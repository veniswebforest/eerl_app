import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:iec_executive/features/home/data/iec_home_mock_data.dart';
import 'package:iec_executive/features/home/model/iec_home_data.dart';
import 'package:iec_executive/features/inbox/data/iec_inbox_mock_data.dart';
import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/inbox/view/iec_inbox_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

Future<void> _pumpInbox(
  WidgetTester tester,
  IecInboxData data, {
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
      home: IecLocalizationScope(child: IecInboxScreen(data: data)),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpShell(WidgetTester tester, IecHomeData data) async {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: IecDashboardShell(homeData: data),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the three requests waiting for approval', (tester) async {
    await _pumpInbox(tester, IecInboxMockData.requests);

    expect(
      find.text('From your sources and their Pickup Supervisor'),
      findsOneWidget,
    );
    for (final text in [
      'To approve',
      'Complaints',
      'Escalations',
      'Recommendations',
      'Done',
      'Schedule change',
      'Location change',
      'Person at the pickup point',
      'Shree Sai Dairy',
      'Green Park Society',
      'Mobile 98765 43214 → 98250 11111',
      'Sent 21 Oct',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
    expect(find.text('Waiting'), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('first day shows the empty state', (tester) async {
    await _pumpInbox(tester, IecInboxMockData.empty);

    expect(find.text('Nothing to approve'), findsOneWidget);
    expect(
      find.text(
        'When a source asks to change its pickups, address or contact person, it shows up here.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('iec-inbox-empty')), findsOneWidget);
  });

  testWidgets('tabs switch and back leaves the Inbox', (tester) async {
    await _pumpInbox(tester, IecInboxMockData.requests);

    await tester.ensureVisible(find.byKey(const Key('iec-inbox-tab-done')));
    await tester.tap(find.byKey(const Key('iec-inbox-tab-done')));
    await tester.pumpAndSettle();
    expect(find.text('Schedule change'), findsNothing);

    await tester.ensureVisible(
      find.byKey(const Key('iec-inbox-tab-to-approve')),
    );
    await tester.tap(find.byKey(const Key('iec-inbox-tab-to-approve')));
    await tester.pumpAndSettle();
    expect(find.text('Schedule change'), findsOneWidget);
  });

  testWidgets('Open Inbox and the drawer open it; back returns', (
    tester,
  ) async {
    await _pumpShell(tester, IecHomeMockData.workingDay);

    await tester.ensureVisible(find.byKey(const Key('iec-open-inbox')));
    await tester.tap(find.byKey(const Key('iec-open-inbox')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('iec-inbox-screen')), findsOneWidget);

    await tester.tap(find.byType(AppSquareBackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('iec-inbox-screen')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('dashboard-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('dashboard-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('iec-drawer-inbox')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('iec-inbox-screen')), findsOneWidget);
  });

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('fits narrow and wide screens in $language', (tester) async {
      for (final size in const [Size(320, 640), Size(900, 700)]) {
        for (final data in [
          IecInboxMockData.requests,
          IecInboxMockData.empty,
        ]) {
          await _pumpInbox(tester, data, locale: Locale(language), size: size);
          expect(tester.takeException(), isNull);
        }
      }
    });
  }
}
