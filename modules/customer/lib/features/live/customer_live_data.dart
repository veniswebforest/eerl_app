import 'dart:convert';

import 'package:customer/core/customer_format.dart';
import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/features/pickups/model/customer_pickup_record.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';

/// What the Customer's screens read from the phone's database. All SQL is in
/// the host app's outbound queries (`OutboundQueries`, "Source"); this only
/// turns its rows into the screens' models.
abstract final class CustomerLiveData {
  /// Reads everything Home and the screens behind it show. [collections]
  /// and [milestone] come from the online My collection call, which is not
  /// stored on the phone: they are passed in as last fetched.
  static Future<CustomerHomeData> load(
    OutboundLiveSession session, {
    required CustomerLocalizations l10n,
    required String locale,
    Map<CustomerPeriod, CustomerCollection> collections = const {},
    CustomerMilestone? milestone,
  }) async {
    final q = session.queries;
    final today = DateTime.parse(session.clock.today);
    final words = _Words(l10n, locale);

    final profile = await q.sourceProfile();
    final upcoming = await q.sourceUpcomingPickups();
    final past = await q.sourcePastPickups();
    final requestRows = await q.sourceRequests();
    final extraRows = await q.sourceExtraAsks();
    final toCome = await q.sourceScheduleToCome();

    // kg by item, grouped by pickup.
    final itemsByPickup = <String, List<CustomerPickupItem>>{};
    for (final row in await q.sourcePickupItems()) {
      final name = _text(row['item_name']);
      itemsByPickup
          .putIfAbsent('${row['pickup_id']}', () => [])
          .add(
            CustomerPickupItem(
              name: name.isEmpty ? l10n.mixedWaste : name,
              kg: _number(row['quantity']) ?? 0,
            ),
          );
    }

    // A pickup's complaints and mistake reports, with their replies.
    final asksByPickup = <String, List<CustomerPickupAsk>>{};
    for (final row in requestRows) {
      final pickupId = _text(row['due_pickup_id']);
      final kind = _text(row['kind']);
      if (pickupId.isEmpty) continue;
      if (kind != 'ENTRY_CORRECTION' && kind != 'COMPLAINT') continue;
      asksByPickup
          .putIfAbsent(pickupId, () => [])
          .add(
            CustomerPickupAsk(
              kind: kind == 'COMPLAINT'
                  ? CustomerPickupAskKind.complaint
                  : CustomerPickupAskKind.correction,
              status: switch (_text(row['status'])) {
                'APPROVED' => CustomerPickupAskStatus.approved,
                'DECLINED' => CustomerPickupAskStatus.declined,
                'ANSWERED' => CustomerPickupAskStatus.answered,
                _ => CustomerPickupAskStatus.waiting,
              },
              text: words.reply(row) ?? _orNull(row['details']),
            ),
          );
    }

    // The pickup after a skipped one: the soonest that is still to come.
    final scheduled = [
      for (final row in upcoming)
        if (_text(row['state']) == 'SCHEDULED') row,
    ];
    final pickups = <CustomerPickupRecord>[];
    final seen = <String>{};
    for (final row in [...upcoming, ...past]) {
      final id = '${row['id']}';
      if (!seen.add(id)) continue;
      final date = _day(row['due_date']);
      if (date == null) continue;
      final state = _state(row, today);
      final items = itemsByPickup[id] ?? const <CustomerPickupItem>[];
      final total = _number(row['total_kg']);
      Map<String, Object?>? next;
      if (state == CustomerPickupState.skipped) {
        for (final later in scheduled) {
          final day = _day(later['due_date']);
          if (day != null && day.isAfter(date)) {
            next = later;
            break;
          }
        }
      }
      pickups.add(
        CustomerPickupRecord(
          id: id,
          date: date,
          state: state,
          windowStart: _orNull(row['window_start']),
          windowEnd: _orNull(row['window_end']),
          isExtra: _text(row['origin']) == 'EXTRA',
          expectedKg: _number(row['expected_qty_kg']),
          vehicleNumber: _orNull(row['vehicle_number']),
          driverName: _orNull(row['driver_name']),
          collectedAt: _time(row['collected_at']),
          // A collected pickup with no lines still shows its weight.
          items: items.isEmpty && total != null && total > 0
              ? [CustomerPickupItem(name: l10n.mixedWaste, kg: total)]
              : items,
          photoUrls: [
            for (final url in _list(row['photo_urls']))
              if ('$url'.trim().isNotEmpty) '$url'.trim(),
          ],
          skipReason: state == CustomerPickupState.cancelled
              ? words.cancelReason(row)
              : words.skipReasons(row),
          // Why it did not happen, in the words that came with it: the
          // skip, the decline, or the customer's own cancellation.
          skipNote:
              _orNull(row['skip_note']) ??
              _orNull(row['decline_reason']) ??
              _orNull(row['source_cancel_note']),
          nextDate: next == null ? null : _day(next['due_date']),
          nextWindowStart: next == null ? null : _orNull(next['window_start']),
          nextWindowEnd: next == null ? null : _orNull(next['window_end']),
          asks: asksByPickup[id] ?? const [],
        ),
      );
    }

    CustomerPickup? nextPickup;
    if (scheduled.isNotEmpty) {
      final row = scheduled.first;
      final date = _day(row['due_date']);
      if (date != null) {
        nextPickup = CustomerPickup(
          date: date,
          windowStart: _orNull(row['window_start']),
          windowEnd: _orNull(row['window_end']),
          vehicleNumber:
              _orNull(row['vehicle_number']) ??
              _orNull(profile?['vehicle_number']),
        );
      }
    }

    CustomerLastPickup? lastPickup;
    final last = await q.sourceLastPickup();
    if (last != null) {
      final date = _day(last['due_date']);
      if (date != null) {
        lastPickup = CustomerLastPickup(
          date: date,
          kg: _number(last['total_kg']) ?? 0,
        );
      }
    }

    final requests =
        <CustomerRequest>[
          for (final row in requestRows) words.request(row),
          for (final row in extraRows)
            words.extraAsk(
              row,
              supervisorName: _orNull(profile?['supervisor_name']),
            ),
        ]..sort((a, b) {
          final waiting =
              (b.status == CustomerRequestStatus.waiting ? 1 : 0) -
              (a.status == CustomerRequestStatus.waiting ? 1 : 0);
          return waiting != 0 ? waiting : b.sentOn.compareTo(a.sentOn);
        });

    // A change to the pickup point that is still being checked.
    String? pendingChange;
    for (final row in requestRows) {
      if (_text(row['kind']) == 'PICKUP_POINT_CHANGE' &&
          _text(row['status']) == 'WAITING') {
        pendingChange =
            _orNull(row['proposed_summary']) ?? _orNull(row['details']);
        break;
      }
    }

    final notices = <CustomerNotice>[
      for (final row in await q.sourceNotifications()) ?_notice(row),
    ];

    final area = _orNull(profile?['area']), city = _orNull(profile?['city']);
    final signedInWith = _text(profile?['signed_in_with']) == 'EMAIL'
        ? _orNull(profile?['login_email'])
        : _orNull(session.actor.phone) ?? _orNull(profile?['login_email']);
    final itemNames = [
      for (final item in _list(profile?['items']))
        if (item is Map && _text(item['name']).isNotEmpty) _text(item['name']),
    ];
    final mixed = _text(profile?['material_mode']) == 'MIXED';

    return CustomerHomeData(
      today: today,
      now: DateTime.now(),
      pickupPointName: _text(profile?['name']),
      scheduleDays: CustomerFormat.scheduleIn(
        l10n,
        _orNull(profile?['schedule_summary']),
      ),
      scheduleSummary: CustomerFormat.scheduleIn(
        l10n,
        _orNull(profile?['schedule_summary']),
      ),
      scheduleToCome: CustomerFormat.scheduleIn(
        l10n,
        _orNull(toCome?['proposed_summary']),
      ),
      scheduleToComeFrom: _day(toCome?['from_date']),
      area: area,
      city: city,
      hasUnreadNotifications: await q.sourceUnreadNotifications() > 0,
      collections: collections,
      milestone: milestone,
      nextPickup: nextPickup,
      lastPickup: lastPickup,
      waitingRequests: requests
          .where((r) => r.status == CustomerRequestStatus.waiting)
          .length,
      supervisorName: _orNull(profile?['supervisor_name']),
      // Docs: allows_extra = 0 or status = 'PAUSED' hides Extra pickup.
      extraAllowed:
          profile == null ||
          (profile['allows_extra'] != 0 &&
              _text(profile['status']) != 'PAUSED'),
      iecName: _orNull(profile?['iec_name']),
      pausedDays: _pausedDays(profile, today),
      recentPickups: [
        for (final record in pickups)
          if (!record.state.isUpcoming)
            CustomerPickupRef(
              id: record.id,
              date: record.date,
              outcome: words.outcome(record.state),
            ),
      ].take(12).toList(),
      areas: [
        for (final row in await q.sourceAreas())
          CustomerOption('${row['id']}', _text(row['name'])),
      ],
      businessTypes: [
        for (final row in await q.sourceBusinessTypes())
          CustomerOption('${row['id']}', _text(row['name'])),
      ],
      pickups: pickups,
      notices: notices,
      requests: requests,
      point: CustomerPickupPoint(
        category: _orNull(profile?['category']),
        materialMode: profile == null
            ? null
            : (mixed ? l10n.modeMixed : l10n.modeSorted),
        materialSummary: mixed
            ? l10n.mixedWaste
            : itemNames.isEmpty
            ? null
            : l10n.materialSorted(itemNames.join(', ')),
        zone: _orNull(profile?['zone']),
        registeredOn: _day(profile?['registered_on']),
        agreementTill: _day(profile?['agreement_ends_on']),
        iecPhone: _orNull(profile?['iec_phone']),
        supervisorPhone: _orNull(profile?['supervisor_phone']),
        usualVehicle: _orNull(profile?['vehicle_number']),
        routeName: _orNull(profile?['route_name']),
        contactName: _orNull(profile?['contact_name']),
        contactRole: _orNull(profile?['contact_role']),
        contactPhone: _orNull(profile?['contact_phone']),
        contactEmail: _orNull(profile?['contact_email']),
        pendingChange: pendingChange,
        address: _orNull(profile?['address']),
        lat: _number(profile?['lat']),
        lng: _number(profile?['lng']),
        // The address itself; the area and city only when there is none.
        addressLine: _orNull(profile?['address']) ?? [?area, ?city].join(', '),
        signedInWith: signedInWith,
        collectionHeadName: _orNull(await q.sourceCollectionHeadName()),
      ),
    );
  }

