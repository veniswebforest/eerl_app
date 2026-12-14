import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:eerl_app/core/services/thermal_printer_settings.dart';
import 'package:eerl_app/core/services/thermal_slip_table.dart';
import 'package:eerl_app/core/services/thermal_slip_text.dart';
import 'package:eerl_app/core/theme/app_colors.dart';

/// The Table slip as it prints: the very picture sent to the printer, so what
/// is seen here (and shared) is what comes out of it.
class TableSlipPreview extends StatefulWidget {
  const TableSlipPreview({
    super.key,
    required this.slip,
    required this.settings,
  });

  final ThermalSlipData slip;
  final ThermalPrinterSettings settings;

  @override
  State<TableSlipPreview> createState() => _TableSlipPreviewState();
}

class _TableSlipPreviewState extends State<TableSlipPreview> {
  Uint8List? _png;

  /// What the picture was drawn from: it is drawn again only when it changes.
  String? _drawnFrom;

  static String _signature(ThermalSlipData slip, ThermalPrinterSettings s) => [
    ...slip.texts,
    slip.totalAmount,
    for (final item in slip.items) ...[
      item.verifiedQty,
      item.rate,
      item.amount,
    ],
    s.hashCode,
  ].join('|');

  @override
  void initState() {
    super.initState();
    _draw();
  }

  @override
  void didUpdateWidget(TableSlipPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    _draw();
  }

  Future<void> _draw() async {
    final from = _signature(widget.slip, widget.settings);
    if (from == _drawnFrom) return;
    _drawnFrom = from;
    final png = await ThermalSlipTable.png(widget.slip, widget.settings);
    if (mounted && _drawnFrom == from) setState(() => _png = png);
  }

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('collection-receipt-content'),
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppColors.cool300),
      borderRadius: BorderRadius.circular(12),
    ),
    child: _png == null
        ? const SizedBox(
            height: 240,
            child: Center(child: CircularProgressIndicator()),
          )
        : Image.memory(
            _png!,
            key: const Key('collection-table-slip'),
            width: double.infinity,
            fit: BoxFit.fitWidth,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
          ),
  );
}
