import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/verification/view/supervisor_verification_screen.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('supervisor collection filter opens date options', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SupervisorVerificationScreen()),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('verification-date-filter')));
    await tester.pumpAndSettle();

    expect(find.text('Filter By Date'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Last 7 days'), findsOneWidget);

    await tester.tap(find.byKey(const Key('verification-date-lastSevenDays')));
    await tester.pumpAndSettle();

    expect(find.text('Filter By Date'), findsNothing);
  });

  // QA report, App 6 (29 Dec 2026): Verify opened on Today, so a slip from
  // an earlier day was hidden, and one older than 7 days could not be found.
  testWidgets('a waiting slip from weeks ago is listed without choosing a '
      'date', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final old = DateTime.now().toUtc().subtract(const Duration(days: 40));

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SupervisorVerificationScreen(
            loadCollections: () async => [
              CollectionModel(
                id: 'col-old',
                slipNumber: 'TST-261120-05-001',
                centerId: 'center-1',
                agentId: 'agent-1',
                agentName: 'Agent One',
                channel: 'D2D',
                status: 'SUBMITTED',
                handoverPhotoUrls: const [],
                collectedAt: old.toIso8601String(),
                updatedAt: old.toIso8601String(),
                syncState: 'synced',
                totalKg: 12,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('TST-261120-05-001'), findsOneWidget);

    // The date filter still narrows it down, and "All" is one of its choices.
    await tester.tap(find.byKey(const Key('verification-date-filter')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('verification-date-all')), findsOneWidget);
    await tester.tap(find.byKey(const Key('verification-date-today')));
    await tester.pumpAndSettle();
    expect(find.textContaining('TST-261120-05-001'), findsNothing);
  });
}
