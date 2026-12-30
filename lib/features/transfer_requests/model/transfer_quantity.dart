import 'package:eerl_app/features/local_data/model/eerl_models.dart';

/// How much a transfer moves, in the materials' own units. Kilograms and
/// pieces are never added into one number: "930.60 KG · 25.00 PCS".
abstract final class TransferQuantity {
  /// The line of a transfer in the list.
  static String ofTransfer(TransferModel transfer) => _label(
    kilograms: transfer.totalKg,
    pieces: transfer.totalPcs,
    single: transfer.fixedQty ?? transfer.totalQty,
  );

  /// What [items] add up to: what was dispatched, else what was asked for.
  /// [single] is the figure to show when they all have one unit.
  static String ofItems(List<TransferItemModel> items, {double? single}) {
    var kilograms = 0.0;
    var pieces = 0.0;
    for (final item in items) {
      final quantity = item.dispatchedQty ?? item.qty;
      if (item.unitCode?.trim().toUpperCase() == 'PCS') {
        pieces += quantity;
      } else {
        kilograms += quantity;
      }
    }
    return _label(
      kilograms: kilograms,
      pieces: pieces,
      single: single ?? kilograms + pieces,
    );
  }

  /// A figure per line ([amount]) added up in the lines' own units, such as
  /// the stock in hand or what is free to send. The unit comes from the
  /// material, so nothing left reads "0.00 PCS" for pieces, not "0.00 KG".
  static String ofLines(
    List<TransferItemModel> items,
    double Function(TransferItemModel item) amount,
  ) {
    var kilograms = 0.0;
    var pieces = 0.0;
    var hasKilograms = false;
    var hasPieces = false;
    for (final item in items) {
      if (item.unitCode?.trim().toUpperCase() == 'PCS') {
        pieces += amount(item);
        hasPieces = true;
      } else {
        kilograms += amount(item);
        hasKilograms = true;
      }
    }
    if (hasKilograms && hasPieces) {
      return '${kilograms.toStringAsFixed(2)} KG · '
          '${pieces.toStringAsFixed(2)} PCS';
    }
    return hasPieces
        ? '${pieces.toStringAsFixed(2)} PCS'
        : '${kilograms.toStringAsFixed(2)} KG';
  }

  static String _label({
    required double kilograms,
    required double pieces,
    required double single,
  }) {
    if (kilograms > 0 && pieces > 0) {
      return '${kilograms.toStringAsFixed(2)} KG · '
          '${pieces.toStringAsFixed(2)} PCS';
    }
    return '${single.toStringAsFixed(2)} ${pieces > 0 ? 'PCS' : 'KG'}';
  }
}
