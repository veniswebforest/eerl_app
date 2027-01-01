import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';

DateTime _dayOf(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// How often pickups come. The order is the dropdown's.
enum IecSchedulePattern {
  daily,
  weekdays,
  alternate,
  weekly,
  biWeekly,
  monthly,
  onCall,
  oneTime;

  bool get needsWeekdays => this == weekly || this == biWeekly;
  bool get needsMonthDays => this == monthly;
}

/// The most time windows the server takes in one schedule.
const iecMaxSlots = 4;

/// The last day of a month, in [IecSchedule.monthDays] and
/// [IecPaymentTerms.monthDay].
const iecLastDay = -1;

/// A pickup schedule as the form changes it.
class IecSchedule {
  const IecSchedule({
    required this.pattern,
    required this.startsOn,
    this.weekdays = const {},
    this.monthDays = const {},
    this.slots = const [],
    this.endsOn,
    this.nextWorkingDay = false,
    this.allowsExtra = true,
  });

  final IecSchedulePattern pattern;

  /// The first day; for One time, the pickup's own day.
  final DateTime startsOn;

  /// 1 = Monday … 7 = Sunday.
  final Set<int> weekdays;

  /// 1–31, or [iecLastDay].
  final Set<int> monthDays;

  /// `HH:MM` start and end; none: any time.
  final List<(String, String)> slots;
  final DateTime? endsOn;

  /// On a warehouse holiday: the next working day instead of none.
  final bool nextWorkingDay;
  final bool allowsExtra;

  /// The same pickups, whatever day each starts.
  bool sameAs(IecSchedule other) => _key == other._key;

  String get _key => [
    pattern.name,
    if (pattern.needsWeekdays) (weekdays.toList()..sort()),
    if (pattern.needsMonthDays) (monthDays.toList()..sort()),
    // These count from their first day, so another first day is a change.
    if (pattern == IecSchedulePattern.oneTime ||
        pattern == IecSchedulePattern.alternate ||
        pattern == IecSchedulePattern.biWeekly)
      _dayOf(startsOn),
    slots,
    endsOn == null ? null : _dayOf(endsOn!),
    nextWorkingDay,
    allowsExtra,
  ].join('|');

  /// Whether a pickup falls on [date] (docs, "How pickups are made"). The
  /// warehouse's holidays are not on an IEC's phone.
  bool happensOn(DateTime date) {
    final day = _dayOf(date), start = _dayOf(startsOn), end = endsOn;
    if (day.isBefore(start)) return false;
    if (end != null && day.isAfter(_dayOf(end))) return false;
    final since = day.difference(start).inDays;
    switch (pattern) {
      case IecSchedulePattern.daily:
        return true;
      case IecSchedulePattern.weekdays:
        return day.weekday != DateTime.sunday;
      case IecSchedulePattern.alternate:
        return since.isEven;
      case IecSchedulePattern.weekly:
        return weekdays.contains(day.weekday);
      case IecSchedulePattern.biWeekly:
        // Every other week, counted from the week it starts in.
        return weekdays.contains(day.weekday) &&
            ((since + start.weekday - 1) ~/ 7).isEven;
      case IecSchedulePattern.monthly:
        if (monthDays.contains(day.day)) return true;
        // A date the month does not have falls on its last day.
        final last = DateTime.utc(day.year, day.month + 1, 0).day;
        return day.day == last &&
            monthDays.any((d) => d == iecLastDay || d > last);
      case IecSchedulePattern.onCall:
        return false;
      case IecSchedulePattern.oneTime:
        return since == 0;
    }
  }
}

/// One version of a schedule: in force from [from] until the next one.
/// [schedule] is null when the form cannot show its pattern.
class IecScheduleVersion {
  const IecScheduleVersion({
    required this.from,
    required this.summary,
    this.schedule,
  });

  final DateTime from;
  final String summary;
  final IecSchedule? schedule;
}

/// How a pickup point is paid, as the form changes it.
class IecPaymentTerms {
  const IecPaymentTerms({
    this.type = IecPaymentType.none,
    this.rate,
    this.itemRates = const {},
    this.amount,
    this.weekday,
    this.monthDay,
    this.method,
    this.upiId = '',
    this.bankName = '',
    this.accountName = '',
    this.accountNumber = '',
    this.ifsc = '',
  });

  final IecPaymentType type;

  /// One rate for every item; null with a rate per item.
  final double? rate;

  /// Item id to its rate per kg.
  final Map<String, double> itemRates;
  final double? amount;

  /// The payment day: a weekday, or a day of the month (1–28 or
  /// [iecLastDay]).
  final int? weekday;
  final int? monthDay;
  final IecPayMethod? method;
  final String upiId;
  final String bankName;
  final String accountName;
  final String accountNumber;
  final String ifsc;

  bool get perItem => type == IecPaymentType.perKg && itemRates.isNotEmpty;

  bool sameAs(IecPaymentTerms other) => _key == other._key;

  String get _key => type == IecPaymentType.none
      ? 'none'
      : [
          type.name,
          if (type == IecPaymentType.fixed) amount,
          if (type == IecPaymentType.perKg) ...[
            if (!perItem) rate,
            for (final id in itemRates.keys.toList()..sort())
              '$id=${itemRates[id]}',
          ],
          weekday,
          monthDay,
          method?.name,
          if (method == IecPayMethod.upi) upiId,
          if (method == IecPayMethod.bank) ...[
            bankName,
            accountName,
            accountNumber,
            ifsc,
          ],
        ].join('|');
}

/// One version of the payment terms: in force from [from] until the next
/// one. [terms] is null when the phone does not know their kind.
class IecTermsVersion {
  const IecTermsVersion({
    required this.from,
    required this.summary,
    this.terms,
  });

  final DateTime from;
  final String summary;
  final IecPaymentTerms? terms;
}

/// Why pickups pause. The server keeps one text: [wire], then the note.
enum IecPauseReason {
  closed('Closed or renovation'),
  festival('Festival or holiday'),
  lessWaste('Less waste'),

  /// Only the note says why.
  other('');

  const IecPauseReason(this.wire);
  final String wire;

  /// The text for the server.
  String withNote(String note) {
    final typed = note.trim();
    if (this == other) return typed;
    return typed.isEmpty ? wire : '$wire: $typed';
  }

  /// A saved text as its reason and note; a text made elsewhere is a note.
  static (IecPauseReason, String) read(String text) {
    for (final reason in values) {
      if (reason == other || !text.startsWith(reason.wire)) continue;
      final rest = text.substring(reason.wire.length);
      if (rest.isEmpty) return (reason, '');
      if (rest.startsWith(': ')) return (reason, rest.substring(2).trim());
    }
    return (other, text.trim());
  }
}

/// A pause of the pickups: from a day, to a day or until resumed.
class IecPause {
  const IecPause({this.id, required this.from, this.to, required this.reason});

  /// Null for a new one.
  final String? id;
  final DateTime from;

  /// Null: until resumed.
  final DateTime? to;

  /// As the server keeps it ([IecPauseReason.withNote]).
  final String reason;

  bool covers(DateTime day) {
    final d = _dayOf(day), end = to;
    return !d.isBefore(_dayOf(from)) &&
        (end == null || !d.isAfter(_dayOf(end)));
  }

  /// Shares a day with the pause from [from] to [to].
  bool overlaps(DateTime from, DateTime? to) {
    final end = this.to;
    return (to == null || !_dayOf(this.from).isAfter(_dayOf(to))) &&
        (end == null || !_dayOf(end).isBefore(_dayOf(from)));
  }
}

/// What the page's forms work on: the schedule, the payment terms and the
/// pauses of a pickup point, now and to come.
class IecSourcePlan {
  const IecSourcePlan({
    required this.today,
    this.schedules = const [],
    this.terms = const [],
    this.pauses = const [],
    this.items = const [],
    this.sorted = true,
    this.isEvent = false,
    this.canChange = true,
  });

  final DateTime today;

  /// The version in force and those to come, by first day.
  final List<IecScheduleVersion> schedules;

  /// The same for the payment terms; empty when the phone has none.
  final List<IecTermsVersion> terms;

  /// Under way or to come, by first day.
  final List<IecPause> pauses;

  /// What a Sorted pickup point gives, for a rate per item.
  final List<IecChoice> items;
  final bool sorted;

  /// A temporary event point: its schedule needs an end.
  final bool isEvent;

  /// False once the pickup point has ended.
  final bool canChange;

  IecScheduleVersion? scheduleOn(DateTime day) {
    final started = schedules.where(
      (v) => !_dayOf(v.from).isAfter(_dayOf(day)),
    );
    return started.isEmpty ? schedules.firstOrNull : started.last;
  }

  IecScheduleVersion? get scheduleNow => scheduleOn(today);

  List<IecScheduleVersion> get schedulesToCome => [
    for (final version in schedules)
      if (version != scheduleNow && _dayOf(version.from).isAfter(_dayOf(today)))
        version,
  ];

  /// Whether saving [schedule] changes anything: another schedule is in
  /// force on its first day, or one planned for later would go.
  bool isScheduleChange(IecSchedule schedule) {
    final now = scheduleOn(schedule.startsOn)?.schedule;
    return now == null ||
        !now.sameAs(schedule) ||
        schedulesToCome.any(
          (v) => _dayOf(v.from).isAfter(_dayOf(schedule.startsOn)),
        );
  }

  /// The first planned schedule that a new one from [start] takes the place
  /// of.
  IecScheduleVersion? plannedAfter(DateTime start) => schedulesToCome
      .where((v) => !_dayOf(v.from).isBefore(_dayOf(start)))
      .firstOrNull;

  IecTermsVersion? termsOn(DateTime day) =>
      terms.where((v) => !_dayOf(v.from).isAfter(_dayOf(day))).lastOrNull;

  IecTermsVersion? get termsNow => termsOn(today);

  List<IecTermsVersion> get termsToCome => [
    for (final version in terms)
      if (_dayOf(version.from).isAfter(_dayOf(today))) version,
  ];

  /// The pause under way today.
  IecPause? get pauseNow =>
      pauses.where((pause) => pause.covers(today)).firstOrNull;

  /// Whether the phone knows every schedule version well enough to say
  /// which days have a pickup.
  bool get knowsPickupDays =>
      schedules.isNotEmpty && schedules.every((v) => v.schedule != null);

  bool _pickupOn(DateTime day) =>
      scheduleOn(day)?.schedule?.happensOn(day) ?? false;

  /// The scheduled pickup days from [from] to [to], pauses left aside.
  List<DateTime> pickupDays(DateTime from, DateTime to) => [
    for (
      var day = DateTime(from.year, from.month, from.day);
      !day.isAfter(to);
      day = DateTime(day.year, day.month, day.day + 1)
    )
      if (_pickupOn(day)) day,
  ];

  /// The first scheduled pickup on or after [from] that no pause takes
  /// away; [except] is a pause left out of this.
  DateTime? nextPickup(DateTime from, {String? except}) {
    for (var i = 0; i < 400; i++) {
      final day = DateTime(from.year, from.month, from.day + i);
      if (_pickupOn(day) &&
          !pauses.any((p) => p.id != except && p.covers(day))) {
        return day;
      }
    }
    return null;
  }

  IecSourcePlan copyWith({
    List<IecScheduleVersion>? schedules,
    List<IecTermsVersion>? terms,
    List<IecPause>? pauses,
  }) => IecSourcePlan(
    today: today,
    schedules: schedules ?? this.schedules,
    terms: terms ?? this.terms,
    pauses: pauses ?? this.pauses,
    items: items,
    sorted: sorted,
    isEvent: isEvent,
    canChange: canChange,
  );
}
