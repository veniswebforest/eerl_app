/// What the customer asks for: the body of `PUT /due-pickups/{id}`.
class CustomerExtraPickup {
  const CustomerExtraPickup({
    required this.date,
    this.windowStart,
    this.windowEnd,
    required this.expectedQtyKg,
    this.note,
  });

  final DateTime date;

  /// `HH:MM`, both or neither; neither = any time.
  final String? windowStart;
  final String? windowEnd;
  final double expectedQtyKg;
  final String? note;
}

/// What the Extra pickup form needs to know about the pickup point.
class CustomerExtraPickupContext {
  const CustomerExtraPickupContext({
    required this.today,
    required this.pickupPointName,
    this.scheduleDays,
    this.supervisorName,
    this.closedDays = const {},
    this.pausedDays = const {},
  });

  final DateTime today;
  final String pickupPointName;

  /// "Mon, Wed, Fri".
  final String? scheduleDays;

  /// Who confirms the request, named in the "Request sent" popup.
  final String? supervisorName;

  /// Warehouse holidays (date only): grey with a red dot.
  final Set<DateTime> closedDays;

  /// Days inside a pause (date only): grey.
  final Set<DateTime> pausedDays;

  /// The server takes today to 60 days ahead.
  DateTime get lastDay => DateTime(today.year, today.month, today.day + 60);
}
