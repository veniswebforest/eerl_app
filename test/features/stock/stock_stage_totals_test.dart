import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/stock/model/stock_totals.dart';
import 'package:eerl_app/features/stock/widgets/stock_stage_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

StockModel _row(String id, double qty, String? unit) => StockModel(
  id: id,
  centerId: 'c1',
  itemId: id,
  stage: 'RM',
  qty: qty,
  unitCode: unit,
);

void main() {
  test('KG and PCS are totalled apart, KG first', () {
    final rows = [
      _row('a', 40, 'PCS'),
      _row('b', 480, 'KG'),
      _row('c', 500.5, 'kg'),
      _row('d', 2000, null),
    ];

    expect(StockTotals.perUnit(rows), [
      (quantity: '2,980.50', unit: 'KG'),
      (quantity: '40.00', unit: 'PCS'),
    ]);
    expect(StockTotals.label(rows), '2,980.50 KG · 40.00 PCS');
  });

  test('only pieces: no KG figure', () {
    expect(StockTotals.label([_row('a', 12, 'PCS')]), '12.00 PCS');
  });

  test('an empty stage reads zero KG', () {
    expect(StockTotals.label(const []), '0.00 KG');
  });

  for (final width in [320.0, 390.0, 1024.0]) {
    testWidgets('the stage card shows both units at $width wide', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: StockStageCard(
                code: 'RM',
                description: 'Raw Material',
                totals: StockTotals.perUnit([
                  _row('a', 123456.75, 'KG'),
                  _row('b', 12340, 'PCS'),
                ]),
                itemCount: '2',
                icon: 'assets/icons/stock_stage_rm.svg',
                foreground: Colors.purple,
                iconBackground: Colors.white,
                onTap: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        find.textContaining(
          '123,456.75 KG · 12,340.00 PCS (2 items)',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
