import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/approval/model/iec_approval_request.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:iec_executive/features/my_requests/data/iec_my_requests_mock_data.dart';
import 'package:iec_executive/features/my_requests/model/iec_my_request.dart';
import 'package:iec_executive/features/my_requests/view/iec_my_requests_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Locale locale = const Locale('en'),
  Size size = const Size(375, 1600),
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
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

Widget _screen([IecMyRequestsData? data]) => IecLocalizationScope(
  child: IecMyRequestsScreen(data: data ?? IecMyRequestsMockData.requests),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists every request with its state', (tester) async {
    await _pump(tester, _screen());
    for (final text in [
      'My requests',
      'Start pickups · Krishna Kirana Store',
      'With Kiran Shah (Pickup Supervisor) · Follow-ups: 0',
      'Sent today',
      'Escalate after 3',
      'Kiran Shah: “Done. No pickups on those days.”',
      'Arvind Desai: “Approved, from Monday.”',
      'Sent 16 Oct',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('filters by status', (tester) async {
    await _pump(tester, _screen());
    await _tap(tester, find.byKey(const Key('iec-request-filter-declined')));
    expect(find.text('Schedule change · Shree Sai Dairy'), findsOneWidget);
    expect(find.text('Pause pickups · Sunrise School'), findsNothing);
    expect(find.byKey(const Key('iec-follow-up')), findsNothing);
  });

  testWidgets('follow up works once a day', (tester) async {
    await _pump(tester, _screen());
    await _tap(tester, find.byKey(const Key('iec-follow-up')));
    expect(find.text('Kiran Shah is reminded.'), findsOneWidget);
    expect(find.textContaining('Follow-ups: 1'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    await _tap(tester, find.byKey(const Key('iec-follow-up')));
    expect(find.textContaining('Follow-ups: 1'), findsOneWidget);
  });

  testWidgets('after 3 follow-ups it goes to the Collection Head', (
    tester,
  ) async {
    await _pump(
      tester,
      _screen(
        IecMyRequestsData(
          today: DateTime(2026, 10, 22),
          collectionHeadName: 'Arvind Desai',
          requests: [
            IecMyRequest(
              kind: IecApprovalKind.other,
              pointName: 'Sunrise School',
              summary: 'Waiting long',
              status: IecRequestStatus.waiting,
              sentTo: IecSendTo.supervisor,
              receiverName: 'Kiran Shah',
              sentOn: DateTime(2026, 10, 18),
              followUps: 3,
            ),
          ],
        ),
      ),
    );
    await _tap(tester, find.byKey(const Key('iec-escalate')));
    expect(find.text('Arvind Desai gets it now.'), findsOneWidget);
    expect(find.textContaining('(Collection Head)'), findsOneWidget);
    expect(find.byKey(const Key('iec-escalate')), findsNothing);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('first day shows the empty state', (tester) async {
    await _pump(tester, _screen(IecMyRequestsMockData.empty));
    expect(find.text('No requests yet'), findsOneWidget);
    expect(find.textContaining('Arvind Desai'), findsOneWidget);
  });

  testWidgets('Home My requests opens the list', (tester) async {
    await _pump(tester, const IecDashboardShell());
    await _tap(tester, find.byKey(const Key('iec-my-requests')));
    expect(find.byType(IecMyRequestsScreen), findsOneWidget);
  });

  testWidgets('fits a narrow phone in every language', (tester) async {
    for (final code in ['en', 'gu', 'hi']) {
      await _pump(
        tester,
        _screen(),
        locale: Locale(code),
        size: const Size(320, 640),
      );
      expect(tester.takeException(), isNull, reason: code);
    }
  });
}
