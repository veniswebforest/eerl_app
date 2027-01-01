import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/source/model/iec_plan_words.dart';
import 'package:iec_executive/features/source/model/iec_source_plan.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Which days a schedule has pickups, what a pause covers, and the words.
void main() {
  final words = IecPlanWords(lookupIecLocalizations(const Locale('en')));
  setUpAll(initializeDateFormatting);

  IecSchedule schedule(
    IecSchedulePattern pattern, {
    DateTime? from,
    DateTime? to,
    Set<int> weekdays = const {},
    Set<int> monthDays = const {},
    List<(String, String)> slots = const [],
  }) => IecSchedule(
    pattern: pattern,
    // A Thursday.
    startsOn: from ?? DateTime(2026, 10, 22),
    endsOn: to,
    weekdays: weekdays,
    monthDays: monthDays,
    slots: slots,
  );

  List<DateTime> next(IecSchedule schedule, int count) => [
    for (var i = 0; i < 400; i++)
      if (schedule.happensOn(
        DateTime(
          schedule.startsOn.year,
          schedule.startsOn.month,
          schedule.startsOn.day + i,
        ),
      ))
        DateTime(
          schedule.startsOn.year,
          schedule.startsOn.month,
          schedule.startsOn.day + i,
        ),
  ].take(count).toList();

  String said(IecSchedule schedule, int count) =>
      words.days(next(schedule, count)).join(', ');

  test('the next pickups of every pattern', () {
    expect(said(schedule(IecSchedulePattern.daily), 2), 'Thu 22, Fri 23 Oct');
    // Not on Sunday.
    expect(
      said(schedule(IecSchedulePattern.weekdays), 4),
      'Thu 22, Fri 23, Sat 24, Mon 26 Oct',
    );
    expect(
      said(schedule(IecSchedulePattern.alternate), 3),
      'Thu 22, Sat 24, Mon 26 Oct',
    );
    expect(
      said(
        schedule(
          IecSchedulePattern.weekly,
          from: DateTime(2026, 10, 26),
          weekdays: {1, 3, 5, 6},
        ),
        5,
      ),
      'Mon 26, Wed 28, Fri 30, Sat 31 Oct, Mon 2 Nov',
    );
    // Every other week, counted from the week of its first day.
    expect(
      said(schedule(IecSchedulePattern.biWeekly, weekdays: {1, 5}), 4),
      'Fri 23 Oct, Mon 2, Fri 6, Mon 16 Nov',
    );
    expect(said(schedule(IecSchedulePattern.oneTime), 5), 'Thu 22 Oct');
    expect(said(schedule(IecSchedulePattern.onCall), 5), '');
    // Nothing after its end.
    expect(
      said(schedule(IecSchedulePattern.daily, to: DateTime(2026, 10, 23)), 5),
      'Thu 22, Fri 23 Oct',
    );
  });

  test('a date the month does not have falls on its last day, once', () {
    final january = DateTime(2027, 1, 30);
    expect(
      said(
        schedule(IecSchedulePattern.monthly, from: january, monthDays: {31}),
        4,
      ),
      'Sun 31 Jan, Sun 28 Feb, Wed 31 Mar, Fri 30 Apr',
    );
    expect(
      said(
        schedule(
          IecSchedulePattern.monthly,
          from: january,
          monthDays: {30, 31, iecLastDay},
        ),
        4,
      ),
      'Sat 30, Sun 31 Jan, Sun 28 Feb, Tue 30 Mar',
    );
  });

  test('a schedule in words, and its times as the app writes them', () {
    String text(IecSchedule s) => words.schedule(s);
    const morning = [('08:00', '10:00')];
    expect(
      text(
        schedule(
          IecSchedulePattern.weekly,
          weekdays: {5, 1, 3},
          slots: morning,
        ),
      ),
      'Every Mon, Wed and Fri, 08:00–10:00',
    );
    expect(text(schedule(IecSchedulePattern.weekdays)), 'Every day except Sun');
    expect(
      text(
        schedule(IecSchedulePattern.monthly, monthDays: {iecLastDay, 22, 1, 3}),
      ),
      'Every month on the 1st, 3rd, 22nd and last day',
    );
    expect(
      text(
        schedule(
          IecSchedulePattern.daily,
          slots: const [('08:00', '10:30'), ('16:00', '19:00')],
        ),
      ),
      'Every day, 08:00–10:30 and 16:00–19:00',
    );
    expect(
      IecPlanWords.easyTimes('Every Mon, 08:00–10:30 and 11:00–13:00'),
      'Every Mon, 8–10:30 am and 11 am–1 pm',
    );
    expect(IecPlanWords.clock(0, 5), '12:05 am');
    expect(
      words.planned(DateTime(2026, 10, 26), 'Every Mon, 8–10 am'),
      'From Mon 26 Oct: every Mon, 8–10 am',
    );
  });

  test('payment terms in words', () {
    expect(words.terms(const IecPaymentTerms()), 'No payment');
    expect(
      words.terms(
        const IecPaymentTerms(
          type: IecPaymentType.perKg,
          rate: 12,
          weekday: 1,
          method: IecPayMethod.cash,
        ),
      ),
      'Paid ₹12 per kg, every Monday, in cash',
    );
    expect(
      words.terms(
        const IecPaymentTerms(
          type: IecPaymentType.fixed,
          amount: 150000.5,
          monthDay: iecLastDay,
          method: IecPayMethod.bank,
        ),
      ),
      'Paid ₹1,50,000.50, on the last day of every month, to the bank',
    );
  });

  test('the reason goes as one text, and comes back as reason and note', () {
    expect(IecPauseReason.closed.withNote(''), 'Closed or renovation');
    expect(
      IecPauseReason.festival.withNote(' Diwali '),
      'Festival or holiday: Diwali',
    );
    expect(IecPauseReason.other.withNote(' Moving '), 'Moving');
    for (final reason in IecPauseReason.values) {
      expect(IecPauseReason.read(reason.withNote('Why')), (reason, 'Why'));
    }
    // Written in the panel, or by the customer.
    expect(IecPauseReason.read('Closed for good'), (
      IecPauseReason.other,
      'Closed for good',
    ));
  });

  group('a plan', () {
    final now = schedule(
      IecSchedulePattern.weekly,
      from: DateTime(2026, 3, 12),
      weekdays: {1, 3, 5},
    );
    final later = schedule(
      IecSchedulePattern.daily,
      from: DateTime(2026, 11, 2),
    );
    final plan = IecSourcePlan(
      today: DateTime(2026, 10, 22),
      schedules: [
        IecScheduleVersion(from: now.startsOn, summary: 'a', schedule: now),
        IecScheduleVersion(from: later.startsOn, summary: 'b', schedule: later),
      ],
      pauses: [
        IecPause(
          id: 'p-1',
          from: DateTime(2026, 10, 30),
          to: DateTime(2026, 11, 3),
          reason: 'Closed',
        ),
      ],
    );

    test('the version in force on a day makes its pickups', () {
      expect(plan.scheduleNow!.summary, 'a');
      expect(plan.schedulesToCome.single.summary, 'b');
      expect(
        words.days(
          plan.pickupDays(DateTime(2026, 10, 29), DateTime(2026, 11, 3)),
        ),
        ['Fri 30 Oct', 'Mon 2', 'Tue 3 Nov'],
      );
      // The pause takes them away.
      expect(plan.nextPickup(DateTime(2026, 10, 29)), DateTime(2026, 11, 4));
      expect(
        plan.nextPickup(DateTime(2026, 10, 29), except: 'p-1'),
        DateTime(2026, 10, 30),
      );
    });

    test('what is a change, and which planned one it replaces', () {
      IecSchedule same(DateTime from) =>
          schedule(IecSchedulePattern.weekly, from: from, weekdays: {5, 3, 1});
      // The same as now, but the planned one would go.
      expect(plan.isScheduleChange(same(DateTime(2026, 10, 26))), isTrue);
      expect(
        plan.plannedAfter(DateTime(2026, 10, 26))!.from,
        DateTime(2026, 11, 2),
      );
      // The planned one, saved again on its own day: nothing changes.
      expect(plan.isScheduleChange(later), isFalse);
      final alone = plan.copyWith(schedules: [plan.schedules.first]);
      expect(alone.isScheduleChange(same(DateTime(2026, 10, 26))), isFalse);
    });

    test('pauses that share a day', () {
      final pause = plan.pauses.single;
      DateTime d(int month, int day) => DateTime(2026, month, day);
      expect(pause.overlaps(d(11, 3), d(11, 9)), isTrue);
      expect(pause.overlaps(d(11, 4), null), isFalse);
      expect(pause.overlaps(d(10, 22), null), isTrue);
      expect(pause.overlaps(d(10, 22), d(10, 29)), isFalse);
      expect(words.range(pause.from, pause.to), 'Fri 30 Oct to Tue 3 Nov');
    });
  });
}
