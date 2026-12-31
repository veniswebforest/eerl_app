import 'dart:convert';

import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/features/dashboard/view/customer_dashboard_shell.dart';
import 'package:customer/features/extra_pickup/widgets/customer_request_sent_popup.dart';
import 'package:customer/features/home/data/customer_home_mock_data.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/features/pickups/model/customer_pickup_record.dart';
import 'package:eerl_app/core/constants/app_constants.dart';
import 'package:eerl_app/features/auth/data/auth_remote_service.dart';
import 'package:eerl_app/features/auth/data/auth_repository.dart';
import 'package:eerl_app/features/outbound/data/outbound_answer_warning.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Seven points found sending from a phone on 31 Dec 2026, each against a
/// line of the docs.
void main() {
  final base = CustomerHomeMockData.workingDay;

  Future<void> open(
    WidgetTester tester,
    CustomerHomeData data, {
    Future<void> Function(CustomerPersonChange change)? onChangePerson,
  }) async {
    tester.view.physicalSize = const Size(390, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CustomerDashboardShell(
          homeData: data,
          onChangePerson: onChangePerson,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('Edit person: a number kept with +91 is ten digits, and a '
      'change can be sent', (tester) async {
    CustomerPersonChange? sent;
    await open(
      tester,
      CustomerHomeData(
        today: base.today,
        pickupPointName: 'Lotus Stores',
        point: const CustomerPickupPoint(
          contactName: 'Test Owner',
          contactRole: 'Owner',
          contactPhone: '+919876543265',
        ),
      ),
      onChangePerson: (change) async => sent = change,
    );
    await tap(tester, 'customer-home-profile');
    await tap(tester, 'customer-profile-pickup-point');
    await tap(tester, 'customer-edit-person');

    EditableText field(String key) => tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(EditableText),
      ),
    );
    expect(field('customer-person-phone').controller.text, '9876543265');

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('customer-person-role')),
        matching: find.byType(EditableText),
      ),
      'Manager',
    );
    await tester.pumpAndSettle();
    await tap(tester, 'customer-person-submit');
    expect(sent, isNotNull);
    expect(sent!.role, 'Manager');
    expect(sent!.phone, '9876543265');
  });

  testWidgets('Escalate: after 3 follow-ups it is sent, with or without '
      'words (the docs: details optional)', (tester) async {
    String? words;
    CustomerRequest? escalated;
    tester.view.physicalSize = const Size(390, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CustomerDashboardShell(
          homeData: CustomerHomeData(
            today: base.today,
            pickupPointName: 'Lotus Stores',
            waitingRequests: 1,
            requests: [
              CustomerRequest(
                id: 'r-1',
                title: 'Pause',
                subject: 'pause',
                status: CustomerRequestStatus.waiting,
                summary: 'Sat 7 – Wed 11 Nov',
                sentOn: base.today,
                withName: 'Nisha Mehta',
                withRole: 'IEC Executive',
                followUps: 3,
                canFollowUp: true,
              ),
            ],
          ),
          onEscalate: (request, text) async {
            escalated = request;
            words = text;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'customer-tile-waiting');
    await tap(tester, 'customer-escalate-r-1');
    // Nothing typed: it can still be sent.
    await tap(tester, 'customer-escalate-submit');
    expect(escalated!.id, 'r-1');
    expect(words, '');
    expect(find.text('Sent to the Collection Head'), findsOneWidget);
  });

  testWidgets('Report a mistake is hidden while one is waiting', (
    tester,
  ) async {
    CustomerPickupRecord collected(List<CustomerPickupAsk> asks) =>
        CustomerPickupRecord(
          id: 'p-1',
          date: base.today.subtract(const Duration(days: 2)),
          state: CustomerPickupState.collected,
          collectedAt: base.today.subtract(const Duration(days: 2)),
          items: const [CustomerPickupItem(name: 'Cardboard', kg: 12)],
          asks: asks,
        );
    Future<void> show(List<CustomerPickupAsk> asks) async {
      await open(
        tester,
        CustomerHomeData(
          today: base.today,
          pickupPointName: 'Lotus Stores',
          pickups: [collected(asks)],
        ),
      );
      await tap(tester, 'customer-tile-past');
      await tap(tester, 'customer-pickup-p-1');
    }

    await show(const []);
    expect(find.byKey(const Key('customer-report-mistake')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await show(const [
      CustomerPickupAsk(
        kind: CustomerPickupAskKind.correction,
        status: CustomerPickupAskStatus.waiting,
        text: 'Wrong weight',
      ),
    ]);
    expect(find.text('Pickup record'), findsOneWidget);
    expect(find.byKey(const Key('customer-report-mistake')), findsNothing);

    // An answered one does not hide it; nor does a complaint.
    await tester.pumpWidget(const SizedBox());
    await show(const [
      CustomerPickupAsk(
        kind: CustomerPickupAskKind.correction,
        status: CustomerPickupAskStatus.declined,
      ),
      CustomerPickupAsk(
        kind: CustomerPickupAskKind.complaint,
        status: CustomerPickupAskStatus.waiting,
      ),
    ]);
    expect(find.byKey(const Key('customer-report-mistake')), findsOneWidget);
  });

  testWidgets('Recommend: the popup names the IEC the server answered', (
    tester,
  ) async {
    Future<void> show(String? iec) async {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(iec),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showCustomerThankYouPopup(
                context,
                businessName: 'Hotel Rajdhani',
                iecName: iec,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    await show('Nisha Mehta');
    expect(
      find.text('Nisha Mehta from our team will contact them.'),
      findsOneWidget,
    );
    // No name in the answer: the general sentence.
    await show(null);
    expect(
      find.text('Our team will contact Hotel Rajdhani soon.'),
      findsOneWidget,
    );
  });

  test('an answer\'s warning is kept for the screen to show', () {
    OutboundAnswerWarning.latest.value = null;
    OutboundAnswerWarning.fromAnswer({
      'data': {'status': 'REQUESTED'},
    });
    expect(OutboundAnswerWarning.latest.value, isNull);
    OutboundAnswerWarning.fromAnswer({
      'data': {
        'status': 'REQUESTED',
        'warning': 'Already has a pickup on Tue 5 Jan, 12:00–16:00.',
      },
    });
    expect(
      OutboundAnswerWarning.latest.value,
      'Already has a pickup on Tue 5 Jan, 12:00–16:00.',
    );
    OutboundAnswerWarning.latest.value = null;
  });

  test('Logout tells the server, and forgets the session even when the '
      'server cannot be reached', () async {
    Future<(List<http.Request>, SharedPreferences)> signOut(
      Future<http.Response> Function(http.Request) answer,
    ) async {
      SharedPreferences.setMockInitialValues({
        AppConstants.accessTokenKey: 'test-session',
      });
      final seen = <http.Request>[];
      final repository = AuthRepository(
        remoteService: AuthRemoteService(
          client: MockClient((request) {
            seen.add(request);
            return answer(request);
          }),
        ),
      );
      await repository.clearAllOnLogout();
      return (seen, await SharedPreferences.getInstance());
    }

    final (seen, prefs) = await signOut((_) async => http.Response('{}', 200));
    expect(seen.single.method, 'POST');
    expect(seen.single.url.path, endsWith('/mobile/auth/logout'));
    expect(seen.single.headers['Authorization'], 'Bearer test-session');
    expect(jsonDecode(seen.single.body), isEmpty);
    expect(prefs.getString(AppConstants.accessTokenKey), isNull);

    // Offline: the phone still signs out.
    final (tried, after) = await signOut(
      (_) async => throw http.ClientException('offline'),
    );
    expect(tried, hasLength(1));
    expect(after.getString(AppConstants.accessTokenKey), isNull);
  });
}
