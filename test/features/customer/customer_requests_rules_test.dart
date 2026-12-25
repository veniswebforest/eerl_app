import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/features/dashboard/view/customer_dashboard_shell.dart';
import 'package:customer/features/home/data/customer_home_mock_data.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// My requests: follow up works once a day while waiting; Escalate unlocks
/// after 3 follow-ups with no answer.
CustomerRequest _request(
  String id, {
  int followUps = 0,
  bool canFollowUp = true,
  bool followUpUsedToday = false,
  bool canGoHigher = true,
  CustomerRequestStatus status = CustomerRequestStatus.waiting,
}) => CustomerRequest(
  id: id,
  title: 'Schedule change',
  subject: 'schedule change',
  status: status,
  summary: 'Weekdays, 8–10 am',
  sentOn: DateTime(2026, 10, 20),
  withName: 'Nisha Mehta',
  withRole: 'IEC Executive',
  followUps: followUps,
  canFollowUp: canFollowUp,
  followUpUsedToday: followUpUsedToday,
  canGoHigher: canGoHigher,
);

void main() {
  Future<void> pump(WidgetTester tester, List<CustomerRequest> requests) async {
    final base = CustomerHomeMockData.workingDay;
    tester.view.physicalSize = const Size(375, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CustomerDashboardShell(
          homeData: CustomerHomeData(
            today: base.today,
            pickupPointName: base.pickupPointName,
            requests: requests,
            waitingRequests: requests.length,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('customer-tile-waiting')));
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String key) =>
      tester.widget<DashboardButton>(find.byKey(Key(key))).onPressed != null;

  testWidgets('the third follow-up unlocks Escalate, and today\'s Follow up '
      'cannot be pressed again', (tester) async {
    await pump(tester, [_request('r-1', followUps: 2)]);
    expect(enabled(tester, 'customer-follow-up-r-1'), isTrue);
    // Two so far: Escalate is still locked.
    expect(find.text('Escalate after 3'), findsOneWidget);
    expect(enabled(tester, 'customer-escalate-r-1'), isFalse);
    // The locked button says what the 3 are, and how far it is.
    expect(
      find.text(
        'Escalate opens after 3 follow-ups with no answer. Done so far: 2 '
        'of 3. You can follow up once a day.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('customer-follow-up-r-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('customer-popup-ok')));
    await tester.pumpAndSettle();

    // Once a day: the button stays in sight but is off; Escalate is on.
    expect(enabled(tester, 'customer-follow-up-r-1'), isFalse);
    expect(find.text('Escalate'), findsOneWidget);
    expect(enabled(tester, 'customer-escalate-r-1'), isTrue);
    // Open now: nothing left to explain.
    expect(find.byKey(const Key('customer-escalate-hint-r-1')), findsNothing);
  });

  testWidgets('with today\'s follow-up used, Escalate after 3 is still in '
      'reach', (tester) async {
    await pump(tester, [
      _request(
        'r-1',
        followUps: 3,
        canFollowUp: false,
        followUpUsedToday: true,
      ),
    ]);
    expect(enabled(tester, 'customer-follow-up-r-1'), isFalse);
    expect(enabled(tester, 'customer-escalate-r-1'), isTrue);
  });

  testWidgets('a request with the Collection Head has Follow up alone: nobody '
      'above to escalate to', (tester) async {
    await pump(tester, [_request('r-1', followUps: 4, canGoHigher: false)]);
    expect(enabled(tester, 'customer-follow-up-r-1'), isTrue);
    expect(find.byKey(const Key('customer-escalate-r-1')), findsNothing);
    expect(find.text('Escalate after 3'), findsNothing);
    expect(find.byKey(const Key('customer-escalate-hint-r-1')), findsNothing);
  });

  testWidgets('a request (not a complaint) escalates in its own words, with '
      'no dangling list of days', (tester) async {
    await pump(tester, [_request('r-1', followUps: 3)]);
    await tester.tap(find.byKey(const Key('customer-escalate-r-1')));
    await tester.pumpAndSettle();
    expect(find.text('Escalate request'), findsOneWidget);
    expect(find.text('Escalate complaint'), findsNothing);
    // The phone has no list of the follow-up days here.
    expect(
      find.text(
        'Nisha Mehta (IEC Executive) has not answered after 3 follow-ups.',
      ),
      findsOneWidget,
    );
    // What is still wrong is asked for before it can be sent.
    expect(
      tester.widget(find.byKey(const Key('customer-escalate-submit'))),
      isNot(isA<DashboardButton>()),
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('customer-escalate-text')),
        matching: find.byType(EditableText),
      ),
      'Still the old days',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('customer-escalate-submit')));
    await tester.pumpAndSettle();
    // Back on My requests, with the popup in the request's words.
    expect(find.byKey(const Key('customer-escalation-sent')), findsOneWidget);
    expect(find.textContaining('can see your request'), findsOneWidget);
    await tester.tap(find.byKey(const Key('customer-popup-ok')));
    await tester.pumpAndSettle();
    expect(find.text('My requests'), findsOneWidget);
    // It is the Collection Head's now.
    expect(find.byKey(const Key('customer-escalate-r-1')), findsNothing);
  });

  testWidgets('a decided request has neither button', (tester) async {
    await pump(tester, [
      _request('r-1', followUps: 3, status: CustomerRequestStatus.approved),
    ]);
    // It no longer waits: the count tile opened the list, where it shows.
    expect(find.byKey(const Key('customer-follow-up-r-1')), findsNothing);
    expect(find.byKey(const Key('customer-escalate-r-1')), findsNothing);
  });
}
