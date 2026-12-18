import 'package:eerl_app/core/providers/app_lock_provider.dart';
import 'package:eerl_app/core/utils/phone_dialer.dart';
import 'package:eerl_app/features/profile/view/delete_account_screen.dart';
import 'package:eerl_app/features/profile/widgets/profile_actions_section.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:iec_executive/features/profile/data/iec_profile_mock_data.dart';
import 'package:iec_executive/features/profile/view/iec_profile_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';
import 'package:pickup_supervisor/features/profile/view/driver_profile_screen.dart';
import 'package:pickup_supervisor/features/profile/view/pickup_supervisor_profile_screens.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:provider/provider.dart';

Finder _key(String key) => find.byKey(Key(key));

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(390, 1400),
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => AppLockProvider(),
      child: MaterialApp(
        key: UniqueKey(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // The Collection agent and supervisor screen reads the database; it uses
  // the same section (profile_screen_session_expiry_test.dart).
  final roles = <String, (String, Widget)>{
    'driver': ('driver-profile', const DriverProfileScreen()),
    'pickup supervisor': (
      'profile',
      const DriverLocalizationScope(
        child: Scaffold(body: PickupSupervisorProfileScreen()),
      ),
    ),
    'iec executive': (
      'iec-profile',
      IecLocalizationScope(
        child: Scaffold(
          body: IecProfileScreen(
            profile: IecProfileMockData.profile,
            onSync: () {},
            onLogout: () {},
          ),
        ),
      ),
    ),
  };

  for (final MapEntry(key: role, value: (prefix, screen)) in roles.entries) {
    testWidgets('$role has every action and opens Delete Account', (
      tester,
    ) async {
      await _pump(tester, screen);
      for (final row in [
        'sync-data',
        'export-outbox',
        'app-lock-switch',
        'logout',
        'delete-account',
      ]) {
        expect(_key('$prefix-$row'), findsOneWidget, reason: row);
      }
      await tester.ensureVisible(_key('$prefix-delete-account'));
      await tester.tap(_key('$prefix-delete-account'));
      await tester.pumpAndSettle();
      expect(find.byType(DeleteAccountScreen), findsOneWidget);
      await tester.tap(_key('delete-account-keep'));
      await tester.pumpAndSettle();
      expect(find.byType(DeleteAccountScreen), findsNothing);
    });
  }

  testWidgets('a role keeps its own sync and logout', (tester) async {
    final calls = <String>[];
    await _pump(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: ProfileActionsSection(
            onSync: () => calls.add('sync'),
            onLogout: () => calls.add('logout'),
          ),
        ),
      ),
    );
    await tester.tap(_key('profile-sync-data'));
    await tester.tap(_key('profile-logout'));
    expect(calls, ['sync', 'logout']);
  });

  testWidgets('a signed-in IEC user never gets the sample delete flow', (
    tester,
  ) async {
    await _pump(tester, const IecDashboardShell(live: true));
    await tester.tap(_key('bottom-nav-profile'));
    await tester.pumpAndSettle();
    final profile = tester.widget<IecProfileScreen>(
      find.byType(IecProfileScreen),
    );
    expect(profile.onDeleteAccount, isNull);
  });

  testWidgets('Delete Account calls the office and never says deleted', (
    tester,
  ) async {
    final opened = <Uri>[];
    final launcher = PhoneDialer.launcher;
    PhoneDialer.launcher = (uri) async {
      opened.add(uri);
      return true;
    };
    addTearDown(() => PhoneDialer.launcher = launcher);
    await _pump(
      tester,
      DeleteAccountScreen(
        load: () async => const DeleteAccountInfo(
          phone: '+91 98250 11223',
          contactName: 'Mahesh Chaudhary',
          unsent: 3,
        ),
      ),
    );
    expect(find.text('Mahesh Chaudhary · +91 98250 11223'), findsOneWidget);
    expect(_key('delete-account-unsent'), findsOneWidget);
    await tester.tap(_key('delete-account-call'));
    await tester.pumpAndSettle();
    expect(opened.single.toString(), 'tel:+919825011223');
    expect(find.byType(DeleteAccountScreen), findsOneWidget);
  });

  testWidgets('without a number Call stays off and the screen says why', (
    tester,
  ) async {
    await _pump(
      tester,
      DeleteAccountScreen(load: () async => throw StateError('no database')),
    );
    expect(find.textContaining('No number on this phone yet'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(_key('delete-account-call')).onPressed,
      isNull,
    );
    expect(_key('delete-account-unsent'), findsNothing);
  });

  testWidgets('fits every width and language', (tester) async {
    for (final code in ['en', 'hi', 'gu']) {
      for (final width in [320.0, 1024.0]) {
        for (final screen in [
          for (final (_, screen) in roles.values) screen,
          DeleteAccountScreen(
            load: () async =>
                const DeleteAccountInfo(phone: '9825011223', unsent: 3),
          ),
        ]) {
          await _pump(
            tester,
            screen,
            size: Size(width, 760),
            locale: Locale(code),
          );
          expect(tester.takeException(), isNull, reason: '$code $width');
        }
      }
    }
  });
}
