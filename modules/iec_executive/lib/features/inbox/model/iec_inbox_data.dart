import 'package:iec_executive/features/request/model/iec_request_review.dart';

/// What a request in the Inbox asks for.
enum IecRequestKind { scheduleChange, locationChange, personAtPickupPoint }

/// A source's request waiting for the IEC Executive.
class IecInboxRequest {
  const IecInboxRequest({
    required this.kind,
    required this.sourceName,
    required this.detail,
    required this.sentOn,
    required this.review,
  });

  final IecRequestKind kind;
  final String sourceName;

  /// What changes, in the source's words.
  final String detail;
  final DateTime sentOn;

  /// What the request screen shows.
  final IecRequestReview review;
}

/// Everything the Inbox shows. Only "To approve" has cards so far; the other
/// tabs carry their counts.
class IecInboxData {
  const IecInboxData({
    required this.toApprove,
    this.complaints = 0,
    this.escalations = 0,
    this.recommendations = 0,
    this.done = 0,
  });

  final List<IecInboxRequest> toApprove;
  final int complaints;
  final int escalations;
  final int recommendations;
  final int done;
}
