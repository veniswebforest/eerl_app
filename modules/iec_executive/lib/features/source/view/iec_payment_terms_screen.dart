import 'package:eerl_app/core/utils/input_formatters.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_choice_chips.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/widgets/iec_save.dart';
import 'package:iec_executive/core/widgets/iec_save_button.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/register_source/widgets/iec_register_parts.dart';
import 'package:iec_executive/features/register_source/widgets/iec_terms_sections.dart';
import 'package:iec_executive/features/source/model/iec_plan_words.dart';
import 'package:iec_executive/features/source/model/iec_source_detail.dart';
import 'package:iec_executive/features/source/model/iec_source_plan.dart';
import 'package:iec_executive/features/source/widgets/iec_plan_parts.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// IEC-M03 Payment Terms: new terms from a day; the old ones hold until
/// then. Pops the saved version.
class IecPaymentTermsScreen extends StatefulWidget {
  const IecPaymentTermsScreen({
    super.key,
    required this.source,
    required this.plan,
    this.onSave,
  });

  final IecSourceDetail source;
  final IecSourcePlan plan;

  /// Saves before the popup says so; left out on sample data.
  final Future<void> Function(IecPaymentTerms terms, DateTime from)? onSave;

  @override
  State<IecPaymentTermsScreen> createState() => _IecPaymentTermsScreenState();
}

