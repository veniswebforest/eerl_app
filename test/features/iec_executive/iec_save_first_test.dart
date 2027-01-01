import 'dart:async';

import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/register_source/view/iec_register_source_screen.dart';
import 'package:iec_executive/features/request/model/iec_request_review.dart';
import 'package:iec_executive/features/request/view/iec_request_screen.dart';
import 'package:iec_executive/features/source/data/iec_source_mock_data.dart';
import 'package:iec_executive/features/source/view/iec_cancel_pickup_screen.dart';
import 'package:iec_executive/features/visits/data/iec_visits_mock_data.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/view/iec_lead_detail_screen.dart';
import 'package:iec_executive/features/visits/view/iec_log_visit_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

/// Every form says "done" only after its save went through; a save that
/// fails leaves the form as it was, and a second tap does not save twice.

/// A save the test ends itself.
class _Save {
  int calls = 0;
  Completer<void>? _running;
  Future<void> call() {
    calls++;
    return (_running = Completer<void>()).future;
  }

  void done() => _running!.complete();
  void fail() => _running!.completeError(
    const LocalWriteValidationException('The phone said no.'),
  );
}

Finder _key(String key) => find.byKey(Key(key));

/// Opens [page] on a first page, as the shell does, so a pop can be seen.
Future<void> _open(WidgetTester tester, WidgetBuilder page) async {
  tester.view.physicalSize = const Size(375, 4200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) =>
                  IecLocalizationScope(child: Builder(builder: page)),
            ),
          ),
          child: const Text('first page'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('first page'));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  await tester.enterText(
    find.descendant(of: _key(key), matching: find.byType(TextField)),
    text,
  );
  await tester.pumpAndSettle();
}

/// The spinner never settles: one frame is enough to see it.
Future<void> _press(WidgetTester tester, Offset place) async {
  await tester.tapAt(place);
  await tester.pump();
}

/// Presses [button] twice, then lets the save fail, then tries again and lets
/// it go through. [stays] is what must still be there after the failure.
Future<void> _failThenSave(
  WidgetTester tester, {
  required _Save save,
  required Finder button,
  required Finder stays,
}) async {
  final place = tester.getCenter(button);
  await _press(tester, place);
  expect(_key('iec-saving'), findsOneWidget);
  await _press(tester, place);
  expect(save.calls, 1, reason: 'a second tap must not save again');

  save.fail();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  expect(find.text('The phone said no.'), findsOneWidget);
  expect(stays, findsOneWidget);
  expect(_key('iec-saving'), findsNothing);
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();

  await _press(tester, place);
  expect(save.calls, 2);
  save.done();
  await tester.pumpAndSettle();
}

