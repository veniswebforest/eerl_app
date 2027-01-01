import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/source/model/iec_source_plan.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

/// Schedules, pauses and payment terms in words. The server writes its own
/// sentence for a schedule and for payment terms; these are the phone's,
/// shown in the forms and kept until the server answers.
class IecPlanWords {
  IecPlanWords(this.l10n);

  final IecLocalizations l10n;
  String get _locale => l10n.localeName;

  /// "Mon 26 Oct".
  String day(DateTime date) => DateFormat('EEE d MMM', _locale).format(date);

  /// [day], with the year once it is no longer plain which one is meant.
  String dayWithYear(DateTime date, DateTime today) =>
      date.difference(today).inDays.abs() < 300
      ? day(date)
      : DateFormat('EEE d MMM yyyy', _locale).format(date);

  /// 1 = "Mon".
  String weekday(int day) =>
      // 1 January 2024 was a Monday.
      DateFormat('E', _locale).format(DateTime(2024, 1, day));

  /// "Mon, Wed and Fri".
  String list(List<String> parts) => parts.length < 2
      ? parts.join()
      : l10n.listAnd(parts.sublist(0, parts.length - 1).join(', '), parts.last);

  /// "Fri 30, Sat 31 Oct, Mon 2 Nov": each month is said once.
  List<String> days(List<DateTime> dates) => [
    for (final (i, date) in dates.indexed)
      DateFormat(
        i + 1 < dates.length &&
                dates[i + 1].month == date.month &&
                dates[i + 1].year == date.year
            ? 'EEE d'
            : 'EEE d MMM',
        _locale,
      ).format(date),
  ];

  /// "Sat 7 to Wed 11 Nov"; one day alone; "From Sat 7 Nov, until resumed".
  String range(DateTime from, DateTime? to) {
    if (to == null) return l10n.pauseUntilResumed(day(from));
    if (!to.isAfter(from)) return day(from);
    final both = days([from, to]);
    return l10n.dayRange(both.first, both.last);
  }

  /// "8:00 am".
  static String clock(int hour, int minute) =>
      '${_hour(hour)}:${'$minute'.padLeft(2, '0')} ${hour < 12 ? 'am' : 'pm'}';

  static int _hour(int hour) => hour % 12 == 0 ? 12 : hour % 12;

  /// "8–10 am", "11:30 am–1 pm" from `HH:MM` times.
  static String window(String start, String end) {
    (int, int) read(String time) {
      final parts = time.split(':');
      return (int.parse(parts.first), int.parse(parts.last));
    }

    String short((int, int) t) =>
        t.$2 == 0 ? '${_hour(t.$1)}' : '${_hour(t.$1)}:${_two(t.$2)}';
    String half((int, int) t) => t.$1 < 12 ? 'am' : 'pm';
    final from = read(start), to = read(end);
    return half(from) == half(to)
        ? '${short(from)}–${short(to)} ${half(to)}'
        : '${short(from)} ${half(from)}–${short(to)} ${half(to)}';
  }

  static String _two(int n) => '$n'.padLeft(2, '0');

  /// A server's sentence with its "08:00–10:00" as "8–10 am".
  static String easyTimes(String text) => text.replaceAllMapped(
    RegExp(r'(\d{1,2}:\d{2})\s*[–-]\s*(\d{1,2}:\d{2})'),
    (m) => window(m[1]!, m[2]!),
  );