class _IecPaymentTermsScreenState extends State<IecPaymentTermsScreen>
    with IecSaver {
  late var _type = _now?.type ?? IecPaymentType.none;
  late var _perItem = _now?.perItem ?? false;

  /// Paid by the week, else by the month; null until chosen.
  bool? _weekly;
  int? _weekday;
  int? _monthDay;
  IecPayMethod? _method;
  DateTime? _from;
  String? _open;

  late final _rate = _text(_figure(_now?.rate));
  late final _amount = _text(_figure(_now?.amount));
  late final _itemRates = {
    for (final item in _plan.items)
      item.id: _text(_figure(_now?.itemRates[item.id])),
  };
  late final _upiId = _text(_now?.upiId);
  late final _bankName = _text(_now?.bankName);
  late final _accountName = _text(_now?.accountName);
  late final _accountNumber = _text(_now?.accountNumber);
  late final _ifsc = _text(_now?.ifsc);

  IecSourcePlan get _plan => widget.plan;
  IecPaymentTerms? get _now => _plan.termsNow?.terms;

  final _controllers = <TextEditingController>[];

  TextEditingController _text(String? value) {
    final controller = TextEditingController(text: value)
      ..addListener(() => setState(() {}));
    _controllers.add(controller);
    return controller;
  }

  static String? _figure(double? value) => value == null
      ? null
      : value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : '$value';

  @override
  void initState() {
    super.initState();
    if (_now case final now? when now.type != IecPaymentType.none) {
      _weekly = now.weekday != null;
      _weekday = now.weekday;
      _monthDay = now.monthDay;
      _method = now.method;
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  static double? _money(TextEditingController controller) {
    final value = double.tryParse(controller.text.trim());
    return value == null || value <= 0 ? null : value;
  }

  static bool _wrong(TextEditingController c, RegExp pattern) =>
      c.text.trim().isNotEmpty && !pattern.hasMatch(c.text.trim());

  /// A rate for each item needs a Sorted pickup point that says its items.
  bool get _canRateItems => _plan.sorted && _plan.items.isNotEmpty;

  /// The terms as filled in; null while something is missing or wrong.
  IecPaymentTerms? get _terms {
    if (_type == IecPaymentType.none) return const IecPaymentTerms();
    final perKg = _type == IecPaymentType.perKg;
    final perItem = perKg && _perItem && _canRateItems;
    final figure = perItem ? null : _money(perKg ? _rate : _amount);
    if (!perItem && figure == null) return null;
    final rates = <String, double>{};
    if (perItem) {
      for (final MapEntry(:key, :value) in _itemRates.entries) {
        final rate = _money(value);
        if (rate == null) return null;
        rates[key] = rate;
      }
    }
    final weekly = _weekly;
    if (weekly == null || (weekly ? _weekday : _monthDay) == null) return null;
    String typed(TextEditingController c) => c.text.trim();
    switch (_method) {
      case null:
        return null;
      case IecPayMethod.cash:
        break;
      case IecPayMethod.upi:
        if (!iecUpiPattern.hasMatch(typed(_upiId))) return null;
      case IecPayMethod.bank:
        if (typed(_accountName).isEmpty ||
            !iecAccountPattern.hasMatch(typed(_accountNumber)) ||
            !iecIfscPattern.hasMatch(typed(_ifsc))) {
          return null;
        }
    }
    final upi = _method == IecPayMethod.upi;
    final bank = _method == IecPayMethod.bank;
    return IecPaymentTerms(
      type: _type,
      rate: perKg ? figure : null,
      itemRates: rates,
      amount: perKg ? null : figure,
      weekday: weekly ? _weekday : null,
      monthDay: weekly ? null : _monthDay,
      method: _method,
      upiId: upi ? typed(_upiId) : '',
      bankName: bank ? typed(_bankName) : '',
      accountName: bank ? typed(_accountName) : '',
      accountNumber: bank ? typed(_accountNumber) : '',
      ifsc: bank ? typed(_ifsc).toUpperCase() : '',
    );
  }

  void _toggle(String field) =>
      setState(() => _open = _open == field ? null : field);

  Future<void> _save(IecPaymentTerms terms, DateTime from) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = IecLocalizations.of(context);
    final words = IecPlanWords(l10n);
    final save = widget.onSave;
    final saved = await saveFirst(
      save == null ? null : () => save(terms, from),
      failedTitle: l10n.termsNotSaved,
    );
    if (!saved || !mounted) return;
    await showIecPlanSavedPopup(
      context,
      id: 'terms-saved',
      title: l10n.termsSavedTitle,
      message: from.isAfter(_plan.today)
          ? l10n.termsSavedLater(widget.source.name, words.day(from))
          : l10n.termsSavedToday(widget.source.name),
    );
    if (mounted) {
      Navigator.of(context).pop(
        IecTermsVersion(from: from, summary: words.terms(terms), terms: terms),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final words = IecPlanWords(l10n);
    final terms = _terms, from = _from;
    final paid = _type != IecPaymentType.none;
    final changed =
        terms != null &&
        from != null &&
        !(_plan.termsOn(from)?.terms?.sameAs(terms) ?? false);

    return IecPlanPage(
      key: const Key('iec-payment-terms-screen'),
      title: l10n.paymentSection,
      subtitle: widget.source.name,
      actions: [
        IecSaveButton(
          saving: saving,
          button: DashboardButton(
            key: const Key('iec-save-terms'),
            label: l10n.savePaymentTerms,
            radius: 12,
            onPressed: changed ? () => _save(terms, from) : null,
          ),
        ),
      ],
      children: [
        IecNowCard(
          caption: l10n.paymentNow,
          text: switch (_plan.termsNow?.summary) {
            null || '' => l10n.noPayment,
            final summary => summary,
          },
          planned: [
            for (final version in _plan.termsToCome)
              words.planned(version.from, version.summary),
          ],
        ),
        IecField(
          label: l10n.newTerms,
          child: DashboardChoiceChips<IecPaymentType>(
            keyPrefix: 'iec-terms-type',
            checkIcon: IecAssets.choiceCheck,
            minHeight: 44,
            selected: _type,
            onSelected: (type) => setState(() => _type = type),
            choices: [
              (IecPaymentType.none, l10n.noPayment),
              (IecPaymentType.perKg, l10n.perKg),
              (IecPaymentType.fixed, l10n.fixedAmount),
            ],
          ),
        ),
        if (paid) ..._paid(l10n, words),
        IecPlanDateField(
          id: 'terms-from',
          label: l10n.startingFromLabel,
          value: _from,
          today: _plan.today,
          open: _open == 'from',
          onToggle: () => _toggle('from'),
          note: l10n.termsDateNote,
          onPicked: (day) => setState(() {
            _from = day;
            _open = null;
          }),
        ),
        if (changed)
          IecPreviewCard(
            key: const Key('iec-terms-preview'),
            caption: l10n.newTermsFrom(words.day(from)),
            text: words.terms(terms),
            detail: words.itemRates(terms, _plan),
          ),
      ],
    );
  }

  List<Widget> _paid(IecLocalizations l10n, IecPlanWords words) {
    final perKg = _type == IecPaymentType.perKg;
    final perItem = perKg && _perItem && _canRateItems;
    return [
      if (perKg && _canRateItems)
        IecField(
          label: l10n.rateLabel,
          child: DashboardChoiceChips<bool>(
            keyPrefix: 'iec-terms-rate',
            checkIcon: IecAssets.choiceCheck,
            minHeight: 44,
            selected: _perItem,
            onSelected: (perItem) => setState(() => _perItem = perItem),
            choices: [(false, l10n.oneRate), (true, l10n.ratePerItem)],
          ),
        ),
      if (perItem)
        for (final item in _plan.items)
          IecTextRow(
            key: ValueKey(item.id),
            id: 'item-${item.id}',
            label: item.name,
            controller: _itemRates[item.id]!,
            hint: l10n.itemRateHint,
            maxLength: 11,
            formatters: AppInputFormatters.money(maxValue: iecMaxRate),
            keyboardType: AppKeyboards.decimal,
          )
      else
        IecTextRow(
          key: ValueKey(_type),
          id: perKg ? 'rate' : 'amount',
          label: perKg ? l10n.ratePerKgLabel : l10n.amountEachDay,
          controller: perKg ? _rate : _amount,
          hint: perKg ? l10n.itemRateHint : l10n.amountHint,
          maxLength: 11,
          formatters: AppInputFormatters.money(
            maxValue: perKg ? iecMaxRate : iecMaxFixedAmount,
          ),
          keyboardType: AppKeyboards.decimal,
        ),
      IecField(
        label: l10n.howOftenLabel,
        child: DashboardChoiceChips<bool?>(
          keyPrefix: 'iec-terms-often',
          checkIcon: IecAssets.choiceCheck,
          minHeight: 44,
          selected: _weekly,
          onSelected: (weekly) => setState(() => _weekly = weekly),
          choices: [(true, l10n.categoryWeekly), (false, l10n.categoryMonthly)],
        ),
      ),
      if (_weekly == true)
        IecField(
          label: l10n.paymentDay,
          child: IecDayPills.weekdays(
            id: 'terms-day',
            selected: {?_weekday},
            onTap: (day) => setState(() => _weekday = day),
          ),
        ),
      if (_weekly == false)
        IecDropdown<int>(
          id: 'terms-month-day',
          label: l10n.paymentDay,
          hint: l10n.select,
          // The server takes 1 to 28, or the last day.
          values: [iecLastDay, for (var day = 1; day <= 28; day++) day],
          value: _monthDay,
          labelOf: (day) =>
              day == iecLastDay ? l10n.lastDayOfMonth : l10n.dayOfMonth('$day'),
          expanded: _open == 'month-day',
          onToggle: () => _toggle('month-day'),
          onSelected: (day) => setState(() {
            _monthDay = day;
            _open = null;
          }),
        ),
      IecField(
        label: l10n.paidBy,
        child: DashboardChoiceChips<IecPayMethod?>(
          keyPrefix: 'iec-terms-method',
          checkIcon: IecAssets.choiceCheck,
          minHeight: 44,
          selected: _method,
          onSelected: (method) => setState(() => _method = method),
          choices: [
            (IecPayMethod.cash, l10n.methodCash),
            (IecPayMethod.upi, l10n.methodUpi),
            (IecPayMethod.bank, l10n.methodBank),
          ],
        ),
      ),
      if (_method == IecPayMethod.upi)
        IecTextRow(
          id: 'upi',
          label: l10n.upiIdLabel,
          controller: _upiId,
          hint: 'name@bank',
          keyboardType: AppKeyboards.email,
          formatters: AppInputFormatters.email,
          error: _wrong(_upiId, iecUpiPattern) ? l10n.upiInvalid : null,
        ),
      if (_method == IecPayMethod.bank) ...[
        IecFieldPair(
          IecTextRow(
            id: 'account-name',
            label: l10n.accountNameLabel,
            controller: _accountName,
            hint: l10n.accountNameLabel,
          ),
          IecTextRow(
            id: 'account',
            label: l10n.accountNumberLabel,
            controller: _accountNumber,
            hint: l10n.accountNumberLabel,
            maxLength: 20,
            keyboardType: AppKeyboards.number,
            formatters: AppInputFormatters.digits(maxLength: 20),
            error: _wrong(_accountNumber, iecAccountPattern)
                ? l10n.accountInvalid
                : null,
          ),
        ),
        IecFieldPair(
          IecTextRow(
            id: 'ifsc',
            label: l10n.ifscLabel,
            controller: _ifsc,
            hint: 'SBIN0001234',
            maxLength: 11,
            formatters: iecCodeFormatters,
            error: _wrong(_ifsc, iecIfscPattern) ? l10n.ifscInvalid : null,
          ),
          IecTextRow(
            id: 'bank',
            label: l10n.bankNameOptional,
            required: false,
            controller: _bankName,
            hint: l10n.bankNameLabel,
          ),
        ),
      ],
    ];
  }
}