  /// `GET /source/collection`'s answer as the collection screens read it.
  static CustomerCollection collection(
    CustomerPeriod period,
    Map<String, Object?> json,
    DateTime today,
  ) {
    final previous = json['previous'];
    final pct = _number(json['changePct']);
    return CustomerCollection(
      period: period,
      from: _day(json['from']) ?? today,
      to: _day(json['to']) ?? today,
      totalKg: _number(json['totalKg']) ?? 0,
      pickups: (_number(json['pickups']) ?? 0).round(),
      changePct: pct?.round(),
      previousFrom: previous is Map ? _day(previous['from']) : null,
      chart: [
        for (final bar in _list(json['chart']))
          if (bar is Map)
            CustomerChartBar(
              label: _text(bar['label']),
              kg: _number(bar['kg']),
            ),
      ],
      byItem: [
        for (final item in _list(json['byItem']))
          if (item is Map)
            CustomerItemKg(
              name: _text(item['name']),
              kg: _number(item['kg']) ?? 0,
            ),
      ],
    );
  }

  /// The milestone card: the highest one reached, and the next.
  static CustomerMilestone? milestone(Map<String, Object?> json) {
    final milestones = json['milestones'];
    if (milestones is! Map) return null;
    final reached = [
      for (final entry in _list(milestones['reached']))
        if (entry is Map) entry,
    ];
    final since = _day(milestones['since']);
    if (reached.isEmpty || since == null) return null;
    reached.sort(
      (a, b) => (_number(a['kg']) ?? 0).compareTo(_number(b['kg']) ?? 0),
    );
    final next = milestones['next'];
    return CustomerMilestone(
      reached: _text(reached.last['label']),
      since: since,
      next: next is Map ? _orNull(next['label']) : null,
    );
  }

