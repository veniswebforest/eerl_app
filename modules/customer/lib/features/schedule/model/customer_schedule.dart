/// How often pickups come. The order is the dropdown's.
enum CustomerSchedulePattern {
  daily,
  weekdays,
  alternate,
  weekly,
  biWeekly,
  monthly,
  oneTime;

  /// The customer picks weekdays.
  bool get needsWeekdays => this == weekly || this == biWeekly;

  /// The customer picks dates of the month.
  bool get needsMonthDays => this == monthly;
}

/// Why the schedule should change (`outbound_requests.reason`).
enum CustomerChangeReason {
  hoursChanged('BUSINESS_HOURS_CHANGED'),
  moreWaste('MORE_WASTE'),
  lessWaste('LESS_WASTE'),
  other('OTHER');

  const CustomerChangeReason(this.code);
  final String code;
}

/// Why pickups should pause.
enum CustomerPauseReason {
  closed('CLOSED_OR_RENOVATION'),
  festival('FESTIVAL_OR_HOLIDAY'),
  lessWaste('LESS_WASTE'),
  other('OTHER');

  const CustomerPauseReason(this.code);
  final String code;
}

/// A schedule change the customer asks for (kind SCHEDULE_CHANGE).
class CustomerScheduleChange {
  const CustomerScheduleChange({
    required this.pattern,
    this.weekdays = const {},
    this.monthDays = const {},
    this.windowStart,
    this.windowEnd,
    required this.startsOn,
    required this.reason,
    this.note,
  });

  final CustomerSchedulePattern pattern;

  /// 1 = Monday … 7 = Sunday.
  final Set<int> weekdays;
  final Set<int> monthDays;

  /// `HH:MM`, both or neither.
  final String? windowStart;
  final String? windowEnd;

  /// The first day of the new schedule; for One time, the pickup's day.
  final DateTime startsOn;
  final CustomerChangeReason reason;
  final String? note;

  /// The first [count] pickups of this schedule, from [startsOn].
  List<DateTime> next(int count) => nextPickups(
    pattern: pattern,
    weekdays: weekdays,
    monthDays: monthDays,
    startsOn: startsOn,
    count: count,
  );

  static List<DateTime> nextPickups({
    required CustomerSchedulePattern pattern,
    required Set<int> weekdays,
    required Set<int> monthDays,
    required DateTime startsOn,
    required int count,
  }) {
    final start = DateTime(startsOn.year, startsOn.month, startsOn.day);
    if (pattern == CustomerSchedulePattern.oneTime) return [start];
    final found = <DateTime>[];
    // The Monday of the first week, to count every other week from.
    final firstMonday = start.subtract(Duration(days: start.weekday - 1));
    for (var i = 0; i < 400 && found.length < count; i++) {
      final day = DateTime(start.year, start.month, start.day + i);
      final ok = switch (pattern) {
        CustomerSchedulePattern.daily => true,
        CustomerSchedulePattern.weekdays => day.weekday != DateTime.sunday,
        CustomerSchedulePattern.alternate => i.isEven,
        CustomerSchedulePattern.weekly => weekdays.contains(day.weekday),
        CustomerSchedulePattern.biWeekly =>
          weekdays.contains(day.weekday) &&
              (day.difference(firstMonday).inDays ~/ 7).isEven,
        CustomerSchedulePattern.monthly => monthDays.contains(day.day),
        CustomerSchedulePattern.oneTime => false,
      };
      if (ok) found.add(day);
    }
    return found;
  }
}

/// A pause the customer asks for (kind PAUSE_PICKUPS).
class CustomerPause {
  const CustomerPause({
    required this.from,
    required this.to,
    required this.reason,
    this.note,
  });

  final DateTime from;
  final DateTime to;
  final CustomerPauseReason reason;
  final String? note;

  /// The scheduled pickups inside [from]–[to], for a weekday schedule.
  static List<DateTime> calledOff(
    DateTime from,
    DateTime to,
    Set<int> weekdays,
  ) => [
    for (
      var day = DateTime(from.year, from.month, from.day);
      !day.isAfter(to);
      day = DateTime(day.year, day.month, day.day + 1)
    )
      if (weekdays.contains(day.weekday)) day,
  ];

  /// The first scheduled pickup after [to]; null with no weekdays known.
  static DateTime? startsAgain(DateTime to, Set<int> weekdays) {
    if (weekdays.isEmpty) return null;
    for (var i = 1; i <= 7; i++) {
      final day = DateTime(to.year, to.month, to.day + i);
      if (weekdays.contains(day.weekday)) return day;
    }
    return null;
  }
}
