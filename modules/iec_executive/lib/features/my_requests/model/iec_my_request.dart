import 'package:iec_executive/features/approval/model/iec_approval_request.dart';

enum IecRequestStatus { waiting, approved, declined }

/// One approval the IEC Executive asked for.
class IecMyRequest {
  const IecMyRequest({
    required this.kind,
    required this.pointName,
    required this.summary,
    required this.status,
    required this.sentTo,
    required this.receiverName,
    required this.sentOn,
    this.reply,
    this.followUps = 0,
    this.followedUpToday = false,
    this.id,
  });

  /// The request's id on the phone (`outbound_requests.id`); null on
  /// sample data.
  final String? id;

  final IecApprovalKind kind;
  final String pointName;
  final String summary;
  final IecRequestStatus status;

  /// Who has it, and their name.
  final IecSendTo sentTo;
  final String receiverName;
  final DateTime sentOn;

  /// The receiver's words, once answered.
  final String? reply;
  final int followUps;

  /// Only one follow-up a day.
  final bool followedUpToday;

  IecMyRequest followedUp() => _with(
    sentTo: sentTo,
    receiverName: receiverName,
    followUps: followUps + 1,
    followedUpToday: true,
  );

  IecMyRequest escalatedTo(String headName) => _with(
    sentTo: IecSendTo.collectionHead,
    receiverName: headName,
    followUps: followUps,
    followedUpToday: followedUpToday,
  );

  IecMyRequest _with({
    required IecSendTo sentTo,
    required String receiverName,
    required int followUps,
    required bool followedUpToday,
  }) => IecMyRequest(
    kind: kind,
    pointName: pointName,
    summary: summary,
    status: status,
    sentTo: sentTo,
    receiverName: receiverName,
    sentOn: sentOn,
    reply: reply,
    followUps: followUps,
    followedUpToday: followedUpToday,
    id: id,
  );
}

class IecMyRequestsData {
  const IecMyRequestsData({
    required this.today,
    required this.collectionHeadName,
    required this.requests,
  });

  final DateTime today;
  final String collectionHeadName;
  final List<IecMyRequest> requests;
}
