import 'dart:io';
import 'dart:ui' as ui;

import 'package:customer/features/dashboard/view/customer_dashboard_shell.dart';
import 'package:customer/features/home/data/customer_home_mock_data.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/features/pickups/model/customer_pickup_record.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _data = CustomerHomeMockData.workingDay;
final _shotKey = GlobalKey();

Future<void> _home(
  WidgetTester tester, {
  CustomerHomeData? data,
  bool live = false,
  Locale locale = const Locale('en'),
  Size size = const Size(375, 1600),
  Future<void> Function(CustomerMistakeReport report)? onReportMistake,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _shotKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CustomerDashboardShell(
          homeData: data ?? _data,
          live: live,
          onReportMistake: onReportMistake,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  // A card far down a list is built only once it is scrolled to.
  if (find.byKey(Key(key)).evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      find.byKey(Key(key)),
      200,
      scrollable: find.byType(Scrollable).last,
    );
  }
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

/// Set `SHOTS` to a folder to save pictures of the screens for a look.
final _shots = Platform.environment['SHOTS'];

Future<void> _shot(WidgetTester tester, String name) async {
  final folder = _shots;
  if (folder == null) return;
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 400)),
  );
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final boundary =
        _shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$folder/cs_$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() async {
    if (_shots == null) return;
    final loader = FontLoader('Manrope');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(
        Future.value(
          ByteData.view(
            File('assets/font/Manrope-$weight.ttf').readAsBytesSync().buffer,
          ),
        ),
      );
    }
    await loader.load();
  });

  testWidgets('Upcoming: soonest first, grouped by week', (tester) async {
    await _home(tester, size: const Size(375, 1048));
    await _tap(tester, 'customer-all-pickups');

    expect(find.text('This week'), findsOneWidget);
    expect(find.text('Next week'), findsOneWidget);
    expect(find.text('Tomorrow · Fri 23 Oct'), findsOneWidget);
    expect(find.text('Sat 24 Oct · Extra pickup'), findsOneWidget);
    expect(find.text('About 80 kg'), findsOneWidget);
    expect(find.text('11 am–12 pm'), findsOneWidget);
    expect(find.text('Mon 26 Oct'), findsOneWidget);
    expect(find.text('Wed 28 Oct'), findsOneWidget);
    expect(find.text('Scheduled'), findsNWidgets(3));
    expect(find.text('Confirmed'), findsOneWidget);
    // Past pickups are on the other tab.
    expect(find.text('Wed 21 Oct'), findsNothing);

    final first = tester.getTopLeft(find.text('Tomorrow · Fri 23 Oct')).dy;
    final last = tester.getTopLeft(find.text('Wed 28 Oct')).dy;
    expect(first, lessThan(last));
    await _shot(tester, 'pickups_upcoming');
  });

  testWidgets('Past: newest first, with what was collected and its tags', (
    tester,
  ) async {
    await _home(tester, size: const Size(375, 1364));
    await _tap(tester, 'customer-all-pickups');
    await _tap(tester, 'customer-pickups-tab-past');

    expect(find.text('This week'), findsOneWidget);
    expect(find.text('Last week'), findsOneWidget);
    expect(find.text('18.5 kg'), findsOneWidget);
    expect(find.text('Milk pouch 10.0 · Cardboard 8.5'), findsOneWidget);
    expect(find.text('Collected 8:42 am'), findsOneWidget);
    expect(find.text('Collected'), findsNWidgets(4));
    expect(find.text('Weight corrected'), findsOneWidget);
    expect(find.text('Complaint · waiting'), findsOneWidget);
    expect(find.text('Skipped · vehicle breakdown'), findsOneWidget);
    expect(find.text('Skipped'), findsOneWidget);
    expect(find.text('Complaint · answered'), findsOneWidget);
    expect(find.text('Tomorrow · Fri 23 Oct'), findsNothing);

    final newest = tester.getTopLeft(find.text('Wed 21 Oct')).dy;
    final oldest = tester.getTopLeft(find.text('Wed 14 Oct')).dy;
    expect(newest, lessThan(oldest));
    await _shot(tester, 'pickups_past');
  });

  testWidgets('both tabs say so when they have nothing', (tester) async {
    await _home(
      tester,
      data: CustomerHomeMockData.firstDay,
      size: const Size(375, 812),
    );
    await _tap(tester, 'customer-all-pickups');
    expect(find.text('No pickups planned yet'), findsOneWidget);
    // The drawing's calendar names the month.
    expect(find.text('october'), findsOneWidget);
    await _shot(tester, 'pickups_upcoming_empty');

    await _tap(tester, 'customer-pickups-tab-past');
    expect(find.text('No past pickups yet'), findsOneWidget);
    await _shot(tester, 'pickups_past_empty');
  });

  testWidgets('Next pickup on Home opens that pickup', (tester) async {
    await _home(tester, size: const Size(375, 812));
    await _tap(tester, 'customer-next-pickup');

    expect(find.text('Pickup · Fri 23 Oct'), findsOneWidget);
    expect(find.text('Pickup details'), findsOneWidget);
    expect(find.text('Tomorrow, Fri 23 Oct · 8–10 am'), findsOneWidget);
    expect(find.text('GJ-05-AB-1234 · Ramesh Patel'), findsOneWidget);
    expect(find.text('Scheduled'), findsOneWidget);
    expect(find.byKey(const Key('customer-report-mistake')), findsNothing);
    await _shot(tester, 'pickup_pending');
  });

  testWidgets('a pickup not on a trip yet says when the vehicle shows', (
    tester,
  ) async {
    await _home(tester);
    await _tap(tester, 'customer-all-pickups');
    await _tap(tester, 'customer-pickup-p-1026');

    expect(find.text('Mon 26 Oct · 8–10 am'), findsOneWidget);
    expect(find.text('Shown the day before'), findsOneWidget);
  });

  testWidgets('a skipped pickup says why and offers a complaint', (
    tester,
  ) async {
    // Tall enough for the last card of the list to be built.
    await _home(tester);
    await _tap(tester, 'customer-all-pickups');
    await _tap(tester, 'customer-pickups-tab-past');
    await _tap(tester, 'customer-pickup-p-1014');
    tester.view.physicalSize = const Size(375, 812);
    await tester.pumpAndSettle();

    expect(find.text('Pickup · Wed 14 Oct'), findsOneWidget);
    expect(find.text('Wed 14 Oct · 8–10 am'), findsOneWidget);
    expect(find.text('Why it was skipped'), findsOneWidget);
    // The reason and the next pickup sit inside the status banner.
    final banner = find.byKey(const Key('customer-pickup-skip'));
    expect(
      find.descendant(
        of: banner,
        matching: find.textContaining('Vehicle breakdown'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: banner,
        matching: find.text('Thu 15 Oct, 8–10 am'),
      ),
      findsOneWidget,
    );
    // No vehicle or driver on a skipped pickup.
    expect(find.text('Vehicle and driver'), findsNothing);
    await _shot(tester, 'pickup_skipped');

    await _tap(tester, 'customer-complain-pickup');
    expect(find.text('Complaint or feedback'), findsOneWidget);
  });

  testWidgets('a collected pickup shows its record', (tester) async {
    await _home(tester, size: const Size(375, 950));
    await _tap(tester, 'customer-all-pickups');
    await _tap(tester, 'customer-pickups-tab-past');
    await _tap(tester, 'customer-pickup-p-1019');

    expect(find.text('Pickup record'), findsOneWidget);
    expect(find.text('Mon 19 Oct 2026, 8:35 am'), findsOneWidget);
    // The weight is the one main figure, with each item under it.
    expect(find.text('20.0 kg'), findsOneWidget);
    expect(find.text('Milk pouch 9.5 kg'), findsOneWidget);
    expect(find.text('Cardboard 10.5 kg'), findsOneWidget);
    expect(find.byKey(const Key('customer-pickup-photo-1')), findsOneWidget);
    expect(find.text('Correction · approved'), findsOneWidget);
    expect(find.textContaining('Cardboard 9.0 → 10.5 kg'), findsOneWidget);
    expect(find.byKey(const Key('customer-complain-pickup')), findsNothing);
    await _shot(tester, 'pickup_record');
  });

  testWidgets('Report a mistake: a weight needs its item and the right kg', (
    tester,
  ) async {
    CustomerMistakeReport? sent;
    await _home(
      tester,
      size: const Size(375, 900),
      onReportMistake: (report) async => sent = report,
    );
    await _tap(tester, 'customer-all-pickups');
    await _tap(tester, 'customer-pickups-tab-past');
    await _tap(tester, 'customer-pickup-p-1019');
    await _tap(tester, 'customer-report-mistake');

    expect(find.text('Pickup on Mon 19 Oct, 8:35 am'), findsOneWidget);
    bool canSend() =>
        tester
                .widgetList(find.byKey(const Key('customer-mistake-submit')))
                .single
            is! Container;
    expect(canSend(), isFalse);
    // The item and the weight appear only for a wrong weight.
    expect(find.byKey(const Key('customer-mistake-item')), findsNothing);

    await _tap(tester, 'customer-mistake-kind-0');
    await _tap(tester, 'customer-mistake-item');
    await _tap(tester, 'customer-mistake-item-Cardboard');
    expect(find.text('10.5 kg'), findsOneWidget);
    expect(canSend(), isFalse);
    await tester.enterText(find.byKey(const Key('customer-mistake-kg')), '12');
    await tester.enterText(
      find.byKey(const Key('customer-mistake-note')),
      'We weighed it before handing it over.',
    );
    await tester.pumpAndSettle();
    expect(canSend(), isTrue);
    expect(
      find.text(
        'Kiran Shah will check it against the weighbridge slip and let you '
        'know. The record changes once it’s confirmed.',
      ),
      findsOneWidget,
    );
    await _shot(tester, 'mistake');

    await _tap(tester, 'customer-mistake-submit');
    expect(sent!.pickupId, 'p-1019');
    expect(sent!.kind.code, 'WEIGHT');
    expect(sent!.itemName, 'Cardboard');
    expect(sent!.correctKg, 12);
    expect(sent!.note, 'We weighed it before handing it over.');

    expect(find.text('Request sent'), findsOneWidget);
    await _tap(tester, 'customer-request-sent-done');
    // Back on the record.
    expect(find.text('Pickup record'), findsOneWidget);
  });

  testWidgets('another kind of mistake needs words, not a weight', (
    tester,
  ) async {
    CustomerMistakeReport? sent;
    await _home(tester, onReportMistake: (report) async => sent = report);
    await _tap(tester, 'customer-all-pickups');
    await _tap(tester, 'customer-pickups-tab-past');
    await _tap(tester, 'customer-pickup-p-1021');
    await _tap(tester, 'customer-report-mistake');
    await _tap(tester, 'customer-mistake-kind-3');

    expect(find.byKey(const Key('customer-mistake-kg')), findsNothing);
    await tester.enterText(
      find.byKey(const Key('customer-mistake-note')),
      'It was another vehicle.',
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'customer-mistake-submit');

    expect(sent!.kind.code, 'VEHICLE');
    expect(sent!.itemName, isNull);
    expect(sent!.correctKg, isNull);
  });

  testWidgets('in the app Report a mistake opens from the record; with no '
      'way to send yet, Send request says Coming Soon and never Request sent', (
    tester,
  ) async {
    await _home(tester, live: true);
    await _tap(tester, 'customer-all-pickups');
    await _tap(tester, 'customer-pickups-tab-past');
    await _tap(tester, 'customer-pickup-p-1021');
    await _tap(tester, 'customer-report-mistake');

    expect(find.byKey(const Key('customer-mistake-submit')), findsOneWidget);
    await _tap(tester, 'customer-mistake-kind-3');
    await tester.enterText(
      find.byKey(const Key('customer-mistake-note')),
      'The date is wrong.',
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'customer-mistake-submit');

    expect(find.text('Request sent'), findsNothing);
    expect(find.text('Coming Soon'), findsOneWidget);
    // Still on the form.
    expect(find.byKey(const Key('customer-mistake-submit')), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('a scheduled pickup whose day passed reads Not collected', (
    tester,
  ) async {
    await _home(
      tester,
      data: CustomerHomeData(
        today: DateTime(2026, 10, 22),
        pickupPointName: 'Shree Sai Dairy',
        pickups: [
          CustomerPickupRecord(
            id: 'p-1',
            date: DateTime(2026, 10, 20),
            state: CustomerPickupState.scheduled,
          ),
        ],
      ),
    );
    await _tap(tester, 'customer-all-pickups');
    expect(find.text('No pickups planned yet'), findsOneWidget);

    await _tap(tester, 'customer-pickups-tab-past');
    expect(find.text('Not collected'), findsOneWidget);
  });

  for (final locale in ['en', 'hi', 'gu']) {
    for (final width in [320.0, 390.0, 1024.0]) {
      testWidgets('no overflow in $locale at ${width.toInt()}', (tester) async {
        await _home(tester, locale: Locale(locale), size: Size(width, 900));
        await _tap(tester, 'customer-all-pickups');
        expect(tester.takeException(), isNull);
        await _tap(tester, 'customer-pickups-tab-past');
        expect(tester.takeException(), isNull);
        await _tap(tester, 'customer-pickup-p-1019');
        expect(tester.takeException(), isNull);
        await _tap(tester, 'customer-report-mistake');
        await _tap(tester, 'customer-mistake-kind-0');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
