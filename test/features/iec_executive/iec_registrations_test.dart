import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:iec_executive/features/registrations/data/iec_registrations_mock_data.dart';
import 'package:iec_executive/features/registrations/view/iec_my_registrations_screen.dart';
import 'package:iec_executive/features/registrations/view/iec_registration_screen.dart';
import 'package:iec_executive/features/source/data/iec_source_mock_data.dart';
import 'package:iec_executive/features/source/view/iec_source_detail_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Locale locale = const Locale('en'),
  Size size = const Size(375, 3200),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

Finder _key(String key) => find.byKey(Key(key));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openTab(WidgetTester tester) async {
  await _pump(tester, const IecDashboardShell());
  await _tap(tester, _key('bottom-nav-my-registrations'));
}

void main() {
  testWidgets('lists registrations and filters by status', (tester) async {
    await _openTab(tester);
    for (final text in [
      'Adajan · sent Thu 22 Oct',
      'Adajan · approved Wed 21 Oct',
      'Vesu · saved Thu 22 Oct',
      'Vesu · rejected Tue 20 Oct',
      'Waiting for approval',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
    await _tap(tester, find.text('Draft').first);
    expect(find.text('Annapurna Sweets'), findsOneWidget);
    expect(find.text('Hotel Rajdhani'), findsNothing);
  });

  testWidgets('first day shows No registrations yet', (tester) async {
    await _pump(
      tester,
      Scaffold(
        body: IecLocalizationScope(
          child: IecMyRegistrationsScreen(
            registrations: const [],
            onRegisterSource: () {},
            onOpen: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('No registrations yet'), findsOneWidget);
  });

  testWidgets('an empty filter or search shows the no-data view', (
    tester,
  ) async {
    await _openTab(tester);
    await tester.enterText(find.byType(TextField).last, 'zzz');
    await tester.pumpAndSettle();
    expect(_key('iec-registrations-empty'), findsOneWidget);
    // There are registrations, only none like this.
    expect(find.text('Nothing matches'), findsOneWidget);
    expect(find.text('No registrations yet'), findsNothing);

    await _tap(tester, _key('bottom-nav-my-visits'));
    await tester.enterText(find.byType(TextField).last, 'zzz');
    await tester.pumpAndSettle();
    expect(_key('iec-visits-empty'), findsOneWidget);
  });

  testWidgets('the app with no data shows both no-data views', (tester) async {
    await _pump(tester, const IecDashboardShell(live: true));
    await _tap(tester, _key('bottom-nav-my-visits'));
    expect(find.text('No visits yet'), findsOneWidget);
    await _tap(tester, _key('bottom-nav-my-registrations'));
    expect(find.text('No registrations yet'), findsOneWidget);
  });

  testWidgets('a rejected one shows why and opens the filled form', (
    tester,
  ) async {
    await _openTab(tester);
    await _tap(tester, find.text('Vesu Heights Society'));
    expect(find.text('Why the office rejected it'), findsOneWidget);
    await _tap(tester, _key('iec-edit-registration'));
    expect(find.text('From your lead: Vesu Heights Society'), findsOneWidget);
  });

  testWidgets('Delete asks first', (tester) async {
    await _openTab(tester);
    await _tap(tester, find.text('Annapurna Sweets'));
    await _tap(tester, _key('iec-delete-draft'));
    await _tap(tester, _key('iec-keep-draft'));
    expect(find.byType(IecRegistrationScreen), findsOneWidget);

    await _tap(tester, _key('iec-delete-draft'));
    await _tap(tester, _key('iec-confirm-delete'));
    expect(find.byType(IecRegistrationScreen), findsNothing);
    expect(find.text('Annapurna Sweets'), findsNothing);
  });

  testWidgets('a draft saved from the form can be continued', (tester) async {
    await _openTab(tester);
    await _tap(tester, _key('iec-registrations-register'));
    await tester.enterText(
      find.descendant(
        of: _key('iec-source-business'),
        matching: find.byType(TextField),
      ),
      'Sagar Dairy',
    );
    await _tap(tester, _key('iec-source-draft'));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Sagar Dairy'));
    await _tap(tester, _key('iec-edit-registration'));
    expect(find.text('Sagar Dairy'), findsWidgets);
    expect(find.byType(TextField), findsWidgets);
  });

  testWidgets('an approved one opens a new source', (tester) async {
    await _openTab(tester);
    await _tap(tester, find.text('Krishna Kirana Store'));
    await _tap(tester, _key('iec-open-source'));
    expect(find.text('No pickups planned yet.'), findsOneWidget);
    expect(find.text('0 kg · 0 pickups'), findsOneWidget);
  });

  testWidgets('cancelling a pickup moves it to recent', (tester) async {
    await _pump(
      tester,
      IecLocalizationScope(
        child: IecSourceDetailScreen(
          source: IecSourceMockData.active('Shree Sai Dairy'),
        ),
      ),
    );
    expect(find.text('133.0 kg · 9 of 10 pickups'), findsOneWidget);
    await _tap(tester, _key('iec-cancel-for-source'));
    await _tap(tester, _key('iec-cancel-pickup-0'));
    await _tap(tester, find.text('Closed or holiday'));
    await _tap(tester, _key('iec-cancel-this-pickup'));
    expect(_key('iec-pickup-cancelled-popup'), findsOneWidget);
    await _tap(tester, _key('iec-back-to-source'));
    expect(find.text('Cancelled by source'), findsOneWidget);
  });

  testWidgets('screens fit a narrow phone in every language', (tester) async {
    for (final code in ['en', 'gu', 'hi']) {
      for (final registration in IecRegistrationsMockData.all) {
        await _pump(
          tester,
          IecLocalizationScope(
            child: IecRegistrationScreen(registration: registration),
          ),
          locale: Locale(code),
          size: const Size(320, 640),
        );
        expect(tester.takeException(), isNull, reason: '$code registration');
      }
      await _pump(
        tester,
        IecLocalizationScope(
          child: IecSourceDetailScreen(
            source: IecSourceMockData.active('Shree Sai Dairy'),
          ),
        ),
        locale: Locale(code),
        size: const Size(320, 640),
      );
      expect(tester.takeException(), isNull, reason: '$code source');
    }
  });
}
