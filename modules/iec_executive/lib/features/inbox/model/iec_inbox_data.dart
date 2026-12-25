import 'package:iec_executive/features/request/model/iec_request_review.dart';

/// What a request in the Inbox asks for.
enum IecRequestKind {
  scheduleChange,
  locationChange,
  personAtPickupPoint,

  /// A pause the customer asks for (`PAUSE_PICKUPS`).
  pausePickups,

  /// A change to the pickup point's person, address, pin or area, as the
  /// phone holds it (`PICKUP_POINT_CHANGE`).
  pointDetails,

  /// A complaint: answered, not approved (`COMPLAINT`).
  complaint,
}

/// Where a request stands.
enum IecInboxStatus { waiting, approved, declined, answered }

/// A source's request waiting for the IEC Executive.
class IecInboxRequest {
  const IecInboxRequest({
    required this.kind,
    required this.sourceName,
    required this.detail,
    required this.sentOn,
    required this.review,
    this.id,
    this.status = IecInboxStatus.waiting,
    this.reply,
    this.sourceId,
  });

  final IecRequestKind kind;
  final String sourceName;

  /// What changes, in the source's words.
  final String detail;
  final DateTime sentOn;

  /// What the request screen shows.
  final IecRequestReview review;

  /// The request's id on the phone (`outbound_requests.id`); null on
  /// sample data.
  final String? id;
  final IecInboxStatus status;

  /// What was replied, once decided.
  final String? reply;

  /// The pickup point it is about (`outbound_requests.source_id`).
  final String? sourceId;
}

/// A business a customer suggested that nobody has visited yet.
class IecInboxLead {
  const IecInboxLead({
    required this.id,
    required this.name,
    required this.recommendedBy,
    this.contact,
    this.phone,
    this.address,
    this.createdOn,
  });

  final String id;
  final String name;
  final String recommendedBy;
  final String? contact;
  final String? phone;
  final String? address;
  final DateTime? createdOn;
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
    this.complaintList = const [],
    this.recommendationList = const [],
    this.doneList = const [],
  });

  final List<IecInboxRequest> toApprove;
  final int complaints;
  final int escalations;
  final int recommendations;
  final int done;

  /// The lists behind the counts, on the phone's data (empty on sample
  /// data, where only "To approve" is drawn).
  final List<IecInboxRequest> complaintList;
  final List<IecInboxLead> recommendationList;
  final List<IecInboxRequest> doneList;
}
