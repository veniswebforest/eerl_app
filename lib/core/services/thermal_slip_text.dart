import 'dart:math' as math;
import 'dart:typed_data';

import 'package:eerl_app/core/services/thermal_printer_settings.dart';
import 'package:intl/intl.dart';

/// One item on the slip.
class ThermalSlipItem {
  const ThermalSlipItem({
    required this.name,
    required this.unit,
    required this.collectedQty,
    required this.verifiedQty,
    this.standardName,
    this.rate,
    this.amount,
  });

  final String name;

  /// The standard name shown under a centre's own name for the item.
  final String? standardName;
  final String unit;
  final double collectedQty;

  /// What is paid for.
  final double verifiedQty;
  final double? rate;
  final double? amount;
}

/// Everything the collection slip shows, as plain values. The labels are
/// fixed English words: a thermal printer cannot draw Gujarati or Hindi.
class ThermalSlipData {
  const ThermalSlipData({
    required this.slipNumber,
    required this.dateTime,
    required this.center,
    required this.agent,
    required this.type,
    required this.items,
    required this.paidBy,
    required this.totalAmount,
    this.supervisor,
    this.givenBy,
    this.labour,
  });

  final String slipNumber;
  final String dateTime;
  final String center;
  final String agent;
  final String type;
  final String? supervisor;
  final String? givenBy;
  final String? labour;
  final List<ThermalSlipItem> items;

  /// CASH, UPI or PENDING. Empty when no payment is taken (an MRF slip):
  /// the slip then has no "Payment by" line.
  final String paidBy;

  /// Null when the slip shows no price.
  final double? totalAmount;

  Iterable<String> get texts => [
    slipNumber,
    dateTime,
    center,
    agent,
    type,
    ?supervisor,
    ?givenBy,
    ?labour,
    paidBy,
    for (final item in items) ...[item.name, ?item.standardName, item.unit],
  ];
}

/// One cell of a boxed table row: where its text starts on the line, how
/// many letters it is wide and how the text sits in it. A line drawn as a
/// picture (letters the printer lacks) places each cell by these numbers, so
/// the box stays straight whatever the letters are.
class ThermalSlipCell {
  const ThermalSlipCell(
    this.text,
    this.start,
    this.width,
    this.align, {
    this.bold = false,
  });

  final String text;
  final int start;
  final int width;
  final ThermalSlipAlign align;

  /// This cell alone in bold.
  final bool bold;
}

/// One printed line and how it is printed.
class ThermalSlipLine {
  const ThermalSlipLine(
    this.text, {
    this.align = ThermalSlipAlign.left,
    this.bold = false,
    this.tall = false,
    this.cells,
  });

  final String text;

  /// A row of a boxed table: its cells. The `|` borders are in [text] too.
  final List<ThermalSlipCell>? cells;
  final ThermalSlipAlign align;
  final bool bold;

  /// Double height.
  final bool tall;

  /// The same line in bold.
  ThermalSlipLine asBold() =>
      ThermalSlipLine(text, align: align, bold: true, tall: tall, cells: cells);

  /// Whether the letter at [index] of the text is bold: the whole line, or
  /// the bold cell it sits in with its padding and bars.
  bool boldAt(int index) {
    if (bold) return true;
    for (final cell in cells ?? const <ThermalSlipCell>[]) {
      if (cell.bold &&
          index >= cell.start - 2 &&
          index < cell.start + cell.width) {
        return true;
      }
    }
    return false;
  }

  @override
  String toString() => text;
}

enum ThermalSlipAlign { left, center, right }

/// The collection slip as printer text: a header, a table of items, totals and
/// a thank-you, in the printer's own font. Much less data than a picture, so
/// it prints at once and stays sharp on any printer.
class ThermalSlipText {
  ThermalSlipText._();

