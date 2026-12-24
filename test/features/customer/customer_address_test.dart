import 'dart:io';
import 'dart:ui' as ui;

import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/features/account/widgets/customer_pin_map.dart';
import 'package:customer/features/dashboard/view/customer_dashboard_shell.dart';
import 'package:customer/features/home/data/customer_home_mock_data.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _data = CustomerHomeMockData.workingDay;
final _shotKey = GlobalKey();

/// The map the form built, to drag as a finger would.
GoogleMap? _map;

Future<void> _open(
  WidgetTester tester, {
  bool live = false,
  Locale locale = const Locale('en'),
  Size size = const Size(375, 1400),
  Future<void> Function(CustomerAddressChange change)? onChangeAddress,
  Future<(double, double)?> Function()? locate,
}) async {
  _map = null;
  CustomerPinMap.mapBuilder = (map) {
    _map = map;
    return const SizedBox.expand(key: Key('map-stand-in'));
  };
  addTearDown(() => CustomerPinMap.mapBuilder = (map) => map);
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
          homeData: _data,
          live: live,
          onChangeAddress: onChangeAddress,
          locate: locate,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _tap(tester, 'customer-home-profile');
  await _tap(tester, 'customer-profile-pickup-point');
  await _tap(tester, 'customer-edit-address');
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

/// Drags the map so the pin sits on [lat], [lng], and lets it come to rest.
Future<void> _drag(WidgetTester tester, double lat, double lng) async {
  _map!.onCameraMove!(CameraPosition(target: LatLng(lat, lng), zoom: 17));
  _map!.onCameraIdle!();
  await tester.pumpAndSettle();
}

bool _canSend(WidgetTester tester) =>
    tester.widgetList(find.byKey(const Key('customer-address-submit'))).single
        is! Container;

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

  testWidgets('opens on the address and the pin that are on record', (
    tester,
  ) async {
    await _open(tester, size: const Size(375, 967));

    expect(find.text('Address and location'), findsOneWidget);
    expect(find.text('21.1959° N, 72.7933° E'), findsOneWidget);
    expect(find.text('U 9, 10, Siddhgiri Tower'), findsOneWidget);
    expect(find.text('B/H Navyug College Rd'), findsOneWidget);
    expect(find.text('Adajan'), findsOneWidget);
    expect(find.text('395009'), findsOneWidget);
    expect(
      find.text('A new area may change your Pickup Supervisor.'),
      findsOneWidget,
    );
    // The map starts on the pin, close enough to see the gate.
    expect(_map!.initialCameraPosition.target, const LatLng(21.1959, 72.7933));
    expect(_map!.initialCameraPosition.zoom, 17);
    // Nothing differs from the record yet.
    expect(_canSend(tester), isFalse);
    await _shot(tester, 'edit_address');
  });

  testWidgets('dragging the map moves the pin, and that alone can be sent', (
    tester,
  ) async {
    CustomerAddressChange? sent;
    await _open(tester, onChangeAddress: (change) async => sent = change);

    await _drag(tester, 21.2, 72.8);
    expect(find.text('21.2000° N, 72.8000° E'), findsOneWidget);
    expect(_canSend(tester), isTrue);

    await _tap(tester, 'customer-address-submit');
    expect(sent!.lat, 21.2);
    expect(sent!.lng, 72.8);
    expect(sent!.building, 'U 9, 10, Siddhgiri Tower');
    expect(sent!.areaId, 'area-adajan');
    expect(sent!.pinCode, '395009');
    expect(
      sent!.address(city: 'Surat'),
      'U 9, 10, Siddhgiri Tower, B/H Navyug College Rd, Adajan, Surat 395009',
    );

    expect(find.text('Request sent'), findsOneWidget);
    expect(
      find.text(
        'Nisha Mehta from our team will check it and let you know. Until '
        'then, your current address stays.',
      ),
      findsOneWidget,
    );
    await _tap(tester, 'customer-request-sent-done');
    expect(find.text('Our team for you'), findsOneWidget);
  });

  testWidgets('Use my current location puts the pin where the phone is', (
    tester,
  ) async {
    await _open(tester, locate: () async => (21.1707, 72.8312));

    await _tap(tester, 'customer-use-my-location');
    expect(find.text('21.1707° N, 72.8312° E'), findsOneWidget);
    expect(_canSend(tester), isTrue);
  });

  testWidgets('with the location off it says what to do and keeps the pin', (
    tester,
  ) async {
    await _open(tester, locate: () async => null);

    await _tap(tester, 'customer-use-my-location');
    expect(find.text('Location not found'), findsOneWidget);
    expect(
      find.text(
        'Turn on location and allow the app to use it, then try again.',
      ),
      findsOneWidget,
    );
    expect(find.text('21.1959° N, 72.7933° E'), findsOneWidget);
    expect(_canSend(tester), isFalse);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('a new area and PIN code can be sent; the PIN needs 6 digits', (
    tester,
  ) async {
    CustomerAddressChange? sent;
    await _open(tester, onChangeAddress: (change) async => sent = change);

    await _tap(tester, 'customer-area');
    await _tap(tester, 'customer-area-area-vesu');
    await tester.enterText(
      find.byKey(const Key('customer-address-pin-code')),
      '39500',
    );
    await tester.pumpAndSettle();
    expect(_canSend(tester), isFalse);
    // Only digits are taken.
    await tester.enterText(
      find.byKey(const Key('customer-address-pin-code')),
      '395a007',
    );
    await tester.pumpAndSettle();
    expect(find.text('395007'), findsOneWidget);
    expect(_canSend(tester), isTrue);

    await tester.enterText(
      find.byKey(const Key('customer-address-building')),
      '',
    );
    await tester.pumpAndSettle();
    expect(_canSend(tester), isFalse);
    await tester.enterText(
      find.byKey(const Key('customer-address-building')),
      'Shop 4, Sai Plaza',
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'customer-address-submit');

    expect(sent!.building, 'Shop 4, Sai Plaza');
    expect(sent!.areaId, 'area-vesu');
    expect(sent!.areaName, 'Vesu');
    expect(sent!.pinCode, '395007');
    // The pin was not moved.
    expect(sent!.lat, 21.1959);
  });

  testWidgets('in the app it says Coming Soon until it can be saved', (
    tester,
  ) async {
    await _open(tester, live: true);

    expect(find.byKey(const Key('customer-address-submit')), findsNothing);
    expect(find.text('Coming Soon'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  for (final locale in ['en', 'hi', 'gu']) {
    for (final width in [320.0, 390.0, 1024.0]) {
      testWidgets('no overflow in $locale at ${width.toInt()}', (tester) async {
        await _open(tester, locale: Locale(locale), size: Size(width, 900));
        expect(tester.takeException(), isNull);
        await _tap(tester, 'customer-area');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
