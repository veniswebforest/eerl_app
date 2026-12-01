import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_pickup_form_widgets.dart';

/// The stop summary keeps a long location label inside the card.
void main() {
  testWidgets('a long location label does not overflow the stop summary', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.all(20),
            child: DriverPickupStopSummary(
              title: 'Shree Ganesh Society Main Gate Pickup Point',
              subtitle: 'Adajan, Surat · Daily · Mixed waste',
              locationLabel: 'સ્થાન મેળ ખાતું નથી — 1.2 km દૂર',
              locationMatched: false,
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(DriverPickupStopSummary), findsOneWidget);
  });
}