  /// Marks and accented letters a printer's own font lacks, as the plain
  /// letters beside them: "Test · Agent" prints as "Test - Agent".
  static String plain(String text) {
    const map = {
      '·': '-',
      '•': '-',
      '–': '-',
      '—': '-',
      '‒': '-',
      '−': '-',
      '‘': "'",
      '’': "'",
      '“': '"',
      '”': '"',
      '×': 'x',
      '…': '...',
      '₹': 'Rs ',
      '\u00A0': ' ',
      '\u202F': ' ',
      '\u2009': ' ',
      '\t': ' ',
      'à': 'a',
      'á': 'a',
      'â': 'a',
      'ä': 'a',
      'ã': 'a',
      'å': 'a',
      'è': 'e',
      'é': 'e',
      'ê': 'e',
      'ë': 'e',
      'ì': 'i',
      'í': 'i',
      'î': 'i',
      'ï': 'i',
      'ò': 'o',
      'ó': 'o',
      'ô': 'o',
      'ö': 'o',
      'õ': 'o',
      'ù': 'u',
      'ú': 'u',
      'û': 'u',
      'ü': 'u',
      'ç': 'c',
      'ñ': 'n',
      'À': 'A',
      'Á': 'A',
      'Â': 'A',
      'Ä': 'A',
      'È': 'E',
      'É': 'E',
      'Ê': 'E',
      'Ì': 'I',
      'Í': 'I',
      'Ò': 'O',
      'Ó': 'O',
      'Ô': 'O',
      'Ö': 'O',
      'Ù': 'U',
      'Ú': 'U',
      'Ü': 'U',
      'Ç': 'C',
      'Ñ': 'N',
    };
    final out = StringBuffer();
    for (final rune in text.runes) {
      final char = String.fromCharCode(rune);
      out.write(map[char] ?? char);
    }
    return out.toString();
  }

  static bool isPlain(String text) =>
      text.runes.every((rune) => rune >= 0x20 && rune < 0x7F);

  /// True when every word on the slip is plain letters once marks are made
  /// plain. A slip with Gujarati or Hindi names has some lines that are
  /// drawn as a small picture (see [ThermalSlipRaster]); they still sit in
  /// the same design.
  static bool canPrintAsText(ThermalSlipData data) =>
      data.texts.every((text) => isPlain(plain(text)));

  /// Letters across one line, for the paper, side margins and font set.
  static int columns(ThermalPrinterSettings settings) => settings.columns;

  /// The same slip with every word made plain where it can be.
  static ThermalSlipData _cleaned(ThermalSlipData data) {
    String? clean(String? text) => text == null ? null : plain(text);
    return ThermalSlipData(
      slipNumber: plain(data.slipNumber),
      dateTime: plain(data.dateTime),
      center: plain(data.center),
      agent: plain(data.agent),
      type: plain(data.type),
      supervisor: clean(data.supervisor),
      givenBy: clean(data.givenBy),
      labour: clean(data.labour),
      paidBy: plain(data.paidBy),
      totalAmount: data.totalAmount,
      items: [
        for (final item in data.items)
          ThermalSlipItem(
            name: plain(item.name),
            standardName: clean(item.standardName),
            unit: plain(item.unit),
            collectedQty: item.collectedQty,
            verifiedQty: item.verifiedQty,
            rate: item.rate,
            amount: item.amount,
          ),
      ],
    );
  }

  /// The slip's lines for [settings]: its width, title and compactness.
  static List<ThermalSlipLine> layoutFor(
    ThermalSlipData data,
    ThermalPrinterSettings settings,
  ) => layout(
    data,
    settings.columns,
    title: settings.showTitle ? settings.title : '',
    compact: settings.compact,
  );

