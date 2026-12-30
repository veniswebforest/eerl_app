import 'package:intl/intl.dart';

import 'package:eerl_app/features/local_data/model/eerl_models.dart';

/// One unit's share of a stock total, e.g. `980.00` `KG`.
typedef StockUnitTotal = ({String quantity, String unit});

/// Stock totals per unit. KG and PCS are never added into one number: a
/// stage holding both reads "980.00 KG · 40.00 PCS".
abstract final class StockTotals {
  static const separator = ' · ';

  /// The total of [items] for each unit they are kept in, KG first, then the
  /// other units in the order they are met. An item with no unit counts as KG.
  /// With no items it is a single zero in KG.
  static List<StockUnitTotal> perUnit(Iterable<StockModel> items) {
    final totals = <String, double>{};
    for (final item in items) {
      final unit = _unit(item.unitCode);
      totals[unit] = (totals[unit] ?? 0) + item.qty;
    }
    return fromUnitTotals(totals);
  }

  /// The same list from sums already made per unit code (the Home tile's
  /// query), so Home and the Stock screen read alike.
  static List<StockUnitTotal> fromUnitTotals(Map<String, double> byUnit) {
    final totals = <String, double>{};
    for (final entry in byUnit.entries) {
      final unit = _unit(entry.key);
      totals[unit] = (totals[unit] ?? 0) + entry.value;
    }
    if (totals.isEmpty) totals['KG'] = 0;
    final format = NumberFormat('#,##0.00');
    final units = totals.keys.toList()
      ..sort((a, b) => (a == 'KG' ? 0 : 1).compareTo(b == 'KG' ? 0 : 1));
    return [
      for (final unit in units)
        (quantity: format.format(totals[unit]), unit: unit),
    ];
  }

  static String _unit(String? code) {
    final unit = code?.trim().toUpperCase() ?? '';
    return unit.isEmpty ? 'KG' : unit;
  }

  /// [fromUnitTotals] for the Home tile, one unit a line:
  /// "2,840.00 KG" over "25.00 PCS".
  static String labelOf(Map<String, double> byUnit) => [
    for (final total in fromUnitTotals(byUnit))
      '${total.quantity} ${total.unit}',
  ].join("\n");

  /// [perUnit] as one line, e.g. "3,080.00 KG" or "980.00 KG · 40.00 PCS".
  static String label(Iterable<StockModel> items) => [
    for (final total in perUnit(items)) '${total.quantity} ${total.unit}',
  ].join(separator);
}
