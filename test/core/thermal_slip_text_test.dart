import 'dart:typed_data';
import 'dart:convert';

import 'package:eerl_app/core/services/thermal_printer_settings.dart';
import 'package:eerl_app/core/services/thermal_slip_text.dart';
import 'package:flutter_test/flutter_test.dart';

const slip = ThermalSlipData(
  slipNumber: 'AAN-261005-07-012',
  dateTime: '05 Oct 2026, 09:25 AM',
  center: 'Adajan Central Centre',
  agent: 'Amit Sharma',
  type: 'RAMP',
  givenBy: 'Suresh Bhai',
  paidBy: 'CASH',
  totalAmount: 1145.7,
  items: [
    ThermalSlipItem(
      name: 'PET Bottles Clear Large',
      standardName: 'PET Clear',
      unit: 'KG',
      collectedQty: 12.5,
      verifiedQty: 12,
      rate: 25,
      amount: 300,
    ),
    ThermalSlipItem(
      name: 'Carton',
      unit: 'KG',
      collectedQty: 40,
      verifiedQty: 40,
      rate: 21.14,
      amount: 845.7,
    ),
    ThermalSlipItem(
      name: 'Bottle Caps',
      unit: 'PCS',
      collectedQty: 100,
      verifiedQty: 100,
    ),
  ],
);

String sheet(List<ThermalSlipLine> lines) =>
    lines.map((l) => l.text).join('\n');

