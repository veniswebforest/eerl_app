import 'package:eerl_app/features/outbound/data/outbound_writes.dart';
import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/request/model/iec_request_outcome.dart';
import 'package:iec_executive/features/request/model/iec_request_review.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';

/// The IEC's Inbox on the phone's own data (outbound SQLite doc, 25 Dec
/// 2026, IEC-M05): what a customer sends to its IEC, and the decision on
/// it. All SQL is in the host app's outbound queries and writes.
abstract final class IecLiveInbox {
  /// Every tab: To approve, Complaints, Recommendations and Done.
  static Future<IecInboxData> load(
    OutboundLiveSession session, {
    required IecLocalizations l10n,
    required String locale,
  }) async {
    final q = session.queries;
    final words = _Words(l10n, locale);

    Future<List<IecInboxRequest>> tab(String name) async => [
      for (final row in await q.iecInboxRequests(name))
        await words.request(session, row),
    ];

    final counts = await q.iecInboxCounts();
    int count(String key) => (counts[key] as num?)?.toInt() ?? 0;
    return IecInboxData(
      toApprove: await tab('TO_APPROVE'),
      complaintList: await tab('COMPLAINTS'),
      doneList: await tab('DONE'),
      recommendationList: [
        for (final row in await q.iecRecommendations())
          IecInboxLead(
            id: _text(row['id']),
            name: _text(row['name']),
            recommendedBy: _text(row['recommended_by_name']),
            contact: _orNull(row['contact_name']),
            phone: _orNull(row['contact_phone']),
            address: _orNull(row['address']),
            createdOn: _time(row['created_at']),
          ),
      ],
      complaints: count('complaints'),
      recommendations: count('recommendations'),
      done: count('done'),
    );
  }

  /// Approve, Decline or Answer: the row marked pending and its outbox item
  /// (`POST /outbound-requests/{id}/decide`) in one transaction.
  static Future<void> decide(
    OutboundLiveSession session,
    IecInboxRequest request,
    IecRequestOutcome outcome,
    String? reply,
  ) => session.change(
    () => session.writes.decideRequest(
      requestId: request.id ?? '',
      decision: switch (outcome) {
        IecRequestOutcome.approved => RequestDecision.approve,
        IecRequestOutcome.declined => RequestDecision.decline,
        IecRequestOutcome.answered => RequestDecision.answer,
      },
      reply: reply,
    ),
  );

  static String _text(Object? value) => value?.toString().trim() ?? '';

  static String? _orNull(Object? value) {
    final text = _text(value);
    return text.isEmpty ? null : text;
  }

  /// A UTC time as the clock in India reads it.
  static DateTime? _time(Object? value) {
    final parsed = DateTime.tryParse(_text(value));
    if (parsed == null) return null;
    final ist = parsed.toUtc().add(const Duration(hours: 5, minutes: 30));
    return DateTime(ist.year, ist.month, ist.day, ist.hour, ist.minute);
  }

  static DateTime? _day(Object? value) {
    final parsed = DateTime.tryParse(_text(value));
    return parsed == null
        ? null
        : DateTime(parsed.year, parsed.month, parsed.day);
  }
}

/// The words of a request row: its kind, its reason and what it asks.
class _Words {
  _Words(this.l10n, this.locale);

  final IecLocalizations l10n;
  final String locale;

  String day(DateTime date) => DateFormat('EEE d MMM', locale).format(date);

  String? reason(String code) => switch (code) {
    'BUSINESS_HOURS_CHANGED' => l10n.reqReasonHours,
    'MORE_WASTE' => l10n.reqReasonMore,
    'LESS_WASTE' => l10n.reqReasonLess,
    'CLOSED_OR_RENOVATION' => l10n.reqReasonClosed,
    'FESTIVAL_OR_HOLIDAY' => l10n.reqReasonFestival,
    'MISSED_PICKUP' => l10n.aboutMissed,
    'STAFF_BEHAVIOUR' => l10n.aboutStaff,
    'WRONG_WEIGHT' => l10n.aboutWeight,
    'FEEDBACK' => l10n.aboutFeedback,
    'OTHER' => l10n.reqReasonOther,
    _ => null,
  };

