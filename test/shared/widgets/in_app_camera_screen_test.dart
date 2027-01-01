import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/in_app_camera_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows no camera message when cameras list is empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: InAppCameraScreen(cameras: []),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No camera found on this device.'), findsOneWidget);
    expect(find.text('Use System Camera'), findsOneWidget);
  });

  testWidgets('close button pops the InAppCameraScreen', (tester) async {
    bool popped = false;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const InAppCameraScreen(cameras: []),
                ),
              );
              popped = true;
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(InAppCameraScreen), findsOneWidget);

    final closeButton = find.byIcon(Icons.close_rounded);
    expect(closeButton, findsOneWidget);
    await tester.tap(closeButton);
    await tester.pumpAndSettle();

    expect(find.byType(InAppCameraScreen), findsNothing);
    expect(popped, isTrue);
  });

  testWidgets('the shutter has a name for a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (locale, name) in [
      (const Locale('en'), 'Capture Photo'),
      (const Locale('gu'), null),
      (const Locale('hi'), null),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const InAppCameraScreen(cameras: []),
        ),
      );
      await tester.pumpAndSettle();
      final node = tester.getSemantics(find.byKey(const Key('camera-shutter')));
      expect(node.label, name ?? isNotEmpty);
      // No camera here: a button that cannot be used.
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.flagsCollection.isEnabled.toBoolOrNull(), isFalse);
    }
    semantics.dispose();
  });
}
