import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:iec_executive/features/register_source/view/iec_register_source_screen.dart';
import 'package:iec_executive/features/visits/data/iec_visits_mock_data.dart';
import 'package:iec_executive/features/visits/view/iec_update_follow_up_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Locale locale = const Locale('en'),
  Size size = const Size(375, 4200),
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

Future<void> _choose(WidgetTester tester, String id, int option) async {
  await _tap(tester, _key('iec-source-$id'));
  await _tap(tester, _key('iec-source-$id-option-$option'));
}

/// Short answers are pills, all in sight: one tap picks one.
Future<void> _pick(WidgetTester tester, String id, int option) =>
    _tap(tester, _key('iec-source-$id-option-$option'));

Future<void> _type(WidgetTester tester, String id, String text) async {
  await tester.enterText(
    find.descendant(
      of: _key('iec-source-$id'),
      matching: find.byType(TextField),
    ),
    text,
  );
  await tester.pumpAndSettle();
}

Future<void> _pickDay(WidgetTester tester, String id, int day) async {
  await _tap(tester, _key('iec-source-$id'));
  await _tap(tester, _key('dashboard-day-10-$day'));
  await _tap(tester, _key('dashboard-date-done'));
}

Widget _fromLead() => IecLocalizationScope(
  child: IecRegisterSourceScreen(
    today: IecVisitsMockData.visits.today,
    lead: IecVisitsMockData.visits.leads.first,
  ),
);

/// Warehouse, weekly Monday and Thursday mornings, mixed material.
Future<void> _fillRest(WidgetTester tester) async {
  await _choose(tester, 'warehouse', 0);
  await _pick(tester, 'pattern', 0);
  await _tap(tester, _key('iec-source-day-1'));
  await _tap(tester, _key('iec-source-day-4'));
  await _tap(tester, find.text('Morning 8 am–12 pm'));
  await _pickDay(tester, 'start', 26);
  await _pick(tester, 'material', 1);
}

