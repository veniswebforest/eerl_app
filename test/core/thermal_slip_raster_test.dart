import 'dart:typed_data';

import 'package:eerl_app/core/services/thermal_slip_raster.dart';
import 'package:eerl_app/core/services/thermal_slip_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a picture line becomes a GS v 0 raster of its inked dots', () {
    // 10 dots wide, 2 rows: ink in the first and the last dot of row one.
    final rgba = Uint8List(10 * 2 * 4);
    rgba[3] = 255;
    rgba[(9 * 4) + 3] = 255;
    final out = ThermalSlipRaster.rasterCommand(rgba, 10, 2);
    expect(out.sublist(0, 8), [0x1D, 0x76, 0x30, 0x00, 2, 0, 2, 0]);
    // Row one: bit 7 of byte 0, and bit 6 of byte 1 (dot 9). Row two: blank.
    expect(out.sublist(8), [0x80, 0x40, 0x00, 0x00]);
  });

  testWidgets('a row of cells is drawn as a picture of the full width', (
    tester,
  ) async {
    final lines = ThermalSlipText.layout(
      const ThermalSlipData(
        slipNumber: 'S',
        dateTime: 'D',
        center: 'સેન્ટર',
        agent: 'A',
        type: 'D2D',
        paidBy: 'CASH',
        totalAmount: 1,
        items: [],
      ),
      48,
    );
    final row = lines.firstWhere((l) => l.text.startsWith('Centre'));
    final out = (await tester.runAsync(
      () => ThermalSlipRaster.line(row, 576, 12),
    ))!;
    expect(out.sublist(0, 4), [0x1D, 0x76, 0x30, 0x00]);
    final bytesPerRow = out[4] + out[5] * 256;
    final height = out[6] + out[7] * 256;
    expect(bytesPerRow, 72);
    expect(height, greaterThanOrEqualTo(22));
  });
}