  static CustomerPickupState _state(Map<String, Object?> row, DateTime today) {
    final date = _day(row['due_date']);
    final extra = _text(row['origin']) == 'EXTRA';
    return switch (_text(row['state'])) {
      'SCHEDULED' =>
        date != null && date.isBefore(today)
            ? CustomerPickupState.notCollected
            : extra
            ? CustomerPickupState.confirmed
            : CustomerPickupState.scheduled,
      'REQUESTED' =>
        date != null && date.isBefore(today)
            ? CustomerPickupState.notAnswered
            : CustomerPickupState.requested,
      'DECLINED' => CustomerPickupState.declined,
      'COLLECTED' => CustomerPickupState.collected,
      'NOTHING_COLLECTED' => CustomerPickupState.nothingCollected,
      'SKIPPED' => CustomerPickupState.skipped,
      _ => CustomerPickupState.cancelled,
    };
  }

  /// The pause covering today, as days (at most 90, for the date pickers).
  static Set<DateTime> _pausedDays(
    Map<String, Object?>? profile,
    DateTime today,
  ) {
    final from = _day(profile?['pause_from']);
    if (from == null) return const {};
    final limit = DateTime(today.year, today.month, today.day + 90);
    final to = _day(profile?['pause_to']) ?? limit;
    final days = <DateTime>{};
    for (
      var day = from.isBefore(today) ? today : from;
      !day.isAfter(to) && !day.isAfter(limit);
      day = DateTime(day.year, day.month, day.day + 1)
    ) {
      days.add(day);
    }
    return days;
  }

