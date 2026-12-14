import 'package:flutter/material.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/services/thermal_printer_service.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/collection/widgets/printer_settings_sheet.dart';

/// "Choose a printer": Bluetooth, Wi-Fi or USB, the test strips switch and
/// Printer settings. It scrolls, so it never overflows a short screen.
/// Pops with the transport chosen.
class PrinterTransportSheet extends StatefulWidget {
  const PrinterTransportSheet({
    super.key,
    required this.testPrint,
    required this.onTestPrintChanged,
    required this.onSettingsClosed,
    this.showUsb = true,
  });

  /// Whether the next print is the five test strips.
  final bool testPrint;
  final ValueChanged<bool> onTestPrintChanged;

  /// Printer settings were closed: the slip shown may follow a new paper size.
  final VoidCallback onSettingsClosed;
  final bool showUsb;

  @override
  State<PrinterTransportSheet> createState() => _PrinterTransportSheetState();
}

class _PrinterTransportSheetState extends State<PrinterTransportSheet> {
  late bool _testPrint = widget.testPrint;

  Widget _tile(
    ThermalPrinterTransport transport,
    IconData icon,
    String title,
    String subtitle,
  ) => ListTile(
    key: ValueKey('printer-transport-${transport.name}'),
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(
      backgroundColor: AppColors.primary50,
      child: Icon(icon, color: AppColors.primary500),
    ),
    title: Text(title),
    subtitle: Text(subtitle),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => Navigator.of(context).pop(transport),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.collectionChoosePrinter,
              style: AppTextStyles.semiboldH7_18,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.collectionChoosePrinterHint,
              style: AppTextStyles.regularB8_12.copyWith(
                color: AppColors.neutral600,
              ),
            ),
            const SizedBox(height: 12),
            _tile(
              ThermalPrinterTransport.bluetooth,
              Icons.bluetooth_rounded,
              l10n.collectionBluetoothPrinter,
              l10n.collectionBluetoothPrinterHint,
            ),
            _tile(
              ThermalPrinterTransport.wifi,
              Icons.wifi_rounded,
              l10n.collectionWifiPrinter,
              l10n.collectionWifiPrinterHint,
            ),
            if (widget.showUsb)
              _tile(
                ThermalPrinterTransport.usb,
                Icons.usb_rounded,
                l10n.collectionUsbPrinter,
                l10n.collectionUsbPrinterHint,
              ),
            const Divider(height: 24),
            SwitchListTile(
              key: const Key('printer-test-switch'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.printerTestSwitch),
              subtitle: Text(l10n.printerTestSwitchHint),
              value: _testPrint,
              onChanged: (value) {
                setState(() => _testPrint = value);
                widget.onTestPrintChanged(value);
              },
            ),
            ListTile(
              key: const Key('printer-settings-tile'),
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: AppColors.primary50,
                child: Icon(Icons.tune_rounded, color: AppColors.primary500),
              ),
              title: Text(l10n.printerSettingsTitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => const PrinterSettingsSheet(),
              ).then((_) => widget.onSettingsClosed()),
            ),
          ],
        ),
      ),
    );
  }
}
