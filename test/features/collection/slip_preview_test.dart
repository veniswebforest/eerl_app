import 'package:eerl_app/core/services/thermal_slip_text.dart';
import 'package:eerl_app/features/collection/widgets/slip_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the preview shows the slip lines the printer prints', (
    tester,
  ) async {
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
    final lines = ThermalSlipText.layout(slip, 48);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SlipPreview(lines: lines, columns: 48),
          ),
        ),
      ),
    );
    expect(
      find.byKey(const Key('collection-slip-line')),
      findsNWidgets(lines.length),
    );
    expect(find.text('Collection slip'), findsOneWidget);
    expect(find.textContaining('Rs 250.00'), findsOneWidget);
    expect(find.textContaining('Carton'), findsOneWidget);
  });
}
