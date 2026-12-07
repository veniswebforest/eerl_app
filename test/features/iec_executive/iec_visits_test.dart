import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:iec_executive/features/visits/data/iec_visits_mock_data.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/view/iec_log_visit_screen.dart';
import 'package:iec_executive/features/visits/view/iec_my_visits_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Locale locale = const Locale('en'),
  Size size = const Size(375, 2200),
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

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _key(String key) => find.byKey(Key(key));

Future<void> _type(WidgetTester tester, String key, String text) async {
  await tester.enterText(
    find.descendant(of: _key(key), matching: find.byType(TextField)),
    text,
  );
  await tester.pumpAndSettle();
}

Future<void> _fillDetails(WidgetTester tester) async {
  await _type(tester, 'iec-visit-business', 'Hotel Sagar');
  await _tap(tester, _key('iec-visit-type'));
  await _tap(tester, _key('iec-visit-type-option-0'));
  await _type(tester, 'iec-visit-contact', 'Vikram Joshi');
  await _type(tester, 'iec-visit-mobile', '9825077881');
  await _type(tester, 'iec-visit-address', 'Station Road, Surat');
  await _tap(tester, _key('iec-visit-pin'));
  await _tap(tester, _key('iec-visit-continue'));
}

/// [outcome] is the option's place in the list.
Future<void> _fillOutcome(WidgetTester tester, int outcome) async {
  await _tap(tester, _key('iec-visit-outcome'));
  await _tap(tester, _key('iec-visit-outcome-option-$outcome'));
  await _type(tester, 'iec-visit-notes', 'Agreed to start.');
  if (outcome == 2) {
    await _tap(tester, _key('iec-visit-reason'));
    await _tap(tester, _key('iec-visit-reason-option-0'));
  } else {
    await _tap(tester, _key('iec-visit-follow-up'));
    await _tap(tester, _key('dashboard-day-10-24'));
    await _tap(tester, _key('dashboard-date-done'));
  }
  await _tap(tester, _key('iec-visit-continue'));
}

/// The tab as the shell hosts it, inside a Scaffold.
Widget _tabPage(IecVisitsData data) => Scaffold(
  body: IecLocalizationScope(
    child: IecMyVisitsScreen(data: data, onLogVisit: () {}, onOpenLead: (_) {}),
  ),
);

Widget _flow() => IecLocalizationScope(
  child: IecLogVisitScreen(data: IecVisitsMockData.visits),
);

void main() {
  testWidgets('My visits lists leads and filters them', (tester) async {
    await _pump(tester, _tabPage(IecVisitsMockData.visits));
    for (final text in [
      'Today',
      'Yesterday',
      'Hotel Rajdhani',
      'Follow-up today',
      'Follow-up Mon 26 Oct',
      'Closed · not interested',
      'Mon 19 Oct · Needs follow-up',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }

    await _tap(tester, find.text('Follow-ups due'));
    expect(find.text('Hotel Rajdhani'), findsOneWidget);
    expect(find.text('Annapurna Sweets'), findsNothing);

    await _tap(tester, find.text('Closed'));
    expect(find.text('Shanti Nagar Society'), findsOneWidget);
    expect(find.text('Hotel Rajdhani'), findsNothing);
  });

  testWidgets('first day shows No visits yet', (tester) async {
    await _pump(tester, _tabPage(IecVisitsMockData.empty));
    expect(find.text('No visits yet'), findsOneWidget);
    expect(_key('iec-visits-log'), findsOneWidget);
  });

  testWidgets('step 1 needs its fields', (tester) async {
    await _pump(tester, _flow());
    await _tap(tester, _key('iec-visit-continue'));
    expect(find.text('This is required.'), findsWidgets);
    expect(find.text('Set the location pin.'), findsOneWidget);
    expect(find.text('Outcome *'), findsNothing);
  });

  testWidgets('a known mobile names whose it is', (tester) async {
    await _pump(tester, _flow());
    await _type(tester, 'iec-visit-mobile', '9825043214');
    expect(
      find.text('This number is already with Shree Sai Dairy.'),
      findsOneWidget,
    );
  });

  testWidgets('interested visit can be checked, then back keeps answers', (
    tester,
  ) async {
    await _pump(tester, _flow());
    await _fillDetails(tester);
    await _fillOutcome(tester, 0);
    for (final text in [
      'Check and save',
      'Hotel Sagar · Hotel',
      'Adajan (from the pin)',
      'Sat 24 Oct 2026',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(_key('iec-save-register'), findsOneWidget);

    await _tap(tester, find.byType(AppSquareBackButton));
    await _tap(tester, find.byType(AppSquareBackButton));
    expect(find.text('Hotel Sagar'), findsOneWidget);
  });

  testWidgets('not interested asks a reason and cannot register', (
    tester,
  ) async {
    await _pump(tester, _flow());
    await _fillDetails(tester);
    await _fillOutcome(tester, 2);
    expect(find.text('Not interested · Has a buyer or dealer'), findsOneWidget);
    expect(find.text('Next follow-up'), findsNothing);
    expect(_key('iec-save-register'), findsNothing);
  });

  testWidgets('Home Log visit saves into My visits', (tester) async {
    await _pump(tester, const IecDashboardShell());
    await _tap(tester, _key('iec-log-visit'));
    await _fillDetails(tester);
    await _fillOutcome(tester, 1);
    await _tap(tester, _key('iec-save-visit'));
    expect(
      find.text('Hotel Sagar: follow up on Sat 24 Oct. It’s in My visits.'),
      findsOneWidget,
    );
    await _tap(tester, _key('iec-see-my-visits'));
    expect(find.byType(IecLogVisitScreen), findsNothing);
    expect(find.text('Hotel Sagar'), findsOneWidget);
  });

  testWidgets('fits a narrow phone in every language', (tester) async {
    for (final code in ['en', 'gu', 'hi']) {
      await _pump(
        tester,
        _flow(),
        locale: Locale(code),
        size: const Size(320, 640),
      );
      await _fillDetails(tester);
      await _tap(tester, _key('iec-visit-outcome'));
      await _tap(tester, _key('iec-visit-outcome-option-0'));
      await _tap(tester, _key('iec-visit-follow-up'));
      expect(tester.takeException(), isNull, reason: code);
    }
  });
}
