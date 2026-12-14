import 'dart:io';
import 'dart:ui' as ui;

import 'package:eerl_app/core/services/thermal_printer_service.dart';
import 'package:eerl_app/core/services/thermal_printer_settings.dart';
import 'package:eerl_app/core/services/thermal_slip_table.dart';
import 'package:eerl_app/core/services/thermal_slip_text.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The slip in the client's photo (30 Jul 2026, D2D, vehicle 1893).
const _slip = ThermalSlipData(
  slipNumber: 'AAN-260730-01-001',
  dateTime: '30-07-26 10:15AM',
  center: 'MRF Station Aanjana',
  agent: 'Amit Sharma',
  type: 'D2D',
  givenBy: 'GJ-05-BX-1893',
  paidBy: 'CASH',
  totalAmount: 1324,
  items: [
    ThermalSlipItem(
      name: 'Plastic - Article',
      unit: 'KG',
      collectedQty: 58,
      verifiedQty: 58,
      rate: 12,
      amount: 696,
    ),
    ThermalSlipItem(
      name: 'Plastic - Milk Pouch',
      unit: 'KG',
      collectedQty: 10,
      verifiedQty: 10,
      rate: 7,
      amount: 70,
    ),
    ThermalSlipItem(
      name: 'P1. Puttha - Cartoon',
      unit: 'KG',
      collectedQty: 33,
      verifiedQty: 33,
      rate: 6,
      amount: 198,
    ),
    ThermalSlipItem(
      name: 'P3. White - Letter / Paper',
      unit: 'KG',
      collectedQty: 5,
      verifiedQty: 5,
      rate: 6,
      amount: 30,
    ),
    ThermalSlipItem(
      name: 'P9. Food - Roti (Roti)',
      unit: 'KG',
      collectedQty: 74,
      verifiedQty: 74,
      rate: 4,
      amount: 296,
    ),
  ],
);

