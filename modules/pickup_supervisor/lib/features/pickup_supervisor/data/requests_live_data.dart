import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// A request kind in words.
String requestKindLabel(DriverLocalizations l10n, String? kind) =>
    switch (kind) {
      'VEHICLE' => l10n.liveKindVehicle,
      'LABOUR' => l10n.liveKindLabour,
      'PICKUP_POINT_CHANGE' => l10n.liveKindPointChange,
      'START_PICKUPS' => l10n.liveKindStart,
      'STOP_PICKUPS' => l10n.liveKindStop,
      'PAUSE_PICKUPS' => l10n.liveKindPause,
      'SCHEDULE_CHANGE' => l10n.liveKindSchedule,
      'ROUTE_OR_VEHICLE' => l10n.liveKindRoute,
      'ENTRY_CORRECTION' => l10n.liveKindCorrection,
      'COMPLAINT' => l10n.liveKindComplaint,
      _ => l10n.liveKindOther,
    };

/// A customer's reason code in words; null when there is none.
String? requestReasonLabel(DriverLocalizations l10n, String? code) =>
    switch (code) {
      'MISSED_PICKUP' => l10n.psReasonMissed,
      'STAFF_BEHAVIOUR' => l10n.psReasonStaff,
      'WRONG_WEIGHT' => l10n.psReasonWrongWeight,
      'FEEDBACK' => l10n.psReasonFeedback,
      'WEIGHT' => l10n.psReasonWeight,
      'ITEM' => l10n.psReasonItem,
      'DATE_OR_TIME' => l10n.psReasonDate,
      'VEHICLE' => l10n.psReasonVehicle,
      'OTHER' => l10n.otherIssue,
      _ => null,
    };

/// One line of a correction: what was recorded and what it should be. Both
/// the same when the asker left it as it is.
class CorrectionChange {
  const CorrectionChange({
    required this.item,
    required this.before,
    required this.after,
  });

  final String item;
  final String before;
  final String after;

  bool get changed => before != after;
}

/// An ISO time or `YYYY-MM-DD` day as "27 Nov" (IST).
String requestDay(String? value) {
  final at = DateTime.tryParse(value ?? '');
  if (at == null) return '';
  final ist = value!.length > 10
      ? at.toUtc().add(const Duration(hours: 5, minutes: 30))
      : at;
  return DateFormat('d MMM').format(ist);
}

/// One card on Approval requests: a request sent to me, or an extra pickup
/// an IEC asked for (outbound doc, Pickup Supervisor screens · Approval
/// Requests).
class LiveApproval {
  const LiveApproval({
    required this.id,
    required this.isExtraPickup,
    required this.title,
    required this.source,
    required this.detail,
    required this.time,
    required this.status,
    this.sourceName = '',
    this.raisedBy = '',
    this.dayPassed = false,
    this.isComplaint = false,
    this.isCorrection = false,
    this.sourceId,
    this.tripNumber = '',
    this.reason,
    this.dates,
    this.pickupDay,
    this.changes = const [],
    this.photoUrl,
    this.reply = '',
  });

  /// The pickup point it is about.
  final String? sourceId;
  final String tripNumber;

  /// The customer's reason, in words.
  final String? reason;

  /// "From 2 Jan to 5 Jan": the days an IEC's request is for.
  final String? dates;

  /// The day of the pickup a customer's complaint or mistake report is about.
  final String? pickupDay;

  /// A correction's before and after, per item (or the whole weight).
  final List<CorrectionChange> changes;
  final String? photoUrl;

  /// What was answered (Done).
  final String reply;

  /// A customer's complaint: it is answered, never approved or declined
  /// (the server's `422 NOT_FOR_KIND`).
  final bool isComplaint;

  /// A driver's correction: approving it changes the stop's record. Every
  /// other request is only answered.
  final bool isCorrection;

  /// An extra pickup whose day went by before anyone answered: accepting
  /// answers `409 DATE_PASSED`, so only Decline is offered.
  final bool dayPassed;

