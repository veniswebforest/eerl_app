import 'dart:io';
import 'dart:ui' as ui;

import 'package:customer/features/dashboard/view/customer_dashboard_shell.dart';
import 'package:customer/features/home/data/customer_home_mock_data.dart';
import 'package:customer/features/recommend/model/customer_recommendation.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _data = CustomerHomeMockData.workingDay;
final _shotKey = GlobalKey();

Future<void> _home(
  WidgetTester tester, {
  bool live = false,
  bool withData = true,
  Locale locale = const Locale('en'),
  Size size = const Size(375, 1600),
  Future<String?> Function(CustomerRecommendation recommendation)? onRecommend,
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
          homeData: withData ? _data : null,
          live: live,
          onRecommend: onRecommend,
        ),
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

Future<void> _type(WidgetTester tester, String key, String text) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.enterText(find.byKey(Key(key)), text);
  await tester.pumpAndSettle();
}

bool _canSend(WidgetTester tester) =>
    tester.widgetList(find.byKey(const Key('customer-recommend-submit'))).single
        is! Container;

Future<void> _fill(WidgetTester tester) async {
  await _type(tester, 'customer-recommend-name', 'Hotel Rajdhani');
  await _type(tester, 'customer-recommend-person', 'Rakesh Joshi');
  await _type(tester, 'customer-recommend-phone', '9876543210');
  await _tap(tester, 'customer-area');
  await _tap(tester, 'customer-area-area-vesu');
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

  testWidgets('opens empty, with Send grey', (tester) async {
    await _home(tester, size: const Size(375, 1013));
    await _tap(tester, 'customer-action-recommend');

    expect(find.text('Recommend a business'), findsOneWidget);
    expect(
      find.text(
        'Know a business with waste to recycle? Our team will contact them.',
      ),
      findsOneWidget,
    );
    expect(find.text('Choose an area'), findsOneWidget);
    for (final type in [
      'Hotel',
      'Dairy',
      'Housing society',
      'Shop',
      'Office',
      'Other',
    ]) {
      expect(find.text(type), findsOneWidget);
    }
    expect(_canSend(tester), isFalse);
    await _shot(tester, 'recommend_empty');
  });

  testWidgets('the area list opens under the box and marks the picked one', (
    tester,
  ) async {
    await _home(tester);
    await _tap(tester, 'customer-action-recommend');
    await _tap(tester, 'customer-area');

    for (final area in ['Adajan', 'Vesu', 'Pal', 'Piplod', 'Athwa']) {
      expect(find.text(area), findsOneWidget);
    }
    await _tap(tester, 'customer-area-area-vesu');
    expect(find.text('Adajan'), findsNothing);
    expect(find.text('Vesu'), findsOneWidget);

    await _tap(tester, 'customer-area');
    await _shot(tester, 'recommend_area_open');
    final row = tester.widget<Semantics>(
      find
          .ancestor(
            of: find.byKey(const Key('customer-area-area-vesu')),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(row.properties.selected, isTrue);
  });

  testWidgets('Send needs the name, the person, ten digits and the area', (
    tester,
  ) async {
    await _home(tester);
    await _tap(tester, 'customer-action-recommend');

    await _type(tester, 'customer-recommend-name', 'Hotel Rajdhani');
    await _type(tester, 'customer-recommend-person', 'Rakesh Joshi');
    await _type(tester, 'customer-recommend-phone', '98765');
    await _tap(tester, 'customer-area');
    await _tap(tester, 'customer-area-area-vesu');
    expect(_canSend(tester), isFalse);

    await _type(tester, 'customer-recommend-phone', '9876543210');
    expect(_canSend(tester), isTrue);
  });

  testWidgets('sends what was typed, then Thank you; Done goes back to Home', (
    tester,
  ) async {
    CustomerRecommendation? sent;
    await _home(
      tester,
      size: const Size(375, 1013),
      onRecommend: (recommendation) async {
        sent = recommendation;
        return null;
      },
    );
    await _tap(tester, 'customer-action-recommend');
    await _fill(tester);
    await _type(tester, 'customer-recommend-address', 'Near Vesu Char Rasta');
    await _tap(tester, 'customer-recommend-type-0');
    await _type(
      tester,
      'customer-recommend-note',
      'About 50 kg of cardboard a week',
    );
    await _shot(tester, 'recommend_filled');
    await _tap(tester, 'customer-recommend-submit');

    expect(sent!.businessName, 'Hotel Rajdhani');
    expect(sent!.contactName, 'Rakesh Joshi');
    expect(sent!.phone, '9876543210');
    expect(sent!.areaId, 'area-vesu');
    expect(sent!.address, 'Near Vesu Char Rasta');
    expect(sent!.categoryId, 'cat-hotel');
    expect(sent!.note, 'About 50 kg of cardboard a week');

    expect(find.text('Thank you!'), findsOneWidget);
    expect(
      find.text('Our team will contact Hotel Rajdhani soon.'),
      findsOneWidget,
    );
    await _shot(tester, 'recommend_thanks');
    await _tap(tester, 'customer-thank-you-done');
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.byKey(const Key('customer-recommend-submit')), findsNothing);
  });

  testWidgets('Recommend another clears the form and stays on it', (
    tester,
  ) async {
    await _home(tester);
    await _tap(tester, 'customer-action-recommend');
    await _fill(tester);
    await _tap(tester, 'customer-recommend-type-1');
    await _tap(tester, 'customer-recommend-submit');
    await _tap(tester, 'customer-recommend-another');

    expect(find.text('Thank you!'), findsNothing);
    expect(find.text('Hotel Rajdhani'), findsNothing);
    expect(find.text('Choose an area'), findsOneWidget);
    expect(_canSend(tester), isFalse);
  });

  testWidgets('the optional answers are left out when empty; a type can be '
      'taken off again', (tester) async {
    CustomerRecommendation? sent;
    await _home(
      tester,
      onRecommend: (recommendation) async {
        sent = recommendation;
        return null;
      },
    );
    await _tap(tester, 'customer-action-recommend');
    await _fill(tester);
    await _tap(tester, 'customer-recommend-type-2');
    await _tap(tester, 'customer-recommend-type-2');
    await _tap(tester, 'customer-recommend-submit');

    expect(sent!.address, isNull);
    expect(sent!.categoryId, isNull);
    expect(sent!.note, isNull);
  });

  testWidgets('in the app it opens from Home; with no way to send yet, Send '
      'says Coming Soon and never Thank you', (tester) async {
    // The pickup point's data is given here so an area can be picked.
    await _home(tester, live: true);
    await _tap(tester, 'customer-action-recommend');

    expect(find.text('Recommend a business'), findsWidgets);
    expect(find.byKey(const Key('customer-recommend-submit')), findsOneWidget);
    await _fill(tester);
    await _tap(tester, 'customer-recommend-submit');

    expect(find.text('Thank you!'), findsNothing);
    expect(find.text('Coming Soon'), findsOneWidget);
    // Still on the form, with what was typed.
    expect(find.text('Hotel Rajdhani'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  for (final locale in ['en', 'hi', 'gu']) {
    for (final width in [320.0, 390.0, 1024.0]) {
      testWidgets('no overflow in $locale at ${width.toInt()}', (tester) async {
        await _home(tester, locale: Locale(locale), size: Size(width, 900));
        await _tap(tester, 'customer-action-recommend');
        expect(tester.takeException(), isNull);
        await _tap(tester, 'customer-area');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
