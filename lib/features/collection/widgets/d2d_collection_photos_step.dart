import 'dart:io';

import 'package:flutter/material.dart';
import 'package:eerl_app/shared/widgets/app_image_source_provider.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/utils/input_formatters.dart';
import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/providers/bluetooth_weight_provider.dart';
import 'package:eerl_app/features/bootstrap/service/item_image_cache_service.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/shared/widgets/app_photo_capture.dart';

enum D2dMeasureUnit { kg, pcs }

/// How the giver is paid. [pending] (18 Dec 2026): pay later; nothing
/// leaves the centre wallet until the payment is recorded.
enum D2dPaymentMode { cash, upi, pending }

/// One detail from step 1 shown at the top of the items step.
typedef CollectionStepDetail = ({String label, String value, IconData icon});

D2dMeasureUnit defaultCollectionUnit(ItemModel item) {
  final code = item.unitCode.trim().toUpperCase();
  return code == 'PCS' || code == 'PC' || code == 'PIECE'
      ? D2dMeasureUnit.pcs
      : D2dMeasureUnit.kg;
}

class D2dCollectionPhotosStep extends StatelessWidget {
  const D2dCollectionPhotosStep({
    super.key,
    required this.weightProvider,
    required this.selectedItems,
    required this.items,
    required this.photos,
    required this.collectionWeights,
    required this.verifiedWeights,
    required this.units,
    required this.paymentMode,
    this.showPaymentMode = true,
    required this.onCollectionWeightChanged,
    required this.onVerifiedWeightChanged,
    required this.onCapture,
    required this.onRemove,
    required this.onPreview,
    required this.onPaymentModeChanged,
    this.onAddItem,
    this.onRemoveItem,
    this.details = const [],
    this.collectionType,
    this.onEditDetails,
    this.photosRequired = true,
    this.weightGapErrors = const {},
  });

  /// The reason under a line whose weighed figure is further from the
  /// declared one than the centre allows, by item.
  final Map<int, String> weightGapErrors;

  final BluetoothWeightProvider weightProvider;
  final List<int> selectedItems;
  final List<ItemModel> items;
  final Map<int, List<XFile>> photos;
  final Map<int, String> collectionWeights;
  final Map<int, String> verifiedWeights;
  final Map<int, D2dMeasureUnit> units;
  final D2dPaymentMode paymentMode;
  final bool showPaymentMode;
  final void Function(int item, String value) onCollectionWeightChanged;
  final void Function(int item, String value) onVerifiedWeightChanged;
  final ValueChanged<int> onCapture;
  final void Function(int item, int photoIndex) onRemove;
  final ValueChanged<XFile> onPreview;
  final ValueChanged<D2dPaymentMode> onPaymentModeChanged;

  /// Opens the material list. Null hides the "Add collection item" row.
  final VoidCallback? onAddItem;

  /// Takes an item off; null hides each card's delete icon.
  final ValueChanged<int>? onRemoveItem;

  /// What was chosen on step 1 (vehicle, given by, labour, ragpicker),
  /// shown at the top; empty hides the card.
  final List<CollectionStepDetail> details;

  /// The collection type (D2D, MRF, Ramp) and its icon, first in the summary.
  final ({String name, String icon})? collectionType;

  /// Goes back to step 1 to change [details]; null hides the edit button.
  final VoidCallback? onEditDetails;

