import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:iec_executive/features/approval/model/iec_approval_request.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/approval/data/iec_approval_mock_data.dart';
import 'package:iec_executive/features/approval/view/iec_ask_approval_screen.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

bool? _result;

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size size = const Size(375, 1500),
}) async {
  _result = null;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async =>
              _result = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => IecLocalizationScope(
                    child: IecAskApprovalScreen(data: IecApprovalMockData.form),
                  ),
                ),
              ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _send(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField), 'Please add Mon and Thu.');
  await _tap(tester, find.byKey(const Key('iec-send-request')));
}

void main() {
  testWidgets('starts with the supervisor of the pickup point', (tester) async {
    await _open(tester);
    for (final text in [
      'Ask for approval',
      'Nothing changes until they approve',
      'Krishna Kirana Store · Adajan',
      'Pickup Supervisor · Kiran Shah',
      'Collection Head · Arvind Desai',
      'Mon 26 Oct',
      'Kiran Shah gets it in the app. You’ll see the reply in My requests.',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.byKey(const Key('iec-approval-to')), findsNothing);
  });

  testWidgets('info line follows Send to; only Pause pickups has To', (
    tester,
  ) async {
    await _open(tester);
    await _tap(tester, find.text('Collection Head · Arvind Desai'));
    expect(
      find.text('Arvind Desai gets it. You’ll see the reply in My requests.'),
      findsOneWidget,
    );

    await _tap(tester, find.text('Pause pickups'));
    expect(find.byKey(const Key('iec-approval-to')), findsOneWidget);
    await _tap(tester, find.text('Other'));
    expect(find.byKey(const Key('iec-approval-to')), findsNothing);
  });

  testWidgets('another pickup point can be picked', (tester) async {
    await _open(tester);
    await _tap(tester, find.byKey(const Key('iec-approval-point')));
    await _tap(tester, find.text('Sunrise School · Vesu'));
    expect(find.text('Sunrise School · Vesu'), findsOneWidget);
  });

  testWidgets('Send is grey until the details are written', (tester) async {
    await _open(tester);
    DashboardButton send() =>
        tester.widget(find.byKey(const Key('iec-send-request')));
    const missing = 'Write the details and reason.';
    expect(send().onPressed, isNull);
    expect(send().variant, DashboardButtonVariant.muted);
    await _tap(tester, find.byKey(const Key('iec-send-request')));
    expect(find.byKey(const Key('iec-request-sent-popup')), findsNothing);

    // Nothing is called wrong before the field was touched, or in it.
    expect(find.text(missing), findsNothing);
    await _tap(tester, find.byType(TextField));
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(find.text(missing), findsNothing);
    expect(send().onPressed, isNull);

    // Left empty: why Send is grey.
    await _tap(tester, find.text('Pause pickups'));
    expect(find.text(missing), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Closed for a week');
    await tester.pump();
    expect(find.text(missing), findsNothing);
    expect(send().onPressed, isNotNull);
    expect(send().variant, DashboardButtonVariant.filled);
  });

  testWidgets('See my requests closes the form with true', (tester) async {
    await _open(tester);
    await _send(tester);
    expect(find.text('Request sent'), findsOneWidget);
    expect(
      find.textContaining('Kiran Shah (Pickup Supervisor)'),
      findsOneWidget,
    );
    await _tap(tester, find.byKey(const Key('iec-see-my-requests')));
    expect(_result, isTrue);
    expect(find.byType(IecAskApprovalScreen), findsNothing);
  });

  testWidgets('Back to home closes the form with false', (tester) async {
    await _open(tester);
    await _tap(tester, find.text('Collection Head · Arvind Desai'));
    await _send(tester);
    expect(
      find.textContaining('Arvind Desai (Collection Head)'),
      findsOneWidget,
    );
    await _tap(tester, find.byKey(const Key('iec-back-to-home')));
    expect(_result, isFalse);
  });

  testWidgets('Home New request opens the form', (tester) async {
    tester.view.physicalSize = const Size(375, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: IecDashboardShell(),
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const Key('iec-new-request')));
    expect(find.byType(IecAskApprovalScreen), findsOneWidget);
  });

  Future<void> pumpForm(
    WidgetTester tester,
    Future<void> Function(IecApprovalRequest request) onSubmit,
  ) async {
    tester.view.physicalSize = const Size(375, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: IecLocalizationScope(
          child: IecAskApprovalScreen(
            data: IecApprovalMockData.form,
            onSubmit: onSubmit,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('in the app the request is saved before Request sent shows', (
    tester,
  ) async {
    IecApprovalRequest? saved;
    await pumpForm(tester, (request) async => saved = request);
    await _send(tester);

    expect(saved, isNotNull);
    expect(saved!.point.name, 'Krishna Kirana Store');
    expect(saved!.sendTo.code, 'SUPERVISOR');
    expect(saved!.kind.code, 'START_PICKUPS');
    expect(saved!.from, DateTime(2026, 10, 26));
    expect(saved!.to, isNull);
    expect(saved!.details, 'Please add Mon and Thu.');
    expect(find.byKey(const Key('iec-request-sent-popup')), findsOneWidget);
  });

  testWidgets('a save that is refused says why and keeps the form: never '
      'Request sent', (tester) async {
    await pumpForm(
      tester,
      (_) async => throw const LocalWriteValidationException(
        'This pickup point has no Pickup Supervisor yet.',
      ),
    );
    await _send(tester);

    expect(find.byKey(const Key('iec-request-sent-popup')), findsNothing);
    expect(find.text('Request Not Sent'), findsOneWidget);
    expect(
      find.text('This pickup point has no Pickup Supervisor yet.'),
      findsOneWidget,
    );
    // Still on the form, with what was typed.
    expect(find.text('Please add Mon and Thu.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('in the app, with no pickup points on the phone, New request '
      'says so instead of opening an empty form', (tester) async {
    tester.view.physicalSize = const Size(375, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: IecDashboardShell(live: true),
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const Key('iec-new-request')));

    expect(find.byType(IecAskApprovalScreen), findsNothing);
    expect(find.text('No pickup points yet'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('fits a narrow phone in every language', (tester) async {
    for (final code in ['en', 'gu', 'hi']) {
      await _open(tester, locale: Locale(code), size: const Size(320, 640));
      await _send(tester);
      expect(
        find.byKey(const Key('iec-request-sent-popup')),
        findsOneWidget,
        reason: code,
      );
      expect(tester.takeException(), isNull, reason: code);
    }
  });
}
