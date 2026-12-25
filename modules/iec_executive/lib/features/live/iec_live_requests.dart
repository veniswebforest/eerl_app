import 'package:iec_executive/features/my_requests/model/iec_my_request.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/features/outbound/data/outbound_writes.dart';
import 'package:iec_executive/features/approval/model/iec_approval_request.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';

/// Ask for approval on the phone's own data: the pickup points to ask about
/// and the save. All SQL is in the host app's outbound queries and writes.
abstract final class IecLiveRequests {
  /// The pickup points the IEC looks after, each with its Pickup Supervisor.
  static Future<List<IecApprovalPoint>> points(
    OutboundLiveSession session,
  ) async {
    String text(Object? value) => value?.toString().trim() ?? '';
    return [
      for (final row in await session.queries.iecPickupPoints())
        IecApprovalPoint(
          name: text(row['name']),
          area: text(row['area_name']),
          supervisorName: text(row['pickup_supervisor_name']),
          id: text(row['id']),
          supervisorId: text(row['pickup_supervisor_id']),
        ),
    ];
  }

  /// Saves the request: the `outbound_requests` row, marked pending, and
  /// its outbox item (`PUT /outbound-requests/{id}`) in one transaction.
  /// Until the server's row arrives the phone shows who has it: the pickup
  /// point's Pickup Supervisor, or the Collection Head of `me.outbound`.
  ///
  /// Throws a [LocalWriteValidationException] with the sentence to show
  /// when it cannot be saved. Returns the new request's id.
  static Future<String> save(
    OutboundLiveSession session,
    IecApprovalRequest request,
    IecLocalizations l10n,
  ) async {
    final sourceId = request.point.id ?? '';
    if (sourceId.isEmpty) {
      throw LocalWriteValidationException(l10n.requestNotSentMessage);
    }
    final toHead = request.sendTo == IecSendTo.collectionHead;
    // The server refuses it too (422 NO_SUPERVISOR): say so before saving.
    if (!toHead && request.point.supervisorName.trim().isEmpty) {
      throw LocalWriteValidationException(l10n.noSupervisorForPoint);
    }
    String ymd(DateTime day) => DateFormat('yyyy-MM-dd').format(day);
    String? filled(Object? value) {
      final text = value?.toString().trim() ?? '';
      return text.isEmpty ? null : text;
    }

    final head = toHead ? await session.queries.collectionHead() : null;
    final headId = toHead ? await session.queries.collectionHeadId() : null;
    final to = request.to;
    final id = session.newId();
    await session.change(
      () => session.writes.askRequest(
        OutboundRequestDraft(
          id: id,
          kind: request.kind.code,
          raisedAs: 'IEC',
          sendTo: request.sendTo.code,
          details: request.details.trim(),
          assigneeId: toHead
              ? filled(headId)
              : filled(request.point.supervisorId),
          assigneeName: toHead
              ? filled(head?['name'])
              : filled(request.point.supervisorName),
          sourceId: sourceId,
          sourceName: request.point.name,
          fromDate: ymd(request.from),
          // Only a pause has a last day.
          toDate: request.kind == IecApprovalKind.pausePickups && to != null
              ? ymd(to)
              : null,
        ),
      ),
    );
    return id;
  }

  /// My requests as the screen reads them, waiting first.
  static Future<IecMyRequestsData> myRequests(
    OutboundLiveSession session,
  ) async {
    String text(Object? value) => value?.toString().trim() ?? '';
    final head = await session.queries.collectionHead();
    final requests = <IecMyRequest>[];
    for (final row in await session.queries.myRequests()) {
      final sent = DateTime.tryParse(text(row['raised_at']));
      // The day in India.
      final ist = sent?.toUtc().add(const Duration(hours: 5, minutes: 30));
      final waiting = text(row['status']) == 'WAITING';
      requests.add(
        IecMyRequest(
          id: text(row['id']),
          kind: IecApprovalKind.values.firstWhere(
            (kind) => kind.code == text(row['kind']),
            orElse: () => IecApprovalKind.other,
          ),
          pointName: text(row['source_name']),
          summary: text(row['details']),
          status: switch (text(row['status'])) {
            'APPROVED' => IecRequestStatus.approved,
            'DECLINED' => IecRequestStatus.declined,
            _ => IecRequestStatus.waiting,
          },
          sentTo: text(row['send_to']) == IecSendTo.collectionHead.code
              ? IecSendTo.collectionHead
              : IecSendTo.supervisor,
          // Nobody named: the office has it.
          receiverName: text(row['assignee_name']),
          sentOn: ist == null
              ? DateTime.parse(session.clock.today)
              : DateTime(ist.year, ist.month, ist.day),
          reply: text(row['reply']).isEmpty ? null : text(row['reply']),
          followUps: (row['follow_ups'] as num?)?.toInt() ?? 0,
          // Once an IST day: the query says whether today's is still free.
          followedUpToday: waiting && row['can_follow_up'] != 1,
        ),
      );
    }
    return IecMyRequestsData(
      today: DateTime.parse(session.clock.today),
      collectionHeadName: text(head?['name']),
      requests: requests,
    );
  }

  /// Follow up a waiting request: once an IST day.
  static Future<void> followUp(
    OutboundLiveSession session,
    IecMyRequest request,
  ) => session.change(() => session.writes.followUpRequest(request.id ?? ''));

  /// Escalate a request to a Pickup Supervisor, after 3 follow-ups.
  static Future<void> escalate(
    OutboundLiveSession session,
    IecMyRequest request,
  ) => session.change(() => session.writes.escalateRequest(request.id ?? ''));
}
