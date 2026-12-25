/// Pickup category chip beside a schedule.
enum IecScheduleCategory { weekly, daily }

/// What the request screen shows about one request.
class IecRequestReview {
  const IecRequestReview({
    required this.askedBy,
    required this.sentAt,
    required this.change,
  });

  /// Name, role and phone of the person who asked.
  final String askedBy;
  final DateTime sentAt;
  final IecRequestChange change;
}

sealed class IecRequestChange {
  const IecRequestChange();
}

/// A value replaced by another: a schedule or the person at the pickup point.
class IecValueChange extends IecRequestChange {
  const IecValueChange({
    required this.now,
    required this.askedFor,
    this.nowCategory,
    this.askedCategory,
    this.reason,
    this.note,
    this.from,
    this.supervisorName,
    this.routeName,
  });

  final String now;
  final String askedFor;
  final IecScheduleCategory? nowCategory;
  final IecScheduleCategory? askedCategory;
  final String? reason;
  final String? note;
  final DateTime? from;

  /// With [routeName], says who is told on approval.
  final String? supervisorName;
  final String? routeName;
}

/// The pickup pin and address moved.
class IecLocationChange extends IecRequestChange {
  const IecLocationChange({
    required this.roadName,
    required this.placeName,
    required this.nowPlace,
    required this.askedPlace,
    required this.distanceMeters,
    required this.newAddress,
    required this.areaName,
    required this.supervisorName,
  });

  final String roadName;
  final String placeName;
  final String nowPlace;
  final String askedPlace;
  final int distanceMeters;
  final String newAddress;
  final String areaName;
  final String supervisorName;
}

/// A complaint: what it is about and what happened, with the pickup it
/// concerns when one was named.
class IecComplaintChange extends IecRequestChange {
  const IecComplaintChange({
    required this.about,
    required this.details,
    this.pickup,
    this.hasPhoto = false,
  });

  final String about;
  final String details;

  /// The pickup's day and time, in words.
  final String? pickup;
  final bool hasPhoto;
}