  /// The slip as lines [columns] letters wide: the title, the details, the
  /// items with their quantity, rate and amount, a summary of the quantities,
  /// the payment and the total, divided by lines of `-`. [title] is the name
  /// at the top (empty: none). [compact] leaves out the lines that only
  /// decorate, so the slip is short.
  static List<ThermalSlipLine> layout(
    ThermalSlipData source,
    int columns, {
    String title = 'EERL',
    bool compact = false,
  }) {
    final data = _cleaned(source);
    final lines = <ThermalSlipLine>[];
    void add(String text, {bool bold = false}) =>
        lines.add(ThermalSlipLine(text, bold: bold));
    void centred(String text, {bool bold = false}) {
      for (final part in _wrap(text, columns)) {
        lines.add(
          ThermalSlipLine(part, align: ThermalSlipAlign.center, bold: bold),
        );
      }
    }

    /// [left] against the left margin, [right] against the right one.
    void pair(String left, String right, {bool bold = false}) {
      final text = _row(left, right, columns);
      lines.add(
        ThermalSlipLine(
          text,
          bold: bold,
          cells: [
            ThermalSlipCell(
              left,
              0,
              columns - right.length - 1,
              ThermalSlipAlign.left,
            ),
            ThermalSlipCell(
              right,
              columns - right.length,
              right.length,
              ThermalSlipAlign.right,
            ),
          ],
        ),
      );
    }

    final rule = '-' * columns;
    final strong = compact ? rule : '=' * columns;

    if (title.trim().isNotEmpty) centred(plain(title.trim()));
    centred('Collection slip', bold: true);
    pair('Slip no', data.slipNumber);
    add(rule);

    // Details: a label, then its value; a long value goes on under the first
    // line of it.
    add('Collection details', bold: true);
    final facts = <(String, String?)>[
      ('Date', data.dateTime),
      ('Centre', data.center),
      ('Agent', data.agent),
      ('Type', data.type.toUpperCase()),
      ('Supervisor', data.supervisor),
      ('Given by', data.givenBy),
      ('Labour', data.labour),
    ].where((fact) => fact.$2?.trim().isNotEmpty ?? false).toList();
    final longest = facts.map((fact) => fact.$1.length).fold(0, math.max);
    final labelWidth = longest >= 10 ? longest + 1 : 10;
    for (final (label, value) in facts) {
      final parts = _wrap(value!.trim(), columns - labelWidth);
      for (var i = 0; i < parts.length; i++) {
        final shown = i == 0 ? label : '';
        lines.add(
          ThermalSlipLine(
            shown.padRight(labelWidth) + parts[i],
            cells: [
              ThermalSlipCell(shown, 0, labelWidth, ThermalSlipAlign.left),
              ThermalSlipCell(
                parts[i],
                labelWidth,
                columns - labelWidth,
                ThermalSlipAlign.left,
              ),
            ],
          ),
        );
      }
    }
    add(rule);

    // Items: one table. A long name wraps and its numbers sit on its last
    // line. An item shows once; its standard name is added in brackets only
    // when it is another name.
    final count = '(${data.items.length})';
    String nameOf(ThermalSlipItem item) {
      final standard = item.standardName?.trim() ?? '';
      final same = standard.toLowerCase() == item.name.trim().toLowerCase();
      return standard.isEmpty || same
          ? item.name.trim()
          : '${item.name.trim()} ($standard)';
    }

    String qtyOf(ThermalSlipItem item) =>
        '${_number(item.verifiedQty)} ${item.unit}';
    String rateOf(ThermalSlipItem item) =>
        item.rate == null ? '-' : _money(item.rate!);
    String amountOf(ThermalSlipItem item) =>
        item.amount == null ? '-' : _money(item.amount!);
    int widest(String head, String Function(ThermalSlipItem) of, int least) => [
      least,
      head.length + 1,
      for (final item in data.items) of(item).length + 1,
    ].reduce(math.max);
    final qty = widest('Qty', qtyOf, 7);
    final rate = widest('Rate', rateOf, 7);
    final amount = widest('Amount', amountOf, 10);
    final name = columns - qty - rate - amount;
    add('Items $count', bold: true);
    if (name >= 14) {
      ThermalSlipLine tableRow(List<String> texts, {bool bold = false}) {
        final buffer = StringBuffer(texts[0].padRight(name));
        final cells = <ThermalSlipCell>[
          ThermalSlipCell(texts[0], 0, name - 1, ThermalSlipAlign.left),
        ];
        var at = name;
        for (final (i, width) in [qty, rate, amount].indexed) {
          buffer.write(texts[i + 1].padLeft(width));
          cells.add(
            ThermalSlipCell(texts[i + 1], at, width, ThermalSlipAlign.right),
          );
          at += width;
        }
        return ThermalSlipLine(
          buffer.toString().trimRight(),
          bold: bold,
          cells: cells,
        );
      }

      lines
        ..add(tableRow(['Item', 'Qty', 'Rate', 'Amount'], bold: true))
        ..add(ThermalSlipLine(rule));
      if (data.items.isEmpty) add('No items');
      for (final item in data.items) {
        final names = _wrap(nameOf(item), name - 1);
        for (var i = 0; i < names.length - 1; i++) {
          add(names[i]);
        }
        lines.add(
          tableRow([names.last, qtyOf(item), rateOf(item), amountOf(item)]),
        );
      }
    } else {
      // Narrow paper (58 mm): the name, then quantity x rate on the left and
      // the amount on the right.
      pair('Item / Qty x Rate', 'Amount', bold: true);
      add(rule);
      if (data.items.isEmpty) add('No items');
      for (final item in data.items) {
        _wrap(nameOf(item), columns).forEach(add);
        pair('  ${qtyOf(item)} x ${rateOf(item)}', amountOf(item));
      }
    }
    add(rule);

    // The quantities by unit: weight and pieces side by side when they fit.
    final units = <String, ({double collected, double verified})>{};
    for (final item in data.items) {
      final unit = units[item.unit] ?? (collected: 0, verified: 0);
      units[item.unit] = (
        collected: unit.collected + item.collectedQty,
        verified: unit.verified + item.verifiedQty,
      );
    }
    String headingOf(String unit) => unit == 'KG'
        ? 'Total weight (KG)'
        : unit == 'PCS'
        ? 'Total pieces (PCS)'
        : 'Total ($unit)';
    String signed(double value) => '${value > 0 ? '+' : ''}${_number(value)}';
    final half = (columns - 2) ~/ 2;
    add('Quantity summary', bold: true);
    if (units.isNotEmpty && units.length <= 2 && columns >= 40) {
      // One block of rows; the second unit on the right of the first.
      String side(String label, String value) =>
          label.padRight(half - value.length) + value;
      final entries = units.entries.toList();
      String both(String left, String right) =>
          right.isEmpty ? left : '${left.padRight(half)}  $right';
      add(
        both(
          headingOf(entries[0].key),
          entries.length > 1 ? headingOf(entries[1].key) : '',
        ),
        bold: true,
      );
      String valueOf(
        MapEntry<String, ({double collected, double verified})> e,
        String what,
      ) => switch (what) {
        'Collected' => '${_number(e.value.collected)} ${e.key}',
        'Verified' => '${_number(e.value.verified)} ${e.key}',
        _ => '${signed(e.value.verified - e.value.collected)} ${e.key}',
      };
      for (final what in ['Collected', 'Verified', 'Difference']) {
        add(
          both(
            side(what, valueOf(entries[0], what)),
            entries.length > 1 ? side(what, valueOf(entries[1], what)) : '',
          ),
          bold: what == 'Difference',
        );
      }
    } else {
      for (final entry in units.entries) {
        add(headingOf(entry.key), bold: true);
        pair('Collected', '${_number(entry.value.collected)} ${entry.key}');
        pair('Verified', '${_number(entry.value.verified)} ${entry.key}');
        pair(
          'Difference',
          '${signed(entry.value.verified - entry.value.collected)} '
              '${entry.key}',
          bold: true,
        );
      }
    }
    add(rule);

    if (data.paidBy.trim().isNotEmpty) {
      pair('Payment by', data.paidBy.toUpperCase());
    }
    add(strong);
    pair(
      'TOTAL',
      data.totalAmount == null ? '-' : 'Rs ${_money(data.totalAmount!)}',
      bold: true,
    );
    add(strong);

    centred('Collected by: ${data.agent}');
    centred('Thank you', bold: true);
    if (!compact) centred('System generated slip');
    return lines;
  }

