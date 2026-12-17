import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// What the printer does with the paper once the slip is printed.
enum ThermalCutMode { none, partial, full }

/// ESC/POS cut: GS V 0 full, GS V 1 partial.
extension ThermalCutCommand on ThermalCutMode {
  List<int> get command => switch (this) {
    ThermalCutMode.none => const [],
    ThermalCutMode.partial => const [0x1D, 0x56, 0x01],
    ThermalCutMode.full => const [0x1D, 0x56, 0x00],
  };
}

/// What is sent to the printer: the slip as text in the printer's own font
/// (clear and fast), as a picture of the slip on screen (any letters), or as a
/// picture of a boxed table in an Arial-like font (Arimo), like a printed bill.
enum ThermalSlipStyle { text, picture, table }

/// How fast the slip is sent to a Bluetooth printer. Printers of different
/// companies have different buffers: Safe waits for the printer to answer each
/// piece, Fast does not.
enum ThermalPrintSpeed { safe, normal, fast }

/// How a slip is printed on the connected printer. One saved profile covers
/// printers of any company: 58 or 80 mm paper, with or without an auto cutter,
/// slower or faster Bluetooth.
class ThermalPrinterSettings {
  const ThermalPrinterSettings({
    this.paperMm = 80,
    this.cutMode = ThermalCutMode.partial,
    this.speed = ThermalPrintSpeed.normal,
    this.feedBeforeCut = 4,
    // The boxed table slip, like a printed bill (14 Dec 2026).
    this.style = ThermalSlipStyle.table,
    this.showTitle = true,
    this.title = 'EERL',
    this.compact = false,
    this.sideMarginDots = 0,
    this.boldText = false,
  });

  static const defaults = ThermalPrinterSettings();
  static const paperSizes = <int>[58, 80];
  static const maxFeedLines = 10;

  /// Lines to feed so the blank paper under the slip is as tall as the blank
  /// strip above it (the head to cutter distance, about 14 mm): the print then
  /// sits in the middle of the cut slip and the last line is not cut.
  int get centeredFeedLines => compact ? 5 : 4;

  /// Side margins on offer, in dots (8 dots = 1 mm): none, small, medium, large.
  static const sideMargins = <int>[0, 12, 24, 40];
  static const maxTitleLength = 20;

  /// 58 or 80.
  final int paperMm;
  final ThermalCutMode cutMode;
  final ThermalPrintSpeed speed;

  /// Blank lines fed before the cut (or before tearing, with no cutter), so
  /// the last printed line clears the cutter. The paper between the print head
  /// and the cutter is also what shows as a blank strip above the next slip.
  final int feedBeforeCut;

  /// Table (the default) draws the slip as boxed tables; Text uses the
  /// printer's own font; Picture sends the slip shown on screen.
  final ThermalSlipStyle style;

  /// The name at the top of the slip, and whether it is printed at all.
  final bool showTitle;
  final String title;

  /// The small font with tight lines: more on a line, fewer lines of paper.
  final bool compact;

  /// Blank dots kept at each side, so nothing is cut off at the edge of a
  /// printer whose printable width is a little less than the paper's.
  final int sideMarginDots;

  /// Every line in bold (the printer's emphasised mode): thermal print is
  /// thin and fades, bold stays readable.
  final bool boldText;

  /// Printable dots across the paper at 203 dpi.
  int get widthDots => paperMm == 80 ? 576 : 384;

  /// Dots left for the slip once both side margins are kept.
  int get printableDots => widthDots - 2 * sideMarginDots;

  /// The printer's small font (B) is 9 dots wide, the normal one (A) 12.
  int get charDots => compact ? 9 : 12;

  /// Letters across one line of the slip.
  int get columns => printableDots ~/ charDots;

  /// Biggest piece sent to a Bluetooth printer at once (bytes), whatever the
  /// connection allows.
  /// Normal fills a usual 247-byte connection; Fast takes all a larger one
  /// allows. A picture slip is tens of KB, so fewer pieces print sooner.
  int get bleMaxChunk => switch (speed) {
    ThermalPrintSpeed.safe => 100,
    ThermalPrintSpeed.normal => 244,
    ThermalPrintSpeed.fast => 509,
  };

