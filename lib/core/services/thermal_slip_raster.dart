import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:eerl_app/core/services/thermal_slip_text.dart';
import 'package:flutter/painting.dart';

/// Draws one slip line as a small raster picture, for letters a printer's own
/// font lacks (Gujarati, Hindi). It uses the phone's fonts, so any language
/// the phone shows can be printed, in the same place the text line would be.
abstract final class ThermalSlipRaster {
  /// A dot is black when the letter covers it this much (0-255).
  static const _inkAbove = 110;

  /// Height of the printer's normal text line in dots.
  /// Text height of the printer's small (17) and normal (24) font, in dots.
  static double _lineDots(int charDots) => charDots <= 9 ? 17.0 : 24.0;

  static Future<List<int>> line(
    ThermalSlipLine line,
    int widthDots,
    int charDots,
  ) async {
    final fontSize = line.tall
        ? _lineDots(charDots) * 1.6
        : _lineDots(charDots) * 0.9;
    final weight = line.bold ? FontWeight.w700 : FontWeight.w400;
    TextPainter painter(String text, double maxWidth, TextAlign align) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: const Color(0xFF000000),
            fontSize: fontSize,
            fontWeight: weight,
            height: 1.1,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: align,
      )..layout(minWidth: maxWidth, maxWidth: maxWidth);
      return painter;
    }

    final cells = line.cells;
    if (cells != null) {
      return _tableRow(line, cells, widthDots, charDots, fontSize, weight);
    }
    final painters = <(TextPainter, double)>[
      (
        painter(
          line.text.trimRight(),
          widthDots.toDouble(),
          line.align == ThermalSlipAlign.center
              ? TextAlign.center
              : TextAlign.left,
        ),
        0,
      ),
    ];
    final height = painters
        .map((p) => p.$1.height)
        .reduce((a, b) => a > b ? a : b)
        .ceil();

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    for (final (painter, dx) in painters) {
      painter.paint(canvas, ui.Offset(dx, 0));
    }
    final picture = recorder.endRecording();
    final image = await picture.toImage(widthDots, height);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    picture.dispose();
    if (data == null) return const [];
    return rasterCommand(data.buffer.asUint8List(), widthDots, height);
  }

  /// A row of cells: each cell's text drawn at the place it has in the text
  /// line, made smaller when it is wider than the cell, with the bold of its
  /// own cell. The row keeps the height of a text line.
  static Future<List<int>> _tableRow(
    ThermalSlipLine line,
    List<ThermalSlipCell> cells,
    int widthDots,
    int charDots,
    double fontSize,
    FontWeight weight,
  ) async {
    FontWeight weightOf(ThermalSlipCell cell) =>
        cell.bold ? FontWeight.w700 : weight;
    final pitch = charDots <= 9 ? 22.0 : 30.0;
    final painters = [
      for (final cell in cells)
        TextPainter(
          text: TextSpan(
            text: cell.text,
            style: TextStyle(
              color: const Color(0xFF000000),
              fontSize: fontSize,
              fontWeight: weightOf(cell),
              height: 1.1,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout(),
    ];
    final height = painters
        .map((p) => p.height)
        .fold<double>(pitch, (a, b) => a > b ? a : b)
        .ceil();
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final ink = ui.Paint()..color = const Color(0xFF000000);
    final text = line.text;
    for (var i = 0; i < text.length; i++) {
      if (text[i] != '|') continue;
      canvas.drawRect(
        ui.Rect.fromLTWH(
          i * charDots + charDots / 2 - 1,
          0,
          2,
          height.toDouble(),
        ),
        ink,
      );
    }
    for (var i = 0; i < cells.length; i++) {
      final cell = cells[i];
      final box = cell.width * charDots.toDouble();
      final painter = painters[i];
      final scale = painter.width > box && painter.width > 0
          ? box / painter.width
          : 1.0;
      final shown = painter.width * scale;
      final dx =
          cell.start * charDots +
          switch (cell.align) {
            ThermalSlipAlign.left => 0.0,
            ThermalSlipAlign.right => box - shown,
            ThermalSlipAlign.center => (box - shown) / 2,
          };
      canvas
        ..save()
        ..translate(dx, (height - painter.height) / 2)
        ..scale(scale, 1);
      painter.paint(canvas, ui.Offset.zero);
      canvas.restore();
    }
    final picture = recorder.endRecording();
    final image = await picture.toImage(widthDots, height);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    picture.dispose();
    if (data == null) return const [];
    return rasterCommand(data.buffer.asUint8List(), widthDots, height);
  }

  /// `GS v 0` for an RGBA picture: a dot is black where the letter is.
  static List<int> rasterCommand(Uint8List rgba, int width, int height) {
    final bytesPerRow = (width + 7) ~/ 8;
    final out = BytesBuilder(copy: false)
      ..add([
        0x1D,
        0x76,
        0x30,
        0x00,
        bytesPerRow & 0xFF,
        bytesPerRow >> 8,
        height & 0xFF,
        height >> 8,
      ]);
    final data = Uint8List(bytesPerRow * height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (rgba[(y * width + x) * 4 + 3] > _inkAbove) {
          data[y * bytesPerRow + (x >> 3)] |= 0x80 >> (x & 7);
        }
      }
    }
    return (out..add(data)).takeBytes();
  }
}
