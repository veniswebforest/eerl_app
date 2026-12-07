import 'package:eerl_app/core/providers/locale_provider.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:iec_executive/features/profile/data/iec_profile_mock_data.dart';
import 'package:iec_executive/features/profile/model/iec_profile.dart';
import 'package:iec_executive/features/profile/view/iec_help_screen.dart';
import 'package:iec_executive/features/profile/view/iec_notifications_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

var _loggedOut = false;

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Locale locale = const Locale('en'),
  Size size = const Size(375, 1500),
}) async {
  _loggedOut = false;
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

Future<void> _profileTab(WidgetTester tester) async {
  await _pump(
    tester,
    IecDashboardShell(onLogout: (_) async => _loggedOut = true),
  );
  await _tap(tester, _key('bottom-nav-profile'));
}

void main() {
  testWidgets('Profile shows the account', (tester) async {
    await _profileTab(tester);
    for (final text in [
      'Nisha Mehta',
      'Adajan, Vesu, Pal',
      '+91 98250 11223',
      'Arvind Desai · 98250 22233',
      'Fri 6 Nov',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
  });

  testWidgets('Profile changes the app language', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final provider = LocaleProvider();
    tester.view.physicalSize = const Size(375, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider<LocaleProvider?>.value(
        value: provider,
        child: Consumer<LocaleProvider?>(
          builder: (_, locale, _) => MaterialApp(
            locale: locale?.locale ?? const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const IecDashboardShell(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, _key('bottom-nav-profile'));
    await _tap(tester, _key('profile-language-selector'));
    await _tap(tester, _key('profile-language-gu'));
    expect(provider.locale?.languageCode, 'gu');
    expect(find.text('તમારું એકાઉન્ટ'), findsOneWidget);
  });

  testWidgets('sync sends what is saved, then log out is clean', (
    tester,
  ) async {
    await _profileTab(tester);
    await _tap(tester, _key('iec-profile-logout'));
    expect(find.text('2 visits, 1 registration not sent'), findsOneWidget);
    await _tap(tester, _key('iec-popup-cancel'));
    expect(_loggedOut, isFalse);

    await _tap(tester, _key('iec-profile-sync'));
    await _tap(tester, _key('iec-sync-now'));
    expect(find.text('Everything is sent'), findsOneWidget);
    await _tap(tester, _key('iec-sync-back'));

    await _tap(tester, _key('iec-profile-logout'));
    expect(find.textContaining('code from Arvind Desai'), findsOneWidget);
    await _tap(tester, _key('iec-popup-confirm'));
    expect(_loggedOut, isTrue);
  });

  testWidgets('delete account asks, takes a code, then signs out', (
    tester,
  ) async {
    await _profileTab(tester);
    await _tap(tester, _key('iec-profile-delete'));
    await _tap(tester, _key('iec-delete-continue'));
    await _tap(tester, _key('iec-popup-confirm'));
    expect(_key('iec-delete-code-screen'), findsOneWidget);

    final boxes = find.byType(TextField);
    for (var i = 0; i < 6; i++) {
      await tester.enterText(boxes.at(i), '${i + 1}');
      await tester.pump();
    }
    await tester.pumpAndSettle();
    await _tap(tester, _key('iec-delete-verify'));
    expect(find.text('Account deleted'), findsOneWidget);
    await _tap(tester, _key('iec-back-to-sign-in'));
    expect(_loggedOut, isTrue);
  });

  testWidgets('a notification leads to its place', (tester) async {
    await _profileTab(tester);
    await _tap(tester, _key('iec-profile-bell'));
    expect(find.text('Earlier this week'), findsOneWidget);
    await _tap(tester, find.text('Registration rejected'));
    expect(_key('iec-my-registrations-screen'), findsOneWidget);
  });

  testWidgets('no notifications shows the empty frame', (tester) async {
    await _pump(
      tester,
      const IecLocalizationScope(
        child: IecNotificationsScreen(notifications: IecNotifications()),
      ),
    );
    expect(find.text('No notifications'), findsOneWidget);
  });

  testWidgets('questions open one at a time', (tester) async {
    await _pump(tester, const IecLocalizationScope(child: IecHelpScreen()));
    expect(find.textContaining('Open Sync status'), findsOneWidget);
    await _tap(tester, _key('iec-faq-1'));
    expect(find.textContaining('Open Sync status'), findsNothing);
    expect(find.textContaining('then Edit and resubmit'), findsOneWidget);
  });

  testWidgets('screens fit a narrow phone in every language', (tester) async {
    for (final code in ['en', 'gu', 'hi']) {
      for (final screen in [
        const IecHelpScreen(),
        const IecNotificationsScreen(
          notifications: IecProfileMockData.notifications,
        ),
      ]) {
        await _pump(
          tester,
          IecLocalizationScope(child: screen),
          locale: Locale(code),
          size: const Size(320, 640),
        );
        expect(tester.takeException(), isNull, reason: code);
      }
      await _pump(
        tester,
        const IecDashboardShell(),
        locale: Locale(code),
        size: const Size(320, 640),
      );
      await _tap(tester, _key('bottom-nav-profile'));
      // The list builds its rows as they come into view.
      await tester.scrollUntilVisible(
        _key('iec-profile-logout'),
        200,
        scrollable: find
            .descendant(
              of: _key('iec-profile-screen'),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await _tap(tester, _key('iec-profile-logout'));
      expect(tester.takeException(), isNull, reason: code);
    }
  });
}
