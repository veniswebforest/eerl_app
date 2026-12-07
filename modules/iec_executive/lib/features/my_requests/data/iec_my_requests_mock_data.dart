import 'package:iec_executive/features/approval/model/iec_approval_request.dart';
import 'package:iec_executive/features/my_requests/model/iec_my_request.dart';

/// Static values of the "My requests" frames.
abstract final class IecMyRequestsMockData {
  /// `--dart-define=IEC_FIRST_DAY=true` shows the empty frame.
  static IecMyRequestsData get current =>
      const bool.fromEnvironment('IEC_FIRST_DAY') ? empty : requests;

  static final empty = IecMyRequestsData(
    today: DateTime(2026, 10, 22),
    collectionHeadName: 'Arvind Desai',
    requests: const [],
  );

  static final requests = IecMyRequestsData(
    today: DateTime(2026, 10, 22),
    collectionHeadName: 'Arvind Desai',
    requests: [
      IecMyRequest(
        kind: IecApprovalKind.startPickups,
        pointName: 'Krishna Kirana Store',
        summary: 'Add to Adajan Morning from Mon 26 Oct: Mon and Thu, 9–11 am',
        status: IecRequestStatus.waiting,
        sentTo: IecSendTo.supervisor,
        receiverName: 'Kiran Shah',
        sentOn: DateTime(2026, 10, 22),
      ),
      IecMyRequest(
        kind: IecApprovalKind.pausePickups,
        pointName: 'Sunrise School',
        summary: '1 – 10 Nov · exams, school closed',
        status: IecRequestStatus.approved,
        sentTo: IecSendTo.supervisor,
        receiverName: 'Kiran Shah',
        sentOn: DateTime(2026, 10, 19),
        reply: 'Done. No pickups on those days.',
      ),
      IecMyRequest(
        kind: IecApprovalKind.routeOrVehicle,
        pointName: 'Green Park Society',
        summary: 'Move to Pal Morning; the gate closes at 11 am',
        status: IecRequestStatus.approved,
        sentTo: IecSendTo.collectionHead,
        receiverName: 'Arvind Desai',
        sentOn: DateTime(2026, 10, 18),
        reply: 'Approved, from Monday.',
      ),
      IecMyRequest(
        kind: IecApprovalKind.scheduleChange,
        pointName: 'Shree Sai Dairy',
        summary: 'Daily instead of Mon, Wed, Fri',
        status: IecRequestStatus.declined,
        sentTo: IecSendTo.supervisor,
        receiverName: 'Kiran Shah',
        sentOn: DateTime(2026, 10, 16),
        reply:
            'Not enough waste for daily yet. We’ll add extra pickups when needed.',
      ),
    ],
  );
}
