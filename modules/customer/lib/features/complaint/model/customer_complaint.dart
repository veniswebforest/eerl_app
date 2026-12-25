/// Who answers a complaint (`outbound_requests.send_to`).
enum CustomerComplaintTo {
  supervisor('SUPERVISOR'),
  iec('IEC');

  const CustomerComplaintTo(this.code);
  final String code;
}

/// What a complaint is about (`outbound_requests.reason`).
enum CustomerComplaintAbout {
  missedPickup('MISSED_PICKUP'),
  staffBehaviour('STAFF_BEHAVIOUR'),
  wrongWeight('WRONG_WEIGHT'),
  feedback('FEEDBACK'),
  other('OTHER');

  const CustomerComplaintAbout(this.code);
  final String code;
}

/// A complaint or feedback the customer sends (kind COMPLAINT).
class CustomerComplaint {
  const CustomerComplaint({
    this.sendTo,
    required this.about,
    this.pickupId,
    this.details,
  });

  /// Null when the pickup point has nobody named to choose from: the office
  /// then decides who answers.
  final CustomerComplaintTo? sendTo;
  final CustomerComplaintAbout about;

  /// The pickup it is about, when one was named.
  final String? pickupId;
  final String? details;
}
