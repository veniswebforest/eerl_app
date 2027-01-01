import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/source/data/iec_source_mock_data.dart';
import 'package:iec_executive/features/source/model/iec_source_detail.dart';
import 'package:iec_executive/features/source/model/iec_source_plan.dart';
import 'package:iec_executive/features/source/view/iec_change_schedule_screen.dart';
import 'package:iec_executive/features/source/view/iec_source_detail_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

/// Change schedule, Pause pickups and Payment terms, opened from the pickup
/// point page as a person does. The sample day is Thu 22 Oct 2026.
final _source = IecSourceMockData.active('Shree Sai Dairy');
final _plan = _source.plan!;

Future<void> _open(WidgetTester tester, Widget screen) async {
  // Tall, so nothing has to be scrolled to.
  tester.view.physicalSize = const Size(390, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: IecLocalizationScope(child: screen),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Object target) async {
  await tester.tap(
    target is String
        ? find.byKey(Key(target))
        : target is Finder
        ? target
        : throw ArgumentError(target),
  );
  await tester.pumpAndSettle();
}

/// Picks [day] of the month the calendar shows, [months] further on.
Future<void> _pick(
  WidgetTester tester,
  String field,
  int day, {
  int months = 0,
}) async {
  await _tap(tester, field);
  final calendar = find.byKey(Key('$field-calendar'));
  for (var i = 0; i < months; i++) {
    await _tap(tester, 'dashboard-month-next');
  }
  // A day of the month before can have the same number.
  final cells = find.descendant(of: calendar, matching: find.text('$day'));
  await _tap(tester, day > 15 ? cells.last : cells.first);
  await _tap(tester, 'dashboard-date-done');
}

bool _enabled(WidgetTester tester, String key) =>
    tester.widget<DashboardButton>(find.byKey(Key(key))).onPressed != null;

void main() {
  testWidgets('change schedule: one more day from Monday', (tester) async {
    await _open(tester, IecSourceDetailScreen(source: _source));
    await _tap(tester, 'iec-change-schedule');
    expect(find.text('Schedule now'), findsOneWidget);
    // As it is now: nothing to save.
    expect(find.text('8:00 am'), findsOneWidget);
    expect(_enabled(tester, 'iec-save-schedule'), isFalse);

    await _pick(tester, 'iec-schedule-start', 26);
    expect(find.text('Mon 26 Oct'), findsOneWidget);
    // Only a date: still the same schedule.
    expect(_enabled(tester, 'iec-save-schedule'), isFalse);

    await _tap(tester, 'iec-schedule-day-6');
    expect(find.text('New schedule from Mon 26 Oct'), findsOneWidget);
    expect(find.text('Every Mon, Wed, Fri and Sat, 8–10 am'), findsOneWidget);
    expect(
      find.text('Next pickups: Mon 26, Wed 28, Fri 30, Sat 31 Oct, Mon 2 Nov'),
      findsOneWidget,
    );

    await _tap(tester, 'iec-save-schedule');
    expect(find.text('Schedule changed'), findsOneWidget);
    expect(
      find.text(
        'Shree Sai Dairy’s new schedule starts on Mon 26 Oct. Until then its '
        'pickups stay as they are. Kiran Shah is told to check the route.',
      ),
      findsOneWidget,
    );
    await _tap(tester, 'iec-back-to-source');
    expect(find.byKey(const Key('iec-source-detail-screen')), findsOneWidget);
    expect(find.text('Every Mon, Wed and Fri, 8–10 am'), findsOneWidget);
    expect(
      find.textContaining('From Mon 26 Oct: every Mon, Wed, Fri and Sat'),
      findsOneWidget,
    );
  });

  testWidgets('change schedule: monthly dates, a second time and the more '
      'options', (tester) async {
    IecSchedule? saved;
    await _open(
      tester,
      IecChangeScheduleScreen(
        source: _source,
        plan: _plan,
        onSave: (schedule) async => saved = schedule,
      ),
    );
    await _tap(tester, 'iec-schedule-pattern');
    await _tap(tester, find.text('Monthly (choose dates)'));
    await _pick(tester, 'iec-schedule-start', 26);
    // No date chosen yet.
    expect(_enabled(tester, 'iec-save-schedule'), isFalse);
    await _tap(tester, 'iec-schedule-date-5');
    await _tap(tester, 'iec-schedule-date--1');
    expect(
      find.text('Every month on the 5th and last day, 8–10 am'),
      findsOneWidget,
    );

    await _tap(tester, 'iec-schedule-add-time');
    // The second time is not filled.
    expect(_enabled(tester, 'iec-save-schedule'), isFalse);
    await _tap(tester, 'iec-schedule-remove-1');
    expect(_enabled(tester, 'iec-save-schedule'), isTrue);

    expect(find.text('Holidays: skip · Extra pickups allowed'), findsOneWidget);
    await _tap(tester, 'iec-schedule-more');
    await _tap(tester, 'iec-schedule-holiday-1');
    await _tap(tester, 'iec-schedule-extra');
    await _pick(tester, 'iec-schedule-end', 20, months: 1);
    expect(
      find.text(
        'Ends on Fri 20 Nov · Holidays: next working day · No extra pickups',
      ),
      findsOneWidget,
    );

    await _tap(tester, 'iec-save-schedule');
    expect(saved!.monthDays, {5, iecLastDay});
    expect(saved!.slots, [('08:00', '10:00')]);
    expect(saved!.startsOn, DateTime(2026, 10, 26));
    expect(saved!.endsOn, DateTime(2026, 11, 20));
    expect(saved!.nextWorkingDay, isTrue);
    expect(saved!.allowsExtra, isFalse);
  });

  testWidgets('change schedule: an event pickup point needs an end and is '
      'not on call', (tester) async {
    await _open(
      tester,
      IecChangeScheduleScreen(
        source: _source,
        plan: IecSourcePlan(
          today: _plan.today,
          schedules: _plan.schedules,
          isEvent: true,
        ),
      ),
    );
    await _tap(tester, 'iec-schedule-pattern');
    expect(find.text('On call'), findsNothing);
    await _tap(tester, find.text('Daily'));
    await _pick(tester, 'iec-schedule-start', 26);
    expect(_enabled(tester, 'iec-save-schedule'), isFalse);
    await _pick(tester, 'iec-schedule-end', 30);
    expect(_enabled(tester, 'iec-save-schedule'), isTrue);
  });

  testWidgets('a save that fails keeps the form and says why', (tester) async {
    await _open(
      tester,
      IecChangeScheduleScreen(
        source: _source,
        plan: _plan,
        onSave: (_) async =>
            throw const LocalWriteValidationException('The phone is full.'),
      ),
    );
    await _pick(tester, 'iec-schedule-start', 26);
    await _tap(tester, 'iec-schedule-day-6');
    await tester.tap(find.byKey(const Key('iec-save-schedule')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('The phone is full.'), findsOneWidget);
    expect(find.text('Schedule changed'), findsNothing);
    expect(find.byKey(const Key('iec-change-schedule-screen')), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  testWidgets('pause for a few days, change it, and take it away', (
    tester,
  ) async {
    await _open(tester, IecSourceDetailScreen(source: _source));
    await _tap(tester, 'iec-pause-pickups');
    expect(_enabled(tester, 'iec-save-pause'), isFalse);
    await _pick(tester, 'iec-pause-from', 7, months: 1);
    await _tap(tester, 'iec-pause-until-0');
    await _pick(tester, 'iec-pause-to', 11);
    await _tap(tester, 'iec-pause-reason-1');
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('iec-pause-note')),
        matching: find.byType(TextField),
      ),
      'Closed for Diwali',
    );
    await tester.pumpAndSettle();
    expect(find.text('No pickups on Mon 9 and Wed 11 Nov'), findsOneWidget);
    expect(find.text('Pickups start again on Fri 13 Nov'), findsOneWidget);
    await _tap(tester, 'iec-save-pause');
    expect(find.text('Pause saved'), findsOneWidget);
    expect(
      find.textContaining('Pickups start again on Fri 13 Nov.'),
      findsOneWidget,
    );
    await _tap(tester, 'iec-back-to-source');

    // On the page: planned, and still active today.
    expect(find.text('Pause planned'), findsOneWidget);
    expect(find.text('Sat 7 to Wed 11 Nov'), findsOneWidget);
    expect(
      find.text('Festival or holiday · Closed for Diwali'),
      findsOneWidget,
    );
    expect(find.text('Active'), findsOneWidget);

    // Another on the same days is refused.
    await _tap(tester, 'iec-pause-pickups');
    await _pick(tester, 'iec-pause-from', 9, months: 1);
    await _tap(tester, 'iec-pause-until-1');
    await _tap(tester, 'iec-pause-reason-0');
    expect(
      find.text(
        'Already paused: Sat 7 to Wed 11 Nov. Pick other days, or change '
        'that pause.',
      ),
      findsOneWidget,
    );
    expect(_enabled(tester, 'iec-save-pause'), isFalse);
    Navigator.of(
      tester.element(find.byKey(const Key('iec-pause-screen'))),
    ).pop();
    await tester.pumpAndSettle();

    await _tap(tester, 'iec-change-pause');
    expect(find.text('Change the pause'), findsOneWidget);
    expect(_enabled(tester, 'iec-save-pause'), isFalse);
    await _tap(tester, 'iec-pause-until-1');
    await _tap(tester, 'iec-save-pause');
    expect(find.text('From Sat 7 Nov, until resumed'), findsWidgets);
    await tester.pumpAndSettle(const Duration(seconds: 10));

    await _tap(tester, 'iec-change-pause');
    await _tap(tester, 'iec-end-pause');
    expect(find.text('Remove the pause?'), findsOneWidget);
    await _tap(tester, 'iec-keep-pause');
    expect(find.byKey(const Key('iec-pause-screen')), findsOneWidget);
    await _tap(tester, 'iec-end-pause');
    await _tap(tester, 'iec-confirm-end-pause');
    expect(find.byKey(const Key('iec-source-detail-screen')), findsOneWidget);
    expect(find.text('Pause planned'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  testWidgets('pause from today until resumed, and resume on the page', (
    tester,
  ) async {
    await _open(tester, IecSourceDetailScreen(source: _source));
    await _tap(tester, 'iec-pause-pickups');
    await _pick(tester, 'iec-pause-from', 22);
    await _tap(tester, 'iec-pause-until-1');
    await _tap(tester, 'iec-pause-reason-3');
    expect(
      find.text('No pickups from today until you resume them'),
      findsOneWidget,
    );
    expect(
      find.text('Cancelled: Fri 23 Oct, Sat 24 Oct (extra), Mon 26 Oct'),
      findsOneWidget,
    );
    // Other needs its words.
    await _tap(tester, 'iec-save-pause');
    expect(find.text('This is required.'), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('iec-pause-note')),
        matching: find.byType(TextField),
      ),
      'New floor',
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'iec-save-pause');
    expect(find.text('Pickups paused'), findsOneWidget);
    await _tap(tester, 'iec-back-to-source');

    expect(find.text('Since Thu 22 Oct, until resumed'), findsOneWidget);
    expect(find.text('No pickups while it is paused.'), findsOneWidget);
    expect(find.byKey(const Key('iec-pause-pickups')), findsNothing);
    expect(find.byKey(const Key('iec-cancel-for-source')), findsNothing);

    // Its first day stays when it is changed.
    await _tap(tester, 'iec-change-pause-now');
    expect(find.byKey(const Key('iec-pause-from-locked')), findsOneWidget);
    await _tap(tester, 'iec-pause-until-0');
    await _pick(tester, 'iec-pause-to', 30);
    expect(find.text('The pause ends on Fri 30 Oct'), findsOneWidget);
    await _tap(tester, 'iec-save-pause');
    expect(find.text('Till Fri 30 Oct'), findsOneWidget);
    expect(
      find.text(
        'No pickups while it is paused. Pickups start again on Mon 2 Nov.',
      ),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 10));

    await _tap(tester, 'iec-resume-pickups');
    expect(
      find.text(
        'The pause ends now. Shree Sai Dairy’s next pickup is Fri 23 Oct, '
        '8–10 am.',
      ),
      findsOneWidget,
    );
    await _tap(tester, 'iec-confirm-end-pause');
    expect(find.text('Pickups resumed'), findsOneWidget);
    await _tap(tester, 'iec-back-to-source');
    expect(find.text('Active'), findsOneWidget);
    expect(find.byKey(const Key('iec-pause-pickups')), findsOneWidget);
    expect(find.byKey(const Key('iec-cancel-for-source')), findsOneWidget);
  });

  testWidgets('payment terms: a rate per kg every Monday in cash', (
    tester,
  ) async {
    await _open(tester, IecSourceDetailScreen(source: _source));
    await _tap(tester, 'iec-edit-payment');
    expect(find.text('Payment now'), findsOneWidget);
    await _tap(tester, 'iec-terms-type-1');
    await tester.enterText(find.byKey(const Key('iec-source-rate')), '12');
    await _tap(tester, 'iec-terms-often-0');
    await _tap(tester, 'iec-terms-day-1');
    await _tap(tester, 'iec-terms-method-0');
    expect(_enabled(tester, 'iec-save-terms'), isFalse);
    await _pick(tester, 'iec-terms-from', 2, months: 1);
    expect(find.text('New terms from Mon 2 Nov'), findsOneWidget);
    expect(find.text('Paid ₹12 per kg, every Monday, in cash'), findsOneWidget);
    await _tap(tester, 'iec-save-terms');
    expect(
      find.text(
        'Shree Sai Dairy’s new terms start on Mon 2 Nov. Until then the '
        'payment stays as it is.',
      ),
      findsOneWidget,
    );
    await _tap(tester, 'iec-back-to-source');
    expect(find.text('No payment'), findsOneWidget);
    expect(
      find.text('From Mon 2 Nov: paid ₹12 per kg, every Monday, in cash'),
      findsOneWidget,
    );
  });

  testWidgets('payment terms: a rate for every item, then to the bank', (
    tester,
  ) async {
    (IecPaymentTerms, DateTime)? saved;
    await _open(
      tester,
      IecSourceDetailScreen(
        source: _source,
        onSaveTerms: (terms, from) async => saved = (terms, from),
      ),
    );
    await _tap(tester, 'iec-edit-payment');
    await _tap(tester, 'iec-terms-type-1');
    await _tap(tester, 'iec-terms-rate-1');
    Future<void> type(String id, String text) async {
      await tester.enterText(find.byKey(Key('iec-source-$id')), text);
      await tester.pumpAndSettle();
    }

    await type('item-milk-pouch', '14');
    await _tap(tester, 'iec-terms-often-1');
    await _tap(tester, 'iec-terms-month-day');
    await _tap(tester, find.text('Last day of the month'));
    await _tap(tester, 'iec-terms-method-2');
    await type('account-name', 'Shree Sai Dairy');
    await type('account', '000012345678');
    await type('ifsc', 'SBIN1');
    await _pick(tester, 'iec-terms-from', 22);
    // One item has no rate, and the IFSC is not one.
    expect(_enabled(tester, 'iec-save-terms'), isFalse);
    await type('item-cardboard', '9');
    expect(_enabled(tester, 'iec-save-terms'), isFalse);
    await type('ifsc', 'sbin0001234');
    expect(find.text('Milk pouch ₹14, Cardboard ₹9 per kg'), findsOneWidget);
    await _tap(tester, 'iec-save-terms');

    final (terms, from) = saved!;
    expect(from, DateTime(2026, 10, 22));
    expect(terms.itemRates, {'milk-pouch': 14, 'cardboard': 9});
    expect(terms.rate, isNull);
    expect(terms.monthDay, iecLastDay);
    expect(terms.method, IecPayMethod.bank);
    expect(terms.ifsc, 'SBIN0001234');
  });

  testWidgets('an ended pickup point has nothing to change', (tester) async {
    final ended = _source.copyWith(
      plan: IecSourcePlan(
        today: _plan.today,
        schedules: _plan.schedules,
        terms: _plan.terms,
        canChange: false,
      ),
    );
    await _open(tester, IecSourceDetailScreen(source: ended));
    expect(find.byKey(const Key('iec-change-schedule')), findsNothing);
    expect(find.byKey(const Key('iec-pause-pickups')), findsNothing);
    expect(find.byKey(const Key('iec-edit-payment')), findsNothing);
  });

  test('sample data keeps its plan for a source just approved', () {
    final IecSourceDetail fresh = IecSourceMockData.fresh('New');
    expect(fresh.plan, isNotNull);
  });
}
