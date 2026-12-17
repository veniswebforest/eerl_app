import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/dashboard/model/iec_tab.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:iec_executive/features/visits/data/iec_visits_mock_data.dart';
import 'package:iec_executive/features/visits/view/iec_lead_detail_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Locale locale = const Locale('en'),
  Size size = const Size(375, 1800),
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

Finder _key(String key) => find.byKey(Key(key));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The shell on its My visits tab, with a lead's detail open.
Future<void> _open(WidgetTester tester, String lead) async {
  await _pump(tester, const IecDashboardShell());
  await _tap(tester, _key('bottom-nav-${IecTab.myVisits.pageKey}'));
  await _tap(tester, find.text(lead));
}

Future<void> _answer(WidgetTester tester, String answer) async {
  await _tap(tester, _key('iec-lead-update'));
  await _tap(tester, _key('iec-answer-$answer'));
  await tester.enterText(find.byType(TextField), 'Still deciding.');
  await tester.pumpAndSettle();
  await _tap(tester, _key('iec-follow-up-save'));
}

/// Lets the toast leave, so its timer does not outlive the test.
Future<void> _toastGone(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('an open lead shows its details and visits', (tester) async {
    await _open(tester, 'Hotel Rajdhani');
    for (final text in [
      'Lead details',
      'Needs follow-up · due today',
      'Vikram Joshi · Manager',
      'Today, Thu 22 Oct',
      'Shree Sai Dairy',
      'Mon 19 Oct · Needs follow-up',
      'Fri 16 Oct · New lead',
      'Register a source',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('a follow-up due is the common pending colour in My visits and '
      'its detail', (tester) async {
    await _pump(tester, const IecDashboardShell());
    await _tap(tester, _key('bottom-nav-${IecTab.myVisits.pageKey}'));
    final chip = tester.widget<Text>(find.text('Follow-up today'));
    expect(chip.style?.color, AppStatusColors.pendingText);

    await _tap(tester, find.text('Hotel Rajdhani'));
    final title = tester.widget<Text>(find.text('Needs follow-up · due today'));
    expect(title.style?.color, AppStatusColors.pendingText);
  });

  testWidgets('Save waits for an answer and a note', (tester) async {
    await _open(tester, 'Hotel Rajdhani');
    await _tap(tester, _key('iec-lead-update'));
    await _tap(tester, _key('iec-follow-up-save'));
    expect(find.text('This is required.'), findsNothing);

    await _tap(tester, _key('iec-answer-moreTime'));
    await _tap(tester, _key('iec-follow-up-save'));
    expect(find.text('This is required.'), findsOneWidget);
  });

  testWidgets('Need more time: Cancel stays, Done sets the date', (
    tester,
  ) async {
    await _open(tester, 'Hotel Rajdhani');
    await _answer(tester, 'moreTime');
    await _tap(tester, _key('dashboard-date-cancel'));
    expect(_key('iec-update-follow-up-screen'), findsOneWidget);

    await _tap(tester, _key('iec-follow-up-save'));
    await _tap(tester, _key('dashboard-day-10-24'));
    await _tap(tester, _key('dashboard-date-done'));
    expect(find.text('Follow-up set for Sat 24 Oct'), findsOneWidget);
    expect(_key('iec-my-visits-screen'), findsOneWidget);
    expect(find.text('Follow-up Sat 24 Oct'), findsOneWidget);
    await _toastGone(tester);
  });

  testWidgets('Not interested closes the lead; Reopen opens it', (
    tester,
  ) async {
    await _open(tester, 'Hotel Rajdhani');
    await _answer(tester, 'notInterested');
    expect(find.text('Still deciding.'), findsOneWidget);
    await _tap(tester, _key('iec-close-lead'));
    expect(_key('iec-not-interested-screen'), findsOneWidget);

    await _tap(tester, _key('iec-reason-betterRate'));
    await _tap(tester, _key('iec-close-lead'));
    expect(find.text('Hotel Rajdhani closed'), findsOneWidget);
    await _toastGone(tester);

    await _tap(tester, find.text('Hotel Rajdhani'));
    expect(find.text('Wants a better rate'), findsOneWidget);
    expect(find.text('Closed on'), findsOneWidget);
    await _tap(tester, _key('iec-lead-reopen'));
    await _tap(tester, _key('dashboard-day-10-24'));
    await _tap(tester, _key('dashboard-date-done'));
    expect(find.text('Follow-up set for Sat 24 Oct'), findsOneWidget);
    expect(find.text('Follow-up Sat 24 Oct'), findsOneWidget);
    await _toastGone(tester);
  });

  testWidgets('back from update returns to the detail', (tester) async {
    await _open(tester, 'Annapurna Sweets');
    await _tap(tester, _key('iec-lead-update'));
    await _tap(tester, find.byType(AppSquareBackButton));
    expect(_key('iec-lead-detail-screen'), findsOneWidget);
  });

  testWidgets('details fit a narrow phone in every language', (tester) async {
    for (final code in ['en', 'gu', 'hi']) {
      for (final lead in IecVisitsMockData.visits.leads) {
        await _pump(
          tester,
          IecLocalizationScope(
            child: IecLeadDetailScreen(
              lead: lead,
              today: IecVisitsMockData.visits.today,
            ),
          ),
          locale: Locale(code),
          size: const Size(320, 640),
        );
        expect(tester.takeException(), isNull, reason: '$code ${lead.name}');
      }
    }
  });
}