  /// A notification row. The icon comes from `type`, never the wording.
  static CustomerNotice? _notice(Map<String, Object?> row) {
    final at = _time(row['created_at']);
    if (at == null) return null;
    final type = _text(row['type']);
    final link = Uri.tryParse(_text(row['deep_link']));
    final host = link?.host ?? '';
    final id = (link?.pathSegments.isNotEmpty ?? false)
        ? link!.pathSegments.first
        : null;
    return CustomerNotice(
      id: '${row['id']}',
      kind: switch (type) {
        'SOURCE_PICKUP_SKIPPED' => CustomerNoticeKind.held,
        'SOURCE_PICKUP_COLLECTED' ||
        'SOURCE_WEIGHT_CORRECTED' ||
        'SOURCE_MILESTONE' ||
        'OUTBOUND_REQUEST_DECIDED' => CustomerNoticeKind.done,
        _ => CustomerNoticeKind.pickup,
      },
      title: _text(row['title']),
      body: _text(row['body']),
      at: at,
      target: switch (host) {
        'due-pickups' => CustomerNoticeTarget.pickup,
        'outbound-requests' => CustomerNoticeTarget.requests,
        'source-collection' => CustomerNoticeTarget.collection,
        _ => CustomerNoticeTarget.none,
      },
      pickupId: host == 'due-pickups' ? id : null,
    );
  }

  static String _text(Object? value) => value?.toString().trim() ?? '';

  static String? _orNull(Object? value) {
    final text = _text(value);
    return text.isEmpty ? null : text;
  }

  static double? _number(Object? value) => value is num
      ? value.toDouble()
      : double.tryParse(value?.toString() ?? '');

  /// A day (`YYYY-MM-DD`, or the day of a time in IST).
  static DateTime? _day(Object? value) {
    final text = _text(value);
    if (text.isEmpty) return null;
    if (text.length > 10) {
      final at = _time(text);
      return at == null ? null : DateTime(at.year, at.month, at.day);
    }
    final parsed = DateTime.tryParse(text);
    return parsed == null
        ? null
        : DateTime(parsed.year, parsed.month, parsed.day);
  }

  /// A UTC time as the clock in India reads it.
  static DateTime? _time(Object? value) {
    final parsed = DateTime.tryParse(_text(value));
    if (parsed == null) return null;
    final ist = parsed.toUtc().add(const Duration(hours: 5, minutes: 30));
    return DateTime(
      ist.year,
      ist.month,
      ist.day,
      ist.hour,
      ist.minute,
      ist.second,
    );
  }

  static List<Object?> _list(Object? value) {
    if (value is List) return value;
    if (value is String && value.isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is List) return decoded;
      } on FormatException {
        return const [];
      }
    }
    return const [];
  }
}

