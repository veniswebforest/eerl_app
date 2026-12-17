import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/app_version_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

Widget _app(Locale locale) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: const Scaffold(body: AppVersionLabel()),
);

void main() {
  setUpAll(() {
    PackageInfo.setMockInitialValues(
      appName: 'EERL',
      packageName: 'com.eerl.app',
      version: '1.4.0',
      buildNumber: '27',
      buildSignature: '',
    );
  });

  testWidgets('shows only the installed build number', (tester) async {
    await tester.pumpWidget(_app(const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('Build 27'), findsOneWidget);
    expect(find.textContaining('1.4.0'), findsNothing);
  });

  testWidgets('follows the chosen language', (tester) async {
    await tester.pumpWidget(_app(const Locale('hi')));
    await tester.pumpAndSettle();

    final text = tester.widget<Text>(
      find.byKey(const Key('app-version-label')),
    );
    expect(text.data, 'बिल्ड 27');
  });

  testWidgets('falls back to English without the app strings', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AppVersionLabel())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Build 27'), findsOneWidget);
  });
}
