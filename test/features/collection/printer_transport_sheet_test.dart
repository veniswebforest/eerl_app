import 'package:eerl_app/core/services/thermal_printer_service.dart';
import 'package:eerl_app/features/collection/widgets/printer_transport_sheet.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the printer sheet scrolls on a short screen, with no overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 420);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ThermalPrinterTransport? chosen;
    var test = false;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async =>
                  chosen = await showModalBottomSheet<ThermalPrinterTransport>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => PrinterTransportSheet(
                      testPrint: false,
                      onTestPrintChanged: (value) => test = value,
                      onSettingsClosed: () {},
                    ),
                  ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Everything is reachable by scrolling.
    await tester.ensureVisible(find.byKey(const Key('printer-test-switch')));
    await tester.tap(find.byKey(const Key('printer-test-switch')));
    await tester.pump();
    expect(test, isTrue);
    await tester.ensureVisible(find.byKey(const Key('printer-settings-tile')));
    expect(find.byKey(const Key('printer-settings-tile')), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('printer-transport-bluetooth')),
    );
    await tester.tap(find.byKey(const ValueKey('printer-transport-bluetooth')));
    await tester.pumpAndSettle();
    expect(chosen, ThermalPrinterTransport.bluetooth);
    expect(tester.takeException(), isNull);
  });
}