void main() {
  // QA report, App 20 and App 33 (29 Dec 2026).
  group('what the slip says', () {
    const mrf = ThermalSlipData(
      slipNumber: 'AAN-261229-07-003',
      dateTime: '29-12-26 10:05AM',
      center: 'Adajan Central Centre',
      agent: 'Amit Sharma',
      type: 'MRF',
      supervisor: 'Jayesh',
      labour: 'Dinesh',
      paidBy: '',
      totalAmount: null,
      items: [
        ThermalSlipItem(
          name: 'Carton',
          unit: 'KG',
          collectedQty: 10.255,
          verifiedQty: 10.255,
          rate: 95,
          amount: 974.23,
        ),
      ],
    );

    test('no payment taken: the slip has no "Payment by" line', () {
      final text = sheet(ThermalSlipText.layout(mrf, 48));
      expect(text, isNot(contains('Payment by')));
      expect(text, contains('Supervisor Jayesh'));
      expect(text, contains('Labour     Dinesh'));
      // A slip that took cash still says so.
      expect(sheet(ThermalSlipText.layout(slip, 48)), contains('Payment by'));
    });

    test('a weight keeps its third decimal, so weight x rate can be '
        'checked', () {
      final text = sheet(ThermalSlipText.layout(mrf, 48));
      expect(text, contains('10.255 KG'));
      expect(text, isNot(contains('10.26 KG')));
      expect(ThermalSlipText.number(12.5), '12.50');
      expect(ThermalSlipText.number(12), '12');
    });
  });

  group('slip layout', () {
    test('80 mm: the title, details, items, summary and total', () {
      final lines = ThermalSlipText.layout(slip, 48);
      expect(lines.every((line) => line.text.length <= 48), isTrue);
      final text = sheet(lines);
      for (final row in [
        'EERL',
        'Slip no                        AAN-261005-07-012',
        'Collection details',
        'Date      05 Oct 2026, 09:25 AM',
        'Centre    Adajan Central Centre',
        'Agent     Amit Sharma',
        'Type      RAMP',
        'Given by  Suresh Bhai',
        'Items (3)',
        'Item                        Qty   Rate    Amount',
        'Large (PET Clear)         12 KG  25.00    300.00',
        'Carton                    40 KG  21.14    845.70',
        'Bottle Caps             100 PCS      -         -',
        'Quantity summary',
        'Total weight (KG)        Total pieces (PCS)',
        'Collected      52.50 KG  Collected       100 PCS',
        'Verified          52 KG  Verified        100 PCS',
        'Difference     -0.50 KG  Difference        0 PCS',
        'Payment by                                  CASH',
        'TOTAL                                Rs 1,145.70',
        'Collected by: Amit Sharma',
        'System generated slip',
      ]) {
        expect(text, contains(row));
      }
      expect(text, contains('=' * 48));
      expect(text, isNot(contains('|')));
      // A long name wraps, with its numbers on the last line; the name
      // shows once.
      expect(text, contains('PET Bottles Clear\nLarge (PET Clear)'));
      expect('Carton'.allMatches(text).length, 1);
      expect('PET Clear'.allMatches(text).length, 1);
    });

    test('bold: the headings, the difference and the total only', () {
      final lines = ThermalSlipText.layout(slip, 48);
      bool boldOf(String start) =>
          lines.firstWhere((l) => l.text.startsWith(start)).bold;
      for (final heading in [
        'Collection slip',
        'Collection details',
        'Items (3)',
        'Item  ',
        'Quantity summary',
        'Total weight',
        'Difference',
        'TOTAL',
        'Thank you',
      ]) {
        expect(boldOf(heading), isTrue, reason: heading);
      }
      for (final plain in ['Date', 'Centre', 'Agent', 'Carton', 'Verified']) {
        expect(boldOf(plain), isFalse, reason: plain);
      }
    });

    test('a standard name equal to the item name is not repeated', () {
      const same = ThermalSlipData(
        slipNumber: 'S',
        dateTime: 'D',
        center: 'C',
        agent: 'A',
        type: 'D2D',
        paidBy: 'CASH',
        totalAmount: 5,
        items: [
          ThermalSlipItem(
            name: 'Carton',
            standardName: ' carton ',
            unit: 'KG',
            collectedQty: 1,
            verifiedQty: 1,
            rate: 5,
            amount: 5,
          ),
        ],
      );
      expect(
        'arton'.allMatches(sheet(ThermalSlipText.layout(same, 48))).length,
        1,
      );
    });

    test('58 mm: the name, then quantity x rate and the amount', () {
      final text = sheet(ThermalSlipText.layout(slip, 32));
      expect(text, contains('Item / Qty x Rate         Amount'));
      expect(text, contains('  12 KG x 25.00           300.00'));
      expect(text, contains('  100 PCS x -                  -'));
      expect(text, contains('TOTAL                Rs 1,145.70'));
      // Each unit has its own block when they do not fit side by side.
      expect(text, contains('Total weight (KG)\nCollected'));
    });

    test('table rows carry their cells for a picture', () {
      final lines = ThermalSlipText.layout(slip, 48);
      final item = lines.firstWhere((l) => l.text.startsWith('Carton'));
      expect(item.cells!.map((c) => c.text), [
        'Carton',
        '40 KG',
        '21.14',
        '845.70',
      ]);
      for (final cell in item.cells!.skip(1)) {
        final shown = item.text.substring(cell.start, cell.start + cell.width);
        expect(shown.trim(), cell.text);
      }
    });

    test('long names wrap and long values never pass the paper', () {
      const long = ThermalSlipData(
        slipNumber: 'S',
        dateTime: 'D',
        center: 'A very long centre name that needs more than one line to fit',
        agent: 'Agent',
        type: 'D2D',
        paidBy: 'UPI',
        totalAmount: null,
        items: [
          ThermalSlipItem(
            name: 'Supercalifragilisticexpialidocious plastic material',
            unit: 'KG',
            collectedQty: 1,
            verifiedQty: 1,
            rate: 1000000,
            amount: 1000000,
          ),
        ],
      );
      for (final columns in [32, 48]) {
        final lines = ThermalSlipText.layout(long, columns);
        expect(lines.every((l) => l.text.length <= columns), isTrue);
        expect(sheet(lines), contains('TOTAL'));
        expect(sheet(lines), contains('-'));
      }
    });

    test('only plain English text goes as text', () {
      expect(ThermalSlipText.canPrintAsText(slip), isTrue);
      const gujarati = ThermalSlipData(
        slipNumber: 'S',
        dateTime: 'D',
        center: 'સેન્ટર',
        agent: 'A',
        type: 'T',
        paidBy: 'CASH',
        totalAmount: 1,
        items: [],
      );
      expect(ThermalSlipText.canPrintAsText(gujarati), isFalse);
    });
  });

  group('slip bytes', () {
    test('reset, the text, a feed and the chosen cut', () {
      final out = ThermalSlipText.build(
        slip,
        settings: const ThermalPrinterSettings(paperMm: 58),
      );
      expect(out.take(2), [0x1B, 0x40]);
      final text = latin1.decode(
        out.where((b) => b >= 0x20 && b < 0x7F || b == 0x0A).toList(),
      );
      expect(text, contains('Collection slip'));
      expect(text, contains('Rs 1,145.70'));
      expect(out.sublist(out.length - 6), [0x1B, 0x64, 4, 0x1D, 0x56, 0x01]);
    });

    test('80 mm, full cut and no cutter', () {
      final full = ThermalSlipText.build(
        slip,
        settings: const ThermalPrinterSettings(
          paperMm: 80,
          cutMode: ThermalCutMode.full,
          feedBeforeCut: 6,
        ),
      );
      expect(full.sublist(full.length - 6), [0x1B, 0x64, 6, 0x1D, 0x56, 0x00]);
      final none = ThermalSlipText.build(
        slip,
        settings: const ThermalPrinterSettings(cutMode: ThermalCutMode.none),
      );
      expect(none.sublist(none.length - 3), [0x1B, 0x64, 4]);
    });

    test('a slip is tiny next to a picture of it', () {
      expect(ThermalSlipText.build(slip).length, lessThan(2500));
    });
  });

  group('marks and other scripts', () {
    const marked = ThermalSlipData(
      slipNumber: 'S1',
      dateTime: '05 Oct 2026, 09:25 AM',
      center: 'Webforest Test Centre · do not use',
      agent: 'Webforest Test · Agent',
      type: 'D2D',
      paidBy: 'CASH',
      totalAmount: 10,
      items: [
        ThermalSlipItem(
          name: 'Café – Plastic ‘A’',
          unit: 'KG',
          collectedQty: 1,
          verifiedQty: 1,
          rate: 10,
          amount: 10,
        ),
      ],
    );

    test('a middle dot or dash prints as a plain mark, so it stays text', () {
      expect(ThermalSlipText.plain('Test · Agent'), 'Test - Agent');
      expect(ThermalSlipText.canPrintAsText(marked), isTrue);
      final text = sheet(ThermalSlipText.layout(marked, 48));
      expect(text, contains('Webforest Test - Agent'));
      expect(text, contains('Cafe - Plastic'));
      expect(ThermalSlipText.isPlain(text.replaceAll('\n', ' ')), isTrue);
    });

    test('Gujarati lines are drawn as pictures, the rest stays text', () async {
      const mixed = ThermalSlipData(
        slipNumber: 'S1',
        dateTime: '05 Oct 2026, 09:25 AM',
        center: 'સેન્ટર',
        agent: 'Amit',
        type: 'D2D',
        paidBy: 'CASH',
        totalAmount: 10,
        items: [
          ThermalSlipItem(
            name: 'પ્લાસ્ટિક',
            unit: 'KG',
            collectedQty: 1,
            verifiedQty: 1,
            rate: 10,
            amount: 10,
          ),
        ],
      );
      final drawn = <String>[];
      final out = await ThermalSlipText.buildWithPictures(
        mixed,
        drawLine: (line, width, charDots) async {
          drawn.add(line.text);
          return const [0xAA, 0xBB];
        },
      );
      // The rows with Gujarati are pictures.
      expect(drawn.where((t) => t.contains('સેન્ટર')).length, 1);
      expect(drawn.where((t) => t.contains('પ્લાસ્ટિક')).length, 1);
      expect(out.contains(0xAA), isTrue);
      expect(out.sublist(out.length - 6), [0x1B, 0x64, 4, 0x1D, 0x56, 0x01]);
    });
  });

  group('compact slip, title and margins', () {
    test('compact leaves out the extra lines', () {
      final normal = ThermalSlipText.layout(slip, 48);
      final compact = ThermalSlipText.layout(slip, 48, compact: true);
      expect(compact.length, lessThan(normal.length));
      final text = sheet(compact);
      expect(text, isNot(contains('System generated')));
      expect(text, isNot(contains('===')));
    });

    test('the name at the top can be changed or left out', () {
      final custom = ThermalSlipText.layout(slip, 48, title: 'ACME RECYCLERS');
      expect(custom.first.text, 'ACME RECYCLERS');
      final hidden = ThermalSlipText.layout(slip, 48, title: '');
      expect(hidden.first.text, 'Collection slip');
      expect(sheet(hidden), isNot(contains('EERL')));
    });

    test('settings give the width: font, margins and columns', () {
      // The default slip is the normal one, 48 letters on 80 mm paper.
      expect(ThermalPrinterSettings.defaults.columns, 48);
      expect(const ThermalPrinterSettings(compact: true).columns, 64);
      expect(
        const ThermalPrinterSettings(compact: true, sideMarginDots: 24).columns,
        58,
      );
      expect(
        const ThermalPrinterSettings(compact: false, sideMarginDots: 0).columns,
        48,
      );
      expect(
        const ThermalPrinterSettings(
          paperMm: 58,
          sideMarginDots: 12,
          compact: true,
        ).columns,
        40,
      );
    });

    test('the printer is told the font, the line gap and the margins', () {
      final out = ThermalSlipText.build(
        slip,
        settings: const ThermalPrinterSettings(
          compact: true,
          sideMarginDots: 24,
        ),
      );
      expect(out.sublist(0, 19), [
        0x1B, 0x40, // reset
        0x1B, 0x4D, 1, // small font
        0x1B, 0x33, 22, // tight lines
        0x1D, 0x4C, 24, 0, // left margin 24 dots
        0x1D, 0x57, 0x10, 0x02, // width 528 dots
        0x1B, 0x61, 1, // centred title
      ]);
      final normal = ThermalSlipText.build(
        slip,
        settings: const ThermalPrinterSettings(
          compact: false,
          sideMarginDots: 0,
          showTitle: false,
        ),
      );
      expect(normal.sublist(0, 6), [0x1B, 0x40, 0x1B, 0x4D, 0, 0x1B]);

      expect(normal[6], 0x32);
    });
  });

  group('bold text', () {
    // Counts the "emphasis on" commands (ESC E 1) before the lines.
    int emphasised(Uint8List out) {
      var n = 0;
      for (var i = 0; i + 2 < out.length; i++) {
        if (out[i] == 0x1B && out[i + 1] == 0x45 && out[i + 2] == 1) n++;
      }
      return n;
    }

    test('only headings and the detail labels are bold by default', () {
      final lines = ThermalSlipText.layoutFor(
        slip,
        ThermalPrinterSettings.defaults,
      );
      final out = ThermalSlipText.build(slip);
      final all = ThermalSlipText.build(
        slip,
        settings: const ThermalPrinterSettings(boldText: true),
      );
      expect(emphasised(all), greaterThanOrEqualTo(lines.length));
      expect(ThermalPrinterSettings.defaults.boldText, isFalse);
      expect(emphasised(out), lessThan(lines.length));
    });

    test('turned off, the same as the default', () {
      const off = ThermalPrinterSettings(boldText: false);
      final lines = ThermalSlipText.layoutFor(slip, off);
      final out = ThermalSlipText.build(slip, settings: off);
      expect(emphasised(out), lessThan(lines.length));
    });

    test('a line drawn as a picture is bold too', () async {
      const gujarati = ThermalSlipData(
        slipNumber: 'S',
        dateTime: 'D',
        center: 'સેન્ટર',
        agent: 'A',
        type: 'T',
        paidBy: 'CASH',
        totalAmount: 1,
        items: [],
      );
      final bold = <bool>[];
      await ThermalSlipText.buildWithPictures(
        gujarati,
        settings: const ThermalPrinterSettings(boldText: true),
        drawLine: (line, width, charDots) async {
          bold.add(line.bold);
          return const [];
        },
      );
      expect(bold, isNotEmpty);
      expect(bold.every((b) => b), isTrue);
    });
  });
}
