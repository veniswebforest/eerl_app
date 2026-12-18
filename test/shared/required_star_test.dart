import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/features/prices/model/price_ui_models.dart';
import 'package:eerl_app/features/prices/view/ask_price_change_screen.dart';
import 'package:eerl_app/features/transfer_requests/view/supervisor_transfer_reject_screen.dart';
import 'package:eerl_app/features/verification/view/reject_collection_screen.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/app_labeled_dropdown.dart';
import 'package:eerl_app/shared/widgets/app_photo_capture.dart';
import 'package:eerl_app/shared/widgets/app_required_text.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/register_source/view/iec_register_source_screen.dart';
import 'package:iec_executive/features/visits/data/iec_visits_mock_data.dart';
import 'package:iec_executive/features/visits/view/iec_log_visit_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

/// Each starred label on screen with the colour of its star.
Map<String, Color?> starsOn(WidgetTester tester) {
  final stars = <String, Color?>{};
  for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
    final text = rich.text.toPlainText().trimRight();
    if (!text.endsWith('*')) continue;
    Color? color;
    void visit(InlineSpan span, TextStyle inherited) {
      if (span is! TextSpan) return;
      final style = inherited.merge(span.style);
      if (span.text?.contains('*') ?? false) color = style.color;
      for (final child in span.children ?? const <InlineSpan>[]) {
        visit(child, style);
      }
    }

    visit(rich.text, const TextStyle());
    stars[text.substring(0, text.length - 1).trimRight()] = color;
  }
  return stars;
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(375, 4200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shared fields: red star only when required', (tester) async {
    Widget dropdown(String label, {required bool required}) =>
        AppLabeledDropdown(
          label: label,
          hint: 'Select',
          options: const ['A'],
          selectedIndex: -1,
          expanded: false,
          requiredField: required,
          onToggle: () {},
          onSelected: (_) {},
        );
    await _pump(
      tester,
      Scaffold(
        body: Column(
          children: [
            const AppRequiredText('Flagged', required: true),
            const AppRequiredText('Optional text'),
            const DashboardFieldLabel('Name'),
            const DashboardFieldLabel('To', required: false),
            dropdown('Type', required: true),
            dropdown('Role', required: false),
            AppPhotoCapture(
              label: 'Take Photo',
              isRequired: true,
              onCapture: () {},
            ),
          ],
        ),
      ),
    );
    expect(starsOn(tester), {
      'Flagged': AppColors.red600,
      'Name': AppColors.red600,
      'Type': AppColors.red600,
      'Take Photo': AppColors.red600,
    });
  });

  testWidgets('IEC Log a visit: every required field, none optional', (
    tester,
  ) async {
    await _pump(
      tester,
      IecLocalizationScope(
        child: IecLogVisitScreen(data: IecVisitsMockData.visits),
      ),
    );
    final stars = starsOn(tester);
    expect(stars.values.toSet(), {AppColors.red600});
    expect(stars.keys, contains('Use current location'));
    expect(stars.keys, hasLength(6));
    expect(stars.keys.where((label) => label.contains('optional')), isEmpty);

    // The pin has its place once set, so its star goes.
    await tester.tap(find.byKey(const Key('iec-visit-pin')));
    await tester.pumpAndSettle();
    expect(starsOn(tester).keys, isNot(contains('Use current location')));
    expect(starsOn(tester)['Area (from the pin)'], AppColors.red600);
  });

  testWidgets('IEC Register source: location is required', (tester) async {
    await _pump(
      tester,
      IecLocalizationScope(
        child: IecRegisterSourceScreen(
          today: IecVisitsMockData.visits.today,
          lead: IecVisitsMockData.visits.leads.first,
        ),
      ),
    );
    final stars = starsOn(tester);
    expect(stars.values.toSet(), {AppColors.red600});
    expect(stars.keys, contains('Location'));
    expect(stars.keys, isNot(contains('GSTIN')));
  });

  testWidgets('Ask price change: price and reason', (tester) async {
    await _pump(
      tester,
      const AskPriceChangeScreen(requestContext: _priceContext),
    );
    expect(starsOn(tester), {
      'New price per KG': AppColors.red600,
      'Reason': AppColors.red600,
    });
  });

  testWidgets('Reject transfer: remarks are starred only with Other', (
    tester,
  ) async {
    await _pump(
      tester,
      SupervisorTransferRejectScreen(onBack: () {}, onConfirm: (_) async {}),
    );
    expect(starsOn(tester).keys, isNot(contains('Remarks')));
    await tester.tap(
      find.byKey(const ValueKey('supervisor-transfer-reject-reason-3')),
    );
    await tester.pumpAndSettle();
    expect(starsOn(tester)['Remarks'], AppColors.red600);
  });

  testWidgets('Reject collection: the Other box is starred', (tester) async {
    await _pump(
      tester,
      const RejectCollectionScreen(collectionNumber: 'COL-001'),
    );
    expect(starsOn(tester).keys, isNot(contains('Other')));
    await tester.tap(find.text('Other'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('verification-reject-other')), findsOneWidget);
    expect(starsOn(tester)['Other'], AppColors.red600);
  });
}

const _priceContext = PriceRequestContext(
  itemId: 'pet',
  itemName: 'PET Bottles',
  unitCode: 'KG',
  currentRate: 45,
  fromName: 'SMC',
  fromLevel: 'CHANNEL',
);
