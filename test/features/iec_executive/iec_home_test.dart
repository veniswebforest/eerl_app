import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/core/router/role_home_navigation.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/home/widgets/iec_todays_summary.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:iec_executive/features/home/data/iec_home_mock_data.dart';
import 'package:iec_executive/features/home/model/iec_home_data.dart';

Future<void> _pump(
  WidgetTester tester, {
  IecHomeData? data,
  Locale locale = const Locale('en'),
  Size size = const Size(375, 812),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: IecDashboardShell(homeData: data),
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

int _tab(WidgetTester tester) =>
    tester.widget<IndexedStack>(find.byType(IndexedStack)).index!;

void main() {
  test('sign-in as IEC opens the IEC Executive home', () {
    final role = DashboardUserRoleX.fromKey('IEC');
    expect(role, DashboardUserRole.iecAgent);
    expect(homeLocationForRole(role), AppRoutes.iecExecutiveHome);
  });

  testWidgets('shows the working day', (tester) async {
    await _pump(tester, data: IecHomeMockData.workingDay);

    expect(find.text('Thu 22 Oct 2026 · Adajan, Vesu, Pal'), findsOneWidget);
    // The online card every role shares: the outbox count and Sync Now.
    expect(find.text('You’re Online'), findsOneWidget);
    expect(find.text('3 item(s) pending sync'), findsOneWidget);
    expect(find.byKey(const Key('iec-home-sync-now')), findsOneWidget);
    expect(
      find.text('3 to approve · 1 complaint · 1 escalation'),
      findsOneWidget,
    );
    expect(
      find.text(
        '42 pickup points · 18 registered by you · 2 need your attention',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the first day', (tester) async {
    await _pump(tester, data: IecHomeMockData.firstDay);

    expect(find.text('You’re Online'), findsOneWidget);
    expect(find.text('Nothing waiting yet'), findsOneWidget);
    expect(
      find.text('None yet · they show up once your registrations are approved'),
      findsOneWidget,
    );
    expect(find.text('0'), findsNWidgets(4));
  });

  testWidgets('compact home: one row of counts, everything on one screen', (
    tester,
  ) async {
    await _pump(tester, data: IecHomeMockData.workingDay);

    final tiles = [
      'iec-tile-new-leads',
      'iec-tile-follow-ups',
      'iec-tile-waiting-approval',
      'iec-tile-rejected',
    ].map((k) => tester.getRect(find.byKey(Key(k)))).toList();
    for (final tile in tiles) {
      expect(tile.top, tiles.first.top);
      expect(tile.height, tiles.first.height);
    }
    // Inbox and pickup points show above the floating bottom bar on a
    // 375 x 812 phone without scrolling, and the four actions start on the
    // first screen. (17 Dec: the role card now sits under the header on every
    // role's home, so the actions need a short scroll to show in full.)
    final barTop = tester
        .getRect(find.byKey(const ValueKey('bottom-nav-home')))
        .top;
    for (final key in ['iec-open-inbox', 'iec-pickup-points']) {
      expect(
        tester.getRect(find.byKey(Key(key))).bottom,
        lessThan(barTop),
        reason: key,
      );
    }
    for (final key in [
      'iec-log-visit',
      'iec-register-source',
      'iec-new-request',
      'iec-my-requests',
    ]) {
      expect(
        tester.getRect(find.byKey(Key(key))).top,
        lessThan(barTop),
        reason: key,
      );
    }
    // The inbox count and the pickup points needing attention are badges.
    expect(
      find.descendant(
        of: find.byKey(const Key('iec-open-inbox')),
        matching: find.text('5'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('tiles and the bottom bar switch tabs', (tester) async {
    await _pump(tester);

    for (final (key, index) in [
      ('iec-tile-new-leads', 1),
      ('iec-tile-follow-ups', 1),
      ('iec-tile-waiting-approval', 2),
      ('iec-tile-rejected', 2),
    ]) {
      await _tap(tester, key);
      expect(_tab(tester), index, reason: key);
      await tester.tap(find.byKey(const ValueKey('bottom-nav-home')));
      await tester.pumpAndSettle();
      expect(_tab(tester), 0);
    }

    await tester.tap(find.byKey(const ValueKey('bottom-nav-profile')));
    await tester.pumpAndSettle();
    expect(_tab(tester), 3);
  });

  testWidgets('menu icon opens the drawer; badges show waiting counts', (
    tester,
  ) async {
    await _pump(tester, data: IecHomeMockData.workingDay);
    expect(find.byKey(const Key('iec-drawer')), findsNothing);

    await tester.tap(find.byKey(const Key('dashboard-menu-button')));
    await tester.pumpAndSettle();

    expect(find.text('Nisha Mehta'), findsOneWidget);
    // The role shows in the drawer (and on the home's role card behind it).
    expect(
      find.descendant(
        of: find.byKey(const Key('iec-drawer')),
        matching: find.text('IEC Executive'),
      ),
      findsOneWidget,
    );
    expect(find.text('Powered by Eco Vision'), findsOneWidget);
    for (final label in [
      'My visits',
      'My registrations',
      'My pickup points',
      'Inbox',
      'My requests',
      'Sync status',
      'Notifications',
      'Help & support',
      'Logout',
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    // Inbox: the same 5 as on Home; Notifications: 2 unread.
    expect(
      find.descendant(
        of: find.byKey(const Key('iec-drawer-inbox')),
        matching: find.text('5'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('iec-drawer-notifications')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('first day: no badges in the drawer', (tester) async {
    await _pump(tester, data: IecHomeMockData.firstDay);
    await tester.tap(find.byKey(const Key('dashboard-menu-button')));
    await tester.pumpAndSettle();
    for (final key in ['iec-drawer-inbox', 'iec-drawer-notifications']) {
      expect(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(Container),
        ),
        findsNothing,
        reason: key,
      );
    }
  });

  testWidgets('tapping outside closes the drawer; entries switch tabs', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('dashboard-menu-button')));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(350, 400));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('iec-drawer')), findsNothing);

    for (final (key, index) in [
      ('iec-drawer-my-visits', 1),
      ('iec-drawer-my-registrations', 2),
    ]) {
      await tester.tap(find.byKey(const Key('bottom-nav-home')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('dashboard-menu-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('iec-drawer')), findsNothing, reason: key);
      expect(_tab(tester), index, reason: key);
    }
  });

  testWidgets('logout entry asks the host to sign out', (tester) async {
    var loggedOut = false;
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: IecDashboardShell(onLogout: (_) async => loggedOut = true),
      ),
    );
    await tester.tap(find.byKey(const Key('dashboard-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('iec-drawer-logout')));
    await tester.pumpAndSettle();
    // "Log out?" asks first.
    expect(loggedOut, isFalse);
    await tester.tap(find.byKey(const Key('iec-popup-confirm')));
    await tester.pumpAndSettle();
    expect(loggedOut, isTrue);
  });

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('fits narrow and wide screens in $language', (tester) async {
      for (final size in const [Size(320, 640), Size(900, 700)]) {
        for (final data in [
          IecHomeMockData.workingDay,
          IecHomeMockData.firstDay,
        ]) {
          await _pump(tester, data: data, locale: Locale(language), size: size);
          await tester.tap(find.byKey(const Key('dashboard-menu-button')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    });
  }

  // "Rejected" is shorter than its neighbours, and on a tablet every tile is
  // wider than its words.
  testWidgets('each count stands in the middle of its tile', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    for (final size in const [Size(375, 812), Size(1024, 768)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const IecDashboardShell(),
        ),
      );
      await tester.pumpAndSettle();
      final tiles = find.byType(IecCountTile);
      expect(tiles, findsNWidgets(4));
      for (var i = 0; i < 4; i++) {
        final texts = find.descendant(
          of: tiles.at(i),
          matching: find.byType(Text),
        );
        for (var t = 0; t < 2; t++) {
          expect(
            tester.getCenter(texts.at(t)).dx,
            closeTo(tester.getCenter(tiles.at(i)).dx, 0.5),
          );
        }
      }
    }
  });

  testWidgets('a role without a module does not get its tab', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: IecDashboardShell(
          grantedPermissions: {'HOME', 'OB_LEADS', 'PROFILE'},
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final key in ['home', 'my-visits', 'profile']) {
      expect(find.byKey(Key('bottom-nav-$key')), findsOneWidget, reason: key);
    }
    expect(find.byKey(const Key('bottom-nav-my-registrations')), findsNothing);
  });
}
