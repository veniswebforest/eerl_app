/// Where a pickup stands, as the customer is shown it.
enum CustomerPickupState {
  /// From the schedule, today or later.
  scheduled,

  /// An extra pickup the customer asked for, not answered yet.
  requested,

  /// An extra pickup that was accepted.
  confirmed,
  declined,
  collected,
  nothingCollected,
  skipped,
  cancelled,

  /// Scheduled, the day has passed and nothing was recorded.
  notCollected,

  /// An extra pickup asked for whose day went by with no answer.
  notAnswered;

  /// Still to come: shown under Upcoming.
  bool get isUpcoming =>
      this == scheduled || this == requested || this == confirmed;
}

/// Kg of one material in a pickup.
class CustomerPickupItem {
  const CustomerPickupItem({required this.name, required this.kg});

  final String name;
  final double kg;
}

/// What a request about a pickup is, and where it stands.
enum CustomerPickupAskKind { correction, complaint }

enum CustomerPickupAskStatus { waiting, answered, approved, declined }

/// A correction or complaint the customer raised about a pickup.
class CustomerPickupAsk {
  const CustomerPickupAsk({
    required this.kind,
    required this.status,
    this.text,
  });

  final CustomerPickupAskKind kind;
  final CustomerPickupAskStatus status;

  /// What changed and the reply, shown as it is.
  final String? text;

  /// An approved correction changed the recorded weight.
  bool get weightCorrected =>
      kind == CustomerPickupAskKind.correction &&
      status == CustomerPickupAskStatus.approved;
}

/// One pickup: a `source_pickups` row with its items.
class CustomerPickupRecord {
  const CustomerPickupRecord({
    required this.id,
    required this.date,
    required this.state,
    this.windowStart,
    this.windowEnd,
    this.isExtra = false,
    this.expectedKg,
    this.vehicleNumber,
    this.driverName,
    this.collectedAt,
    this.items = const [],
    this.photoCount = 0,
    this.photoUrls = const [],
    this.skipReason,
    this.skipNote,
    this.nextDate,
    this.nextWindowStart,
    this.nextWindowEnd,
    this.asks = const [],
  });

  final String id;
  final DateTime date;
  final CustomerPickupState state;

  /// `HH:MM`; both null = any time.
  final String? windowStart;
  final String? windowEnd;
  final bool isExtra;

  /// What the customer said an extra pickup would weigh.
  final double? expectedKg;

  /// Null on an upcoming pickup until it is on a trip.
  final String? vehicleNumber;
  final String? driverName;
  final DateTime? collectedAt;
  final List<CustomerPickupItem> items;

  /// How many pictures a sample pickup has (it has no links).
  final int photoCount;

  /// The pictures taken at the pickup, as links.
  final List<String> photoUrls;

  /// The pictures to draw: the links, or the sample's count.
  int get photos => photoUrls.isNotEmpty ? photoUrls.length : photoCount;

  /// Why it was skipped, in words.
  final String? skipReason;

  /// What the office said about it.
  final String? skipNote;

  /// The pickup that makes up for a skipped one.
  final DateTime? nextDate;
  final String? nextWindowStart;
  final String? nextWindowEnd;
  final List<CustomerPickupAsk> asks;

  double get totalKg => items.fold(0, (sum, item) => sum + item.kg);
}

/// What is wrong in a collected pickup's record (`outbound_requests.reason`).
enum CustomerMistakeKind {
  weight('WEIGHT'),
  item('ITEM'),
  dateOrTime('DATE_OR_TIME'),
  vehicle('VEHICLE'),
  other('OTHER');

  const CustomerMistakeKind(this.code);
  final String code;
}

/// A mistake the customer reports (kind ENTRY_CORRECTION).
class CustomerMistakeReport {
  const CustomerMistakeReport({
    required this.pickupId,
    required this.kind,
    this.itemName,
    this.correctKg,
    this.note,
  });

  final String pickupId;
  final CustomerMistakeKind kind;

  /// For a wrong weight: the material and what it should weigh.
  final String? itemName;
  final double? correctKg;
  final String? note;
}