  /// The pickup point and who asked (the popups' words).
  final String sourceName;
  final String raisedBy;

  final String id;
  final bool isExtraPickup;
  final String title;
  final String source;
  final String detail;
  final String time;

  /// WAITING / REQUESTED, APPROVED / DUE…, DECLINED.
  final String status;

  bool get declined => status == 'DECLINED';

  bool get answered => status == 'ANSWERED';

  static String _kg(num kg) =>
      kg == kg.roundToDouble() ? '${kg.round()}' : '$kg';

  static Future<List<LiveApproval>> load(
    OutboundLiveSession session,
    DriverLocalizations l10n, {
    required bool toApprove,
  }) async {
    final rows = await session.queries.approvalRequests(toApprove: toApprove);
    final changes = <String, List<CorrectionChange>>{
      for (final row in rows)
        if (row['what'] == 'REQUEST' && row['proposed'] != null)
          row['id']! as String: await _changes(
            session,
            l10n,
            row['id']! as String,
          ),
    };
    String? dates(Map<String, Object?> row) {
      final from = requestDay(row['from_date'] as String?);
      final to = requestDay(row['to_date'] as String?);
      if (from.isEmpty) return null;
      return to.isEmpty ? l10n.psFromDate(from) : l10n.psFromToDate(from, to);
    }

    return [
      for (final row in rows)
        if (row['what'] == 'EXTRA_PICKUP')
          LiveApproval(
            id: row['id']! as String,
            isExtraPickup: true,
            title: l10n.attentionExtraPickup,
            source: row['source_name'] as String? ?? '',
            // The day, the time window ("Any time" when none), the expected
            // kg, the note, and who asked when it was not the pickup point.
            detail: [
              requestDay(row['from_date'] as String?),
              row['window_start'] == null || row['window_end'] == null
                  ? l10n.liveAnyTime
                  : formatShiftRange(
                      row['window_start']! as String,
                      row['window_end']! as String,
                    ),
              if (row['expected_qty_kg'] != null)
                l10n.apAboutKg(_kg(row['expected_qty_kg']! as num)),
              if ((row['details'] as String?)?.trim().isNotEmpty ?? false)
                (row['details']! as String).trim(),
              if ((row['raised_by_name'] as String?)?.trim().isNotEmpty ??
                  false)
                if (row['raised_by_name'] != row['source_name'])
                  l10n.apAskedBy((row['raised_by_name']! as String).trim()),
            ].where((s) => s.isNotEmpty).join(' · '),
            time: l10n.liveSentOn(requestDay(row['sent_at'] as String?)),
            status: row['status'] as String? ?? '',
            sourceName: row['source_name'] as String? ?? '',
            raisedBy: row['raised_by_name'] as String? ?? '',
            sourceId: row['source_id'] as String?,
            reply: (row['reply'] as String?)?.trim() ?? '',
            // Once answered, the day no longer matters.
            dayPassed: toApprove && row['day_passed'] == 1,
          )
        else
          LiveApproval(
            id: row['id']! as String,
            isExtraPickup: false,
            title: requestKindLabel(l10n, row['kind'] as String?),
            source: row['source_name'] as String? ?? '',
            tripNumber: row['trip_number'] as String? ?? '',
            sourceId: row['source_id'] as String?,
            reason: requestReasonLabel(l10n, row['reason'] as String?),
            dates: dates(row),
            changes: changes[row['id']] ?? const [],
            photoUrl: row['photo_url'] as String?,
            reply: (row['reply'] as String?)?.trim() ?? '',
            detail: row['details'] as String? ?? '',
            time: l10n.liveSentOn(requestDay(row['sent_at'] as String?)),
            status: row['status'] as String? ?? '',
            sourceName: row['source_name'] as String? ?? '',
            // A customer asks as its pickup point.
            raisedBy:
                (row['raised_as'] == 'SOURCE'
                        ? row['source_name']
                        : row['raised_by_name'])
                    as String? ??
                '',
            pickupDay:
                row['raised_as'] == 'SOURCE' && row['pickup_date'] != null
                ? requestDay(row['pickup_date'] as String?)
                : null,
            isComplaint: row['kind'] == 'COMPLAINT',
            isCorrection: row['kind'] == 'ENTRY_CORRECTION',
          ),
    ];
  }

