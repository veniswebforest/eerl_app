import 'dart:convert';

import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/live/iec_live_plan.dart';
import 'package:iec_executive/features/pickup_points/model/iec_pickup_point.dart';
import 'package:iec_executive/features/source/model/iec_plan_words.dart';
import 'package:iec_executive/features/source/model/iec_source_detail.dart';
import 'package:iec_executive/features/source/view/iec_cancel_pickup_screen.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';

/// My pickup points and one pickup point on the phone's own data. All SQL
/// is in the host app's outbound queries and writes.
abstract final class IecLivePoints {
  /// Both tabs: the pickup points I registered and the ones I look after.
  static Future<IecPickupPointsData> list(OutboundLiveSession session) async {
    final mine = <IecPickupPoint>[], assigned = <IecPickupPoint>[];
    for (final row in await session.queries.iecPickupPointCards()) {
      final waiting = _int(row['waiting']), missed = _int(row['missed']);
      final registeredByMe = row['registered_by_me'] == 1;
      final point = IecPickupPoint(
        id: _text(row['id']),
        name: _text(row['name']),
        paused: row['paused_now'] == 1,
        category: _category(row['pickup_category']),
        material: _text(row['material_mode']) == 'MIXED'
            ? IecMaterialMode.mixed
            : IecMaterialMode.sorted,
        area: _text(row['area_name']),
        lastPickupOn: _day(row['last_pickup_on']),
        // An IEC's phone holds no weights.
        lastPickupKg: null,
        // What waits for me comes first; then a pickup whose day is over.
        attention: waiting > 0
            ? IecRequestsWaiting(waiting)
            : missed > 0
            ? IecMissedPickups(missed)
            : const IecNoOpenIssues(),
        contact: IecPerson(
          name: _text(row['contact_name']),
          phone: _text(row['contact_phone']),
        ),
        supervisor: IecPerson(
          name: _text(row['pickup_supervisor_name']),
          phone: _text(row['pickup_supervisor_phone']),
        ),
        registeredBy: registeredByMe || _text(row['registered_by_name']).isEmpty
            ? null
            : _text(row['registered_by_name']),
      );
      if (registeredByMe) mine.add(point);
      if (row['looked_after_by_me'] == 1) assigned.add(point);
    }
    return IecPickupPointsData(
      registeredByMe: mine,
      registeredByMeCount: mine.length,
      assignedToMe: assigned,
      assignedToMeCount: assigned.length,
    );
  }

