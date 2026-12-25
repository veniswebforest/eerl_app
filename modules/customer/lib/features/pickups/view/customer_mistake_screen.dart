import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/customer_format.dart';
import 'package:customer/core/widgets/customer_form_page.dart';
import 'package:customer/core/widgets/customer_submit_button.dart';
import 'package:customer/features/pickups/model/customer_pickup_record.dart';
import 'package:customer/l10n/customer_localization_scope.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_choice_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';

/// CS-M05 Report a mistake in a collected pickup: what is wrong, and for a
/// weight the item and what it should weigh.
class CustomerMistakeScreen extends StatefulWidget {
  const CustomerMistakeScreen({
    super.key,
    required this.pickup,
    this.supervisorName,
    required this.onSubmit,
    this.onSent,
    this.onAddPhoto,
  });

  final CustomerPickupRecord pickup;

  /// Who checks it, named in the amber note.
  final String? supervisorName;
  final Future<void> Function(CustomerMistakeReport report) onSubmit;
  final void Function(BuildContext context)? onSent;
  final VoidCallback? onAddPhoto;

  @override
  State<CustomerMistakeScreen> createState() => _CustomerMistakeScreenState();
}

class _CustomerMistakeScreenState extends State<CustomerMistakeScreen> {
  final _kg = TextEditingController();
  final _note = TextEditingController();
  CustomerMistakeKind? _kind;
  CustomerPickupItem? _item;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _kg.addListener(_changed);
    _note.addListener(_changed);
  }

  @override
  void dispose() {
    _kg.dispose();
    _note.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  double? get _kgValue {
    final value = double.tryParse(_kg.text.trim());
    return value == null || value < 0 || value > 100000 ? null : value;
  }

  /// A weight needs its item and the right figure; anything else needs words.
  bool get _valid => switch (_kind) {
    null => false,
    CustomerMistakeKind.weight => _item != null && _kgValue != null,
    _ => _note.text.trim().isNotEmpty,
  };

  Future<void> _chooseItem() async {
    final picked = await showModuleSheet<CustomerPickupItem>(
      context,
      builder: (_) => CustomerLocalizationScope(
        child: Builder(
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                CustomerLocalizations.of(context).itemLabel,
                style: AppTextStyles.semiboldH7_18.copyWith(
                  color: AppColors.neutral950,
                ),
              ),
              const SizedBox(height: 8),
              for (final item in widget.pickup.items)
                ListTile(
                  key: Key('customer-mistake-item-${item.name}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    item.name,
                    style: AppTextStyles.regularB7_14.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                  trailing: Text(
                    CustomerFormat.kg(context, item.kg),
                    style: AppTextStyles.mediumSH8_14.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
                  onTap: () => Navigator.of(context).pop(item),
                ),
            ],
          ),
        ),
      ),
    );
    if (mounted && picked != null) setState(() => _item = picked);
  }

  Future<void> _submit() async {
    final kind = _kind;
    if (kind == null || !_valid || _saving) return;
    final weight = kind == CustomerMistakeKind.weight;
    final note = _note.text.trim();
    setState(() => _saving = true);
    try {
      await widget.onSubmit(
        CustomerMistakeReport(
          pickupId: widget.pickup.id,
          kind: kind,
          itemName: weight ? _item?.name : null,
          correctKg: weight ? _kgValue : null,
          note: note.isEmpty ? null : note,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (mounted) widget.onSent?.call(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final pickup = widget.pickup;
    final at = pickup.collectedAt;
    final when = at == null
        ? CustomerFormat.day(context, pickup.date)
        : l10n.whenComma(
            CustomerFormat.day(context, at),
            CustomerFormat.clock(context, TimeOfDay.fromDateTime(at)),
          );
    final vehicle = [
      ?pickup.vehicleNumber,
      ?pickup.driverName,
    ].where((part) => part.isNotEmpty).join(' · ');
    final name = widget.supervisorName?.trim() ?? '';
    final item = _item;
    const gap = SizedBox(height: 24);
    const small = SizedBox(height: 8);
    return CustomerFormPage(
      title: l10n.reportMistake,
      subtitle: l10n.pickupOnAt(when),
      scrollKey: const Key('customer-mistake-scroll'),
      button: CustomerSubmitButton(
        buttonKey: const Key('customer-mistake-submit'),
        label: l10n.sendRequest,
        enabled: _valid,
        saving: _saving,
        onPressed: _submit,
      ),
      children: [
        DashboardCard(
          radius: 12,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (vehicle.isNotEmpty) ...[
                  Text(
                    vehicle,
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  [
                    for (final i in pickup.items)
                      '${i.name} ${CustomerFormat.kg(context, i.kg)}',
                    l10n.totalKg(CustomerFormat.kg(context, pickup.totalKg)),
                  ].join(' · '),
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    height: 18 / 12,
                    color: AppColors.neutral700,
                  ),
                ),
              ],
            ),
          ),
        ),
        gap,
        DashboardFieldLabel(l10n.whatIsWrong),
        small,
        DashboardChoiceChips<CustomerMistakeKind?>(
          keyPrefix: 'customer-mistake-kind',
          minHeight: 44,
          checkIcon: CustomerAssets.check,
          selected: _kind,
          onSelected: (kind) => setState(() => _kind = kind),
          choices: [
            (CustomerMistakeKind.weight, l10n.wrongWeight),
            (CustomerMistakeKind.item, l10n.wrongItem),
            (CustomerMistakeKind.dateOrTime, l10n.wrongDateTime),
            (CustomerMistakeKind.vehicle, l10n.wrongVehicle),
            (CustomerMistakeKind.other, l10n.reasonOther),
          ],
        ),
        if (_kind == CustomerMistakeKind.weight) ...[
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DashboardFieldLabel(l10n.itemLabel),
                    small,
                    DashboardPickerBox(
                      key: const Key('customer-mistake-item'),
                      value: item?.name ?? l10n.choose,
                      placeholder: item == null,
                      icon: CustomerAssets.chevron,
                      iconQuarterTurns: 1,
                      onTap: _chooseItem,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DashboardFieldLabel(l10n.recordedLabel, required: false),
                    small,
                    Container(
                      key: const Key('customer-mistake-recorded'),
                      height: 55,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.neutral50,
                        border: Border.all(color: AppColors.cool400),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item == null
                            ? l10n.noValue
                            : CustomerFormat.kg(context, item.kg),
                        style: AppTextStyles.regularB7_14.copyWith(
                          color: AppColors.neutral950,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          gap,
          DashboardFieldLabel(l10n.correctWeight),
          small,
          DashboardTextField(
            key: const Key('customer-mistake-kg'),
            controller: _kg,
            hint: l10n.correctWeightHint,
            maxLength: 8,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            formatters: [
              FilteringTextInputFormatter.allow(
                RegExp(r'^\d{0,6}(\.\d{0,1})?'),
              ),
            ],
          ),
        ],
        gap,
        // The words are required for everything but a weight.
        DashboardFieldLabel(
          l10n.mistakeNote,
          required: _kind != null && _kind != CustomerMistakeKind.weight,
        ),
        small,
        DashboardTextArea(
          key: const Key('customer-mistake-note'),
          controller: _note,
          hint: l10n.mistakeNoteHint,
          height: 88,
          maxLength: 150,
        ),
        if (widget.onAddPhoto != null) ...[
          const SizedBox(height: 16),
          DottedBorder(
            options: const RoundedRectDottedBorderOptions(
              radius: Radius.circular(12),
              color: AppColors.primary500,
              dashPattern: [4, 3],
              strokeWidth: 1,
              padding: EdgeInsets.zero,
            ),
            child: Material(
              color: AppColors.primary50,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const Key('customer-mistake-photo'),
                onTap: widget.onAddPhoto,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        CustomerAssets.camera,
                        width: 20,
                        height: 20,
                        colorFilter: SharedIcons.tint(AppColors.primary500),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.addPhoto,
                          style: AppTextStyles.mediumSH8_14.copyWith(
                            color: AppColors.neutral950,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        // Who checks it, in the amber note.
        Container(
          key: const Key('customer-mistake-info'),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF6DC),
            border: Border.all(color: AppColors.warnBorder),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                CustomerAssets.info,
                width: 18,
                height: 18,
                colorFilter: SharedIcons.tint(AppColors.amberDeep),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  name.isEmpty
                      ? l10n.mistakeInfoNoName
                      : l10n.mistakeInfo(name),
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    height: 17 / 12,
                    color: AppColors.amberDeep,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
