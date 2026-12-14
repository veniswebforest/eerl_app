import 'dart:typed_data';

import 'package:eerl_app/core/services/thermal_printer_settings.dart';

/// Five short strips, each starting the printer a different way, so the strip
/// with the smallest blank space above its first line shows which command
/// makes a printer leave a gap at the top. Each strip is cut on its own.
abstract final class ThermalTestPrint {
  /// What each strip does before its text.
  static const strips = <String>[
    '1 no setup',
    '2 reset',
    '3 reset + font',
    '4 reset + font + margins',
    '5 reset + font + margins + title',
  ];

  static const _esc = 0x1B;
  static const _gs = 0x1D;

  static Uint8List build(ThermalPrinterSettings settings) {
    final out = BytesBuilder(copy: false);
    final margin = settings.sideMarginDots;
    final width = settings.printableDots;
    for (var i = 0; i < strips.length; i++) {
      // Each strip adds one more thing to the one before.
      if (i >= 1) out.add(const [_esc, 0x40]);
      if (i >= 2) {
        out.add([_esc, 0x4D, settings.compact ? 1 : 0]);
        out.add(settings.compact ? const [_esc, 0x33, 22] : const [_esc, 0x32]);
      }
      if (i >= 3) {
        out.add([
          _gs, 0x4C, margin & 0xFF, margin >> 8, //
          _gs, 0x57, width & 0xFF, width >> 8,
        ]);
      }
      if (i >= 4) {
        out.add(const [_esc, 0x61, 1, _esc, 0x45, 1, _gs, 0x21, 0x01]);
        out.add('EERL'.codeUnits);
        out.add(const [0x0A, _gs, 0x21, 0x00, _esc, 0x61, 0]);
      }
      out
        ..add('TEST STRIP ${strips[i]}\n'.codeUnits)
        ..add('Measure the blank space above this line.\n'.codeUnits)
        ..add('${'-' * 32}\n'.codeUnits)
        ..add([_esc, 0x64, settings.feedBeforeCut])
        ..add(settings.cutMode.command);
    }
    return out.takeBytes();
  }
}