void main() {
  final today = IecVisitsMockData.visits.today;

  testWidgets('Log a visit', (tester) async {
    final save = _Save();
    await _open(
      tester,
      (_) => IecLogVisitScreen(
        data: IecVisitsMockData.visits,
        onSave: (result) async {
          await save();
          return result.lead;
        },
      ),
    );
    await _type(tester, 'iec-visit-business', 'Hotel Sagar');
    await _tap(tester, _key('iec-visit-type'));
    await _tap(tester, _key('iec-visit-type-option-0'));
    await _type(tester, 'iec-visit-contact', 'Vikram Joshi');
    await _type(tester, 'iec-visit-mobile', '9825077881');
    await _type(tester, 'iec-visit-address', 'Station Road, Surat');
    await _tap(tester, _key('iec-visit-pin'));
    await _tap(tester, _key('iec-visit-continue'));
    await _tap(tester, _key('iec-visit-outcome'));
    await _tap(tester, _key('iec-visit-outcome-option-0'));
    await _type(tester, 'iec-visit-notes', 'Agreed to start.');
    await _tap(tester, _key('iec-visit-follow-up'));
    await _tap(tester, _key('dashboard-day-10-24'));
    await _tap(tester, _key('dashboard-date-done'));
    await _tap(tester, _key('iec-visit-continue'));

    await _failThenSave(
      tester,
      save: save,
      button: _key('iec-save-visit'),
      stays: _key('iec-log-visit-screen'),
    );
    // Only now the visit is said to be saved.
    expect(find.textContaining('saved'), findsWidgets);
  });

  testWidgets('Register a source', (tester) async {
    final save = _Save();
    IecSourceDraft? sent;
    await _open(
      tester,
      (_) => IecRegisterSourceScreen(
        today: today,
        lead: IecVisitsMockData.visits.leads.first,
        onSubmit: (form) {
          sent = form;
          return save();
        },
      ),
    );
    await _tap(tester, _key('iec-source-warehouse'));
    await _tap(tester, _key('iec-source-warehouse-option-0'));
    await _tap(tester, _key('iec-source-pattern-option-0'));
    await _tap(tester, _key('iec-source-day-1'));
    await _tap(tester, _key('iec-source-window-option-0'));
    await _tap(tester, _key('iec-source-start'));
    await _tap(tester, _key('dashboard-day-10-26'));
    await _tap(tester, _key('dashboard-date-done'));
    await _tap(tester, _key('iec-source-material-option-1'));

    await _failThenSave(
      tester,
      save: save,
      button: _key('iec-source-submit'),
      stays: find.text('From your lead: Hotel Rajdhani'),
    );
    expect(_key('iec-sent-for-approval-popup'), findsOneWidget);
    expect(sent!.business.text, 'Hotel Rajdhani');
  });

  testWidgets('the registration form says what is wrong where it is', (
    tester,
  ) async {
    await _open(
      tester,
      (_) => IecRegisterSourceScreen(
        today: today,
        lead: IecVisitsMockData.visits.leads.first,
      ),
    );
    const wrongEmail = 'Enter a valid email address.';
    // Not while it is being typed: only once the field is left.
    await _type(tester, 'iec-source-email', 'owner@');
    expect(find.text(wrongEmail), findsNothing);
    await _tap(tester, _key('iec-source-business'));
    expect(find.text(wrongEmail), findsOneWidget);
    // It stays while it is corrected, and goes as soon as it is right.
    await _type(tester, 'iec-source-email', 'owner@sagar');
    expect(find.text(wrongEmail), findsOneWidget);
    await _type(tester, 'iec-source-email', 'owner@sagar.in');
    expect(find.text(wrongEmail), findsNothing);
    await _type(tester, 'iec-source-email', 'owner@sagar.');
    expect(find.text(wrongEmail), findsNothing);
    // A tap elsewhere is enough: the field keeps the keyboard, and Submit
    // would stay grey without a word.
    await _tap(tester, find.text('Register a source').first);
    expect(find.text(wrongEmail), findsOneWidget);
    await _type(tester, 'iec-source-email', 'owner@sagar.in');

    // Two points and a third decimal do not go in at all.
    await _tap(tester, find.text('Per kg'));
    await _type(tester, 'iec-source-rate', '12.5');
    await _type(tester, 'iec-source-rate', '1.2.3');
    expect(find.text('1.2.3'), findsNothing);

    await _tap(tester, find.text('Documents (optional)'));
    await _type(tester, 'iec-source-gstin', '24ABC');
    expect(
      tester.widget<Text>(_key('iec-source-missing')).data,
      contains('GSTIN'),
    );
    await _type(tester, 'iec-source-gstin', '24ABCDE1234F1Z5');
    await _type(tester, 'iec-source-pan', 'ZZZZZ1234F');
    expect(
      tester.widget<Text>(_key('iec-source-missing')).data,
      contains('GSTIN'),
    );
    await _type(tester, 'iec-source-pan', 'ABCDE1234F');
    expect(
      tester.widget<Text>(_key('iec-source-missing')).data,
      isNot(contains('GSTIN')),
    );
  });

  testWidgets('Update follow-up and Reopen', (tester) async {
    final save = _Save();
    IecLead? saved;
    await _open(
      tester,
      (_) => IecLeadDetailScreen(
        lead: IecVisitsMockData.visits.leads.first,
        today: today,
        onSave: (lead) {
          saved = lead;
          return save();
        },
      ),
    );
    await _tap(tester, _key('iec-lead-update'));
    await _tap(tester, _key('iec-answer-agreed'));
    await tester.enterText(find.byType(TextField), 'Starts on Monday.');
    await tester.pumpAndSettle();
    await _failThenSave(
      tester,
      save: save,
      button: _key('iec-follow-up-save'),
      stays: find.text('Starts on Monday.'),
    );
    expect(saved!.visits.first.note, 'Starts on Monday.');
    expect(_key('iec-update-follow-up-screen'), findsNothing);
  });

  testWidgets('a registered lead has nothing left to do', (tester) async {
    final lead = IecVisitsMockData.visits.leads.first;
    await _open(
      tester,
      (_) => IecLeadDetailScreen(
        lead: IecLead(
          id: 'l-1',
          name: lead.name,
          type: lead.type,
          contact: lead.contact,
          mobile: lead.mobile,
          address: lead.address,
          street: lead.street,
          area: lead.area,
          followUpOn: lead.followUpOn,
          visits: lead.visits,
          registered: true,
        ),
        today: today,
      ),
    );
    expect(find.text('Registered as a source'), findsOneWidget);
    for (final key in ['iec-lead-update', 'iec-lead-register']) {
      expect(_key(key), findsNothing, reason: key);
    }
    // Without a pin there is no map to open.
    expect(find.text('View on map'), findsNothing);
  });

  testWidgets('Cancel a pickup: Other needs its words', (tester) async {
    final save = _Save();
    final notes = <String?>[];
    await _open(
      tester,
      (_) => IecCancelPickupScreen(
        source: IecSourceMockData.active('Riverside Cafe'),
        onSubmit: (pickup, reason, note) {
          notes.add(note);
          return save();
        },
      ),
    );
    await _tap(tester, _key('iec-cancel-pickup-0'));
    await _tap(tester, find.text('Other'));
    await _tap(tester, _key('iec-cancel-this-pickup'));
    expect(save.calls, 0);
    expect(find.text('This is required.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Road is closed.');
    await tester.pumpAndSettle();
    expect(find.text('This is required.'), findsNothing);
    await _failThenSave(
      tester,
      save: save,
      button: _key('iec-cancel-this-pickup'),
      stays: find.text('Road is closed.'),
    );
    expect(notes.last, 'Road is closed.');
    expect(_key('iec-pickup-cancelled-popup'), findsOneWidget);
  });

  testWidgets('Approve is sent once, however often it is tapped', (
    tester,
  ) async {
    final save = _Save();
    await _open(
      tester,
      (_) => IecRequestScreen(
        request: IecInboxRequest(
          id: 'r-1',
          kind: IecRequestKind.scheduleChange,
          sourceName: 'Riverside Cafe',
          detail: 'From 5 Jan',
          sentOn: DateTime(2026, 12, 24),
          review: IecRequestReview(
            askedBy: 'Riverside Cafe',
            sentAt: DateTime(2026, 12, 24, 18, 5),
            change: const IecValueChange(
              now: '08:00–10:00',
              askedFor: '10:00–12:00',
              reason: 'Business hours changed',
            ),
          ),
        ),
        onDecide: (_, _) => save(),
      ),
    );
    final approve = _key('iec-request-approve');
    final place = tester.getCenter(approve);
    await _press(tester, place);
    await _press(tester, place);
    expect(save.calls, 1);
    save.fail();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('The phone said no.'), findsOneWidget);
    expect(approve, findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}