  /// Before → after of a correction: per item, or a Mixed stop's weight.
  static Future<List<CorrectionChange>> _changes(
    OutboundLiveSession session,
    DriverLocalizations l10n,
    String id,
  ) async {
    final q = session.queries;
    final mixed = await q.correctionMixed(id);
    final askedKg = mixed?['asked_kg'] as num?;
    if (askedKg != null) {
      final now = mixed?['now_kg'] as num?;
      return [
        CorrectionChange(
          item: l10n.psTotalWeight,
          before: now == null ? '—' : '${_kg(now)} kg',
          after: '${_kg(askedKg)} kg',
        ),
      ];
    }
    return [
      for (final row in await q.correctionLines(id))
        if (row['now_qty'] case final num now)
          CorrectionChange(
            item: row['item_name'] as String? ?? '',
            before: '${_kg(now)} ${_unit(row['unit'])}'.trim(),
            after:
                '${_kg(row['asked_qty'] as num? ?? now)} ${_unit(row['unit'])}'
                    .trim(),
          ),
    ];
  }

  static String _unit(Object? unit) => '${unit ?? ''}'.toLowerCase();
}

/// One of my requests to the Collection Head (outbound doc, My Requests).
class LiveMyRequest {
  const LiveMyRequest({
    required this.id,
    required this.title,
    required this.status,
    required this.description,
    required this.response,
    required this.sent,
    required this.canFollowUp,
    this.assignee = '',
    this.followUps = 0,
  });

  /// Who has it now; empty: the office.
  final String assignee;
  final int followUps;

  final String id;
  final String title;

  /// WAITING | APPROVED | DECLINED.
  final String status;
  final String description;
  final String response;
  final String sent;
  final bool canFollowUp;

  static Future<List<LiveMyRequest>> load(
    OutboundLiveSession session,
    DriverLocalizations l10n,
  ) async {
    final rows = await session.queries.myRequests();
    return [
      for (final r in rows)
        LiveMyRequest(
          id: r['id']! as String,
          title: l10n.liveKindFor(
            requestKindLabel(l10n, r['kind'] as String?),
            (r['route_name'] ?? r['trip_number'] ?? r['source_name'] ?? '')
                as String,
          ),
          status: r['status'] as String? ?? 'WAITING',
          description: [
            r['details'] as String? ?? '',
            if (r['from_date'] != null)
              [
                requestDay(r['from_date'] as String?),
                if (r['to_date'] != null) requestDay(r['to_date'] as String?),
              ].join(' – '),
          ].where((s) => s.isNotEmpty).join(' · '),
          assignee: (r['assignee_name'] as String?)?.trim() ?? '',
          followUps: (r['follow_ups'] as num?)?.toInt() ?? 0,
          response: r['decided_by_name'] == null
              ? l10n.psWaitingWith(
                  (r['assignee_name'] as String?)?.trim().isNotEmpty ?? false
                      ? (r['assignee_name']! as String).trim()
                      : l10n.liveTheOffice,
                )
              : [
                  l10n.liveAnsweredBy(
                    r['decided_by_name']! as String,
                    requestDay(r['decided_at'] as String?),
                  ),
                  if ((r['reply'] as String?)?.isNotEmpty ?? false)
                    r['reply']! as String,
                ].join(' · '),
          sent: l10n.liveSentOn(requestDay(r['raised_at'] as String?)),
          canFollowUp: r['can_follow_up'] == 1,
        ),
    ];
  }
}

/// A trip or route the "For" sheet of Ask the Collection Head offers.
String routeChoiceTime(Map<String, Object?> route) =>
    '${formatClock(route['start_time'] as String? ?? '')} – '
    '${formatClock(route['end_time'] as String? ?? '')}';
