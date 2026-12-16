import 'package:eerl_app/features/records/model/collection_detail_status.dart';
import 'package:eerl_app/features/records/view/collection_detail_screen.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    CollectionDetailStatus status,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CollectionDetailScreen(status: status),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows title, status, summary, info and items in order', (
    tester,
  ) async {
    await pump(tester, CollectionDetailStatus.approved, const Size(375, 812));

    expect(find.text('Collection Details'), findsOneWidget);
    double top(Finder f) => tester.getTopLeft(f).dy;
    final status = find.byKey(const Key('collection-detail-status'));
    final summary = find.byKey(const Key('collection-detail-summary'));
    expect(top(status), lessThan(top(summary)));
    expect(find.text('Verified & Approved'), findsOneWidget);
    expect(find.text('Total Price'), findsWidgets);
    expect(find.text('₹35,550.00'), findsWidgets);
    expect(find.text('Collection info'), findsOneWidget);
    expect(find.text('Slip number'), findsOneWidget);
    expect(find.text('Payment Type'), findsOneWidget);
  });

  testWidgets('Preview Slip stays on screen without scrolling', (
    tester,
  ) async {
    await pump(tester, CollectionDetailStatus.pending, const Size(375, 667));

    final button = find.byKey(const Key('collection-detail-preview-slip'));
    expect(button, findsOneWidget);
    expect(tester.getBottomLeft(button).dy, lessThanOrEqualTo(667));
  });

  testWidgets('a rejected collection shows the reason in the status card', (
    tester,
  ) async {
    await pump(tester, CollectionDetailStatus.rejected, const Size(375, 812));

    final status = find.byKey(const Key('collection-detail-status'));
    expect(
      find.descendant(of: status, matching: find.text('Reason for Reject')),
      findsOneWidget,
    );
  });

  testWidgets('a draft offers Save and Submit at the bottom', (tester) async {
    await pump(tester, CollectionDetailStatus.draft, const Size(375, 667));

    expect(find.byKey(const Key('collection-detail-status')), findsNothing);
    expect(
      find.byKey(const Key('collection-detail-save-draft')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('collection-detail-submit')), findsOneWidget);
  });

  testWidgets('fits a tablet without layout errors', (tester) async {
    await pump(tester, CollectionDetailStatus.approved, const Size(1180, 820));
    expect(tester.takeException(), isNull);
  });
}
