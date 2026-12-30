import 'package:eerl_app/features/auth/data/auth_repository.dart';
import 'package:eerl_app/features/auth/model/verify_otp_response.dart';
import 'package:eerl_app/features/auth/presentation/auth_provider.dart';
import 'package:eerl_app/features/auth/view/no_role_access_screen.dart';
import 'package:eerl_app/features/auth/view/otp_screen.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// An account whose roles are none of the mobile app's gets its own screen
/// instead of somebody else's home.
class _Repository extends AuthRepository {
  _Repository(this.roles, {this.issue});

  final List<String> roles;

  /// `me.setup.issue`: why the person cannot use the app now.
  final String? issue;

  @override
  Future<VerifyOtpResponse> verifyOtp({
    required String phone,
    required String otp,
  }) async => VerifyOtpResponse(
    accessToken: 'token',
    sessionExpiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
    roles: roles,
    me: issue == null
        ? null
        : BootstrapMe.fromJson({
            'roles': <Object?>[],
            'centers': <Object?>[],
            'setup': {'complete': false, 'issue': issue},
          }),
  );
}

void main() {
  test('which role keys the mobile app knows', () {
    for (final key in const [
      'AGENT',
      'COLLECTION_AGENT',
      'SUPERVISOR',
      'COLLECTION_MANAGER',
      'ADMIN',
      'PICKUP_SUPERVISOR',
      'DRIVER',
      'IEC',
      'SOURCE',
      'pickup-supervisor',
    ]) {
      expect(DashboardUserRoleX.tryFromKey(key), isNotNull, reason: key);
      expect(DashboardUserRoleX.isUnknownKey(key), isFalse, reason: key);
    }
    for (final key in const ['WAREHOUSE_INCHARGE', 'ACCOUNTANT', 'xyz']) {
      expect(DashboardUserRoleX.tryFromKey(key), isNull, reason: key);
      expect(DashboardUserRoleX.isUnknownKey(key), isTrue, reason: key);
    }
    // No role stored at all is not "unknown": the old default stays.
    expect(DashboardUserRoleX.isUnknownKey(null), isFalse);
    expect(DashboardUserRoleX.isUnknownKey(''), isFalse);
    expect(DashboardUserRoleX.fromKey(null), DashboardUserRole.collectionAgent);
  });

  Future<(List<DashboardUserRole>, List<String>)> signIn(
    WidgetTester tester,
    List<String> roles, {
    String? issue,
  }) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final homes = <DashboardUserRole>[];
    final events = <String>[];
    final auth = AuthProvider(repository: _Repository(roles, issue: issue))
      ..setPhoneNumber('9876543210')
      ..setOtp('123456');
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: OtpScreen(
            phoneNumber: '9876543210',
            loadInitialRole: () async => DashboardUserRole.collectionAgent,
            onAuthenticated: homes.add,
            onNoRoleAccess: () => events.add('no-access'),
            onSetupIssue: events.add,
            startInitialSync: () async {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('Verify'));
    await tester.pump();
    await tester.pump();
    return (homes, events);
  }

  testWidgets('roles that match none of the app\'s open the no-access screen, '
      'not a home', (tester) async {
    final (homes, events) = await signIn(tester, const [
      'WAREHOUSE_INCHARGE',
      'ACCOUNTANT',
    ]);
    expect(events, ['no-access']);
    expect(homes, isEmpty);
  });

  testWidgets('one known role among unknown ones opens its home, with no '
      'picker', (tester) async {
    final (homes, events) = await signIn(tester, const [
      'WAREHOUSE_INCHARGE',
      'DRIVER',
    ]);
    expect(events, isEmpty);
    expect(homes, [DashboardUserRole.driver]);
  });

  testWidgets('a centre that is closed: the server\'s sentence, not a home', (
    tester,
  ) async {
    const issue = 'Udhna Transfer Station is closed for now (suspended).';
    for (final role in const ['AGENT', 'SUPERVISOR', 'DRIVER']) {
      final (homes, events) = await signIn(tester, [role], issue: issue);
      expect(events, [issue], reason: role);
      expect(homes, isEmpty, reason: role);
    }
  });

  testWidgets('the screen names the number and only logs out', (tester) async {
    for (final size in const [
      Size(320, 568),
      Size(390, 844),
      Size(1024, 1366),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final locale in const [Locale('en'), Locale('hi'), Locale('gu')]) {
        var loggedOut = 0;
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey('$size$locale'),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: NoRoleAccessScreen(
              identifier: '+91 9876543210',
              onLogout: () async => loggedOut++,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size $locale');
        expect(find.textContaining('+91 9876543210'), findsOneWidget);
        if (locale.languageCode == 'en') {
          expect(find.text('No access on the mobile app'), findsOneWidget);
          expect(
            find.text(
              '+91 9876543210 has no role that can use the mobile app. '
              'Please contact your manager or the office.',
            ),
            findsOneWidget,
          );
        }
        await tester.tap(find.byKey(const Key('no-role-access-logout')));
        await tester.pumpAndSettle();
        expect(loggedOut, 1);
      }
    }
  });

  testWidgets('without the number it speaks of the account', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: NoRoleAccessScreen(onLogout: () async {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This account has no role that can use the mobile app. Please '
        'contact your manager or the office.',
      ),
      findsOneWidget,
    );
  });
}
