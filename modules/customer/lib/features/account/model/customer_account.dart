/// What a notification is about, which picks its icon.
enum CustomerNoticeKind {
  /// A pickup is coming or was arranged: the van, blue.
  pickup,

  /// Something was held back (skipped, paused, declined): the bars, orange.
  held,

  /// Something was done or answered: the tick, green.
  done,
}

/// What a notification opens.
enum CustomerNoticeTarget { none, pickup, requests, collection }

/// One row of the `notifications` table with `role = 'SOURCE'`.
class CustomerNotice {
  const CustomerNotice({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    this.target = CustomerNoticeTarget.none,
    this.pickupId,
  });

  final String id;
  final CustomerNoticeKind kind;
  final String title;
  final String body;
  final DateTime at;
  final CustomerNoticeTarget target;

  /// The pickup it opens, for [CustomerNoticeTarget.pickup].
  final String? pickupId;
}

enum CustomerRequestStatus { waiting, approved, declined, answered }

/// One of the customer's own requests (`outbound_requests`).
class CustomerRequest {
  const CustomerRequest({
    required this.id,
    required this.title,
    required this.subject,
    required this.status,
    required this.summary,
    required this.sentOn,
    this.withName,
    this.withRole,
    this.followUps = 0,
    this.followUpDates = const [],
    this.noAnswerSince,
    this.reply,
    this.canFollowUp = false,
    this.followUpUsedToday = false,
    this.canGoHigher = true,
    this.isComplaint = false,
    this.notAnswered = false,
  });

  final String id;

  /// "Complaint · bags left at the gate".
  final String title;

  /// How a sentence names it: "schedule change", "bags left at the gate".
  final String subject;
  final CustomerRequestStatus status;
  final String summary;
  final DateTime sentOn;

  /// Who has it while it waits; null = our office.
  final String? withName;

  /// "Pickup Supervisor", "IEC Executive", "Collection Head".
  final String? withRole;
  final int followUps;
  final List<DateTime> followUpDates;
  final DateTime? noAnswerSince;

  /// The reply, with who gave it: "Kiran Shah: “…”".
  final String? reply;

  /// A waiting request that can be followed up, and escalated after
  /// [followUpsBeforeEscalation].
  final bool canFollowUp;

  /// Follow up works once a day while it waits: true once today's is used
  /// (or while the request itself is still being sent). The button then
  /// shows but cannot be pressed, and Escalate stays in reach.
  final bool followUpUsedToday;

  /// False once it is with the Collection Head: nobody above to go to.
  final bool canGoHigher;

  /// A complaint, not a request: the escalation's words name it so.
  final bool isComplaint;

  /// An extra pickup asked for whose day went by unanswered: it reads
  /// "Not answered" instead of "Waiting".
  final bool notAnswered;

  static const followUpsBeforeEscalation = 3;

  /// Escalate unlocks after 3 follow-ups with no answer, for a request that
  /// is not with the Collection Head already.
  bool get canEscalate => canGoHigher && followUps >= followUpsBeforeEscalation;

  CustomerRequest copyWith({
    int? followUps,
    List<DateTime>? followUpDates,
    String? withName,
    String? withRole,
    bool? canFollowUp,
    bool? followUpUsedToday,
    bool? canGoHigher,
  }) => CustomerRequest(
    isComplaint: isComplaint,
    notAnswered: notAnswered,
    id: id,
    title: title,
    subject: subject,
    status: status,
    summary: summary,
    sentOn: sentOn,
    withName: withName ?? this.withName,
    withRole: withRole ?? this.withRole,
    followUps: followUps ?? this.followUps,
    followUpDates: followUpDates ?? this.followUpDates,
    noAnswerSince: noAnswerSince,
    reply: reply,
    canFollowUp: canFollowUp ?? this.canFollowUp,
    followUpUsedToday: followUpUsedToday ?? this.followUpUsedToday,
    canGoHigher: canGoHigher ?? this.canGoHigher,
  );
}

/// The pickup point as its customer sees it (`source_profile`).
class CustomerPickupPoint {
  const CustomerPickupPoint({
    this.photo,
    this.category,
    this.materialMode,
    this.materialSummary,
    this.zone,
    this.registeredOn,
    this.agreementTill,
    this.iecPhone,
    this.supervisorPhone,
    this.usualVehicle,
    this.routeName,
    this.contactName,
    this.contactRole,
    this.contactPhone,
    this.contactEmail,
    this.pendingChange,
    this.address,
    this.lat,
    this.lng,
    this.addressLine,
    this.signedInWith,
    this.collectionHeadName,
    this.building,
    this.street,
    this.pinCode,
  });

  /// The pickup point's photo: a web address, or an asset of the app. With
  /// none, the first letter of the name stands in.
  final String? photo;

  final String? category;

  /// "Sorted" or "Mixed".
  final String? materialMode;

  /// "Sorted: milk pouch, cardboard".
  final String? materialSummary;
  final String? zone;
  final DateTime? registeredOn;
  final DateTime? agreementTill;
  final String? iecPhone;
  final String? supervisorPhone;
  final String? usualVehicle;
  final String? routeName;
  final String? contactName;
  final String? contactRole;
  final String? contactPhone;
  final String? contactEmail;

  /// A change to the person that is still waiting: "new mobile 98250 11111".
  final String? pendingChange;
  final String? address;
  final double? lat;
  final double? lng;

  /// The short address on Profile: "Adajan, Surat 395009".
  final String? addressLine;

  /// The phone or email the customer signed in with.
  final String? signedInWith;
  final String? collectionHeadName;

  /// The address in parts, when known: the edit form starts from them.
  final String? building;
  final String? street;
  final String? pinCode;
}

/// A change to the person at the pickup point (kind PICKUP_POINT_CHANGE).
class CustomerPersonChange {
  const CustomerPersonChange({
    required this.name,
    this.role,
    required this.phone,
    this.email,
  });

  final String name;
  final String? role;
  final String phone;
  final String? email;
}

/// A change to the address and the pin on the gate (kind
/// PICKUP_POINT_CHANGE).
class CustomerAddressChange {
  const CustomerAddressChange({
    required this.building,
    required this.street,
    required this.areaId,
    required this.areaName,
    required this.pinCode,
    required this.lat,
    required this.lng,
  });

  final String building;
  final String street;
  final String areaId;
  final String areaName;
  final String pinCode;
  final double lat;
  final double lng;

  /// The one line the server stores: "Building, Street, Area PIN".
  String address({String? city}) => [
    building,
    street,
    areaName,
    [?city, pinCode].join(' '),
  ].where((part) => part.trim().isNotEmpty).join(', ');
}