  /// [left] and [right] on one line, the right one against the margin. When
  /// they do not fit together the left one is cut.
  static String _row(String left, String right, int columns) {
    final room = columns - right.length - 1;
    final cut = left.length > room
        ? left.substring(0, room < 0 ? 0 : room)
        : left;
    return cut.padRight(columns - right.length) + right;
  }

  /// Breaks [text] into lines of at most [width] letters, at spaces where it
  /// can; a word longer than a line is cut.
  static List<String> _wrap(String text, int width) {
    final lines = <String>[];
    var current = '';
    for (final word in text.trim().split(RegExp(r'\s+'))) {
      var rest = word;
      while (rest.length > width) {
        if (current.isNotEmpty) {
          lines.add(current);
          current = '';
        }
        lines.add(rest.substring(0, width));
        rest = rest.substring(width);
      }
      if (rest.isEmpty) continue;
      final joined = current.isEmpty ? rest : '$current $rest';
      if (joined.length <= width) {
        current = joined;
      } else {
        lines.add(current);
        current = rest;
      }
    }
    if (current.isNotEmpty) lines.add(current);
    return lines.isEmpty ? [''] : lines;
  }

  /// 58 or 1.25: a quantity as it is printed.
  static String number(double value) => _number(value);

  /// 1,145.70: money as it is printed.
  static String money(double value) => _money(value);

