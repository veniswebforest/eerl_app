import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/utils/input_formatters.dart';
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

/// Capital letters and digits: GSTIN, PAN, IFSC.
final iecCodeFormatters = [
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
    return IecFormSection(
      icon: Icons.inventory_2_outlined,
      title: l10n.materialSection,
      complete: draft.materialComplete,
      children: [
        IecChipField<IecMaterialMode>(
          id: 'source-material',
          label: l10n.sortedOrMixedLabel,
          values: IecMaterialMode.values,
          value: draft.material,
          labelOf: (m) =>
              m == IecMaterialMode.sorted ? l10n.sorted : l10n.mixed,
          onSelected: (m) => draft.update(() => draft.material = m),
        ),
        if (draft.material == IecMaterialMode.sorted)
          IecField(
            label: l10n.itemsLabel,
            compact: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DashboardPickerBox(
                  key: const Key('iec-source-items'),
                  compact: true,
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
    return IecFormSection(
      icon: Icons.payments_outlined,
      title: l10n.paymentSection,
      complete: draft.paymentComplete,
      children: [
        DashboardChoiceChips<IecPaymentType>(
          checkIcon: IecAssets.choiceCheck,
          minHeight: 44,
          selected: draft.payment,
          onSelected: (type) => draft.update(() => draft.payment = type),
          choices: [
            (IecPaymentType.none, l10n.noPayment),
            (IecPaymentType.perKg, l10n.perKg),
            (IecPaymentType.fixed, l10n.fixedAmount),
          ],
        ),
        if (draft.payment != IecPaymentType.none) ...[
          IecFieldPair(
            IecTextRow(
              key: ValueKey(draft.payment),
              id: perKg ? 'rate' : 'amount',
              label: perKg ? l10n.ratePerKgLabel : l10n.amountLabel,
              controller: perKg ? draft.rate : draft.amount,
              hint: perKg ? l10n.rateHint : l10n.amountHint,
              maxLength: 11,
              formatters: AppInputFormatters.money(maxValue: draft.maxFigure),
              keyboardType: AppKeyboards.decimal,
            ),
            IecDropdown<IecPayWhen>(
              id: 'source-when',
              label: l10n.howOftenLabel,
              hint: l10n.select,
              compact: true,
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
          ),
          IecChipField<IecPayMethod>(
            id: 'source-method',
            label: l10n.howLabel,
            values: IecPayMethod.values,
            value: draft.method,
            labelOf: (m) => _method(l10n, m),
            onSelected: (m) => draft.update(() => draft.method = m),
          ),
          if (draft.method == IecPayMethod.upi)
            IecTextRow(
              id: 'upi',
              label: l10n.upiIdLabel,
              controller: draft.upiId,
              hint: 'name@bank',
              keyboardType: AppKeyboards.email,
              formatters: AppInputFormatters.email,
              error: draft.upiInvalid ? l10n.upiInvalid : null,
            ),
          if (draft.method == IecPayMethod.bank) ...[
            IecFieldPair(
              _bank('bank', l10n.bankNameLabel, draft.bankName),
              _bank('account-name', l10n.accountNameLabel, draft.accountName),
            ),
            IecFieldPair(
              IecTextRow(
                id: 'account',
                label: l10n.accountNumberLabel,
                controller: draft.accountNumber,
                hint: l10n.accountNumberLabel,
                maxLength: 20,
                keyboardType: AppKeyboards.number,
                formatters: AppInputFormatters.digits(maxLength: 20),
                error: draft.accountInvalid ? l10n.accountInvalid : null,
              ),
              IecTextRow(
                id: 'ifsc',
                label: l10n.ifscLabel,
                controller: draft.ifsc,
                hint: 'SBIN0001234',
                maxLength: 11,
                formatters: iecCodeFormatters,
                error: draft.ifscInvalid ? l10n.ifscInvalid : null,
              ),
            ),
          ],
        ],
        if (summary != null) IecSummaryBox(text: summary),
      ],
    );
  }

  Widget _bank(String id, String label, TextEditingController controller) =>
      IecTextRow(id: id, label: label, controller: controller, hint: label);
}

/// GSTIN, PAN and the agreement: all optional, so folded away until opened
/// or already filled.
class IecDocumentsSection extends StatefulWidget {
  const IecDocumentsSection({super.key, required this.draft});

  final IecSourceDraft draft;

  @override
  State<IecDocumentsSection> createState() => _IecDocumentsSectionState();
}

class _IecDocumentsSectionState extends State<IecDocumentsSection> {
  late var _expanded =
      widget.draft.gstin.text.isNotEmpty ||
      widget.draft.pan.text.isNotEmpty ||
      widget.draft.agreementFile != null ||
      widget.draft.agreementTill != null;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final draft = widget.draft;
    final file = draft.agreementFile;
    return IecFormSection(
      key: const Key('iec-source-documents'),
      icon: Icons.description_outlined,
      title: l10n.documentsSection,
      help: draft.live ? l10n.documentsHelpShort : l10n.documentsHelp,
      expanded: _expanded,
      onToggle: () => setState(() => _expanded = !_expanded),
      children: [
        IecFieldPair(
          IecTextRow(
            id: 'gstin',
            label: l10n.gstinLabel,
            required: false,
            controller: draft.gstin,
            hint: '22AAAAA0000A1Z5',
            maxLength: 15,
            formatters: iecCodeFormatters,
            error: draft.gstinInvalid ? l10n.gstinInvalid : null,
          ),
          IecTextRow(
            id: 'pan',
            label: l10n.panLabel,
            required: false,
            controller: draft.pan,
            hint: 'ABCPS1234A',
            maxLength: 10,
            formatters: iecCodeFormatters,
            error: draft.panInvalid
                ? l10n.panInvalid
                : draft.gstinPanMismatch
                ? l10n.gstinPanMismatch
                : null,
          ),
        ),
        // The file upload is not joined yet.
        if (!draft.live) ...[
          IecField(
            label: l10n.agreementSection,
            required: false,
            compact: true,
            child: IecDashedBox(
              key: const Key('iec-source-agreement'),
              minHeight: 48,
              // Static: stands for the picked file.
              onTap: () => draft.update(
                () => draft.agreementFile =
                    'Agreement_${draft.business.text.replaceAll(' ', '')}.pdf',
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.file_upload_outlined,
                    size: 20,
                    color: AppColors.primary500,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      file == null
                          ? l10n.uploadAgreement
                          : l10n.fileUploaded(file),
                      style: AppTextStyles.mediumSH8_14.copyWith(
                        color: AppColors.neutral950,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Text(
            l10n.agreementHelp,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.neutral600,
            ),
          ),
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
