import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:eerl_app/core/services/thermal_printer_service.dart';
import 'package:eerl_app/core/services/thermal_printer_settings.dart';
import 'package:eerl_app/core/services/thermal_slip_text.dart';
import 'package:flutter/painting.dart';

/// Line thickness of the boxes, in dots: one dot fades on thermal paper.
const _line = 2.0;

/// Space between a box's lines and its text, in dots.
const _padX = 6.0;
const _padY = 4.0;

/// The collection slip as a picture of boxed tables in an Arial-like font
/// (Arimo), like a printed bill: the collection type as tick boxes, the
/// details in boxes, the items grouped by unit (KG, then PCS) with their
/// totals, and the total of the collection. It is sent as an ESC/POS raster
/// picture, so it looks the same on printers of any company; it is more data
/// than the text style, so it prints a little slower over Bluetooth.
abstract final class ThermalSlipTable {
  /// The font bundled for this slip (assets/font/Arimo.ttf).
  static const fontFamily = 'Arimo';

  /// The slip as a PNG [ThermalPrinterSettings.widthDots] wide, ready for
  /// `ThermalPrinterBytes.fromPng`.
  static Future<Uint8List> png(
    ThermalSlipData data,
    ThermalPrinterSettings settings,
  ) async {
    final image = await draw(data, settings);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return bytes!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  /// The slip as ESC/POS bytes, drawn straight into printer dots with no
  /// PNG in between: blank paper is sent as a feed, not as rows of dots.
  static Future<Uint8List> escPos(
    ThermalSlipData data,
    ThermalPrinterSettings settings,
  ) async {
    final image = await draw(data, settings);
    try {
      final rgba = (await image.toByteData())!.buffer.asUint8List();
      return ThermalPrinterBytes.fromRows(
        dotRows(rgba, image.width, image.height),
        (image.width + 7) ~/ 8,
        settings,
      );
    } finally {
      image.dispose();
    }
  }

  /// A dot is printed where the picture is darker than this (0-255).
  static const _blackBelow = 160;

  /// The rows of dots of an RGBA picture on white; a blank row is empty.
  static List<Uint8List> dotRows(Uint8List rgba, int width, int height) {
    final bytesPerRow = (width + 7) ~/ 8;
    return [
      for (var y = 0; y < height; y++) _dotRow(rgba, width, y, bytesPerRow),
    ];
  }

  static Uint8List _dotRow(Uint8List rgba, int width, int y, int bytesPerRow) {
    final row = Uint8List(bytesPerRow);
    var any = false;
    for (var x = 0, i = y * width * 4; x < width; x++, i += 4) {
      // Green carries most of the brightness; the picture is black on white.
      if (rgba[i + 1] < _blackBelow) {
        row[x >> 3] |= 0x80 >> (x & 7);
        any = true;
      }
    }
    return any ? row : Uint8List(0);
  }

  /// The slip as an image [ThermalPrinterSettings.widthDots] wide.
  static Future<ui.Image> draw(
    ThermalSlipData data,
    ThermalPrinterSettings settings,
  ) {
    final painter = _SlipPainter(data, settings);
    final height = painter.paint(null);
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..drawRect(
        Rect.fromLTWH(0, 0, settings.widthDots.toDouble(), height),
        Paint()..color = const Color(0xFFFFFFFF),
      );
    painter.paint(canvas);
    return recorder.endRecording().toImage(settings.widthDots, height.ceil());
  }
}

/// One cell of a boxed row: its text, how it sits and whether it is bold.
class _Cell {
  const _Cell(
    this.text, {
    this.align = TextAlign.left,
    this.bold = false,
    this.size,
  });

  final String text;
  final TextAlign align;
  final bool bold;

  /// Text size; the slip's own when null.
  final double? size;
}

/// Lays the slip out top to bottom. With no canvas it only measures, so the
/// picture can be made exactly as tall as the slip.
class _SlipPainter {
  _SlipPainter(this.data, this.settings);

  final ThermalSlipData data;
  final ThermalPrinterSettings settings;

