import 'dart:convert';

import 'package:eerl_app/core/services/thermal_printer_settings.dart';
import 'package:eerl_app/core/services/thermal_test_print.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('five strips, each cut on its own, each with one more setup step', () {
    final out = ThermalTestPrint.build(ThermalPrinterSettings.defaults);
    // Five partial cuts (GS V 1).
    var cuts = 0;
    for (var i = 0; i + 2 < out.length; i++) {
      if (out[i] == 0x1D && out[i + 1] == 0x56 && out[i + 2] == 1) cuts++;
    }
    expect(cuts, 5);
    // The first strip starts with its text: nothing was sent to set it up.
    expect(latin1.decode(out.sublist(0, 12)), 'TEST STRIP 1');
    final text = latin1.decode(out, allowInvalid: true);
    for (final name in ThermalTestPrint.strips) {
      expect(text, contains('TEST STRIP $name'));
    }
    // Reset (ESC @) comes from the second strip on, margins (GS L) from the
    // fourth and the title from the fifth.
    int count(List<int> pattern) {
      var n = 0;
      for (var i = 0; i + pattern.length <= out.length; i++) {
        var same = true;
        for (var j = 0; j < pattern.length; j++) {
          if (out[i + j] != pattern[j]) {
            same = false;
            break;
          }
        }
        if (same) n++;
      }
      return n;
    }

    expect(count([0x1B, 0x40]), 4);
    expect(count([0x1D, 0x4C]), 2);
    expect(count([0x1D, 0x57]), 2);
    expect(text, contains('EERL'));
  });
}