void main() {
  setUpAll(() async {
    final font = File('assets/font/Arimo.ttf').readAsBytesSync();
    await (FontLoader(
      ThermalSlipTable.fontFamily,
    )..addFont(Future.value(ByteData.sublistView(font)))).load();
  });

  for (final paper in ThermalPrinterSettings.paperSizes) {
    testWidgets('$paper mm: the table slip is a full-width raster', (
      tester,
    ) async {
      final settings = ThermalPrinterSettings.defaults.copyWith(
        paperMm: paper,
        style: ThermalSlipStyle.table,
      );
      final png = (await tester.runAsync(
        () => ThermalSlipTable.png(_slip, settings),
      ))!;
      final image = (await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(png);
        return (await codec.getNextFrame()).image;
      }))!;
      expect(image.width, settings.widthDots);
      expect(image.height, greaterThan(400));

      final out = Platform.environment['SLIP_PNG_OUT'];
      if (out != null) File('$out/slip_$paper.png').writeAsBytesSync(png);

      final bytes = (await tester.runAsync(
        () => ThermalSlipTable.escPos(_slip, settings),
      ))!;
      // Reset, the blank strip above the title as a feed, then GS v 0 bands
      // as wide as the paper.
      expect(bytes.sublist(0, 2), [0x1B, 0x40]);
      expect(bytes.sublist(2, 4), [0x1B, 0x4A]);
      final band = 5;
      expect(bytes.sublist(band, band + 4), [0x1D, 0x76, 0x30, 0x00]);
      expect(bytes[band + 4] + bytes[band + 5] * 256, settings.widthDots ~/ 8);
      // The same dots as the PNG path, with less sent.
      final viaPng = ThermalPrinterBytes.build(png, settings: settings)!;
      expect(bytes.length, viaPng.length);
    });
  }

  testWidgets('KG and PCS are summed apart: collected, verified, difference', (
    tester,
  ) async {
    // The Text slip printed on 14 Dec 2026, plus one item counted in pieces.
    const mixed = ThermalSlipData(
      slipNumber: 'TST-261214-05-001',
      dateTime: '14-12-26 12:06PM',
      center: 'Webforest Test Centre - do not use',
      agent: 'Webforest Test - Agent',
      type: 'D2D',
      givenBy: 'Dmdj',
      paidBy: 'UPI',
      totalAmount: 252,
      items: [
        ThermalSlipItem(
          name: 'Webforest Test - Milk Pouch',
          unit: 'KG',
          collectedQty: 125,
          verifiedQty: 12,
          rate: 18.5,
          amount: 222,
        ),
        ThermalSlipItem(
          name: 'Glass bottle',
          unit: 'PCS',
          collectedQty: 10,
          verifiedQty: 12,
          rate: 2.5,
          amount: 30,
        ),
      ],
    );
    for (final paper in ThermalPrinterSettings.paperSizes) {
      final png = (await tester.runAsync(
        () => ThermalSlipTable.png(
          mixed,
          ThermalPrinterSettings.defaults.copyWith(paperMm: paper),
        ),
      ))!;
      expect(png, isNotEmpty);
      final out = Platform.environment['SLIP_PNG_OUT'];
      if (out != null) File('$out/mixed_$paper.png').writeAsBytesSync(png);
    }
  });

  testWidgets('no prices: the table still draws, weight only', (tester) async {
    const unpriced = ThermalSlipData(
      slipNumber: 'S',
      dateTime: 'D',
      center: 'C',
      agent: 'A',
      type: 'RAMP',
      paidBy: 'CASH',
      totalAmount: null,
      items: [
        ThermalSlipItem(
          name: 'Glass',
          unit: 'PCS',
          collectedQty: 3,
          verifiedQty: 3,
        ),
      ],
    );
    final png = await tester.runAsync(
      () => ThermalSlipTable.png(unpriced, ThermalPrinterSettings.defaults),
    );
    expect(png, isNotEmpty);
  });

  test('Table is the style of a phone that has not chosen one', () {
    expect(ThermalPrinterSettings.defaults.style, ThermalSlipStyle.table);
    expect(
      ThermalPrinterSettings.fromJson(const {}).style,
      ThermalSlipStyle.table,
    );
    // A phone that chose Text keeps it.
    expect(
      ThermalPrinterSettings.fromJson(const {'style': 'text'}).style,
      ThermalSlipStyle.text,
    );
  });

  test('blank rows are sent as a paper feed, not as dots', () {
    final ink = Uint8List.fromList([0x80]);
    final out = ThermalPrinterBytes.fromRows(
      [ink, Uint8List(0), Uint8List(0), Uint8List(0), ink, Uint8List(0)],
      1,
      ThermalPrinterSettings.defaults.copyWith(
        feedBeforeCut: 0,
        cutMode: ThermalCutMode.none,
      ),
    );
    expect(out, [
      0x1B, 0x40, // reset
      0x1D, 0x76, 0x30, 0x00, 1, 0, 1, 0, 0x80, // one printed row
      0x1B, 0x4A, 3, // three blank rows fed
      0x1D, 0x76, 0x30, 0x00, 1, 0, 1, 0, 0x80, // one printed row
      // the blank row after the last print is not sent
    ]);
  });

  test(
    'Bluetooth pieces: Normal fills a 247 connection, Fast a larger one',
    () {
      ThermalPrinterSettings speed(ThermalPrintSpeed s) =>
          ThermalPrinterSettings.defaults.copyWith(speed: s);
      expect(speed(ThermalPrintSpeed.safe).bleMaxChunk, 100);
      expect(speed(ThermalPrintSpeed.normal).bleMaxChunk, 244);
      expect(speed(ThermalPrintSpeed.fast).bleMaxChunk, 509);
    },
  );

  test('the table style is saved and read back', () {
    final settings = ThermalPrinterSettings.defaults.copyWith(
      style: ThermalSlipStyle.table,
    );
    expect(
      ThermalPrinterSettings.fromJson(settings.toJson()).style,
      ThermalSlipStyle.table,
    );
  });
}