  /// One pickup point: what it is, its schedule and payment in force, who
  /// to call, its pickups to come and behind it, and what it sent that
  /// still waits for me ([waiting], from the Inbox). Null when the pickup
  /// point is not on the phone.
  static Future<IecSourceDetail?> detail(
    OutboundLiveSession session,
    String sourceId, {
    required IecLocalizations l10n,
    List<IecInboxRequest> waiting = const [],
  }) async {
    final q = session.queries;
    final source = await q.pickupPointDetail(sourceId);
    if (source == null) return null;
    final today = DateTime.parse(session.clock.today);
    final words = _Words(l10n);

    final mixed = _text(source['material_mode']) == 'MIXED';
    final items = [
      for (final row in await q.sourceItems(sourceId))
        if (_text(row['name']).isNotEmpty) _text(row['name']),
    ];
    final plan = await IecLivePlan.load(session, source);
    final pauses = await q.sourcePauses(sourceId);

    // What can still be called off is "to come"; the rest is history.
    final upcoming = <IecPickupRow>[], recent = <IecPickupRow>[];
    for (final row in await q.upcomingPickups(sourceId)) {
      final pickup = words.pickup(row, today);
      if (pickup == null) continue;
      const open = {'REQUESTED', 'DUE', 'PLANNED'};
      (open.contains(_text(row['status'])) ? upcoming : recent).add(pickup);
    }
    final seen = {
      for (final row in [...upcoming, ...recent]) row.id,
    };
    for (final row in await q.iecPastPickups(sourceId)) {
      final pickup = words.pickup(row, today);
      if (pickup != null && seen.add(pickup.id)) recent.add(pickup);
    }
    recent.sort((a, b) => b.date.compareTo(a.date));

    final monthStart = DateTime(today.year, today.month);
    final monthEnd = DateTime(today.year, today.month + 1, 0);
    String ymd(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    final month = await q.iecMonthPickups(
      sourceId,
      monthStart: ymd(monthStart),
      monthEnd: ymd(monthEnd),
    );

    return IecSourceDetail(
      id: sourceId,
      name: _text(source['name']),
      number: _text(source['number']),
      // Its pauses say it before the server's status does (one just saved or
      // ended here).
      paused: pauses.isEmpty
          ? _text(source['status']) == 'PAUSED'
          : plan.pauseNow != null,
      activeSince: _day(source['decided_at']),
      area: _text(source['area_name']),
      category: words.category(_category(source['pickup_category'])),
      materialMode: mixed ? l10n.materialMixed : l10n.materialSorted,
      material: mixed ? l10n.materialMixed : items.join(', '),
      schedule: plan.scheduleNow?.summary ?? '',
      // Routes are not on an IEC's phone.
      route: _text(source['route_name']),
      agreementTill: _day(source['agreement_ends_on']),
      payment: plan.termsNow?.summary ?? '',
      contactName: _text(source['contact_name']),
      contactRole: _text(source['contact_role']),
      contactPhone: _text(source['contact_phone']),
      supervisorName: _text(source['pickup_supervisor_name']),
      supervisorPhone: _text(source['pickup_supervisor_phone']),
      month: monthStart,
      // An IEC's phone holds no weights: the count alone is shown.
      collectedKg: '',
      collected: _int(month['collected']),
      planned: _int(month['planned']),
      upcoming: upcoming,
      recent: recent,
      waiting: [
        for (final request in waiting)
          if (request.sourceId == sourceId &&
              request.status == IecInboxStatus.waiting)
            IecWaitingRow(request: request, detail: request.detail),
      ],
      plan: plan,
    );
  }

  /// The pickup point called a pickup off: the row and its outbox item
  /// (`POST /due-pickups/{id}/cancel-by-source`) in one transaction.
  static Future<void> cancelPickup(
    OutboundLiveSession session,
    IecPickupRow pickup,
    IecCancelReason reason,
    String? note,
    IecLocalizations l10n,
  ) {
    final typed = note?.trim() ?? '';
    // The server's reasons have no "Renovation": it goes as Other, with the
    // word in the note so the supervisor reads why.
    final (code, text) = switch (reason) {
      IecCancelReason.closed => ('CLOSED', typed),
      IecCancelReason.noWaste => ('NO_MATERIAL', typed),
      IecCancelReason.renovation => (
        'OTHER',
        [l10n.cancelRenovation, if (typed.isNotEmpty) typed].join('. '),
      ),
      IecCancelReason.other => ('OTHER', typed),
    };
    return session.change(
      () => session.writes.cancelBySource(
        duePickupId: pickup.id ?? '',
        reason: code,
        note: text.isEmpty ? null : text,
      ),
    );
  }

  static String _text(Object? value) => value?.toString().trim() ?? '';

  static int _int(Object? value) => (value as num?)?.toInt() ?? 0;

  static DateTime? _day(Object? value) {
    final text = _text(value);
    if (text.isEmpty) return null;
    final parsed = DateTime.tryParse(text);
    if (parsed == null) return null;
    // A time is read as the day in India.
    final at = text.length > 10
        ? parsed.toUtc().add(const Duration(hours: 5, minutes: 30))
        : parsed;
    return DateTime(at.year, at.month, at.day);
  }

  static IecPickupCategory _category(Object? value) => switch (_text(value)) {
    'DAILY' => IecPickupCategory.daily,
    'BI_WEEKLY' => IecPickupCategory.biWeekly,
    'MONTHLY' => IecPickupCategory.monthly,
    'ON_CALL' => IecPickupCategory.onCall,
    'ONE_TIME' => IecPickupCategory.oneTime,
    _ => IecPickupCategory.weekly,
  };
}

class _Words {
  _Words(this.l10n);

  final IecLocalizations l10n;

