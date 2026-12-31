import 'package:customer/features/complaint/model/customer_complaint.dart';
import 'package:customer/features/complaint/view/customer_complaint_screen.dart';
import 'package:customer/features/dashboard/view/customer_dashboard_shell.dart';
import 'package:customer/features/home/data/customer_home_mock_data.dart';
import 'package:customer/features/schedule/model/customer_schedule.dart';
import 'package:customer/l10n/customer_localization_scope.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _data = CustomerHomeMockData.workingDay;

Future<void> _home(
  WidgetTester tester, {
  bool live = false,
  bool withData = true,
  Locale locale = const Locale('en'),
  Size size = const Size(375, 1600),
  Future<void> Function(CustomerScheduleChange request)? onChange,
  Future<void> Function(CustomerPause request)? onPause,
  Future<void> Function(CustomerComplaint complaint)? onComplaint,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CustomerDashboardShell(
        homeData: withData ? _data : null,
        live: live,
        onAskScheduleChange: onChange,
        onAskPause: onPause,
        onSendComplaint: onComplaint,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

bool _live(WidgetTester tester, String key) =>
    tester.widgetList(find.byKey(Key(key))).single is! Container;

Future<void> _settleToast(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

void main() {
  group('the schedule rules', () {
    test('next pickups of each pattern', () {
      List<int> days(
        CustomerSchedulePattern pattern, {
        Set<int> weekdays = const {},
        Set<int> monthDays = const {},
      }) => CustomerScheduleChange.nextPickups(
        pattern: pattern,
        weekdays: weekdays,
        monthDays: monthDays,
        startsOn: DateTime(2026, 10, 26), // a Monday
        count: 4,
      ).map((d) => d.day).toList();

      expect(days(CustomerSchedulePattern.daily), [26, 27, 28, 29]);
      expect(days(CustomerSchedulePattern.alternate), [26, 28, 30, 1]);
      // Sunday 1 Nov is left out.
      expect(
        CustomerScheduleChange.nextPickups(
          pattern: CustomerSchedulePattern.weekdays,
          weekdays: const {},
          monthDays: const {},
          startsOn: DateTime(2026, 10, 30),
          count: 3,
        ).map((d) => d.day),
        [30, 31, 2],
      );
      expect(days(CustomerSchedulePattern.weekly, weekdays: {1, 4}), [
        26,
        29,
        2,
        5,
      ]);
      // Every other week: the week of 2 Nov is skipped.
      expect(days(CustomerSchedulePattern.biWeekly, weekdays: {1, 4}), [
        26,
        29,
        9,
        12,
      ]);
      expect(days(CustomerSchedulePattern.monthly, monthDays: {1, 15}), [
        1,
        15,
        1,
        15,
      ]);
      expect(days(CustomerSchedulePattern.oneTime), [26]);
    });

    test('a pause names the pickups it calls off and the next one', () {
      final off = CustomerPause.calledOff(
        DateTime(2026, 11, 7),
        DateTime(2026, 11, 11),
        {1, 3, 5},
      );
      expect(off, [DateTime(2026, 11, 9), DateTime(2026, 11, 11)]);
      expect(
        CustomerPause.startsAgain(DateTime(2026, 11, 11), {1, 3, 5}),
        DateTime(2026, 11, 13),
      );
    });
  });

  testWidgets('Home has a tile for each, and each opens its own form', (
    tester,
  ) async {
    await _home(tester);

    // Two tiles of the quick-action grid.
    expect(find.text('Change schedule'), findsOneWidget);
    expect(find.text('Pause pickups'), findsOneWidget);

    await _tap(tester, 'customer-action-schedule');
    expect(find.byKey(const Key('customer-schedule-submit')), findsOneWidget);
    await tester.tap(find.byType(AppSquareBackButton).last);
    await tester.pumpAndSettle();

    await _tap(tester, 'customer-action-pause');
    expect(find.byKey(const Key('customer-pause-submit')), findsOneWidget);
  });

  testWidgets('a weekly change: days, time, start, reason, then sent', (
    tester,
  ) async {
    CustomerScheduleChange? asked;
    await _home(tester, onChange: (request) async => asked = request);
    await _tap(tester, 'customer-action-schedule');

    expect(find.text('Current schedule'), findsOneWidget);
    expect(find.text('Mon, Wed, Fri · 8–10 am'), findsOneWidget);
    // Days appear only for a pattern that needs them.
    expect(find.byKey(const Key('customer-day-1')), findsNothing);

    await _tap(tester, 'customer-schedule-pattern');
    for (final option in [
      'Daily',
      'Weekdays (Mon–Sat)',
      'Alternate days',
      'Weekly (choose days)',
      'Bi-weekly (every 2 weeks)',
      'Monthly (choose dates)',
      'One time',
    ]) {
      expect(find.text(option), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey('customer-schedule-pattern-3')));
    await tester.pumpAndSettle();

    for (final day in [1, 2, 3, 4, 5, 6]) {
      await _tap(tester, 'customer-day-$day');
    }
    await _tap(tester, 'customer-time-1');
    await _tap(tester, 'customer-schedule-date');
    await _tap(tester, 'dashboard-day-10-26');
    await _tap(tester, 'dashboard-date-done');
    expect(
      find.text(
        'Your next pickups: Mon 26, Tue 27, Wed 28, Thu 29, Fri 30, '
        'Sat 31 Oct…',
      ),
      findsOneWidget,
    );
    expect(_live(tester, 'customer-schedule-submit'), isFalse);
    await _tap(tester, 'customer-change-reason-1');
    expect(_live(tester, 'customer-schedule-submit'), isTrue);

    await _tap(tester, 'customer-schedule-submit');
    expect(asked!.pattern, CustomerSchedulePattern.weekly);
    expect(asked!.weekdays, {1, 2, 3, 4, 5, 6});
    expect(asked!.windowStart, '08:00');
    expect(asked!.windowEnd, '12:00');
    expect(asked!.startsOn, DateTime(2026, 10, 26));
    expect(asked!.reason.code, 'MORE_WASTE');

    expect(find.text('Request sent'), findsOneWidget);
    expect(
      find.text(
        'Nisha Mehta from our team will check it and let you know. Until '
        'then, your pickups stay as they are.',
      ),
      findsOneWidget,
    );
    // Done closes the form.
    await _tap(tester, 'customer-request-sent-done');
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.byType(AppSquareBackButton), findsNothing);
  });

  testWidgets('One time asks for a date and says what it means', (
    tester,
  ) async {
    CustomerScheduleChange? asked;
    await _home(tester, onChange: (request) async => asked = request);
    await _tap(tester, 'customer-action-schedule');
    await _tap(tester, 'customer-schedule-pattern');
    await tester.tap(find.byKey(const ValueKey('customer-schedule-pattern-6')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'One pickup on this date, then no regular pickups. To stop for a '
        'while instead, use Pause.',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('Starts from', findRichText: true),
      findsNothing,
    );
    expect(find.byKey(const Key('customer-day-1')), findsNothing);

    await _tap(tester, 'customer-schedule-date');
    await _tap(tester, 'dashboard-day-10-24');
    await _tap(tester, 'dashboard-date-done');
    await _tap(tester, 'customer-time-0');
    await _tap(tester, 'customer-change-reason-3');
    await _tap(tester, 'customer-schedule-submit');

    expect(asked!.pattern, CustomerSchedulePattern.oneTime);
    expect(asked!.startsOn, DateTime(2026, 10, 24));
    expect(asked!.windowStart, isNull);
    expect(asked!.reason.code, 'OTHER');
  });

  testWidgets('Monthly asks for dates of the month', (tester) async {
    await _home(tester);
    await _tap(tester, 'customer-action-schedule');
    await _tap(tester, 'customer-schedule-pattern');
    await tester.tap(find.byKey(const ValueKey('customer-schedule-pattern-5')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Dates', findRichText: true), findsOneWidget);
    expect(find.byKey(const Key('customer-day-31')), findsOneWidget);
  });

  testWidgets('a pause: the range, what it calls off, then sent', (
    tester,
  ) async {
    CustomerPause? asked;
    await _home(tester, onPause: (request) async => asked = request);
    await _tap(tester, 'customer-action-pause');

    await _tap(tester, 'customer-pause-from');
    await _tap(tester, 'dashboard-month-next');
    await _tap(tester, 'dashboard-day-11-7');
    await _tap(tester, 'dashboard-date-done');
    // The To picker opens by itself; days before the start cannot be picked.
    expect(find.byKey(const Key('dashboard-day-11-6')), findsNothing);
    await _tap(tester, 'dashboard-day-11-11');
    await _tap(tester, 'dashboard-date-done');

    expect(find.text('Sat 7 Nov'), findsOneWidget);
    expect(find.text('Wed 11 Nov'), findsOneWidget);
    expect(
      find.text(
        'No pickups on Mon 9 and Wed 11 Nov. Pickups start again on '
        'Fri 13 Nov.',
      ),
      findsOneWidget,
    );
    expect(_live(tester, 'customer-pause-submit'), isFalse);
    await _tap(tester, 'customer-pause-reason-1');
    await tester.enterText(
      find.byKey(const Key('customer-pause-note')),
      'Closed for Diwali',
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'customer-pause-submit');

    expect(asked!.from, DateTime(2026, 11, 7));
    expect(asked!.to, DateTime(2026, 11, 11));
    expect(asked!.reason.code, 'FESTIVAL_OR_HOLIDAY');
    expect(asked!.note, 'Closed for Diwali');
    expect(
      find.text(
        'Nisha Mehta from our team will check it and let you know. Until '
        'then, pickups go on as usual.',
      ),
      findsOneWidget,
    );
    await _tap(tester, 'customer-see-my-requests');
    expect(
      find.byKey(const Key('customer-requests-filter-all')),
      findsOneWidget,
    );
  });

  testWidgets('a complaint goes to the person picked, with its pickup', (
    tester,
  ) async {
    CustomerComplaint? sent;
    await _home(tester, onComplaint: (complaint) async => sent = complaint);
    await _tap(tester, 'customer-action-complaint');

    expect(find.text('Pickup Supervisor · Kiran Shah'), findsOneWidget);
    expect(find.text('IEC Executive · Nisha Mehta'), findsOneWidget);
    await _tap(tester, 'customer-complaint-about-missedPickup');
    expect(_live(tester, 'customer-complaint-submit'), isFalse);
    await _tap(tester, 'customer-complaint-to-supervisor');
    // The docs: a complaint's words are required.
    expect(_live(tester, 'customer-complaint-submit'), isFalse);

    await _tap(tester, 'customer-complaint-pickup');
    await _tap(tester, 'customer-complaint-pickup-p-1014');
    expect(find.text('Wed 14 Oct · skipped'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('customer-complaint-details')),
      'The vehicle didn’t come',
    );
    await tester.pumpAndSettle();
    expect(find.text('23 / 150'), findsOneWidget);

    await _tap(tester, 'customer-complaint-submit');
    expect(sent!.sendTo!.code, 'SUPERVISOR');
    expect(sent!.about.code, 'MISSED_PICKUP');
    expect(sent!.pickupId, 'p-1014');
    expect(sent!.details, 'The vehicle didn’t come');

    // Back on Home, with the toast.
    expect(find.text('Complaint sent to Kiran Shah'), findsOneWidget);
    expect(find.text('Follow it in My requests.'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    await _settleToast(tester);
  });

  testWidgets('in the app the forms open from Home; with no way to save '
      'yet, Send request says Coming Soon and never Request sent', (
    tester,
  ) async {
    await _home(tester, live: true);

    await _tap(tester, 'customer-action-pause');
    await _tap(tester, 'customer-pause-from');
    await _tap(tester, 'dashboard-day-10-26');
    await _tap(tester, 'dashboard-date-done');
    await _tap(tester, 'dashboard-day-10-28');
    await _tap(tester, 'dashboard-date-done');
    await _tap(tester, 'customer-pause-reason-0');
    await _tap(tester, 'customer-pause-submit');

    expect(find.text('Request sent'), findsNothing);
    expect(find.text('Coming Soon'), findsOneWidget);
    // Still on the form.
    expect(find.byKey(const Key('customer-pause-submit')), findsOneWidget);
    await _settleToast(tester);
  });

  testWidgets('in the app Complaint or feedback opens from Home; with no way '
      'to send yet, Send says Coming Soon and never Complaint sent', (
    tester,
  ) async {
    await _home(tester, live: true);

    await _tap(tester, 'customer-action-complaint');
    expect(find.text('Complaint or feedback'), findsWidgets);
    await _tap(tester, 'customer-complaint-to-iec');
    await _tap(tester, 'customer-complaint-about-feedback');
    await tester.enterText(
      find.byKey(const Key('customer-complaint-details')),
      'A word about it',
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'customer-complaint-submit');

    expect(find.textContaining('Complaint sent'), findsNothing);
    expect(find.text('Coming Soon'), findsOneWidget);
    // Still on the form.
    expect(find.byKey(const Key('customer-complaint-submit')), findsOneWidget);
    await _settleToast(tester);
  });

  testWidgets('with nobody named to send to, what it is about and the words '
      'are enough', (tester) async {
    CustomerComplaint? sent;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CustomerLocalizationScope(
          child: CustomerComplaintScreen(
            onSubmit: (complaint) async => sent = complaint,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Send to'), findsNothing);
    expect(_live(tester, 'customer-complaint-submit'), isFalse);
    await _tap(tester, 'customer-complaint-about-other');
    expect(_live(tester, 'customer-complaint-submit'), isFalse);
    await tester.enterText(
      find.byKey(const Key('customer-complaint-details')),
      'A word about it',
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'customer-complaint-submit');

    expect(sent!.sendTo, isNull);
    expect(sent!.about.code, 'OTHER');
  });

  for (final locale in ['en', 'hi', 'gu']) {
    for (final width in [320.0, 390.0, 1024.0]) {
      testWidgets('no overflow in $locale at ${width.toInt()}', (tester) async {
        await _home(tester, locale: Locale(locale), size: Size(width, 900));
        await _tap(tester, 'customer-action-schedule');
        expect(tester.takeException(), isNull);
        await _tap(tester, 'customer-schedule-pattern');
        await tester.tap(
          find.byKey(const ValueKey('customer-schedule-pattern-3')),
        );
        await tester.pumpAndSettle();
        await _tap(tester, 'customer-time-4');
        expect(tester.takeException(), isNull);
        await tester.tap(find.byType(AppSquareBackButton).last);
        await tester.pumpAndSettle();
        await _tap(tester, 'customer-action-pause');
        await _tap(tester, 'customer-pause-from');
        expect(tester.takeException(), isNull);
        await tester.tap(find.byType(AppSquareBackButton).last);
        await tester.pumpAndSettle();
        await _tap(tester, 'customer-action-complaint');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
