import 'package:eerl_app/core/bluetooth/bluetooth_scale_service.dart';
import 'package:eerl_app/core/providers/bluetooth_weight_provider.dart';
import 'package:eerl_app/features/collection/widgets/bluetooth_weight_panel.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// iOS lets an app find no Bluetooth Classic scale (24 Dec 2026): the scale
/// button says so in place of a scan that can only fail.
void main() {
  Future<BluetoothWeightProvider> pump(WidgetTester tester) async {
    final provider = BluetoothWeightProvider();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: Center(child: BluetoothScaleButton(provider: provider)),
        ),
      ),
    );
    return provider;
  }

  testWidgets('on iPhone and iPad a tap explains, and nothing is scanned', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      final provider = await pump(tester);
      expect(provider.canScan, isFalse);
      await tester.tap(find.byKey(const Key('bluetooth-scale-connect')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.text(
          'Scales connect on Android only. On iPhone and iPad, type the weight.',
        ),
        findsOneWidget,
      );
      // No device list and no error on the button.
      expect(find.text('Nearby Bluetooth Classic devices'), findsNothing);
      expect(provider.status, BluetoothScaleStatus.idle);
      // Let the toast leave before the test ends.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('the service does not try to scan on iOS', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      final service = BluetoothScaleService();
      expect(BluetoothScaleService.discoverySupported, isFalse);
      await service.startScan();
      expect(service.status, BluetoothScaleStatus.idle);
      expect(service.errorMessage, isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('Android keeps scanning', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      expect(BluetoothScaleService.discoverySupported, isTrue);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
