import 'dart:typed_data';

import 'package:eerl_app/core/services/thermal_printer_service.dart';
import 'package:eerl_app/core/services/thermal_printer_settings.dart';
import 'package:flutter_thermal_printer/flutter_thermal_printer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';

/// A slip image: black text rows on white, then blank paper below.
Uint8List slip({int width = 300, int printedRows = 200, int blankRows = 80}) {
  final image = img.Image(width: width, height: printedRows + blankRows);
  img.fill(image, color: img.ColorRgb8(255, 255, 255));
  img.fillRect(
    image,
    x1: 10,
    y1: 0,
    x2: width - 10,
    y2: printedRows - 1,
    color: img.ColorRgb8(0, 0, 0),
  );
  return Uint8List.fromList(img.encodePng(image));
}

/// Finds every `GS v 0` raster command: (bytes per row, rows).
List<(int, int)> bands(Uint8List out) {
  final found = <(int, int)>[];
  var i = 0;
  while (i + 8 <= out.length) {
    if (out[i] == 0x1D && out[i + 1] == 0x76 && out[i + 2] == 0x30) {
      final perRow = out[i + 4] + (out[i + 5] << 8);
      final rows = out[i + 6] + (out[i + 7] << 8);
      found.add((perRow, rows));
      i += 8 + perRow * rows;
    } else {
      i++;
    }
  }
  return found;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('slip bytes', () {
    test('reset, raster bands, feed and a partial cut', () {
      final out = ThermalPrinterBytes.build(
        slip(),
        settings: const ThermalPrinterSettings(paperMm: 58),
      )!;
      expect(out.take(2), [0x1B, 0x40]);
      // 58 mm: 384 dots = 48 bytes a row; the 80 blank rows are left out.
      final raster = bands(out);
      expect(raster.every((band) => band.$1 == 48), isTrue);
      expect(raster.fold<int>(0, (sum, band) => sum + band.$2), lessThan(280));
      expect(raster.length, greaterThan(1));
      expect(raster.every((band) => band.$2 <= 128), isTrue);
      // Feed 4 lines, then GS V 1 as the last bytes.
      expect(out.sublist(out.length - 6), [0x1B, 0x64, 4, 0x1D, 0x56, 0x01]);
    });

    test('the blank tail of the picture is not sent', () {
      final withTail = ThermalPrinterBytes.build(slip(blankRows: 400))!;
      final without = ThermalPrinterBytes.build(slip(blankRows: 0))!;
      expect(withTail.length, without.length);
    });

    test('80 mm paper is wider; a full cut; no cutter feeds only', () {
      final wide = ThermalPrinterBytes.build(
        slip(),
        settings: const ThermalPrinterSettings(
          paperMm: 80,
          cutMode: ThermalCutMode.full,
          feedBeforeCut: 6,
        ),
      )!;
      expect(bands(wide).first.$1, 72);
      expect(wide.sublist(wide.length - 6), [0x1B, 0x64, 6, 0x1D, 0x56, 0x00]);

      final none = ThermalPrinterBytes.build(
        slip(),
        settings: const ThermalPrinterSettings(cutMode: ThermalCutMode.none),
      )!;
      expect(none.sublist(none.length - 3), [0x1B, 0x64, 4]);
      expect(
        List.generate(
          none.length - 2,
          (i) => none[i] == 0x1D && none[i + 1] == 0x56,
        ).any((found) => found),
        isFalse,
      );
    });

    test(
      'the async form builds off the main thread and a bad image is null',
      () async {
        expect(await ThermalPrinterBytes.fromPng(slip()), isNotNull);
        expect(await ThermalPrinterBytes.fromPng(Uint8List(5)), isNull);
      },
    );
  });

  group('printer settings', () {
    test('are saved on the phone and survive bad values', () async {
      SharedPreferences.setMockInitialValues({});
      expect(
        await ThermalPrinterSettings.load(),
        ThermalPrinterSettings.defaults,
      );
      const chosen = ThermalPrinterSettings(
        paperMm: 80,
        cutMode: ThermalCutMode.full,
        speed: ThermalPrintSpeed.fast,
        feedBeforeCut: 7,
        showTitle: false,
        title: 'ACME',
        compact: true,
        sideMarginDots: 40,
        boldText: false,
      );
      await chosen.save();
      expect(await ThermalPrinterSettings.load(), chosen);

      final odd = ThermalPrinterSettings.fromJson({
        'paperMm': 72,
        'cutMode': 'laser',
        'speed': 'warp',
        'feedBeforeCut': 99,
        'sideMarginDots': 13,
        'title': 'A very long name that goes on and on and on',
      });
      expect(odd.sideMarginDots, 0);
      expect(odd.title.length, ThermalPrinterSettings.maxTitleLength);
      expect(odd.paperMm, 80);
      expect(odd.cutMode, ThermalCutMode.partial);
      expect(odd.speed, ThermalPrintSpeed.normal);
      expect(odd.feedBeforeCut, ThermalPrinterSettings.maxFeedLines);
    });
  });

  group('Bluetooth writing', () {
    BleService service(String uuid, List<CharacteristicProperty> props) =>
        BleService(uuid, [BleCharacteristic('2AF1', props, [])]);

    test('picks the printer service and a write that needs no answer', () {
      final services = [
        service('0000180a-0000-1000-8000-00805f9b34fb', [
          CharacteristicProperty.write,
        ]),
        service('49535343-fe7d-4ae5-8fa9-9fafd205e455', [
          CharacteristicProperty.write,
          CharacteristicProperty.writeWithoutResponse,
        ]),
      ];
      final fast = ThermalPrintSpeed.fast;
      final pick = ThermalPrinterService.pickWriteCharacteristic(
        services,
        ThermalPrinterSettings(speed: fast),
      )!;
      expect(pick.characteristic, services[1].characteristics.single);
      expect(pick.withResponse, isFalse);

      // Safe waits for an answer to every piece.
      final safe = ThermalPrinterService.pickWriteCharacteristic(
        services,
        const ThermalPrinterSettings(speed: ThermalPrintSpeed.safe),
      )!;
      expect(safe.withResponse, isTrue);
    });

    test('a printer that takes writes only without an answer', () {
      final pick = ThermalPrinterService.pickWriteCharacteristic([
        service('0000ffe0-0000-1000-8000-00805f9b34fb', [
          CharacteristicProperty.writeWithoutResponse,
        ]),
      ], const ThermalPrinterSettings(speed: ThermalPrintSpeed.safe))!;
      expect(pick.withResponse, isFalse);
      expect(
        ThermalPrinterService.pickWriteCharacteristic([
          service('0000180a-0000-1000-8000-00805f9b34fb', [
            CharacteristicProperty.read,
          ]),
        ], ThermalPrinterSettings.defaults),
        isNull,
      );
    });

    test('the slip is cut into pieces that join back whole', () {
      final bytes = Uint8List.fromList(List.generate(1000, (i) => i % 251));
      final pieces = ThermalPrinterService.chunks(bytes, 180);
      expect(pieces.length, 6);
      expect(pieces.every((piece) => piece.length <= 180), isTrue);
      expect([for (final piece in pieces) ...piece], bytes);
    });
  });
}