  bool get _wide => settings.paperMm == 80;
  double get _left => settings.sideMarginDots.toDouble();
  double get _width => settings.printableDots.toDouble();

  /// Text height: about 9.5 pt on 80 mm paper, smaller on 58 mm; less again
  /// for the compact slip.
  double get _font => (_wide ? 23.0 : 19.0) - (settings.compact ? 2 : 0);

  late Canvas? _canvas;
  double _y = 0;

  double paint(Canvas? canvas) {
    _canvas = canvas;
    _y = 6;
    final priced = data.totalAmount != null;

    final title = settings.showTitle ? settings.title.trim() : '';
    if (title.isNotEmpty) _centred(title, size: _font * 1.35, bold: true);
    _centred('Collection slip', bold: true);
    _gap(4);
    _channels();
    _gap(6);
    _details();
    _gap(8);
    _items(priced);
    _gap(10);
    _quantities();
    _gap(10);
    _totals();
    _gap(8);
    _centred('Collected by : ${data.agent}');
    _centred('Thank you', bold: true);
    if (!settings.compact) _centred('System generated slip');
    return _y + 8;
  }

  // ---------------------------------------------------------------- pieces

  TextPainter _painter(
    String text, {
    double? size,
    bool bold = false,
    TextAlign align = TextAlign.left,
    required double width,
  }) {
    final heavy = bold || settings.boldText;
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: const Color(0xFF000000),
          fontFamily: ThermalSlipTable.fontFamily,
          fontSize: size ?? _font,
          fontWeight: heavy ? FontWeight.w700 : FontWeight.w400,
          // The bundled font is a variable font: its weight is an axis.
          fontVariations: [ui.FontVariation.weight(heavy ? 700 : 400)],
          height: 1.15,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: align,
    )..layout(minWidth: math.max(0, width), maxWidth: math.max(0, width));
  }

  void _gap(double dots) => _y += dots;

  void _centred(String text, {double? size, bool bold = false}) {
    final p = _painter(
      text,
      size: size,
      bold: bold,
      align: TextAlign.center,
      width: _width,
    );
    if (_canvas != null) p.paint(_canvas!, Offset(_left, _y));
    _y += p.height + 2;
  }

  void _text(String text, {bool bold = false}) {
    final p = _painter(text, bold: bold, width: _width - 2 * _padX);
    if (_canvas != null) p.paint(_canvas!, Offset(_left + _padX, _y));
    _y += p.height + 2;
  }

  /// MRF, Ramp and D2D as tick boxes, the collection's own one filled.
  void _channels() {
    final type = data.type.trim().toUpperCase();
    final box = (_font * 0.8).roundToDouble();
    const labels = ['MRF', 'Ramp', 'D2D'];
    final slot = _width / labels.length;
    var height = box;
    for (final (i, label) in labels.indexed) {
      final x = _left + slot * i + _padX;
      final p = _painter(label, width: slot - box - 3 * _padX);
      height = math.max(height, p.height);
      final canvas = _canvas;
      if (canvas == null) continue;
      final rect = Rect.fromLTWH(x, _y + (p.height - box) / 2, box, box);
      canvas.drawRect(
        rect,
        Paint()
          ..color = const Color(0xFF000000)
          ..style = label.toUpperCase() == type
              ? PaintingStyle.fill
              : PaintingStyle.stroke
          ..strokeWidth = _line,
      );
      p.paint(canvas, Offset(x + box + _padX, _y));
    }
    _y += height;
  }

  /// The slip number, date, centre, agent and who handed it over, in boxes:
  /// two to a row on 80 mm paper, one on 58 mm.
  void _details() {
    final facts = <String>[
      'No. : ${data.slipNumber}',
      'Date : ${data.dateTime}',
      'Centre : ${data.center}',
      'Agent : ${data.agent}',
      'Type : ${data.type.trim().toUpperCase()}',
      if (_has(data.supervisor)) 'Supervisor : ${data.supervisor!.trim()}',
      if (_has(data.givenBy)) 'Given by : ${data.givenBy!.trim()}',
      if (_has(data.labour)) 'Labour : ${data.labour!.trim()}',
    ];
    final perRow = _wide ? 2 : 1;
    for (var i = 0; i < facts.length; i += perRow) {
      final cells = [
        for (var j = i; j < i + perRow; j++)
          _Cell(j < facts.length ? facts[j] : ''),
      ];
      _row(cells, List.filled(perRow, _width / perRow));
    }
  }

