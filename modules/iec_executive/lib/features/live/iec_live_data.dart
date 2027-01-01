import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:iec_executive/features/home/model/iec_home_data.dart';
import 'package:iec_executive/features/live/iec_live_notifications.dart';
import 'package:iec_executive/features/live/iec_live_registrations.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/registrations/model/iec_registration.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/view/iec_log_visit_screen.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';

/// What the IEC Executive's screens read from the phone's database, and the
/// writes they make. All SQL is in the host app's outbound queries and writes.
class IecLiveData {
  const IecLiveData({
    required this.home,
    required this.visits,
    this.registrations = const [],
    this.options = const IecSourceOptions(),
    this.signedInUntil,
    this.supportPhone,
    this.supportWhatsapp,
  });

  final String? supportPhone;
  final String? supportWhatsapp;

  final List<IecRegistration> registrations;
  final IecSourceOptions options;
  final DateTime? signedInUntil;

  final IecHomeData home;
  final IecVisitsData visits;

  /// Zeros and empty lists, shown before the first read: never sample data.
  static IecLiveData empty(DateTime today) => IecLiveData(
    home: IecHomeData(
      userName: '',
      today: today,
      areas: const [],
      minutesSinceSync: 0,
      unreadNotifications: 0,
      newLeadsThisWeek: 0,
      followUpsDueToday: 0,
      waitingForApproval: 0,
      rejected: 0,
      collectionHead: null,
      inbox: const IecInboxCounts(),
      pickupPoints: const IecPickupPointCounts(),
    ),
    visits: IecVisitsData(
      today: today,
      leads: const [],
      areas: const [],
      knownMobiles: const {},
    ),
  );

  static Future<IecLiveData> load(
    OutboundLiveSession session, {
    AppDatabase? database,
  }) async {
    final db = database ?? AppDatabase.instance;
    final q = session.queries;
    final today = DateTime.parse(session.clock.today);

    final visitsByLead = <String, List<IecLeadVisit>>{};
    for (final row in await q.iecAllLeadVisits()) {
      visitsByLead
          .putIfAbsent('${row['lead_id']}', () => [])
          .add(
            IecLeadVisit(
              date: _day(row['visited_at']) ?? today,
              state: _state(row['outcome']),
              note: _text(row['note']),
            ),
          );
    }

    // Two cities can each have an area of one name: those say their city.
    final areaRows = await q.areaPicker();
    final sameName = <String, int>{};
    for (final row in areaRows) {
      sameName.update(_text(row['name']), (n) => n + 1, ifAbsent: () => 1);
    }
    final areas = [
      for (final row in areaRows)
        (
          id: '${row['id']}',
          name: sameName[_text(row['name'])] == 1
              ? _text(row['name'])
              : '${_text(row['name'])}, ${_text(row['city_name'])}',
        ),
    ];
    final areaNames = {for (final area in areas) area.id: area.name};

    final inbox = await q.iecInboxCounts();
    final leads = <IecLead>[];
    final mobiles = <String, String>{};
    for (final row in await q.iecLeadCards()) {
      final id = '${row['id']}';
      final phone = _text(row['contact_phone']);
      final name = _text(row['name']);
      final address = _text(row['address']);
      final digits = phone.replaceAll(RegExp(r'\D'), '');
      if (digits.length >= 10) {
        mobiles[digits.substring(digits.length - 10)] = name;
      }
      leads.add(
        IecLead(
          id: id,
          name: name,
          type: IecLeadType.other,
          categoryName: _text(row['category_name']),
          contact: _text(row['contact_name']),
          mobile: phone,
          address: address,
          street: address.split(',').first,
          area: areaNames['${row['area_id']}'] ?? _text(row['area_name']),
          followUpOn: _day(row['next_follow_up_on']),
          lat: (row['lat'] as num?)?.toDouble(),
          lng: (row['lng'] as num?)?.toDouble(),
          registered: row['status'] == 'CONVERTED',
          // The same rule as Home's count.
          newThisWeek:
              _text(row['created_at']).compareTo(session.clock.weekStart) >= 0,
          // A customer suggested this business (4 Dec 2026).
          recommendedBy: _text(row['recommended_by_name']).isEmpty
              ? null
              : _text(row['recommended_by_name']),
          // A lead saved without a visit still has its own status.
          visits:
              visitsByLead[id] ??
              [
                IecLeadVisit(
                  date: _day(row['created_at']) ?? today,
                  state: _state(row['status']),
                  note: _text(row['notes']),
                ),
              ],
        ),
      );
    }

    List<IecChoice> choices(List<Map<String, Object?>> rows) => [
      for (final row in rows) (id: '${row['id']}', name: '${row['name']}'),
    ];
    final options = IecSourceOptions(
      categories: choices(await q.sourceCategoryPicker()),
      areas: areas,
      warehouses: choices(await q.warehousePicker()),
      items: choices(await q.sortedItemPicker()),
    );
    final registrations = await IecLiveRegistrations.load(q, options, today);

    final counts = await q.iecHomeCounts() ?? const {};
    final points = await q.iecPickupPoints();
    final registeredByMe = await q.iecRegisteredSources();
    final headName = await db.getSyncMeta('outbound_collection_head_name');
    final headPhone = await db.getSyncMeta('outbound_collection_head_phone');
    final synced = DateTime.tryParse(
      await db.getSyncMeta('last_bootstrap_at') ?? '',
    );
    final active = {'ACTIVE', 'PAUSED'};

    return IecLiveData(
      registrations: registrations,
      options: options,
      signedInUntil: _day(await db.getSyncMeta('session_expires_at')),
      supportPhone: await db.getSyncMeta('outbound_support_phone'),
      supportWhatsapp: await db.getSyncMeta('outbound_support_whatsapp'),
      visits: IecVisitsData(
        today: today,
        leads: leads,
        areas: [for (final a in areas) a.name],
        areaChoices: areas,
        categories: choices(await q.sourceCategoryPicker()),
        knownMobiles: mobiles,
      ),
      home: IecHomeData(
        userName: session.actor.name,
        today: today,
        areas: [for (final row in await q.iecMyAreaNames()) '${row['name']}'],
        minutesSinceSync: synced == null
            ? 0
            : DateTime.now().difference(synced).inMinutes.clamp(0, 100000),
        unreadNotifications: await q.roleUnreadCount(IecLiveNotifications.role),
        newLeadsThisWeek: _int(counts['new_leads_this_week']),
        followUpsDueToday: (await q.followUpsDue()).length,
        waitingForApproval: _int(counts['waiting_for_approval']),
        rejected: _int(counts['rejected']),
        collectionHead: headName == null || headName.isEmpty
            ? null
            : IecContact(name: headName, phone: headPhone ?? ''),
        // What customers sent to this IEC and still waits (25 Dec 2026).
        inbox: IecInboxCounts(
          toApprove: _int(inbox['to_approve']),
          complaints: _int(inbox['complaints']),
        ),
        pickupPoints: IecPickupPointCounts(
          total: points.length,
          registeredByMe: registeredByMe
              .where((row) => active.contains(row['status']))
              .length,
          // As the list marks them: missed pickups, or requests that wait.
          needAttention: (await q.iecPickupPointCards())
              .where(
                (row) =>
                    row['looked_after_by_me'] == 1 &&
                    (_int(row['missed']) > 0 || _int(row['waiting']) > 0),
              )
              .length,
        ),
      ),
    );
  }