  Future<IecInboxRequest> request(
    OutboundLiveSession session,
    Map<String, Object?> row,
  ) async {
    final q = session.queries;
    final kindCode = IecLiveInbox._text(row['kind']);
    final sourceId = IecLiveInbox._text(row['source_id']);
    final details = IecLiveInbox._text(row['details']);
    final asked = IecLiveInbox._orNull(row['proposed_summary']);
    final why = reason(IecLiveInbox._text(row['reason']));
    final from = IecLiveInbox._day(row['from_date']);
    final to = IecLiveInbox._day(row['to_date']);
    // The note is what the customer typed; when it only repeats the reason
    // it is not shown twice.
    final note = details.isEmpty || details == why ? null : details;

    final IecRequestKind kind;
    final IecRequestChange change;
    final String card;
    switch (kindCode) {
      case 'COMPLAINT':
        kind = IecRequestKind.complaint;
        final pickupId = IecLiveInbox._orNull(row['due_pickup_id']);
        final pickup = pickupId == null
            ? null
            : await q.iecComplaintPickup(pickupId);
        final pickupDay = IecLiveInbox._day(pickup?['due_date']);
        final window = [
          IecLiveInbox._orNull(pickup?['window_start']),
          IecLiveInbox._orNull(pickup?['window_end']),
        ].whereType<String>().join('–');
        change = IecComplaintChange(
          about: why ?? l10n.reqReasonOther,
          // Nothing more than the reason was written.
          details: note ?? '',
          pickup: pickupDay == null
              ? null
              : [day(pickupDay), if (window.isNotEmpty) window].join(', '),
          hasPhoto: IecLiveInbox._orNull(row['photo_url']) != null,
        );
        card = [?why, ?note].join(' · ');
      case 'PAUSE_PICKUPS':
        kind = IecRequestKind.pausePickups;
        final range = from == null
            ? details
            : to == null
            ? l10n.pauseUntilResumed(day(from))
            : l10n.pauseRange(day(from), day(to));
        change = IecValueChange(
          now: l10n.pauseNone,
          askedFor: range,
          reason: why,
          note: note,
        );
        card = range;
      case 'SCHEDULE_CHANGE':
        kind = IecRequestKind.scheduleChange;
        final now = sourceId.isEmpty
            ? null
            : await q.iecCurrentScheduleSummary(sourceId);
        change = IecValueChange(
          now: IecLiveInbox._orNull(now) ?? '—',
          askedFor: asked ?? details,
          reason: why,
          note: note,
          from: from,
        );
        card = asked ?? details;
      default:
        // A change to the pickup point: person, address, pin or area.
        kind = IecRequestKind.pointDetails;
        final now = sourceId.isEmpty ? null : await q.iecSourceNow(sourceId);
        change = IecValueChange(
          now: [
            [
              IecLiveInbox._orNull(now?['contact_name']),
              IecLiveInbox._orNull(now?['contact_role']),
            ].whereType<String>().join(' · '),
            IecLiveInbox._orNull(now?['contact_phone']),
            IecLiveInbox._orNull(now?['contact_email']),
            IecLiveInbox._orNull(now?['address']),
            IecLiveInbox._orNull(now?['area_name']),
          ].whereType<String>().where((part) => part.isNotEmpty).join('\n'),
          askedFor: asked ?? details,
          note: asked == null ? null : note,
        );
        card = asked ?? details;
    }

    final sent = IecLiveInbox._time(row['sent_at']) ?? DateTime.now();
    return IecInboxRequest(
      id: IecLiveInbox._text(row['id']),
      kind: kind,
      sourceName: IecLiveInbox._text(row['source_name']),
      detail: card,
      sentOn: sent,
      status: switch (IecLiveInbox._text(row['status'])) {
        'APPROVED' => IecInboxStatus.approved,
        'DECLINED' => IecInboxStatus.declined,
        'ANSWERED' => IecInboxStatus.answered,
        _ => IecInboxStatus.waiting,
      },
      reply: IecLiveInbox._orNull(row['reply']),
      sourceId: sourceId.isEmpty ? null : sourceId,
      review: IecRequestReview(
        askedBy: [
          IecLiveInbox._text(row['raised_by_name']),
          ?IecLiveInbox._orNull(row['raised_by_phone']),
        ].where((part) => part.isNotEmpty).join(' · '),
        sentAt: sent,
        change: change,
      ),
    );
  }
}
