import 'package:eerl_app/core/services/thermal_printer_settings.dart';
import 'package:eerl_app/core/services/thermal_slip_text.dart';
import 'package:eerl_app/features/collection/widgets/table_slip_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the Table style shows the boxed slip picture', (tester) async {
    const slip = ThermalSlipData(
      slipNumber: 'AAN-1',
      dateTime: '05 Oct 2026, 09:25 AM',
      center: 'Adajan',
      agent: 'Amit',
      type: 'D2D',
      paidBy: 'CASH',
      totalAmount: 250,
      items: [
        ThermalSlipItem(
          name: 'Carton',
          unit: 'KG',
          collectedQty: 5,
          verifiedQty: 5,
          rate: 50,
          amount: 250,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: TableSlipPreview(
              slip: slip,
              settings: ThermalPrinterSettings.defaults.copyWith(
                style: ThermalSlipStyle.table,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // The picture is drawn off the frame clock, in real time.
    for (var i = 0; i < 50; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      if (find
          .byKey(const Key('collection-table-slip'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }
    expect(find.byKey(const Key('collection-table-slip')), findsOneWidget);
    expect(find.byKey(const Key('collection-receipt-content')), findsOneWidget);
  });
}