  /// A weight keeps its third decimal when it has one: 10.255 kg at 95.00
  /// printed as "10.26 KG ... 974.23", which nobody could check.
  static String _number(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    final three = value.toStringAsFixed(3);
    return three.endsWith('0') ? three.substring(0, three.length - 1) : three;
  }

  /// 1,145.70 with Indian grouping, always in English digits.
  static String _money(double value) =>
      NumberFormat('#,##,##0.00', 'en_IN').format(value);

  static const _esc = 0x1B;
  static const _gs = 0x1D;

  /// The printer set up for the slip: reset, the font, the line spacing and
  /// the side margins that keep the text off the edge.
  static List<int> _start(ThermalPrinterSettings settings) {
    final margin = settings.sideMarginDots;
    final width = settings.printableDots;
    return [
      _esc, 0x40, // reset
      _esc, 0x4D, settings.compact ? 1 : 0, // font B (small) or A
      // Tight lines for the small font; the printer's own for the normal one.
      if (settings.compact) ...[_esc, 0x33, 22] else ...[_esc, 0x32],
      _gs, 0x4C, margin & 0xFF, margin >> 8, // left margin
      _gs, 0x57, width & 0xFF, width >> 8, // printable width
    ];
  }

  /// The slip as ESC/POS: reset, the text, a feed and the chosen cut. A line
  /// with letters the printer lacks becomes `?` here; use [buildWithPictures]
  /// to draw those lines.
  static Uint8List build(
    ThermalSlipData data, {
    ThermalPrinterSettings settings = ThermalPrinterSettings.defaults,
  }) {
    final out = BytesBuilder(copy: false)..add(_start(settings));
    for (final line in layoutFor(data, settings)) {
      _addText(out, line, settings.boldText);
    }
    _addEnd(out, settings);
    return out.takeBytes();
  }

  /// As [build], with every line of other letters (Gujarati, Hindi) drawn by
  /// [drawLine] as a small picture in its place, so the slip keeps one design
  /// whatever the names are. [drawLine] gets the width of the printable area
  /// in dots and the width of one letter.
  static Future<Uint8List> buildWithPictures(
    ThermalSlipData data, {
    ThermalPrinterSettings settings = ThermalPrinterSettings.defaults,
    required Future<List<int>> Function(
      ThermalSlipLine line,
      int widthDots,
      int charDots,
    )
    drawLine,
  }) async {
    final out = BytesBuilder(copy: false)..add(_start(settings));
    for (final line in layoutFor(data, settings)) {
      if (isPlain(line.text)) {
        _addText(out, line, settings.boldText);
      } else {
        out.add(
          await drawLine(
            settings.boldText ? line.asBold() : line,
            settings.printableDots,
            settings.charDots,
          ),
        );
      }
    }
    _addEnd(out, settings);
    return out.takeBytes();
  }

  static void _addText(BytesBuilder out, ThermalSlipLine line, bool allBold) {
    out
      ..add([_esc, 0x61, line.align == ThermalSlipAlign.center ? 1 : 0])
      ..add([_gs, 0x21, line.tall ? 0x01 : 0x00]);
    // The emphasis changes inside the line where a bold cell begins or ends.
    var bold = false;
    var first = true;
    var index = 0;
    for (final r in line.text.runes) {
      final want = allBold || line.boldAt(index);
      if (first || want != bold) {
        out.add([_esc, 0x45, want ? 1 : 0]);
        bold = want;
        first = false;
      }
      out.addByte(r < 0x20 || r >= 0x7F ? 0x3F : r);
      index++;
    }
    out.add(const [0x0A]);
  }

  static void _addEnd(BytesBuilder out, ThermalPrinterSettings settings) => out
    ..add(const [_esc, 0x61, 0, _esc, 0x45, 0, _gs, 0x21, 0])
    ..add([_esc, 0x64, settings.feedBeforeCut])
    ..add(settings.cutMode.command);
}
