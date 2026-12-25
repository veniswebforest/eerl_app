import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/inbox/view/iec_inbox_screen.dart';
import 'package:iec_executive/features/request/model/iec_request_outcome.dart';
import 'package:iec_executive/features/request/model/iec_request_review.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

/// The Inbox on the phone's data: every tab lists what it counts, and a
/// decision is saved before the request leaves its list.
IecInboxRequest _request(
  String id,
  IecRequestKind kind, {
  IecInboxStatus status = IecInboxStatus.waiting,
  IecRequestChange? change,
  String? reply,
}) => IecInboxRequest(
  id: id,
  kind: kind,
  sourceName: 'Riverside Cafe',
  detail: 'Detail of $id',
  sentOn: DateTime(2026, 12, 24),
  status: status,
  reply: reply,
  review: IecRequestReview(
    askedBy: 'Riverside Cafe',
    sentAt: DateTime(2026, 12, 24, 18, 5),
    change:
        change ??
        const IecValueChange(
          now: 'Every day except Sun, 08:00–10:00',
          askedFor: 'Every day except Sun, 10:00–12:00',
          reason: 'Business hours changed',
        ),
  ),
);

final _data = IecInboxData(
  toApprove: [_request('r-schedule', IecRequestKind.scheduleChange)],
  complaintList: [
    _request(
      'r-complaint',
      IecRequestKind.complaint,
      change: const IecComplaintChange(
        about: 'Missed pickup',
        details: 'Nobody came on the 23rd.',
        pickup: 'Wed 23 Dec, 08:00–10:00',
        hasPhoto: true,
      ),
    ),
  ],
  doneList: [
    _request(
      'r-done',
      IecRequestKind.pausePickups,
      status: IecInboxStatus.approved,
      reply: 'Noted.',
    ),
  ],
  recommendationList: const [
    IecInboxLead(
      id: 'l-1',
      name: 'Hotel Rajdhani',
      recommendedBy: 'Riverside Cafe',
      contact: 'Suresh',
      phone: '9825000001',
    ),
  ],
  complaints: 1,
  recommendations: 1,
  done: 1,
);

void main() {
  final decided = <(String, IecRequestOutcome, String?)>[];
  IecInboxLead? opened;
  Object? refuse;

  Future<void> pump(WidgetTester tester) async {
    decided.clear();
    opened = null;
    refuse = null;
    tester.view.physicalSize = const Size(375, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: IecLocalizationScope(
          child: IecInboxScreen(
            data: _data,
            onDecide: (request, outcome, reply) async {
              final error = refuse;
              if (error != null) throw error;
              decided.add((request.id!, outcome, reply));
            },
            onOpenLead: (lead) => opened = lead,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String key) async {
    // The tabs are a sideways row: the later ones start off the screen.
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Future<void> settleToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  }

  testWidgets('Complaints lists the complaint; Answer needs a reply and is '
      'saved before the toast', (tester) async {
    await pump(tester);
    await tap(tester, 'iec-inbox-tab-complaints');
    expect(find.text('Complaint'), findsOneWidget);

    await tap(tester, 'iec-inbox-request-r-complaint');
    expect(find.text('Missed pickup'), findsOneWidget);
    expect(find.text('Nobody came on the 23rd.'), findsOneWidget);
    expect(find.text('Wed 23 Dec, 08:00–10:00'), findsOneWidget);
    // A complaint is answered: no Approve, no Decline.
    expect(find.byKey(const Key('iec-request-approve')), findsNothing);
    expect(find.byKey(const Key('iec-request-decline')), findsNothing);

    await tap(tester, 'iec-request-answer');
    await tester.enterText(
      find.byKey(const Key('iec-decline-reply')),
      'Sorry, the van was in the garage.',
    );
    await tester.pumpAndSettle();
    await tap(tester, 'iec-decline-and-reply');

    expect(decided, [
      (
        'r-complaint',
        IecRequestOutcome.answered,
        'Sorry, the van was in the garage.',
      ),
    ]);
    expect(find.text('Complaint Answered!'), findsOneWidget);
    // Back on the Inbox, and it left its list.
    expect(
      find.byKey(const Key('iec-inbox-request-r-complaint')),
      findsNothing,
    );
    await settleToast(tester);
  });

  testWidgets('Approve is saved before Request approved shows', (tester) async {
    await pump(tester);
    await tap(tester, 'iec-inbox-request-r-schedule');
    await tap(tester, 'iec-request-approve');

    expect(decided, [('r-schedule', IecRequestOutcome.approved, null)]);
    expect(find.text('Request approved'), findsOneWidget);
  });

  testWidgets('a decision that cannot be saved says why and keeps the '
      'request open', (tester) async {
    await pump(tester);
    refuse = const LocalWriteValidationException(
      'This request is already decided. Sync to see it.',
    );
    await tap(tester, 'iec-inbox-request-r-schedule');
    await tap(tester, 'iec-request-approve');

    expect(find.text('Request approved'), findsNothing);
    expect(find.text('Decision Not Saved'), findsOneWidget);
    expect(
      find.text('This request is already decided. Sync to see it.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('iec-request-approve')), findsOneWidget);
    await settleToast(tester);
  });

  testWidgets('Done shows what was decided, with the reply and no buttons', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, 'iec-inbox-tab-done');
    expect(find.text('Approved'), findsOneWidget);

    await tap(tester, 'iec-inbox-request-r-done');
    expect(find.text('Noted.'), findsOneWidget);
    expect(find.byKey(const Key('iec-request-approve')), findsNothing);
    expect(find.byKey(const Key('iec-request-answer')), findsNothing);
  });

  testWidgets('Recommendations opens the lead; Escalations is empty', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, 'iec-inbox-tab-recommendations');
    expect(find.text('Hotel Rajdhani'), findsOneWidget);
    expect(find.text('Recommended by Riverside Cafe'), findsOneWidget);
    await tap(tester, 'iec-inbox-lead-l-1');
    expect(opened?.id, 'l-1');

    await tap(tester, 'iec-inbox-tab-escalations');
    expect(find.text('Nothing here'), findsOneWidget);
  });
}
