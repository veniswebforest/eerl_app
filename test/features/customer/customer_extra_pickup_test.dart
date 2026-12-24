import 'package:customer/features/dashboard/view/customer_dashboard_shell.dart';
import 'package:customer/features/extra_pickup/model/customer_extra_pickup.dart';
import 'package:customer/features/extra_pickup/view/customer_extra_pickup_screen.dart';
import 'package:customer/features/home/data/customer_home_mock_data.dart';
import 'package:customer/l10n/customer_localization_scope.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _data = CustomerHomeMockData.workingDay;

final _info = CustomerExtraPickupContext(
  today: _data.today,
  pickupPointName: _data.pickupPointName,
  scheduleDays: _data.scheduleDays,
  supervisorName: _data.supervisorName,
  closedDays: _data.closedDays,
);

Future<void> _app(
  WidgetTester tester,
  Widget home, {
  Locale locale = const Locale('en'),
  Size size = const Size(375, 1500),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _form(
  WidgetTester tester, {
  Future<void> Function(CustomerExtraPickup request)? onSubmit,
  Locale locale = const Locale('en'),
  Size size = const Size(375, 1500),
}) => _app(
  tester,
  CustomerLocalizationScope(
    child: CustomerExtraPickupScreen(
      info: _info,
      onSubmit: onSubmit ?? (_) async {},
    ),
  ),
  locale: locale,
  size: size,
);

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

Future<void> _pickDate(WidgetTester tester, int day) async {
  await _tap(tester, 'customer-extra-date');
  await _tap(tester, 'dashboard-day-10-$day');
  await _tap(tester, 'dashboard-date-done');
}

/// The main button is a real button only once the form is filled.
bool _canSubmit(WidgetTester tester) =>
    tester.widgetList(find.byKey(const Key('customer-extra-submit'))).single
        is! Container;

void main() {
  testWidgets('opens empty, with the button grey', (tester) async {
    await _form(tester);

    expect(find.text('Extra pickup'), findsOneWidget);
    expect(
      find.text('Shree Sai Dairy · usual days Mon, Wed, Fri'),
      findsOneWidget,
    );
    expect(find.text('Choose a date'), findsOneWidget);
    for (final chip in [
      'Any time',
      'Morning 8 am–12 pm',
      'Afternoon 12–4 pm',
      'Evening 4–7 pm',
      'Choose times',
    ]) {
      expect(find.text(chip), findsOneWidget);
    }
    expect(find.text('0 / 150'), findsOneWidget);
    expect(_canSubmit(tester), isFalse);
  });

  testWidgets('the date picker greys closed days and says why', (tester) async {
    await _form(tester);
    await _tap(tester, 'customer-extra-date');

    expect(find.text('October 2026'), findsOneWidget);
    // Sun 25 Oct: the warehouse is closed, so it carries the red dot and
    // cannot be picked.
    expect(find.byKey(const Key('dashboard-day-closed-dot')), findsOneWidget);
    expect(find.byKey(const Key('dashboard-day-10-25')), findsNothing);
    // Yesterday is past.
    expect(find.byKey(const Key('dashboard-day-10-21')), findsNothing);

    await tester.tap(find.text('25'));
    await tester.pump();
    expect(find.text('Day not available'), findsOneWidget);
    expect(find.text('The warehouse is closed on Sun 25 Oct.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    await _tap(tester, 'dashboard-day-10-24');
    await _tap(tester, 'dashboard-date-done');
    expect(find.text('Sat 24 Oct'), findsOneWidget);
    expect(find.text('October 2026'), findsNothing);
  });

  testWidgets('a size fills the weight, and a typed weight picks its size', (
    tester,
  ) async {
    await _form(tester);

    await _tap(tester, 'customer-extra-size-large');
    expect(find.text('250'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('customer-extra-kg')), '80');
    await tester.pumpAndSettle();
    Color pill(String size) => tester
        .widget<Material>(
          find.descendant(
            of: find.byKey(Key('customer-extra-size-$size')),
            matching: find.byType(Material),
          ),
        )
        .color!;
    expect(pill('medium'), AppColors.primary500);
    expect(pill('large'), AppColors.neutral50);
  });

  testWidgets('asks with the date, a preset window, the weight and the note', (
    tester,
  ) async {
    CustomerExtraPickup? asked;
    await _form(tester, onSubmit: (request) async => asked = request);

    await _pickDate(tester, 24);
    expect(_canSubmit(tester), isFalse);
    await _tap(tester, 'customer-time-1');
    expect(_canSubmit(tester), isFalse);
    await tester.enterText(find.byKey(const Key('customer-extra-kg')), '80');
    await tester.enterText(
      find.byKey(const Key('customer-extra-note')),
      'Extra cardboard boxes from the festival stock',
    );
    await tester.pumpAndSettle();
    expect(find.text('45 / 150'), findsOneWidget);
    expect(_canSubmit(tester), isTrue);

    await _tap(tester, 'customer-extra-submit');
    expect(asked, isNotNull);
    expect(asked!.date, DateTime(2026, 10, 24));
    expect(asked!.windowStart, '08:00');
    expect(asked!.windowEnd, '12:00');
    expect(asked!.expectedQtyKg, 80);
    expect(asked!.note, 'Extra cardboard boxes from the festival stock');
  });

  testWidgets('Any time sends no window; Choose times needs both times', (
    tester,
  ) async {
    CustomerExtraPickup? asked;
    await _form(tester, onSubmit: (request) async => asked = request);
    await _pickDate(tester, 23);
    await tester.enterText(find.byKey(const Key('customer-extra-kg')), '20');
    await tester.pumpAndSettle();

    await _tap(tester, 'customer-time-4');
    expect(find.byKey(const Key('customer-time-from')), findsOneWidget);
    expect(find.byKey(const Key('customer-time-to')), findsOneWidget);
    expect(_canSubmit(tester), isFalse);

    await _tap(tester, 'customer-time-0');
    expect(find.byKey(const Key('customer-time-from')), findsNothing);
    expect(_canSubmit(tester), isTrue);
    await _tap(tester, 'customer-extra-submit');
    expect(asked!.windowStart, isNull);
    expect(asked!.windowEnd, isNull);
    expect(asked!.note, isNull);
  });

  group('from Home', () {
    testWidgets('Request sent names the supervisor; Done goes back to Home', (
      tester,
    ) async {
      await _app(tester, CustomerDashboardShell(homeData: _data));
      await _tap(tester, 'customer-action-extra-pickup');
      await _pickDate(tester, 24);
      await _tap(tester, 'customer-time-0');
      await tester.enterText(find.byKey(const Key('customer-extra-kg')), '80');
      await tester.pumpAndSettle();
      await _tap(tester, 'customer-extra-submit');

      expect(find.text('Request sent'), findsOneWidget);
      expect(
        find.text(
          'Kiran Shah, your Pickup Supervisor, will confirm it. You’ll get a '
          'notification, and you can follow it in My requests.',
        ),
        findsOneWidget,
      );

      await _tap(tester, 'customer-request-sent-done');
      expect(find.text('Request sent'), findsNothing);
      expect(find.byKey(const Key('customer-extra-submit')), findsNothing);
      expect(find.text('Quick actions'), findsOneWidget);
    });

    testWidgets('See my requests opens My requests', (tester) async {
      await _app(tester, CustomerDashboardShell(homeData: _data));
      await _tap(tester, 'customer-action-extra-pickup');
      await _pickDate(tester, 24);
      await _tap(tester, 'customer-time-0');
      await tester.enterText(find.byKey(const Key('customer-extra-kg')), '80');
      await tester.pumpAndSettle();
      await _tap(tester, 'customer-extra-submit');

      await _tap(tester, 'customer-see-my-requests');
      expect(find.byKey(const Key('customer-extra-submit')), findsNothing);
      expect(
        find.byKey(const Key('customer-requests-filter-all')),
        findsOneWidget,
      );
    });

    testWidgets('in the app it opens from Home; with no way to save yet, '
        'Ask for this pickup says Coming Soon and never Request sent', (
      tester,
    ) async {
      await _app(tester, CustomerDashboardShell(live: true, homeData: _data));
      await _tap(tester, 'customer-action-extra-pickup');

      expect(find.byKey(const Key('customer-extra-submit')), findsOneWidget);
      expect(
        find.text('Shree Sai Dairy · usual days Mon, Wed, Fri'),
        findsOneWidget,
      );
      await _pickDate(tester, 24);
      await _tap(tester, 'customer-time-0');
      await tester.enterText(find.byKey(const Key('customer-extra-kg')), '80');
      await tester.pumpAndSettle();
      await _tap(tester, 'customer-extra-submit');

      expect(find.text('Request sent'), findsNothing);
      expect(find.text('Coming Soon'), findsOneWidget);
      // Still on the form, with what was filled in.
      expect(find.text('Sat 24 Oct'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('in the app, the host saves the request before it is sent', (
      tester,
    ) async {
      CustomerExtraPickup? saved;
      await _app(
        tester,
        CustomerDashboardShell(
          live: true,
          homeData: _data,
          onAskExtraPickup: (request) async => saved = request,
        ),
      );
      await _tap(tester, 'customer-action-extra-pickup');
      await _pickDate(tester, 24);
      await _tap(tester, 'customer-time-3');
      await tester.enterText(find.byKey(const Key('customer-extra-kg')), '300');
      await tester.pumpAndSettle();
      await _tap(tester, 'customer-extra-submit');

      expect(saved!.windowStart, '16:00');
      expect(saved!.windowEnd, '19:00');
      expect(saved!.expectedQtyKg, 300);
      expect(find.text('Request sent'), findsOneWidget);
    });
  });

  for (final locale in ['en', 'hi', 'gu']) {
    for (final width in [320.0, 390.0, 1024.0]) {
      testWidgets('no overflow in $locale at ${width.toInt()}', (tester) async {
        await _form(tester, locale: Locale(locale), size: Size(width, 900));
        expect(tester.takeException(), isNull);
        await _tap(tester, 'customer-extra-date');
        expect(tester.takeException(), isNull);
        await _tap(tester, 'dashboard-date-cancel');
        await _tap(tester, 'customer-time-4');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