  /// "Log a visit": the lead and today's visit, each with its outbox item.
  /// Answers the new lead's id.
  static Future<String> saveNewVisit(
    OutboundLiveSession session,
    IecVisitResult result,
  ) async {
    final lead = result.lead;
    final visit = lead.visits.first;
    final leadId = session.newId();
    final followUp = _isoDay(lead.followUpOn);
    final path = result.photoPath;
    final photoId = path == null
        ? null
        : await session.stagePhoto(
            localPath: path,
            ownerTable: 'source_leads',
            ownerId: leadId,
            field: 'photo_urls',
            purpose: 'LEAD_PHOTO',
          );
    await session.change(() async {
      await session.writes.saveLead(
        id: leadId,
        name: lead.name,
        categoryId: result.categoryId,
        contactName: lead.contact,
        contactPhone: lead.mobile,
        lat: result.lat,
        lng: result.lng,
        address: lead.address,
        areaId: result.areaId,
        photoIds: [?photoId],
        status: _status(visit.state),
        nextFollowUpOn: followUp,
      );
      await session.writes.addVisit(
        visitId: session.newId(),
        leadId: leadId,
        visitedAt: session.clock.now,
        outcome: _status(visit.state),
        note: visit.note,
        nextFollowUpOn: followUp,
      );
    });
    return leadId;
  }

  /// A follow-up, a close or a reopen of an existing lead. [reason] is the
  /// "not interested" reason, which the server keeps at the start of the note.
  static Future<void> addVisit(
    OutboundLiveSession session,
    IecLead lead, {
    String? reason,
  }) {
    final visit = lead.visits.first;
    final note = [?reason, if (visit.note.isNotEmpty) visit.note].join('. ');
    return session.change(
      () => session.writes.addVisit(
        visitId: session.newId(),
        leadId: lead.id!,
        visitedAt: session.clock.now,
        outcome: _status(visit.state),
        note: note,
        nextFollowUpOn: _isoDay(lead.followUpOn),
      ),
    );
  }

  static String _status(IecLeadState state) => switch (state) {
    IecLeadState.newLead => 'NEW',
    IecLeadState.needsFollowUp => 'FOLLOW_UP',
    IecLeadState.interested => 'INTERESTED',
    IecLeadState.notInterested => 'NOT_INTERESTED',
  };

  static IecLeadState _state(Object? status) => switch (status) {
    'FOLLOW_UP' => IecLeadState.needsFollowUp,
    'INTERESTED' || 'CONVERTED' => IecLeadState.interested,
    'NOT_INTERESTED' => IecLeadState.notInterested,
    _ => IecLeadState.newLead,
  };

  static String _text(Object? value) => value?.toString().trim() ?? '';

  static int _int(Object? value) => (value as num?)?.toInt() ?? 0;

  /// A `YYYY-MM-DD` day, or the IST day of a UTC time.
  static DateTime? _day(Object? value) {
    final text = _text(value);
    var time = DateTime.tryParse(text);
    if (time == null) return null;
    if (text.length > 10) {
      time = time.toUtc().add(const Duration(hours: 5, minutes: 30));
    }
    return DateTime(time.year, time.month, time.day);
  }

  static String? _isoDay(DateTime? day) => day == null
      ? null
      : '${day.year}-${day.month.toString().padLeft(2, '0')}-'
            '${day.day.toString().padLeft(2, '0')}';
}
