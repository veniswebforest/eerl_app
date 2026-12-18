import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/inbox/data/iec_inbox_mock_data.dart';
import 'package:iec_executive/features/inbox/view/iec_inbox_screen.dart';
import 'package:iec_executive/features/request/view/iec_request_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  Locale locale = const Locale('en'),
  Size size = const Size(375, 812),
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
      home: IecLocalizationScope(child: screen),
    ),
  );
  await tester.pumpAndSettle();
}

void _expectAll(List<String> texts) {
  for (final text in texts) {
    expect(find.text(text), findsOneWidget, reason: text);
  }
}

void main() {
  final requests = IecInboxMockData.requests.toApprove;

  testWidgets('schedule change', (tester) async {
    await _pump(tester, IecRequestScreen(request: requests[0]));
    _expectAll([
      'Schedule change',
      'Shree Sai Dairy',
      'Rakesh Shah · Manager · 98765 43214',
      'Wed 21 Oct 2026, 6:10 pm',
      'Mon, Wed, Fri · 8–10 am',
      'Weekly',
      'Weekdays (Mon–Sat) · 8–10 am',
      'Daily',
      'More waste now',
      'Mon 26 Oct 2026',
      'If you approve, Kiran Shah (Pickup Supervisor) is told to check the Adajan Morning route.',
      'Decline',
      'Approve',
    ]);
  });

  testWidgets('location change', (tester) async {
    await _pump(tester, IecRequestScreen(request: requests[1]));
    _expectAll([
      'Location change',
      'Thu 22 Oct 2026, 11:05 am',
      '80 m apart',
      'Now · Main gate, Pal Gam Road',
      'Asked for · Back lane gate, 80 m away',
      'View on map',
      'Area: Pal (no change) · Pickup Supervisor: Kiran Shah (no change)',
      'Check the new pin on your next visit if you’re not sure. The driver’s phone will look for the stop at this pin.',
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('person at the pickup point has no schedule extras', (
    tester,
  ) async {
    await _pump(tester, IecRequestScreen(request: requests[2]));
    _expectAll(['Rakesh Shah · 98765 43214', '98250 11111']);
    for (final absent in ['Reason', 'Note', 'From', 'Weekly']) {
      expect(find.text(absent), findsNothing, reason: absent);
    }
  });

  testWidgets('an Inbox card opens its request; back returns', (tester) async {
    await _pump(tester, IecInboxScreen(data: IecInboxMockData.requests));
    await tester.tap(find.text('Location change'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('iec-request-screen')), findsOneWidget);
    expect(find.text('80 m apart'), findsOneWidget);

    await tester.tap(find.byType(AppSquareBackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('iec-request-screen')), findsNothing);
    expect(find.byKey(const Key('iec-inbox-screen')), findsOneWidget);
  });

  Future<void> openRequest(WidgetTester tester, String title) async {
    await _pump(tester, IecInboxScreen(data: IecInboxMockData.requests));
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('Approve shows the popup, then the request is under Done', (
    tester,
  ) async {
    await openRequest(tester, 'Schedule change');
    await tapKey(tester, 'iec-request-approve');

    expect(find.text('Request approved'), findsOneWidget);
    expect(
      find.text(
        'Shree Sai Dairy sees it in My requests. Kiran Shah (Pickup Supervisor) is told to check the Adajan Morning route.',
      ),
      findsOneWidget,
    );

    await tapKey(tester, 'iec-back-to-inbox');
    expect(find.byKey(const Key('iec-request-screen')), findsNothing);
    expect(find.text('Schedule change'), findsNothing);
    expect(find.text('2'), findsOneWidget); // To approve
    expect(find.text('13'), findsOneWidget); // Done
  });

  testWidgets('location approval names the new pin', (tester) async {
    await openRequest(tester, 'Location change');
    await tapKey(tester, 'iec-request-approve');
    expect(
      find.text(
        'Green Park Society sees it in My requests. The driver’s phone looks for the stop at the new pin from tomorrow.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Decline needs a reply; Cancel stays on the request', (
    tester,
  ) async {
    await openRequest(tester, 'Schedule change');
    await tapKey(tester, 'iec-request-decline');
    expect(find.text('Decline the request'), findsOneWidget);
    expect(
      find.text('Shree Sai Dairy sees your reply in My requests.'),
      findsOneWidget,
    );

    // Nothing happens without a reply.
    await tapKey(tester, 'iec-decline-and-reply');
    expect(find.text('Decline the request'), findsOneWidget);

    await tapKey(tester, 'iec-decline-cancel');
    expect(find.text('Decline the request'), findsNothing);
    expect(find.byKey(const Key('iec-request-screen')), findsOneWidget);
  });

  testWidgets('Decline and reply returns to the Inbox with a toast', (
    tester,
  ) async {
    await openRequest(tester, 'Schedule change');
    await tapKey(tester, 'iec-request-decline');
    await tester.enterText(
      find.byKey(const Key('iec-decline-reply')),
      'Daily pickups start from 1 Dec.',
    );
    await tester.pump();
    await tapKey(tester, 'iec-decline-and-reply');

    expect(find.byKey(const Key('iec-request-screen')), findsNothing);
    expect(find.text('Request Declined!'), findsOneWidget);
    // A reject is red, as in every role.
    expect(
      find.byKey(const Key('app-top-notification-rejected-icon')),
      findsOneWidget,
    );
    expect(find.text('Shree Sai Dairy sees your reply.'), findsOneWidget);
    expect(find.text('Schedule change'), findsNothing);
    expect(find.text('13'), findsOneWidget);

    // Let the toast close itself.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('fits narrow and wide screens in $language', (tester) async {
      for (final size in const [Size(320, 640), Size(900, 700)]) {
        for (final request in requests) {
          await _pump(
            tester,
            IecRequestScreen(request: request),
            locale: Locale(language),
            size: size,
          );
          expect(tester.takeException(), isNull);
        }
      }
    });
  }
}