  /// The agent's `photos_required` setting: false drops each card's star.
  final bool photosRequired;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (details.isNotEmpty) ...[
        _StepOneSummary(
          type: collectionType,
          details: details,
          onEdit: onEditDetails,
        ),
        const SizedBox(height: 12),
      ],
      Text(
        context.l10n.collectionCaptureInstructionShort,
        style: AppTextStyles.semiboldH9_14,
      ),
      const SizedBox(height: 4),
      Text(
        context.l10n.collectionItemsStepHint,
        style: AppTextStyles.mediumSH9_12.copyWith(color: AppColors.neutral600),
      ),
      const SizedBox(height: 12),
      ...selectedItems.map((item) {
        final material = items[item];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _D2dMaterialCard(
            weightGapError: weightGapErrors[item],
            item: item,
            name: material.displayName,
            standardName: material.localName?.trim().isNotEmpty == true
                ? material.name
                : null,
            centreUnitName: material.centreUnitName,
            unitFactor: material.unitFactor,
            imageUrl: material.imageUrl,
            colour: material.colour,
            rate: material.centreUnitName == null
                ? material.rate
                : material.ratePerCentreUnit,
            baseRate: material.rate,
            baseUnitLabel: material.unitCode,
            photos: photos[item] ?? const [],
            collectionWeight: collectionWeights[item] ?? '',
            verifiedWeight: verifiedWeights[item] ?? '',
            unit: units[item] ?? defaultCollectionUnit(material),
            bluetoothTarget: weightProvider.targetItem == item,
            onBluetoothTap:
                material.centreUnitName == null &&
                    (units[item] ?? defaultCollectionUnit(material)) ==
                        D2dMeasureUnit.kg
                ? () => weightProvider.selectTarget(item)
                : null,
            onCollectionWeightChanged: (value) =>
                onCollectionWeightChanged(item, value),
            onVerifiedWeightChanged: (value) =>
                onVerifiedWeightChanged(item, value),
            onCapture: () => onCapture(item),
            onRemove: (index) => onRemove(item, index),
            onPreview: onPreview,
            photosRequired: photosRequired,
            onDelete: onRemoveItem == null ? null : () => onRemoveItem!(item),
          ),
        );
      }),
      if (onAddItem != null) ...[
        if (selectedItems.isEmpty) ...[
          Text(
            context.l10n.collectionItemsEmpty,
            style: AppTextStyles.mediumSH8_14.copyWith(
              color: AppColors.neutral600,
            ),
          ),
          const SizedBox(height: 12),
        ],
        _AddCollectionItemRow(onTap: onAddItem!),
        const SizedBox(height: 16),
      ],
      if (showPaymentMode)
        Container(
          key: const Key('d2d-payment-mode'),
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [HomeStyles.cardShadow],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.collectionPaymentType,
                style: AppTextStyles.mediumSH8_14.copyWith(
                  color: AppColors.neutral600,
                ),
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 8.0;
                  final choices = [
                    _PaymentChoice(
                      choiceKey: const Key('d2d-payment-cash'),
                      label: context.l10n.collectionPaymentCash,
                      icon: 'assets/icons/collection/payment_cash.svg',
                      selected: paymentMode == D2dPaymentMode.cash,
                      onTap: () => onPaymentModeChanged(D2dPaymentMode.cash),
                    ),
                    _PaymentChoice(
                      choiceKey: const Key('d2d-payment-upi'),
                      label: context.l10n.collectionPaymentUpi,
                      icon: 'assets/icons/collection/payment_upi.svg',
                      selected: paymentMode == D2dPaymentMode.upi,
                      onTap: () => onPaymentModeChanged(D2dPaymentMode.upi),
                    ),
                    _PaymentChoice(
                      choiceKey: const Key('d2d-payment-pending'),
                      label: context.l10n.collectionPaymentPending,
                      icon: 'assets/icons/collection/payment_pending.svg',
                      selected: paymentMode == D2dPaymentMode.pending,
                      onTap: () => onPaymentModeChanged(D2dPaymentMode.pending),
                    ),
                  ];
                  // Always one row: the icon over the word keeps three
                  // choices side by side even on a 320 px phone.
                  return Row(
                    children: [
                      for (final (index, choice) in choices.indexed) ...[
                        if (index > 0) const SizedBox(width: gap),
                        Expanded(child: choice),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
    ],
  );
}

class _D2dMaterialCard extends StatelessWidget {
  const _D2dMaterialCard({
    this.weightGapError,
    required this.item,
    required this.name,
    required this.standardName,
    required this.centreUnitName,
    required this.unitFactor,
    required this.imageUrl,
    required this.colour,
    required this.rate,
    required this.baseRate,
    required this.baseUnitLabel,
    required this.photos,
    required this.collectionWeight,
    required this.verifiedWeight,
    required this.unit,
    required this.bluetoothTarget,
    required this.onBluetoothTap,
    required this.onCollectionWeightChanged,
    required this.onVerifiedWeightChanged,
    required this.onCapture,
    required this.onRemove,
    required this.onPreview,
    this.onDelete,
    this.photosRequired = true,
  });

  final String? weightGapError;
  final int item;
  final String name;
  final String? standardName;
  final String? centreUnitName;
  final double? unitFactor;
  final String? imageUrl;
  final String? colour;
  final double? rate;
  final double? baseRate;
  final String baseUnitLabel;
  final List<XFile> photos;
  final String collectionWeight;
  final String verifiedWeight;
  final D2dMeasureUnit unit;
  final bool bluetoothTarget;
  final VoidCallback? onBluetoothTap;
  final ValueChanged<String> onCollectionWeightChanged;
  final ValueChanged<String> onVerifiedWeightChanged;
  final VoidCallback onCapture;
  final ValueChanged<int> onRemove;
  final ValueChanged<XFile> onPreview;
  final VoidCallback? onDelete;
  final bool photosRequired;

  @override
  Widget build(BuildContext context) {
    final unitLabel =
        centreUnitName?.toUpperCase() ??
        (unit == D2dMeasureUnit.kg
            ? context.l10n.collectionUnitKg
            : context.l10n.collectionUnitPcs);
    final headerUnitLabel = centreUnitName == null || unitFactor == null
        ? unitLabel
        : '$_displayUnitLabel '
              '(${_compactNumber(unitFactor!)} ${baseUnitLabel.toLowerCase()})';
    final verifiedQuantity = double.tryParse(verifiedWeight.trim());
    final materialTotal = rate == null || verifiedQuantity == null
        ? null
        : rate! * verifiedQuantity;
    final moneyFormat = NumberFormat('#,##0.00');
    final rateText = rate == null
        ? null
        : '${context.l10n.collectionDetailRate} '
              '₹${moneyFormat.format(rate)}/$_displayUnitLabel';
    final totalAmount = materialTotal == null
        ? null
        : '₹${moneyFormat.format(materialTotal)}';
    final conversionText = centreUnitName == null || unitFactor == null
        ? null
        : _conversionText(
            centreUnitName: centreUnitName!,
            unitFactor: unitFactor!,
            baseUnitLabel: baseUnitLabel,
            verifiedQuantity: verifiedQuantity,
            baseRate: baseRate,
            moneyFormat: moneyFormat,
          );
    final done =
        (double.tryParse(collectionWeight.trim()) ?? 0) > 0 &&
        (verifiedQuantity ?? 0) > 0 &&
        (!photosRequired || photos.isNotEmpty);
    final subtitle = [headerUnitLabel, ?rateText].join('  •  ');
    return Container(
      key: Key('d2d-material-card-$item'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: done ? AppColors.primary500 : AppColors.cool300,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name, unit and rate in one band; a tick once the card is filled.
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(12, 8, onDelete == null ? 12 : 0, 8),

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: done ? AppColors.primary50 : AppColors.cool100,
            ),
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CollectionMaterialThumbnail(
                      name: name,
                      imageUrl: imageUrl,
                      colour: colour,
                    ),
                    if (done)
                      Positioned(
                        right: -6,
                        bottom: -6,
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_circle_rounded,
                            key: Key('collection-item-done-$item'),
                            color: AppColors.primary500,
                            size: 20,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.semiboldH9_14,
                      ),
                      if (standardName != null)
                        Text(
                          standardName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.regularB8_12.copyWith(
                            color: AppColors.neutral600,
                          ),
                        ),
                      Text(
                        subtitle,
                        key: Key('d2d-material-subtitle-$item'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.mediumSH9_12.copyWith(
                          color: AppColors.neutral600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (totalAmount != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 110),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.l10n.collectionDetailMaterialTotal
                                .replaceAll(':', '')
                                .trim(),
                            style: AppTextStyles.mediumSH9_12.copyWith(
                              color: AppColors.neutral600,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              totalAmount,
                              key: Key('d2d-material-total-$item'),
                              style: AppTextStyles.semiboldH9_14.copyWith(
                                color: AppColors.primary600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (onDelete != null)
                  IconButton(
                    key: Key('collection-remove-item-$item'),
                    tooltip: context.l10n.collectionRemoveItemConfirm,
                    onPressed: onDelete,
                    constraints: const BoxConstraints.tightFor(
                      width: 44,
                      height: 44,
                    ),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.red600,
                      size: 22,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _MeasureField(
                        fieldKey: Key('d2d-collection-weight-$item'),
                        labelKey: Key('d2d-collection-label-$item'),
                        label: context.l10n.collectionCollected,
                        value: collectionWeight,
                        unit: unitLabel,
                        required: true,
                        onChanged: onCollectionWeightChanged,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MeasureField(
                        fieldKey: Key('d2d-verified-weight-$item'),
                        labelKey: Key('d2d-verified-label-$item'),
                        label: context.l10n.expenseVerified,
                        required: true,
                        value: verifiedWeight,
                        unit: unitLabel,
                        // The figure alone, like the field beside it: with
                        // "ex" in front it was cut beside the scale icon.
                        hint: collectionWeight.trim().isEmpty
                            ? '123.00'
                            : collectionWeight.trim(),
                        bluetoothTarget: bluetoothTarget,
                        onBluetoothTap: onBluetoothTap,
                        textInputAction: TextInputAction.done,
                        onChanged: onVerifiedWeightChanged,
                      ),
                    ),
                  ],
                ),
                if (conversionText != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    conversionText,
                    style: AppTextStyles.mediumSH9_12.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
                ],
                if (weightGapError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    weightGapError!,
                    key: Key('d2d-weight-gap-error-$item'),
                    style: AppTextStyles.mediumSH9_12.copyWith(
                      color: AppColors.red500,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppPhotoCapture(
                    label: context.l10n.collectionCapturePhoto,
                    isRequired: photosRequired,
                    captureKey: Key('d2d-capture-photo-$item'),
                    // Up to two photos per item.
                    onCapture: photos.length < 2 ? onCapture : null,
                    photos: [
                      for (final (index, photo) in photos.indexed)
                        AppCapturedPhoto(
                          image: appImageSourceProvider(photo.path),
                          onTap: () => onPreview(photo),
                          onRemove: () => onRemove(index),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String get _displayUnitLabel {
    final value = centreUnitName?.trim();
    if (value == null || value.isEmpty) {
      return unit == D2dMeasureUnit.pcs ? 'Piece' : baseUnitLabel.toUpperCase();
    }
    return value[0].toUpperCase() + value.substring(1).toLowerCase();
  }

  String _conversionText({
    required String centreUnitName,
    required double unitFactor,
    required String baseUnitLabel,
    required double? verifiedQuantity,
    required double? baseRate,
    required NumberFormat moneyFormat,
  }) {
    final centreUnit = centreUnitName.trim();
    final parts = <String>[
      '1 $centreUnit = ${_compactNumber(unitFactor)} '
          '${baseUnitLabel.toUpperCase()}',
    ];
    if (verifiedQuantity != null) {
      final quantityText = _compactNumber(verifiedQuantity);
      final pluralUnit = verifiedQuantity == 1 ? centreUnit : '${centreUnit}s';
      parts.add(
        '$quantityText $pluralUnit = '
        '${(verifiedQuantity * unitFactor).toStringAsFixed(2)} '
        '${baseUnitLabel.toUpperCase()}',
      );
    }
    final conversion = parts.join(' · ');
    return baseRate == null
        ? conversion
        : '$conversion '
              '(₹${moneyFormat.format(baseRate)}/${baseUnitLabel.toUpperCase()})';
  }

  String _compactNumber(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value
            .toStringAsFixed(3)
            .replaceFirst(RegExp(r'0+$'), '')
            .replaceFirst(RegExp(r'\.$'), '');
}

class CollectionMaterialThumbnail extends StatelessWidget {
  const CollectionMaterialThumbnail({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.colour,
  });

  final String name;
  final String? imageUrl;
  final String? colour;

  @override
  Widget build(BuildContext context) => FutureBuilder<File?>(
    future: ItemImageCacheService.instance.localFileForUrl(imageUrl),
    builder: (context, snapshot) {
      final file = snapshot.data;
      if (file == null) {
        return Container(
          key: Key('material-colour-swatch-$name'),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _parseMaterialColour(colour),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.cool400),
          ),
        );
      }
      return Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('material-image-$name'),
          onTap: () => AppImagePreviewDialog.show(
            context,
            imageProvider: FileImage(file),
          ),
          borderRadius: BorderRadius.circular(6),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.file(file, width: 40, height: 40, fit: BoxFit.cover),
          ),
        ),
      );
    },
  );
}

Color _parseMaterialColour(String? value) {
  final normalized = value?.trim().replaceFirst('#', '');
  if (normalized == null) return AppColors.primary100;
  final hex = normalized.length == 6 ? 'FF$normalized' : normalized;
  final parsed = int.tryParse(hex, radix: 16);
  return parsed == null ? AppColors.primary100 : Color(parsed);
}

class _MeasureField extends StatefulWidget {
  const _MeasureField({
    required this.fieldKey,
    required this.labelKey,
    required this.label,
    required this.value,
    required this.unit,
    required this.onChanged,
    this.hint,
    this.required = false,
    this.bluetoothTarget = false,
    this.onBluetoothTap,
    this.textInputAction = TextInputAction.next,
  });

  final Key fieldKey;
  final Key labelKey;
  final String label;
  final String value;
  final String unit;
  final String? hint;
  final ValueChanged<String> onChanged;
  final bool required;
  final bool bluetoothTarget;
  final VoidCallback? onBluetoothTap;
  final TextInputAction textInputAction;

  @override
  State<_MeasureField> createState() => _MeasureFieldState();
}

class _MeasureFieldState extends State<_MeasureField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    _focusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant _MeasureField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value &&
        _controller.text != widget.value &&
        !_focusNode.hasFocus) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text.rich(
        key: widget.labelKey,
        TextSpan(
          text: widget.label,
          children: widget.required
              ? const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: AppColors.red600),
                  ),
                ]
              : const [],
        ),
        maxLines: 2,
        style: AppTextStyles.mediumSH8_14,
      ),
      const SizedBox(height: 8),
      SizedBox(
        height: 44,
        child: TextFormField(
          key: widget.fieldKey,
          controller: _controller,
          focusNode: _focusNode,
          onChanged: widget.onChanged,
          keyboardType: AppKeyboards.decimal,
          textInputAction: widget.textInputAction,
          inputFormatters: AppInputFormatters.quantity(),
          style: AppTextStyles.regularB7_14,
          decoration: InputDecoration(
            hintText:
                widget.hint ??
                (widget.required && widget.value.isEmpty ? '123.00' : '---'),
            hintStyle: AppTextStyles.regularB7_14.copyWith(
              color: AppColors.cool600,
            ),
            prefixIcon: Center(
              child: Text(widget.unit, style: AppTextStyles.semiboldH8_16),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 42,
              maxWidth: 42,
            ),
            // Beside the scale icon the figure had room for five letters and
            // its hint was cut ("123.…"): the icon keeps its 44 high tap
            // area in a narrower box, and the gap before it goes.
            contentPadding: EdgeInsets.only(
              right: widget.onBluetoothTap == null ? 8 : 0,
            ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 36,
              maxWidth: 36,
              minHeight: 44,
            ),
            suffixIcon: widget.onBluetoothTap == null
                ? null
                : IconButton(
                    padding: EdgeInsets.zero,
                    key: ValueKey(
                      'verified-weight-bluetooth-${widget.fieldKey}',
                    ),
                    tooltip: 'Use live Bluetooth weight for this item',
                    onPressed: widget.onBluetoothTap,
                    icon: Icon(
                      widget.bluetoothTarget
                          ? Icons.bluetooth_connected_rounded
                          : Icons.bluetooth_rounded,
                      size: 20,
                      color: widget.bluetoothTarget
                          ? AppColors.primary500
                          : AppColors.neutral500,
                    ),
                  ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.cool400),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.cool400),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primary500),
            ),
          ),
        ),
      ),
    ],
  );
}