  static bool _has(String? text) => text != null && text.trim().isNotEmpty;

  /// The items in boxed tables: KG, then PCS, each with its total, then the
  /// total of the collection. With no prices only the weight
  /// is shown.
  void _items(bool priced) {
    final widths = _columns(priced);
    _text('Items (${data.items.length})', bold: true);
    _row(
      _cells(['Material Name', 'Qty', 'Rate', 'Amt'], priced, bold: true),
      widths,
    );

    // Grouped by unit: weight (KG) first, then pieces (PCS), each with its
    // total when the slip has more than one unit.
    final byUnit = <String, List<ThermalSlipItem>>{};
    for (final item in data.items) {
      byUnit.putIfAbsent(_unit(item), () => []).add(item);
    }
    final units = [
      if (byUnit.containsKey('KG')) 'KG',
      if (byUnit.containsKey('PCS')) 'PCS',
      ...byUnit.keys.where((unit) => unit != 'KG' && unit != 'PCS'),
    ];
    final grouped = units.length > 1;
    final groups = <(String, List<ThermalSlipItem>)>[
      for (final unit in units)
        (
          switch (unit) {
            'KG' => 'Weight (KG)',
            'PCS' => 'Pieces (PCS)',
            _ => unit,
          },
          byUnit[unit]!,
        ),
    ];
    if (data.items.isEmpty) {
      _row([const _Cell('No items')], [_width]);
    }
    var first = true;
    for (final (name, items) in groups) {
      if (items.isEmpty) continue;
      if (!first) _gap(8);
      first = false;
      for (final item in items) {
        _row(
          _cells([
            _name(item),
            _qty(item.verifiedQty, item.unit),
            item.rate == null ? '' : ThermalSlipText.money(item.rate!),
            item.amount == null ? '' : ThermalSlipText.money(item.amount!),
          ], priced),
          widths,
        );
      }
      if (grouped) {
        _row(
          _cells(
            ['$name - Total :', _total(items), '', _money(items)],
            priced,
            bold: true,
          ),
          widths,
        );
      }
    }
    _gap(8);
    _row(
      _cells(
        [
          'Total Collection :',
          _total(data.items),
          '',
          data.totalAmount == null
              ? ''
              : ThermalSlipText.money(data.totalAmount!),
        ],
        priced,
        bold: true,
      ),
      widths,
    );
  }

  static String _unit(ThermalSlipItem item) => item.unit.trim().toUpperCase();

  /// Name, weight, rate, amount; the name takes what is left.
  List<double> _columns(bool priced) {
    if (!priced) {
      final wt = _wide ? 140.0 : 110.0;
      return [_width - wt, wt];
    }
    final wt = _wide ? 104.0 : 80.0;
    final rate = _wide ? 96.0 : 70.0;
    final amt = _wide ? 126.0 : 94.0;
    return [_width - wt - rate - amt, wt, rate, amt];
  }

  List<_Cell> _cells(List<String> texts, bool priced, {bool bold = false}) => [
    _Cell(texts[0], bold: bold),
    for (final text in texts.sublist(1, priced ? 4 : 2))
      _Cell(text, align: TextAlign.right, bold: bold),
  ];

  static String _name(ThermalSlipItem item) {
    final standard = item.standardName?.trim() ?? '';
    final name = item.name.trim();
    return standard.isEmpty || standard.toLowerCase() == name.toLowerCase()
        ? name
        : '$name ($standard)';
  }

  /// A quantity with its unit: "12 KG", "3 PCS".
  static String _qty(double qty, String unit) =>
      '${ThermalSlipText.number(qty)} ${unit.trim().toUpperCase()}';

  /// The quantity of [items] for each unit, KG first, one unit to a line.
  static String _total(List<ThermalSlipItem> items) => [
    for (final entry in _byUnit(items).entries)
      _qty(entry.value.verified, entry.key),
  ].join('\n');

