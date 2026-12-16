import 'package:eerl_app/core/utils/input_validators.dart';
import 'package:eerl_app/features/auth/presentation/auth_provider.dart';
import 'package:eerl_app/features/auth/view/login_screen.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  test('validates login email addresses', () {
    expect(InputValidators.isValidEmail('rakesh@abcplastic.in'), isTrue);
    expect(InputValidators.isValidEmail(' a.b@mail.co.in '), isTrue);
    expect(InputValidators.isValidEmail(''), isFalse);
    expect(InputValidators.isValidEmail('rakesh@abcplastic'), isFalse);
    expect(InputValidators.isValidEmail('rakesh abc@x.in'), isFalse);
    expect(InputValidators.isValidEmail('a@b..in'), isFalse);
  });

  testWidgets('switches between phone and email login', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final authProvider = AuthProvider();
    addTearDown(authProvider.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: authProvider,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Login with your phone number'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Please Enter Valid Mobile Number'), findsOneWidget);

    await tester.tap(find.text('Use email instead'));
    await tester.pumpAndSettle();
    expect(find.text('Log in with your email'), findsOneWidget);
    expect(find.text('Please Enter Valid Mobile Number'), findsNothing);

    await tester.enterText(find.byType(TextField), 'rakesh');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'rakesh@abcplastic.in');
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address'), findsNothing);

    await tester.tap(find.text('Use phone number instead'));
    await tester.pumpAndSettle();
    expect(find.text('Enter Your Mobile Number'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(820, 1180), Size(1180, 820), Size(844, 390)]) {
    testWidgets('login fits a ${size.width.toInt()}x${size.height.toInt()} '
        'screen', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final authProvider = AuthProvider();
      addTearDown(authProvider.dispose);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: authProvider,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final tablet = size.shortestSide >= 600;
      // A tablet shows the form in a centred card; a phone lying down
      // keeps the phone layout. Either way the form is at most 480 wide.
      expect(
        find.byKey(const Key('auth-tablet-layout')),
        tablet ? findsOneWidget : findsNothing,
      );
      final button = tester.getRect(find.text('Continue'));
      expect((button.center.dx - size.width / 2).abs(), lessThan(1));
      expect(tester.getSize(find.byType(TextField)).width, lessThan(480));
      expect(tester.takeException(), isNull);
    });
  }
}
