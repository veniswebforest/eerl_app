import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_choice_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/register_source/widgets/iec_register_parts.dart';
import 'package:iec_executive/features/visits/widgets/iec_dashed_box.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

const _gap = SizedBox(height: 16);
final _money = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))];
final _code = [
  FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
  TextInputFormatter.withFunction(
    (_, value) => value.copyWith(text: value.text.toUpperCase()),
  ),
];

class IecMaterialSection extends StatelessWidget {
  const IecMaterialSection({super.key, required this.draft});

  final IecSourceDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final open = draft.open == 'items';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IecSectionHeading(l10n.materialSection),
        _gap,
        IecDropdown<IecMaterialMode>(
          id: 'source-material',
          label: l10n.sortedOrMixedLabel,
          hint: l10n.select,
          values: IecMaterialMode.values,
          value: draft.material,
          labelOf: (m) =>
              m == IecMaterialMode.sorted ? l10n.sorted : l10n.mixed,
          expanded: draft.open == 'material',
          onToggle: () => draft.toggle('material'),
          onSelected: (m) => draft.update(() {
            draft.material = m;
            draft.open = null;
          }),
        ),
        if (draft.material == IecMaterialMode.sorted) ...[
          _gap,
          IecField(
            label: l10n.itemsLabel,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DashboardPickerBox(
                  key: const Key('iec-source-items'),
                  value: draft.items.isEmpty
                      ? l10n.select
                      : l10n.itemsInKg(draft.items.join(', ')),
                  icon: IecAssets.dropdown,
                  iconQuarterTurns: 1,
                  onTap: () => draft.toggle('items'),
                ),
                if (open)
                  Material(
                    color: AppColors.neutral50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.cool400),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (final item in draft.itemNames)
                          CheckboxListTile(
                            key: Key('iec-source-item-$item'),
                            dense: true,
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: AppColors.primary500,
                            title: Text(
                              item,
                              style: AppTextStyles.regularB7_14.copyWith(
                                color: AppColors.neutral950,
                              ),
                            ),
                            value: draft.items.contains(item),
                            onChanged: (on) => draft.update(
                              () => on!
                                  ? draft.items.add(item)
                                  : draft.items.remove(item),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class IecPaymentSection extends StatelessWidget {
  const IecPaymentSection({super.key, required this.draft});

  final IecSourceDraft draft;

  static String _when(IecLocalizations l10n, IecPayWhen w) => switch (w) {
    IecPayWhen.monday => l10n.payMonday,
    IecPayWhen.saturday => l10n.paySaturday,
    IecPayWhen.monthStart => l10n.payMonthStart,
    IecPayWhen.monthEnd => l10n.payMonthEnd,
  };

  static String _method(IecLocalizations l10n, IecPayMethod m) => switch (m) {
    IecPayMethod.cash => l10n.methodCash,
    IecPayMethod.upi => l10n.methodUpi,
    IecPayMethod.bank => l10n.methodBank,
  };

  String? _summary(IecLocalizations l10n) {
    if (draft.payment == IecPaymentType.none) return l10n.noPaymentSummary;
    final figure =
        (draft.payment == IecPaymentType.perKg ? draft.rate : draft.amount).text
            .trim();
    final when = draft.payWhen;
    final method = draft.method;
    if (figure.isEmpty || when == null || method == null) return null;
    final what = draft.payment == IecPaymentType.perKg
        ? l10n.perKgFigure(figure)
        : '₹$figure';
    return l10n.paidSummary(what, _when(l10n, when), _method(l10n, method));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final perKg = draft.payment == IecPaymentType.perKg;
    final summary = _summary(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IecSectionHeading(l10n.paymentSection),
        const SizedBox(height: 12),
        DashboardChoiceChips<IecPaymentType>(
          checkIcon: IecAssets.choiceCheck,
          selected: draft.payment,
          onSelected: (type) => draft.update(() => draft.payment = type),
          choices: [
            (IecPaymentType.none, l10n.noPayment),
            (IecPaymentType.perKg, l10n.perKg),
            (IecPaymentType.fixed, l10n.fixedAmount),
          ],
        ),
        if (draft.payment != IecPaymentType.none) ...[
          const SizedBox(height: 12),
          IecTextRow(
            key: ValueKey(draft.payment),
            id: perKg ? 'rate' : 'amount',
            label: perKg ? l10n.ratePerKgLabel : l10n.amountLabel,
            controller: perKg ? draft.rate : draft.amount,
            hint: perKg ? l10n.rateHint : l10n.amountHint,
            maxLength: 8,
            formatters: _money,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          _gap,
          IecDropdown<IecPayWhen>(
            id: 'source-when',
            label: l10n.howOftenLabel,
            hint: l10n.select,
            values: IecPayWhen.values,
            value: draft.payWhen,
            labelOf: (w) => _when(l10n, w),
            expanded: draft.open == 'when',
            onToggle: () => draft.toggle('when'),
            onSelected: (w) => draft.update(() {
              draft.payWhen = w;
              draft.open = null;
            }),
          ),
          _gap,
          IecDropdown<IecPayMethod>(
            id: 'source-method',
            label: l10n.howLabel,
            hint: l10n.select,
            values: IecPayMethod.values,
            value: draft.method,
            labelOf: (m) => _method(l10n, m),
            expanded: draft.open == 'method',
            onToggle: () => draft.toggle('method'),
            onSelected: (m) => draft.update(() {
              draft.method = m;
              draft.open = null;
            }),
          ),
          if (draft.method == IecPayMethod.upi) ...[
            _gap,
            IecTextRow(
              id: 'upi',
              label: l10n.upiIdLabel,
              controller: draft.upiId,
              hint: 'name@bank',
            ),
          ],
          if (draft.method == IecPayMethod.bank)
            for (final (id, label, controller) in [
              ('bank', l10n.bankNameLabel, draft.bankName),
              ('account-name', l10n.accountNameLabel, draft.accountName),
              ('account', l10n.accountNumberLabel, draft.accountNumber),
              ('ifsc', l10n.ifscLabel, draft.ifsc),
            ]) ...[
              _gap,
              IecTextRow(
                id: id,
                label: label,
                controller: controller,
                hint: label,
              ),
            ],
        ],
        if (summary != null) ...[
          const SizedBox(height: 12),
          IecSummaryBox(text: summary),
        ],
      ],
    );
  }
}

/// GSTIN, PAN and the agreement: all optional.
class IecDocumentsSection extends StatelessWidget {
  const IecDocumentsSection({super.key, required this.draft});

  final IecSourceDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final file = draft.agreementFile;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IecSectionHeading(l10n.documentsSection),
        _gap,
        IecTextRow(
          id: 'gstin',
          label: l10n.gstinLabel,
          required: false,
          controller: draft.gstin,
          hint: '22AAAAA0000A1Z5',
          maxLength: 15,
          formatters: _code,
        ),
        _gap,
        IecTextRow(
          id: 'pan',
          label: l10n.panLabel,
          required: false,
          controller: draft.pan,
          hint: 'ABCPS1234A',
          maxLength: 10,
          formatters: _code,
        ),
        // The file upload is not joined yet.
        if (!draft.live) ...[
          const SizedBox(height: 24),
          IecSectionHeading(l10n.agreementSection, help: l10n.agreementHelp),
          const SizedBox(height: 12),
          IecDashedBox(
            key: const Key('iec-source-agreement'),
            minHeight: 76,
            // Static: stands for the picked file.
            onTap: () => draft.update(
              () => draft.agreementFile =
                  'Agreement_${draft.business.text.replaceAll(' ', '')}.pdf',
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.file_upload_outlined,
                  size: 22,
                  color: AppColors.primary500,
                ),
                const SizedBox(height: 6),
                Text(
                  file == null ? l10n.uploadAgreement : l10n.fileUploaded(file),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.mediumSH8_14.copyWith(
                    color: AppColors.neutral950,
                  ),
                ),
              ],
            ),
          ),
          _gap,
          IecDateRow(
            id: 'agreement-till',
            label: l10n.agreementTillLabel,
            required: false,
            hint: l10n.selectDate,
            value: draft.agreementTill,
            today: draft.today,
            onPicked: (d) => draft.update(() => draft.agreementTill = d),
          ),
        ],
      ],
    );
  }
}