  String category(IecPickupCategory category) => switch (category) {
    IecPickupCategory.weekly => l10n.categoryWeekly,
    IecPickupCategory.onCall => l10n.categoryOnCall,
    IecPickupCategory.daily => l10n.categoryDaily,
    IecPickupCategory.biWeekly => l10n.categoryBiWeekly,
    IecPickupCategory.monthly => l10n.categoryMonthly,
    IecPickupCategory.oneTime => l10n.categoryOneTime,
  };

  /// A pickup as its row reads: the state, and the time window or the
  /// reason beside it.
  IecPickupRow? pickup(Map<String, Object?> row, DateTime today) {
    final date = IecLivePoints._day(row['due_date']);
    if (date == null) return null;
    final status = IecLivePoints._text(row['status']);
    // "8–10 am", as the schedule above it.
    final window = IecPlanWords.easyTimes(
      [
        IecLivePoints._text(row['window_start']),
        IecLivePoints._text(row['window_end']),
      ].where((part) => part.isNotEmpty).join('–'),
    );
    final state = switch (status) {
      'COLLECTED' => IecPickupState.collected,
      'NOT_COLLECTED' => IecPickupState.zeroKg,
      'SKIPPED' => IecPickupState.skipped,
      'SOURCE_CANCELLED' => IecPickupState.cancelled,
      // Called off by the schedule, a pause or a holiday, not by the source.
      'CANCELLED' => IecPickupState.calledOff,
      'DECLINED' => IecPickupState.declined,
      // Still open and its day is over: an IEC's phone has no trips.
      'DUE' || 'PLANNED' when date.isBefore(today) => IecPickupState.missed,
      _ =>
        IecLivePoints._text(row['origin']) == 'EXTRA'
            ? IecPickupState.extra
            : IecPickupState.scheduled,
    };
    List<Object?> reasons() {
      final raw = row['skip_reasons'];
      if (raw is! String || raw.isEmpty) return const [];
      try {
        final decoded = jsonDecode(raw);
        return decoded is List ? decoded : const [];
      } on FormatException {
        return const [];
      }
    }

    // Why it did not happen, in the words that came with it.
    final why = switch (state) {
      IecPickupState.skipped => [
        ...reasons().map(_skipReason),
        IecLivePoints._text(row['skip_note']),
      ].where((part) => part.isNotEmpty).join(' · '),
      IecPickupState.cancelled => [
        _sourceCancelReason(IecLivePoints._text(row['source_cancel_reason'])),
        IecLivePoints._text(row['source_cancel_note']),
      ].where((part) => part.isNotEmpty).join(' · '),
      IecPickupState.calledOff => IecLivePoints._text(row['cancel_reason']),
      IecPickupState.declined => IecLivePoints._text(row['decline_reason']),
      _ => '',
    };
    final open =
        state == IecPickupState.scheduled || state == IecPickupState.extra;
    // A pickup without a window comes at any time of its day.
    final time = window.isEmpty && open ? l10n.windowAnyTime : window;
    return IecPickupRow(
      id: IecLivePoints._text(row['id']),
      date: date,
      state: state,
      detail: why.isEmpty ? time : why,
      time: time.isEmpty ? null : time,
    );
  }

  /// "Other" says nothing by itself: the note beside it does.
  String _skipReason(Object? code) => switch (code) {
    'SOURCE_CLOSED' => l10n.skipSourceClosed,
    'HOLIDAY' => l10n.skipHoliday,
    'SOURCE_ASKED' => l10n.skipSourceAsked,
    'VEHICLE_UNAVAILABLE' => l10n.skipVehicle,
    'CAPACITY_FULL' => l10n.skipCapacity,
    'NOT_ENOUGH_TIME' => l10n.skipTime,
    _ => '',
  };

  String _sourceCancelReason(String code) => switch (code) {
    'CLOSED' => l10n.cancelClosed,
    'NO_MATERIAL' => l10n.cancelNoWaste,
    'HOLIDAY' => l10n.skipHoliday,
    'SHIFTED' => l10n.cancelShifted,
    _ => '',
  };
}
