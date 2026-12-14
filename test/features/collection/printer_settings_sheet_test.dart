import 'package:eerl_app/core/services/thermal_printer_settings.dart';
import 'package:eerl_app/features/collection/widgets/printer_settings_sheet.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('choose paper, cut and speed, then Save keeps them', (
    tester,
  ) async {
    Future<void> tapKey(WidgetTester tester, Key key) async {
      await tester.ensureVisible(find.byKey(key));
      await tester.pump();
      await tester.tap(find.byKey(key));
      await tester.pump();
    }

    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ThermalPrinterSettings? saved;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async =>
                  saved = await showModalBottomSheet<ThermalPrinterSettings>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const PrinterSettingsSheet(),
                  ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Printer settings'), findsOneWidget);

    await tapKey(tester, const ValueKey('printer-paper-58'));
    await tapKey(tester, const ValueKey('printer-cut-full'));
    await tapKey(tester, const ValueKey('printer-speed-fast'));
    await tapKey(tester, const ValueKey('printer-compact-true'));
    await tapKey(tester, const ValueKey('printer-margin-40'));
    await tapKey(tester, const Key('printer-feed-more'));
    await tapKey(tester, const Key('printer-center-print'));
    await tester.ensureVisible(find.byKey(const Key('printer-title-field')));
    await tester.enterText(
      find.byKey(const Key('printer-title-field')),
      'ACME',
    );
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('printer-feed-value')), findsOneWidget);
    await tapKey(tester, const Key('printer-settings-save'));
    await tester.pumpAndSettle();

    const expected = ThermalPrinterSettings(
      paperMm: 58,
      cutMode: ThermalCutMode.full,
      speed: ThermalPrintSpeed.fast,
      feedBeforeCut: 5, // centered, compact
      title: 'ACME',
      compact: true,
      sideMarginDots: 40,
    );
    expect(saved?.toJson(), expected.toJson());
    expect(await ThermalPrinterSettings.load(), expected);
  });
}
