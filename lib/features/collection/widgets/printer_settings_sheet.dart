import 'package:flutter/material.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/services/thermal_printer_settings.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

/// How slips are printed on this phone's printer: paper size, auto cut and
/// Bluetooth speed. Saved once; every print uses it.
class PrinterSettingsSheet extends StatefulWidget {
  const PrinterSettingsSheet({super.key, this.initial});

  /// Tests; otherwise the saved settings are loaded.
  final ThermalPrinterSettings? initial;

  @override
  State<PrinterSettingsSheet> createState() => _PrinterSettingsSheetState();
}

class _PrinterSettingsSheetState extends State<PrinterSettingsSheet> {
  ThermalPrinterSettings? _settings;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial != null) {
      _settings = initial;
    } else {
      ThermalPrinterSettings.load().then((value) {
        if (mounted) setState(() => _settings = value);
      });
    }
  }

  Widget _group<T>({
    required String title,
    required List<(T, String)> options,
    required T selected,
    required String keyPrefix,
    required ValueChanged<T> onSelected,
    String? hint,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: AppTextStyles.semiboldH9_14),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (value, label) in options)
            ChoiceChip(
              key: ValueKey('$keyPrefix-${value is Enum ? value.name : value}'),
              label: Text(label),
              selected: value == selected,
              onSelected: (_) => onSelected(value),
            ),
        ],
      ),
      if (hint != null) ...[
        const SizedBox(height: 6),
        Text(
          hint,
          style: AppTextStyles.regularB8_12.copyWith(
            color: AppColors.neutral600,
          ),
        ),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = _settings;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: settings == null
            ? const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              )
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.printerSettingsTitle,
                      style: AppTextStyles.semiboldH7_18,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.printerSettingsHint,
                      style: AppTextStyles.regularB8_12.copyWith(
                        color: AppColors.neutral600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _group<int>(
                      title: l10n.printerPaperSize,
                      keyPrefix: 'printer-paper',
                      selected: settings.paperMm,
                      options: [
                        (58, l10n.printerPaper58),
                        (80, l10n.printerPaper80),
                      ],
                      onSelected: (value) => setState(
                        () => _settings = _settings!.copyWith(paperMm: value),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _group<ThermalSlipStyle>(
                      title: l10n.printerStyle,
                      keyPrefix: 'printer-style',
                      selected: settings.style,
                      hint: l10n.printerStyleHint,
                      options: [
                        (ThermalSlipStyle.text, l10n.printerStyleText),
                        (ThermalSlipStyle.picture, l10n.printerStylePicture),
                        (ThermalSlipStyle.table, l10n.printerStyleTable),
                      ],
                      onSelected: (value) => setState(
                        () => _settings = _settings!.copyWith(style: value),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _group<bool>(
                      title: l10n.printerCompact,
                      keyPrefix: 'printer-compact',
                      selected: settings.compact,
                      hint: l10n.printerCompactHint,
                      options: [
                        (true, l10n.printerCompact),
                        (false, l10n.printerSpeedNormal),
                      ],
                      onSelected: (value) => setState(
                        () => _settings = _settings!.copyWith(compact: value),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _group<int>(
                      title: l10n.printerSideMargin,
                      keyPrefix: 'printer-margin',
                      selected: settings.sideMarginDots,
                      hint: l10n.printerSideMarginHint,
                      options: [
                        (0, l10n.printerMarginNone),
                        (12, l10n.printerMarginSmall),
                        (24, l10n.printerMarginMedium),
                        (40, l10n.printerMarginLarge),
                      ],
                      onSelected: (value) => setState(
                        () => _settings = _settings!.copyWith(
                          sideMarginDots: value,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      key: const Key('printer-bold-switch'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.printerBoldText,
                        style: AppTextStyles.semiboldH9_14,
                      ),
                      subtitle: Text(l10n.printerBoldTextHint),
                      value: settings.boldText,
                      onChanged: (value) => setState(
                        () => _settings = _settings!.copyWith(boldText: value),
                      ),
                    ),
                    SwitchListTile(
                      key: const Key('printer-title-switch'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.printerShowTitle,
                        style: AppTextStyles.semiboldH9_14,
                      ),
                      value: settings.showTitle,
                      onChanged: (value) => setState(
                        () => _settings = _settings!.copyWith(showTitle: value),
                      ),
                    ),
                    if (settings.showTitle)
                      TextFormField(
                        key: const Key('printer-title-field'),
                        initialValue: settings.title,
                        maxLength: ThermalPrinterSettings.maxTitleLength,
                        decoration: InputDecoration(
                          labelText: l10n.printerTitleName,
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) =>
                            _settings = _settings!.copyWith(title: value),
                      ),
                    const SizedBox(height: 16),
                    _group<ThermalCutMode>(
                      title: l10n.printerCutMode,
                      keyPrefix: 'printer-cut',
                      selected: settings.cutMode,
                      options: [
                        (ThermalCutMode.partial, l10n.printerCutPartial),
                        (ThermalCutMode.full, l10n.printerCutFull),
                        (ThermalCutMode.none, l10n.printerCutNone),
                      ],
                      onSelected: (value) => setState(
                        () => _settings = _settings!.copyWith(cutMode: value),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _group<ThermalPrintSpeed>(
                      title: l10n.printerSpeed,
                      keyPrefix: 'printer-speed',
                      selected: settings.speed,
                      hint: l10n.printerSpeedHint,
                      options: [
                        (ThermalPrintSpeed.safe, l10n.printerSpeedSafe),
                        (ThermalPrintSpeed.normal, l10n.printerSpeedNormal),
                        (ThermalPrintSpeed.fast, l10n.printerSpeedFast),
                      ],
                      onSelected: (value) => setState(
                        () => _settings = _settings!.copyWith(speed: value),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.printerFeedBeforeCut,
                            style: AppTextStyles.semiboldH9_14,
                          ),
                        ),
                        IconButton(
                          key: const Key('printer-feed-less'),
                          onPressed: settings.feedBeforeCut <= 0
                              ? null
                              : () => setState(
                                  () => _settings = _settings!.copyWith(
                                    feedBeforeCut: _settings!.feedBeforeCut - 1,
                                  ),
                                ),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '${settings.feedBeforeCut}',
                          key: const Key('printer-feed-value'),
                          style: AppTextStyles.semiboldH7_18,
                        ),
                        IconButton(
                          key: const Key('printer-feed-more'),
                          onPressed:
                              settings.feedBeforeCut >=
                                  ThermalPrinterSettings.maxFeedLines
                              ? null
                              : () => setState(
                                  () => _settings = _settings!.copyWith(
                                    feedBeforeCut: _settings!.feedBeforeCut + 1,
                                  ),
                                ),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        key: const Key('printer-center-print'),
                        onPressed: () => setState(
                          () => _settings = _settings!.copyWith(
                            feedBeforeCut: _settings!.centeredFeedLines,
                          ),
                        ),
                        icon: const Icon(Icons.vertical_align_center_rounded),
                        label: Text(l10n.printerCenterPrint),
                      ),
                    ),
                    Text(
                      l10n.printerTopGapHint,
                      style: AppTextStyles.regularB8_12.copyWith(
                        color: AppColors.neutral600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        key: const Key('printer-settings-save'),
                        onPressed: () async {
                          final navigator = Navigator.of(context);
                          final chosen = _settings!;
                          await chosen.save();
                          navigator.pop(chosen);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary500,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(l10n.printerSettingsSave),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