class _PaymentChoice extends StatelessWidget {
  const _PaymentChoice({
    required this.choiceKey,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final Key choiceKey;
  final String label;
  final String icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: Material(
      color: selected ? AppColors.primary50 : Colors.white,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: selected ? AppColors.primary500 : AppColors.cool300,
          width: selected ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        key: choiceKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 60,
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        icon,
                        key: ValueKey('payment-icon-$label'),
                        width: 20,
                        height: 20,
                        colorFilter: ColorFilter.mode(
                          selected
                              ? AppColors.primary600
                              : AppColors.neutral900,
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.semiboldH9_14.copyWith(
                          color: selected
                              ? AppColors.primary600
                              : AppColors.neutral900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (selected)
                const Positioned(
                  top: 5,
                  right: 5,
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: AppColors.primary500,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// "Add collection item": opens the material list.
class _AddCollectionItemRow extends StatelessWidget {
  const _AddCollectionItemRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.primary50,
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: AppColors.primary500),
      borderRadius: BorderRadius.circular(10),
    ),
    child: InkWell(
      key: const Key('collection-add-item'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: 55,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.primary600,
              size: 22,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                context.l10n.collectionAddCollectionItem,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.semiboldH9_14.copyWith(
                  color: AppColors.primary600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Step 1's choices at the top of the items step, with a way back to edit.
class _StepOneSummary extends StatelessWidget {
  const _StepOneSummary({required this.details, this.type, this.onEdit});

  final List<CollectionStepDetail> details;
  final ({String name, String icon})? type;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('collection-step-one-summary'),
    width: double.infinity,
    constraints: const BoxConstraints(minHeight: 44),
    padding: EdgeInsets.only(left: 12, right: onEdit == null ? 12 : 0),
    decoration: BoxDecoration(
      color: AppColors.cool100,
      borderRadius: BorderRadius.circular(10),
    ),
    // An icon names each detail on a phone, the word itself where there is
    // room for it. On a phone the type has a line of its own, so the vehicle
    // number and the name keep their width.
    child: LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 480;
        final typeDetail = type == null ? null : _type(context, type!, wide);
        final others = [
          for (final (index, detail) in details.indexed)
            _sized(
              wide ? '${detail.label} ${detail.value}' : detail.value,
              _detail(
                label: detail.label,
                value: detail.value,
                valueKey: Key('collection-step-one-detail-$index'),
                icon: Icon(detail.icon, size: 18, color: AppColors.neutral500),
                showLabel: wide,
              ),
            ),
        ];
        final typeItem = typeDetail == null
            ? null
            : _sized(
                wide
                    ? '${context.l10n.collectionDetailType} ${type!.name}'
                    : type!.name,
                typeDetail,
              );
        return Row(
          children: [
            Expanded(
              child: wide || typeDetail == null || others.isEmpty
                  ? _line([?typeItem, ...others])
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          typeDetail,
                          const SizedBox(height: 6),
                          _line(others),
                        ],
                      ),
                    ),
            ),
            if (onEdit != null)
              IconButton(
                key: const Key('collection-step-one-edit'),
                tooltip: context.l10n.edit,
                onPressed: onEdit,
                constraints: const BoxConstraints.tightFor(
                  width: 44,
                  height: 44,
                ),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: AppColors.primary600,
                ),
              ),
          ],
        );
      },
    ),
  );

  Widget _type(
    BuildContext context,
    ({String name, String icon}) type,
    bool showLabel,
  ) => _detail(
    label: context.l10n.collectionDetailType,
    value: type.name,
    valueKey: const Key('collection-step-one-type'),
    icon: SvgPicture.asset(
      type.icon,
      width: 18,
      height: 18,
      colorFilter: const ColorFilter.mode(
        AppColors.neutral500,
        BlendMode.srcIn,
      ),
    ),
    showLabel: showLabel,
  );

  /// A detail with the share of the line its text needs: a long vehicle
  /// number is not cut to half the line beside an empty name. The 4 is the
  /// room of the icon and its gap, which every detail needs.
  ({Widget child, int flex}) _sized(String text, Widget child) =>
      (child: child, flex: text.trim().length.clamp(1, 40) + 4);

  /// The details side by side with a thin divider between them.
  Widget _line(List<({Widget child, int flex})> items) => Row(
    children: [
      for (final (index, item) in items.indexed) ...[
        if (index > 0)
          Container(
            width: 1,
            height: 18,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: AppColors.cool300,
          ),
        Flexible(flex: item.flex, child: item.child),
      ],
    ],
  );

  Widget _detail({
    required String label,
    required String value,
    required Key valueKey,
    required Widget icon,
    required bool showLabel,
  }) => Tooltip(
    message: label,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLabel)
          Text(
            label,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.neutral600,
            ),
          )
        else
          icon,
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            value.trim().isEmpty ? '-' : value.trim(),
            key: valueKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.semiboldH9_14,
          ),
        ),
      ],
    ),
  );
}
