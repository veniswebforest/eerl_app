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
}