/// The words of a row: titles, reasons and who has a request.
class _Words {
  _Words(this.l10n, this.locale);

  final CustomerLocalizations l10n;
  final String locale;

  String day(DateTime date) => CustomerFormat.dayIn(locale, date);

  String kg(double value) =>
      l10n.weightKg(NumberFormat('0.#', locale).format(value));

  String outcome(CustomerPickupState state) => switch (state) {
    CustomerPickupState.collected => l10n.statusCollected,
    CustomerPickupState.nothingCollected => l10n.statusNothingCollected,
    CustomerPickupState.skipped => l10n.statusSkipped,
    CustomerPickupState.cancelled => l10n.statusCancelled,
    CustomerPickupState.declined => l10n.statusDeclined,
    CustomerPickupState.notCollected => l10n.statusNotCollected,
    CustomerPickupState.notAnswered => l10n.statusNotAnswered,
    CustomerPickupState.scheduled => l10n.statusScheduled,
    CustomerPickupState.requested => l10n.statusWaiting,
    CustomerPickupState.confirmed => l10n.statusConfirmed,
  };

  String? skipReasons(Map<String, Object?> row) {
    final words = [
      for (final code in CustomerLiveData._list(row['skip_reasons']))
        switch ('$code') {
          'SOURCE_CLOSED' => l10n.skipSourceClosed,
          'HOLIDAY' => l10n.skipHoliday,
          'SOURCE_ASKED' => l10n.skipSourceAsked,
          'VEHICLE_UNAVAILABLE' => l10n.skipVehicle,
          'CAPACITY_FULL' => l10n.skipCapacity,
          'NOT_ENOUGH_TIME' => l10n.skipTime,
          _ => l10n.skipOther,
        },
    ];
    return words.isEmpty ? null : words.join(' · ');
  }

  /// "Paused" or "Warehouse holiday": the server's own words otherwise.
  String? cancelReason(Map<String, Object?> row) {
    final reason = CustomerLiveData._text(row['cancel_reason']);
    return switch (reason.toLowerCase()) {
      '' => null,
      'paused' => l10n.cancelledPaused,
      'warehouse holiday' => l10n.cancelledHoliday,
      _ => reason,
    };
  }

  String? reason(String code) => switch (code) {
    'BUSINESS_HOURS_CHANGED' => l10n.reasonHoursChanged,
    'MORE_WASTE' => l10n.reasonMoreWaste,
    'LESS_WASTE' => l10n.reasonLessWaste,
    'CLOSED_OR_RENOVATION' => l10n.reasonClosed,
    'FESTIVAL_OR_HOLIDAY' => l10n.reasonFestival,
    'MISSED_PICKUP' => l10n.aboutMissed,
    'STAFF_BEHAVIOUR' => l10n.aboutStaff,
    'WRONG_WEIGHT' => l10n.aboutWeight,
    'FEEDBACK' => l10n.aboutFeedback,
    'OTHER' => l10n.reasonOther,
    _ => null,
  };

  /// "Kiran Shah: “…”", or the reply alone.
  String? reply(Map<String, Object?> row) {
    final text = CustomerLiveData._orNull(row['reply']);
    final name = CustomerLiveData._orNull(row['decided_by_name']);
    // Decided without a word: still say who decided it.
    if (text == null) return name == null ? null : l10n.decidedByName(name);
    return name == null ? text : l10n.replyBy(name, text);
  }