void main() {
  testWidgets('a lead fills the business and the person', (tester) async {
    await _pump(tester, _fromLead());
    for (final text in [
      'From your lead: Hotel Rajdhani',
      'Vikram Joshi',
      '9825077881',
      'Manager',
      'Adajan',
      'No payment: we collect free of charge',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
  });

  testWidgets('Submit waits for the required fields', (tester) async {
    await _pump(tester, _fromLead());
    await _tap(tester, _key('iec-source-submit'));
    expect(_key('iec-sent-for-approval-popup'), findsNothing);

    await _fillRest(tester);
    expect(
      find.text('Mon 26 Oct · Thu 29 Oct · Mon 2 Nov · Thu 5 Nov · Mon 9 Nov'),
      findsOneWidget,
    );

    // A paid source needs its terms before it can be sent.
    await _tap(tester, find.text('Per kg'));
    await _tap(tester, _key('iec-source-submit'));
    expect(_key('iec-sent-for-approval-popup'), findsNothing);
    await _type(tester, 'rate', '12');
    await _choose(tester, 'when', 0);
    await _pick(tester, 'method', 0);
    expect(
      find.text('Paid ₹12 per kg · Weekly, every Monday · Cash'),
      findsOneWidget,
    );

    await _tap(tester, _key('iec-source-submit'));
    expect(_key('iec-sent-for-approval-popup'), findsOneWidget);
  });

  testWidgets('the bar names the cards still to fill', (tester) async {
    await _pump(tester, _fromLead());
    final missing = _key('iec-source-missing');
    expect(
      tester.widget<Text>(missing).data,
      'Still to fill: Location, Schedule, Material',
    );
    await _tap(tester, _key('iec-source-pin'));
    await _fillRest(tester);
    expect(missing, findsNothing);
    await _tap(tester, _key('iec-source-submit'));
    expect(_key('iec-sent-for-approval-popup'), findsOneWidget);
  });

  testWidgets('the optional documents open on a tap', (tester) async {
    await _pump(tester, _fromLead());
    expect(_key('iec-source-gstin'), findsNothing);
    await _tap(tester, find.text('Documents (optional)'));
    for (final id in ['gstin', 'pan', 'agreement', 'agreement-till']) {
      expect(_key('iec-source-$id'), findsOneWidget, reason: id);
    }
    await _type(tester, 'gstin', '24abcde1234f1z5');
    // Folding away keeps what was typed.
    await _tap(tester, find.text('Documents (optional)'));
    await _tap(tester, find.text('Documents (optional)'));
    expect(find.text('24ABCDE1234F1Z5'), findsOneWidget);
  });

  testWidgets('a tablet shows two fields side by side', (tester) async {
    await _pump(tester, _fromLead(), size: const Size(1024, 1366));
    double top(String id) => tester.getTopLeft(_key('iec-source-$id')).dy;
    expect(top('business'), closeTo(top('type'), 40));
    expect(
      tester.getTopLeft(_key('iec-source-type')).dx,
      greaterThan(tester.getTopRight(_key('iec-source-business')).dx),
    );
  });

  testWidgets('One time asks a date, with no days or extra pickups', (
    tester,
  ) async {
    await _pump(tester, _fromLead());
    await _pick(tester, 'pattern', 1);
    expect(_key('iec-source-day-1'), findsNothing);
    expect(_key('iec-source-extra'), findsNothing);
    await _tap(tester, find.text('Morning 8 am–12 pm'));
    await _pickDay(tester, 'date', 24);
    expect(
      find.text('One pickup: Sat 24 Oct, Morning 8 am–12 pm'),
      findsOneWidget,
    );
  });

  testWidgets('an event needs an end date; sorted needs items', (tester) async {
    await _pump(tester, _fromLead());
    expect(_key('iec-source-event-end'), findsNothing);
    await _choose(tester, 'type', 6);
    expect(_key('iec-source-event-end'), findsOneWidget);

    await _pick(tester, 'material', 0);
    await _tap(tester, _key('iec-source-items'));
    await _tap(tester, _key('iec-source-item-Cardboard'));
    expect(find.text('Cardboard (all in kg)'), findsOneWidget);
  });

  testWidgets('Home opens it empty; Save as draft says so', (tester) async {
    await _pump(tester, const IecDashboardShell());
    await _tap(tester, _key('iec-register-source'));
    expect(find.textContaining('From your lead'), findsNothing);
    await _tap(tester, _key('iec-source-draft'));
    expect(find.text('Saved as draft'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('the lead detail button opens the form', (tester) async {
    await _pump(tester, const IecDashboardShell());
    await _tap(tester, _key('bottom-nav-my-visits'));
    await _tap(tester, find.text('Hotel Rajdhani'));
    await _tap(tester, _key('iec-lead-register'));
    expect(find.text('From your lead: Hotel Rajdhani'), findsOneWidget);
  });

  testWidgets('fits a narrow phone in every language', (tester) async {
    for (final code in ['en', 'gu', 'hi']) {
      await _pump(
        tester,
        _fromLead(),
        locale: Locale(code),
        size: const Size(320, 700),
      );
      await _pick(tester, 'pattern', 0);
      await _pick(tester, 'material', 0);
      await _tap(tester, _key('iec-source-items'));
      expect(tester.takeException(), isNull, reason: code);
    }
  });

  testWidgets('Update follow-up: one tap picks, then Save asks the note', (
    tester,
  ) async {
    for (final code in ['en', 'gu', 'hi']) {
      await _pump(
        tester,
        IecLocalizationScope(
          child: IecUpdateFollowUpScreen(
            today: IecVisitsMockData.visits.today,
            lead: IecVisitsMockData.visits.leads.first,
          ),
        ),
        locale: Locale(code),
        size: const Size(320, 568),
      );
      expect(find.text('Hotel Rajdhani'), findsOneWidget);
      // Nothing chosen yet: Save does nothing.
      await _tap(tester, _key('iec-follow-up-save'));
      expect(find.byIcon(Icons.check_rounded), findsNothing);

      await _tap(tester, _key('iec-answer-agreed'));
      await _tap(tester, _key('iec-answer-moreTime'));
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      // No note yet, so it stays here and says so.
      await _tap(tester, _key('iec-follow-up-save'));
      expect(_key('iec-update-follow-up-screen'), findsOneWidget);
      if (code == 'en') expect(find.text('This is required.'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: code);
    }
  });
}