  /// Collected and verified quantity of [items] for each unit, KG first.
  static Map<String, ({double collected, double verified})> _byUnit(
    List<ThermalSlipItem> items,
  ) {
    final units = <String, ({double collected, double verified})>{};
    for (final item in items) {
      final unit = item.unit.trim().toUpperCase();
      final sum = units[unit] ?? (collected: 0.0, verified: 0.0);
      units[unit] = (
        collected: sum.collected + item.collectedQty,
        verified: sum.verified + item.verifiedQty,
      );
    }
    final kg = units.remove('KG');
    return {'KG': ?kg, ...units};
  }

  /// Collected, verified and the difference, one row for each unit: weight
  /// (KG) and pieces (PCS) apart.
  void _quantities() {
    final units = _byUnit(data.items);
    if (units.isEmpty) return;
    _text('Quantity summary', bold: true);
    final first = _width * (_wide ? 0.31 : 0.28);
    final rest = (_width - first) / 3;
    final widths = [first, rest, rest, rest];
    _row([
      const _Cell('Unit', bold: true),
      // Whole words only: short ones on narrow paper.
      for (final head
          in _wide
              ? const ['Collected', 'Verified', 'Difference']
              : const ['Coll.', 'Verif.', 'Diff.'])
        _Cell(head, align: TextAlign.right, bold: true),
    ], widths);
    for (final MapEntry(key: unit, value: sum) in units.entries) {
      final difference = sum.verified - sum.collected;
      final sign = difference > 0 ? '+' : '';
      _row([
        _Cell(switch (unit) {
          'KG' => 'Weight (KG)',
          'PCS' => 'Pieces (PCS)',
          _ => unit,
        }),
        _Cell(_qty(sum.collected, unit), align: TextAlign.right),
        _Cell(_qty(sum.verified, unit), align: TextAlign.right),
        _Cell(
          '$sign${_qty(difference, unit)}',
          align: TextAlign.right,
          bold: true,
        ),
      ], widths);
    }
  }

  /// Payment by, then the total in large letters.
  void _totals() {
    final widths = [_width * 0.45, _width * 0.55];
    if (data.paidBy.trim().isNotEmpty) {
      _row([
        const _Cell('Payment by'),
        _Cell(data.paidBy.toUpperCase(), align: TextAlign.right, bold: true),
      ], widths);
    }
    final big = _font * 1.4;
    _row([
      _Cell('TOTAL', bold: true, size: big),
      _Cell(
        data.totalAmount == null
            ? '-'
            : 'Rs ${ThermalSlipText.money(data.totalAmount!)}',
        align: TextAlign.right,
        bold: true,
        size: big,
      ),
    ], widths);
  }

  static String _money(List<ThermalSlipItem> items) {
    final amounts = items.map((item) => item.amount).whereType<double>();
    return amounts.isEmpty
        ? ''
        : ThermalSlipText.money(amounts.fold(0.0, (a, b) => a + b));
  }

  /// One boxed row: each cell's text wrapped inside its box, the row as tall
  /// as its tallest cell.
  void _row(List<_Cell> cells, List<double> widths) {
    final painters = [
      for (final (i, cell) in cells.indexed)
        _painter(
          cell.text,
          size: cell.size,
          bold: cell.bold,
          align: cell.align,
          width: widths[i] - 2 * _padX,
        ),
    ];
    final height =
        painters.map((p) => p.height).fold(0.0, math.max) + 2 * _padY;
    final canvas = _canvas;
    if (canvas != null) {
      final ink = Paint()
        ..color = const Color(0xFF000000)
        ..style = PaintingStyle.stroke
        ..strokeWidth = _line;
      var x = _left + _line / 2;
      final right = _left + _width - _line / 2;
      for (final (i, p) in painters.indexed) {
        final w = i == painters.length - 1 ? right - x : widths[i];
        canvas.drawRect(Rect.fromLTWH(x, _y, w, height), ink);
        p.paint(canvas, Offset(x + _padX, _y + _padY));
        x += widths[i];
      }
    }
    _y += height;
  }
}
