import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/transfer_requests/view/create_transfer_request_screen.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _stocks = [
  StockModel(
    id: 's1',
    centerId: 'c',
    itemId: 'pet',
    stage: 'RAW',
    qty: 245.5,
    name: 'PET Bottles',
    unitCode: 'KG',
    localName: 'Clear PET',
  ),
  StockModel(
    id: 's2',
    centerId: 'c',
    itemId: 'hdpe',
    stage: 'RAW',
    qty: 120,
    name: 'HDPE',
    unitCode: 'KG',
  ),
];

Future<void> _pump(
  WidgetTester tester, {
  List<StockModel> stocks = _stocks,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CreateTransferRequestScreen(stockLoader: () async => stocks),
    ),
  );
  await tester.pumpAndSettle();
}

bool _continueEnabled(WidgetTester tester) => tester
    .widget<FilledButton>(find.byKey(const Key('transfer-continue')))
    .enabled;

void main() {
  testWidgets('pick a material, enter how much, then Continue', (tester) async {
    await _pump(tester);

    expect(find.text('Select Items to Transfer'), findsOneWidget);
    expect(find.text('Stock in Hand 245.50 KG'), findsOneWidget);
    // Two materials: no search box needed.
    expect(find.byKey(const Key('create-transfer-search')), findsNothing);
    expect(_continueEnabled(tester), isFalse);

    await tester.tap(find.text('Clear PET'));
    await tester.pumpAndSettle();
    final kg = find.byKey(const Key('transfer-item-kg-pet'));
    expect(kg, findsOneWidget);

    // More than in stock: an error and no Continue.
    await tester.enterText(kg, '300');
    await tester.pump();
    expect(find.text('Cannot enter more than available stock'), findsOneWidget);
    expect(_continueEnabled(tester), isFalse);

    // Tapping into the field keeps the material picked.
    await tester.tap(kg);
    await tester.enterText(kg, '100');
    await tester.pump();
    expect(kg, findsOneWidget);
    expect(_continueEnabled(tester), isTrue);

    // Another material replaces the first: one material per request.
    await tester.tap(find.text('HDPE'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('transfer-item-kg-pet')), findsNothing);
    expect(find.byKey(const Key('transfer-item-kg-hdpe')), findsOneWidget);
  });

  testWidgets('a long list gets a search box', (tester) async {
    await _pump(
      tester,
      stocks: [
        for (final name in ['PET', 'HDPE', 'PP', 'Cardboard'])
          StockModel(
            id: name,
            centerId: 'c',
            itemId: name,
            stage: 'RAW',
            qty: 10,
            name: name,
          ),
      ],
    );

    await tester.enterText(
      find.byKey(const Key('create-transfer-search')),
      'card',
    );
    await tester.pump();
    expect(
      find.byKey(const Key('transfer-material-Cardboard')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('transfer-material-PET')), findsNothing);
  });

  for (final size in [const Size(320, 568), const Size(1024, 768)]) {
    testWidgets('no overflow at ${size.width.toInt()} px', (tester) async {
      await _pump(tester, size: size);
      await tester.tap(find.text('Clear PET'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
