import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// How the Customer screens write weights, days and times ("18.5 kg",
/// "Fri 23 Oct", "8–10 am").
abstract final class CustomerFormat {
  static String _locale(BuildContext context) =>
      Localizations.localeOf(context).toString();

  /// "133.5 kg", "501 kg": one way everywhere, with no empty decimal.
  static String kg(BuildContext context, double value) =>
      kgShort(context, value);

  /// "18.5 kg", "8 kg": no empty decimal, as in a line of text.
  static String kgShort(BuildContext context, double value) =>
      CustomerLocalizations.of(
        context,
      ).weightKg(NumberFormat('0.#', _locale(context)).format(value));

  /// "Fri 23 Oct".
  static String day(BuildContext context, DateTime date) =>
      dayIn(_locale(context), date);

  /// [day] for a given locale: for words made away from a screen (what is
  /// read from the phone's data).
  static String dayIn(String locale, DateTime date) =>
      DateFormat('EEE d MMM', locale).format(date);

  /// "October 2026".
  static String monthYear(BuildContext context, DateTime date) =>
      DateFormat('MMMM yyyy', _locale(context)).format(date);

  /// "September".
  static String month(BuildContext context, DateTime date) =>
      DateFormat('MMMM', _locale(context)).format(date);

  /// "8–10 am", "11 am–12 pm", "8:30–10 am"; null when there is no window.
  static String? window(BuildContext context, String? start, String? end) =>
      windowIn(CustomerLocalizations.of(context), start, end);

  /// [window] with the texts given, away from a screen.
  static String? windowIn(
    CustomerLocalizations l10n,
    String? start,
    String? end,
  ) {
    final from = _time(start), to = _time(end);
    if (from == null || to == null) return null;
    String half(TimeOfDay t) => t.hour < 12 ? l10n.timeAm : l10n.timePm;
    String clock(TimeOfDay t) {
      final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
      return t.minute == 0
          ? '$hour'
          : '$hour:${t.minute.toString().padLeft(2, '0')}';
    }

    return half(from) == half(to)
        ? '${clock(from)}–${clock(to)} ${half(to)}'
        : '${clock(from)} ${half(from)}–${clock(to)} ${half(to)}';
  }

  /// A schedule as the server words it ("Every day except Sun,
  /// 12:00–16:00") with its times as the rest of the app writes them
  /// ("12–4 pm").
  static String? scheduleIn(CustomerLocalizations l10n, String? text) {
    if (text == null) return null;
    return text.replaceAllMapped(
      RegExp(r'(\d{1,2}:\d{2})\s*[–-]\s*(\d{1,2}:\d{2})'),
      (m) => windowIn(l10n, m.group(1), m.group(2)) ?? m.group(0)!,
    );
  }

  /// "8:35 am".
  static String clock(BuildContext context, TimeOfDay time) {
    final l10n = CustomerLocalizations.of(context);
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    return '$hour:${time.minute.toString().padLeft(2, '0')} '
        '${time.hour < 12 ? l10n.timeAm : l10n.timePm}';
  }

  static TimeOfDay? _time(String? hhmm) {
    if (hhmm == null) return null;
    final parts = hhmm.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]), minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  /// "9 pickups · +12% on September"; "9 pickups" when there is nothing to
  /// compare with; "No pickups yet" for an empty period. [long] writes
  /// "compared with" (My collection), else "on" (Home).
  static String summary(
    BuildContext context,
    CustomerCollection collection, {
    bool long = false,
  }) {
    final l10n = CustomerLocalizations.of(context);
    if (collection.isEmpty) return l10n.noPickupsYet;
    final pickups = l10n.pickupCount(collection.pickups);
    final pct = collection.changePct, before = collection.previousFrom;
    if (pct == null || before == null) return pickups;
    final change = '${pct >= 0 ? '+' : '−'}${pct.abs()}%';
    final previous = switch (collection.period) {
      CustomerPeriod.today => l10n.previousYesterday,
      CustomerPeriod.yesterday => l10n.previousDayBefore,
      CustomerPeriod.week => l10n.previousWeek,
      CustomerPeriod.month => month(context, before),
      CustomerPeriod.year => '${before.year}',
    };
    return '$pickups · '
        '${long ? l10n.changeComparedWith(change, previous) : l10n.changeOn(change, previous)}';
  }
}