  /// Pause between pieces when the printer does not answer each one. Normal
  /// and Fast send back to back: Android and iOS already wait until a piece
  /// has gone out, and a pause after every piece (about 175 on a long slip)
  /// let the printer run out of data and stop halfway. Safe keeps a pause for
  /// a printer that loses data at full speed.
  Duration get bleDelay => switch (speed) {
    ThermalPrintSpeed.safe => const Duration(milliseconds: 20),
    ThermalPrintSpeed.normal => Duration.zero,
    ThermalPrintSpeed.fast => Duration.zero,
  };

  /// Safe waits for an answer to every piece; the others do not when the
  /// printer allows it.
  bool get preferWithoutResponse => speed != ThermalPrintSpeed.safe;

  ThermalPrinterSettings copyWith({
    int? paperMm,
    ThermalCutMode? cutMode,
    ThermalPrintSpeed? speed,
    int? feedBeforeCut,
    ThermalSlipStyle? style,
    bool? showTitle,
    String? title,
    bool? compact,
    int? sideMarginDots,
    bool? boldText,
  }) => ThermalPrinterSettings(
    boldText: boldText ?? this.boldText,
    style: style ?? this.style,
    paperMm: paperMm ?? this.paperMm,
    cutMode: cutMode ?? this.cutMode,
    speed: speed ?? this.speed,
    feedBeforeCut: (feedBeforeCut ?? this.feedBeforeCut).clamp(0, maxFeedLines),
    showTitle: showTitle ?? this.showTitle,
    title: _cleanTitle(title ?? this.title),
    compact: compact ?? this.compact,
    sideMarginDots: sideMarginDots ?? this.sideMarginDots,
  );

  static String _cleanTitle(String value) {
    final text = value.trim();
    return text.length > maxTitleLength
        ? text.substring(0, maxTitleLength)
        : text;
  }

  Map<String, Object?> toJson() => {
    'paperMm': paperMm,
    'cutMode': cutMode.name,
    'speed': speed.name,
    'feedBeforeCut': feedBeforeCut,
    'style': style.name,
    'showTitle': showTitle,
    'title': title,
    'compact': compact,
    'sideMarginDots': sideMarginDots,
    'boldText': boldText,
  };

  factory ThermalPrinterSettings.fromJson(Map<String, Object?> json) {
    T pick<T extends Enum>(List<T> values, Object? name, T fallback) {
      for (final value in values) {
        if (value.name == name) return value;
      }
      return fallback;
    }

    final paper = json['paperMm'];
    final feed = json['feedBeforeCut'];
    final margin = json['sideMarginDots'];
    final title = json['title'];
    return ThermalPrinterSettings(
      paperMm: paper is int && paperSizes.contains(paper)
          ? paper
          : defaults.paperMm,
      cutMode: pick(ThermalCutMode.values, json['cutMode'], defaults.cutMode),
      speed: pick(ThermalPrintSpeed.values, json['speed'], defaults.speed),
      feedBeforeCut: feed is int
          ? feed.clamp(0, maxFeedLines)
          : defaults.feedBeforeCut,
      style: pick(ThermalSlipStyle.values, json['style'], defaults.style),
      showTitle: json['showTitle'] is bool
          ? json['showTitle']! as bool
          : defaults.showTitle,
      title: title is String ? _cleanTitle(title) : defaults.title,
      compact: json['compact'] is bool
          ? json['compact']! as bool
          : defaults.compact,
      sideMarginDots: margin is int && sideMargins.contains(margin)
          ? margin
          : defaults.sideMarginDots,
      boldText: json['boldText'] is bool
          ? json['boldText']! as bool
          : defaults.boldText,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ThermalPrinterSettings &&
      other.paperMm == paperMm &&
      other.cutMode == cutMode &&
      other.speed == speed &&
      other.feedBeforeCut == feedBeforeCut &&
      other.style == style &&
      other.showTitle == showTitle &&
      other.title == title &&
      other.compact == compact &&
      other.sideMarginDots == sideMarginDots &&
      other.boldText == boldText;

  @override
  int get hashCode => Object.hash(
    paperMm,
    cutMode,
    speed,
    feedBeforeCut,
    style,
    showTitle,
    title,
    compact,
    sideMarginDots,
    boldText,
  );

  static const _key = 'thermal_printer_settings';

  static Future<ThermalPrinterSettings> load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(_key);
      if (raw == null) return defaults;
      return ThermalPrinterSettings.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    } on Object {
      return defaults;
    }
  }

  Future<void> save() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, jsonEncode(toJson()));
  }
}