  CustomerRequest request(Map<String, Object?> row) {
    final kind = CustomerLiveData._text(row['kind']);
    final why = reason(CustomerLiveData._text(row['reason']));
    final details = CustomerLiveData._text(row['details']);
    final proposed = CustomerFormat.scheduleIn(
      l10n,
      CustomerLiveData._orNull(row['proposed_summary']),
    );
    final from = CustomerLiveData._day(row['from_date']);
    final to = CustomerLiveData._day(row['to_date']);
    final sent = CustomerLiveData._time(row['raised_at']) ?? DateTime.now();

    final String title;
    var summary = details;
    switch (kind) {
      case 'SCHEDULE_CHANGE':
        title = l10n.requestSchedule;
        final base = proposed ?? details;
        summary = why == null || base == why
            ? base
            : l10n.reasonWith(base, why);
      case 'PAUSE_PICKUPS':
        title = l10n.requestPause;
        final range = from == null
            ? details
            : to == null
            ? l10n.pauseUntilResumed(day(from))
            : l10n.pauseRange(day(from), day(to));
        summary = why == null ? range : l10n.reasonWith(range, why);
      case 'PICKUP_POINT_CHANGE':
        title = l10n.requestPoint;
        summary = proposed ?? details;
      case 'ENTRY_CORRECTION':
        // The pickup's own day is not in the row: the day it was sent is
        // not it, so the title names no day.
        title = l10n.requestCorrectionPlain;
      case 'COMPLAINT':
        title = why == null
            ? l10n.requestComplaint
            : l10n.requestComplaintAbout(why.toLowerCase());
        // The title says what it is about: not the same words again.
        if (why != null && details.toLowerCase() == why.toLowerCase()) {
          summary = '';
        }
      default:
        title = l10n.requestOther;
    }

    final sendTo = CustomerLiveData._text(row['send_to']);
    final follows = (CustomerLiveData._number(row['follow_ups']) ?? 0).round();
    final lastFollow = CustomerLiveData._day(row['last_follow_up_at']);
    return CustomerRequest(
      id: '${row['id']}',
      title: title,
      subject: title.toLowerCase(),
      status: switch (CustomerLiveData._text(row['status'])) {
        'APPROVED' => CustomerRequestStatus.approved,
        'DECLINED' => CustomerRequestStatus.declined,
        'ANSWERED' => CustomerRequestStatus.answered,
        _ => CustomerRequestStatus.waiting,
      },
      summary: summary,
      sentOn: sent,
      // Nobody named means our office.
      withName: CustomerLiveData._orNull(row['assignee_name']),
      withRole: switch (sendTo) {
        'IEC' => l10n.roleIec,
        'SUPERVISOR' => l10n.roleSupervisor,
        'COLLECTION_HEAD' => l10n.roleHead,
        _ => null,
      },
      followUps: follows,
      noAnswerSince: follows > 0 ? lastFollow : null,
      reply: reply(row),
      canFollowUp: row['can_follow_up'] == 1,
      // Waiting and not possible right now: today's is used, or the request
      // is still being sent.
      // A request with no follow-up yet shows no dead button while it is
      // being sent.
      followUpUsedToday:
          CustomerLiveData._text(row['status']) == 'WAITING' &&
          row['can_follow_up'] != 1 &&
          lastFollow != null,
      isComplaint: CustomerLiveData._text(row['kind']) == 'COMPLAINT',
      // The query knows who it is with: only a supervisor or an IEC can be
      // escalated past.
      canGoHigher: sendTo == 'SUPERVISOR' || sendTo == 'IEC',
    );
  }

  /// An extra pickup that is waiting or was declined.
  CustomerRequest extraAsk(Map<String, Object?> row, {String? supervisorName}) {
    final date = CustomerLiveData._day(row['due_date']);
    final window = CustomerFormat.windowIn(
      l10n,
      CustomerLiveData._orNull(row['window_start']),
      CustomerLiveData._orNull(row['window_end']),
    );
    final expected = CustomerLiveData._number(row['expected_qty_kg']);
    return CustomerRequest(
      id: '${row['id']}',
      title: l10n.requestExtra,
      subject: l10n.requestExtra.toLowerCase(),
      status: CustomerLiveData._text(row['state']) == 'DECLINED'
          ? CustomerRequestStatus.declined
          : CustomerRequestStatus.waiting,
      summary: [
        if (date != null) [day(date), ?window].join(', '),
        if (expected != null && expected > 0) l10n.aboutKg(kg(expected)),
      ].join(' · '),
      sentOn: CustomerLiveData._time(row['updated_at']) ?? DateTime.now(),
      // An extra pickup waits for the pickup point's Pickup Supervisor.
      withName: supervisorName,
      withRole: supervisorName == null ? null : l10n.roleSupervisor,
      reply: CustomerLiveData._orNull(row['decline_reason']),
      // Its day went by before anyone answered.
      notAnswered: CustomerLiveData._text(row['words']) == 'Not answered',
    );
  }
}