  /// "Every Mon, Wed and Fri, 08:00–10:00", as the server words it.
  String schedule(IecSchedule schedule) {
    final weekdays = [
      for (final day in schedule.weekdays.toList()..sort()) weekday(day),
    ];
    // The last day comes after every date.
    final dates = schedule.monthDays.where((d) => d > 0).toList()..sort();
    final often = switch (schedule.pattern) {
      IecSchedulePattern.daily => l10n.everyDay,
      IecSchedulePattern.weekdays => l10n.everyDayButSunday,
      IecSchedulePattern.alternate => l10n.everyTwoDays,
      IecSchedulePattern.weekly => l10n.everyDays(list(weekdays)),
      IecSchedulePattern.biWeekly => l10n.everyTwoWeeksOn(list(weekdays)),
      IecSchedulePattern.monthly => l10n.everyMonthOn(
        list([
          for (final date in dates) _dateOfMonth(date),
          if (schedule.monthDays.contains(iecLastDay)) l10n.lastDayInList,
        ]),
      ),
      IecSchedulePattern.onCall => l10n.patternOnCall,
      IecSchedulePattern.oneTime => l10n.oneTimeOn(day(schedule.startsOn)),
    };
    return [
      often,
      if (schedule.slots.isNotEmpty)
        list([for (final (start, end) in schedule.slots) '$start–$end']),
    ].join(', ');
  }

  /// "5th" in English; the plain number elsewhere.
  String _dateOfMonth(int date) {
    if (!_locale.startsWith('en')) return '$date';
    final end = switch (date) {
      11 || 12 || 13 => 'th',
      _ => switch (date % 10) {
        1 => 'st',
        2 => 'nd',
        3 => 'rd',
        _ => 'th',
      },
    };
    return '$date$end';
  }

  /// "From Mon 26 Oct: every Mon, Wed, Fri and Sat, 8–10 am".
  String planned(DateTime from, String summary) => l10n.plannedFrom(
    day(from),
    _locale.startsWith('en') && summary.isNotEmpty
        ? '${summary[0].toLowerCase()}${summary.substring(1)}'
        : summary,
  );

  /// A rate or an amount: ₹12, ₹12.50, ₹1,500.
  static String rupees(double value) =>
      '₹${NumberFormat(value == value.roundToDouble() ? '#,##,##0' : '#,##,##0.00', 'en_IN').format(value)}';

  /// "Paid ₹12 per kg, every Monday, in cash".
  String terms(IecPaymentTerms terms) {
    if (terms.type == IecPaymentType.none) return l10n.noPayment;
    return l10n.paidPlan(
      switch (terms.type) {
        IecPaymentType.fixed => rupees(terms.amount ?? 0),
        _ when terms.perItem => l10n.byItem,
        _ => l10n.perKgFigure(rupees(terms.rate ?? 0).substring(1)),
      },
      terms.weekday != null
          ? l10n.payEvery(
              DateFormat(
                'EEEE',
                _locale,
              ).format(DateTime(2024, 1, terms.weekday!)),
            )
          : terms.monthDay == iecLastDay
          ? l10n.payOnLastDay
          : l10n.payOnMonthDay('${terms.monthDay ?? 1}'),
      switch (terms.method) {
        IecPayMethod.upi => l10n.byUpi,
        IecPayMethod.bank => l10n.byBank,
        _ => l10n.byCash,
      },
    );
  }

  /// "Milk pouch ₹14, Cardboard ₹9 per kg"; null with one rate.
  String? itemRates(IecPaymentTerms terms, IecSourcePlan plan) {
    if (!terms.perItem) return null;
    final rates = [
      for (final item in plan.items)
        if (terms.itemRates[item.id] case final rate?)
          '${item.name} ${rupees(rate)}',
    ];
    return '${rates.join(', ')} ${l10n.perKg.toLowerCase()}';
  }

  String reason(IecPauseReason reason) => switch (reason) {
    IecPauseReason.closed => l10n.reqReasonClosed,
    IecPauseReason.festival => l10n.reqReasonFestival,
    IecPauseReason.lessWaste => l10n.reqReasonLess,
    IecPauseReason.other => l10n.reqReasonOther,
  };

  /// "Festival / holiday · Closed for Diwali"; a text from elsewhere as is.
  String pauseReason(IecPause pause) {
    final (code, note) = IecPauseReason.read(pause.reason);
    return [
      if (code != IecPauseReason.other) reason(code),
      if (note.isNotEmpty) note,
    ].join(' · ');
  }
}
