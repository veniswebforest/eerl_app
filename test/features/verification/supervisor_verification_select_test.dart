import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/verification/view/reject_collection_screen.dart';
import 'package:eerl_app/features/verification/view/supervisor_verification_screen.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Supervisor, SUP-M02 (the docs of 18 Dec 2026; the user's request of
/// 30 Dec): Select, Select all, then Approve or Reject the ticked ones.
/// Each waiting collection had to be opened, approved and closed.
void main() {
  CollectionModel slip(String id, {bool weightGap = false}) => CollectionModel(
    id: id,
    slipNumber: 'TST-261230-01-$id',
    centerId: 'center-1',
    centerName: 'Webforest Test Centre · do not use',
    agentId: 'agent-1',
    agentName: 'Agent One',
    channel: 'D2D',
    status: 'SUBMITTED',
    handoverPhotoUrls: const [],
    collectedAt: '2026-12-30T05:00:00.000Z',
    updatedAt: '2026-12-30T05:00:00.000Z',
    syncState: 'synced',
    totalKg: 12,
    weightGap: weightGap,
  );

  late List<String> approved;
  late List<String> rejected;
  late String? rejectedReason;
  late String? askedFor;

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
  }) async {
    approved = [];
    rejected = [];
    rejectedReason = null;
    askedFor = null;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SupervisorVerificationScreen(
            loadCollections: () async => [
              slip('001'),
              slip('002'),
              slip('003', weightGap: true),
            ],
            approveCollections: (ids) async {
              approved = ids;
              return ids.length;
            },
            rejectCollections: (ids, reason, {remarks}) async {
              rejected = ids;
              rejectedReason = reason;
              return ids.length;
            },
            askRejection: (_, label) async {
              askedFor = label;
              return const CollectionRejectionDecision(
                reason: 'Weight Mismatch',
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final select = find.byKey(const Key('verification-select'));
  final selectAll = find.byKey(const Key('verification-select-all'));
  final approve = find.byKey(const Key('verification-approve-selected'));
  final reject = find.byKey(const Key('verification-reject-selected'));
  Finder tick(String id, {bool on = false}) =>
      find.byKey(Key('verification-tick-$id${on ? '-on' : ''}'));

  /// Lets the toast bar leave before the test ends.
  Future<void> settleToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  testWidgets('Select shows ticks; nothing ticked: the buttons are off', (
    tester,
  ) async {
    await pump(tester);
    expect(approve, findsNothing);

    await tester.tap(select);
    await tester.pumpAndSettle();

    expect(tick('001'), findsOneWidget);
    expect(find.text('0 selected'), findsOneWidget);
    expect(find.text('Approve (0)'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(approve).onPressed, isNull);
    expect(tester.widget<OutlinedButton>(reject).onPressed, isNull);

    // Cancel puts the list back.
    await tester.tap(find.byKey(const Key('verification-select-cancel')));
    await tester.pumpAndSettle();
    expect(approve, findsNothing);
    expect(select, findsOneWidget);
  });

  testWidgets('Select all leaves out one with a weight gap, and Approve '
      'sends the ticked ones after a question', (tester) async {
    await pump(tester);
    await tester.tap(select);
    await tester.pumpAndSettle();
    await tester.tap(selectAll);
    await tester.pumpAndSettle();

    expect(tick('001', on: true), findsOneWidget);
    expect(tick('002', on: true), findsOneWidget);
    expect(tick('003', on: true), findsNothing);
    expect(find.text('2 selected'), findsOneWidget);
    expect(
      find.byKey(const Key('verification-select-left-out')),
      findsOneWidget,
    );

    await tester.tap(approve);
    await tester.pumpAndSettle();
    expect(find.text('Approve 2 collections?'), findsOneWidget);
    expect(approved, isEmpty);

    // The dialog's own button, not the one under it.
    await tester.tap(find.text('Approve (2)').last);
    await tester.pumpAndSettle();

    expect(approved, ['001', '002']);
    expect(
      find.byKey(const Key('collections-approved-notification')),
      findsOneWidget,
    );
    expect(find.text('2 collections approved.'), findsOneWidget);
    // Ticking is over.
    expect(approve, findsNothing);
    await settleToast(tester);
  });

  testWidgets('a marked one can still be ticked by hand', (tester) async {
    await pump(tester);
    await tester.tap(select);
    await tester.pumpAndSettle();
    // Up from under the two buttons, as the list's own room allows.
    await tester.drag(find.byKey(const ValueKey('002')), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(tick('003'));
    await tester.pumpAndSettle();

    expect(tick('003', on: true), findsOneWidget);
    expect(find.text('1 selected'), findsOneWidget);
  });

  testWidgets('a long press starts ticking with that collection; Reject '
      'asks the reasons once and sends them for each', (tester) async {
    await pump(tester);
    await tester.longPress(find.byKey(const ValueKey('001')));
    await tester.pumpAndSettle();
    expect(tick('001', on: true), findsOneWidget);

    await tester.tap(tick('002'));
    await tester.pumpAndSettle();
    expect(find.text('Reject (2)'), findsOneWidget);

    await tester.tap(reject);
    await tester.pumpAndSettle();

    expect(askedFor, '2 selected');
    expect(rejected, ['001', '002']);
    expect(rejectedReason, 'Weight Mismatch');
    expect(
      find.byKey(const Key('collections-rejected-notification')),
      findsOneWidget,
    );
    await settleToast(tester);
  });

  for (final size in const [Size(320, 640), Size(390, 844), Size(1024, 768)]) {
    for (final locale in const [Locale('en'), Locale('gu'), Locale('hi')]) {
      testWidgets('ticking fits at ${size.width.toInt()} wide in '
          '${locale.languageCode}', (tester) async {
        await pump(tester, size: size, locale: locale);
        await tester.tap(select);
        await tester.pumpAndSettle();
        await tester.tap(selectAll);
        await tester.pumpAndSettle();
        expect(approve, findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
