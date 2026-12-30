import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/records/widgets/collection_draft_card.dart';
import 'package:eerl_app/features/records/widgets/collection_history_card.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Seen on the phone, 30 Dec 2026: the history card cut the slip number
/// (`TST-261230-0…`), so the slips of one day looked the same, and a D2D
/// draft showed its vehicle number beside a person icon.
void main() {
  CollectionModel model({String? vehicle, String? giver}) => CollectionModel(
    id: 'col-1',
    slipNumber: 'TST-261230-05-007',
    centerId: 'center-1',
    agentId: 'agent-1',
    agentName: 'Agent One',
    channel: 'D2D',
    status: 'SUBMITTED',
    handoverPhotoUrls: const [],
    updatedAt: '2026-12-30T06:00:00Z',
    syncState: 'synced',
    totalKg: 1265.50,
    totalPcs: 122,
    vehiclePlateNumber: vehicle,
    givenByName: giver,
  );

  Future<void> pump(WidgetTester tester, Widget child, double width) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Padding(padding: const EdgeInsets.all(20), child: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final width in [320.0, 390.0, 1024.0]) {
    testWidgets('history card shows the whole slip number at $width wide', (
      tester,
    ) async {
      await pump(
        tester,
        CollectionHistoryCard(item: model(), statusLabel: 'Pending'),
        width,
      );
      final slip = find.text('TST-261230-05-007');
      expect(slip, findsOneWidget);
      // Shrunk to fit when the row is narrow, never ended with "…".
      expect(
        find.ancestor(of: slip, matching: find.byType(FittedBox)),
        findsOneWidget,
      );
      expect(tester.widget<Text>(slip).overflow, isNull);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a draft with a vehicle number shows a vehicle icon', (
    tester,
  ) async {
    await pump(
      tester,
      CollectionDraftCard(
        item: model(vehicle: 'GJ-00-TS-0001'),
        pendingLabel: 'Pending Submission',
        continueLabel: 'Continue',
        onContinue: () {},
        onDiscard: () {},
      ),
      390,
    );
    final icon = find.byKey(const Key('collection-draft-giver-icon'));
    expect(tester.widget<Icon>(icon).icon, Icons.local_shipping_outlined);
  });

  testWidgets('a draft with only a name keeps the person icon', (tester) async {
    await pump(
      tester,
      CollectionDraftCard(
        item: model(giver: 'Ramesh'),
        pendingLabel: 'Pending Submission',
        continueLabel: 'Continue',
        onContinue: () {},
        onDiscard: () {},
      ),
      390,
    );
    final icon = find.byKey(const Key('collection-draft-giver-icon'));
    expect(tester.widget<Icon>(icon).icon, Icons.person_outline_rounded);
  });
}
