import 'package:customer/core/customer_format.dart';
import 'package:customer/core/customer_layout.dart';
import 'package:customer/features/extra_pickup/model/customer_extra_pickup.dart';
import 'package:customer/features/extra_pickup/widgets/customer_time_window_field.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_date_picker.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_page_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// CS-M02 Extra pickup: the day, the time, about how many kg and a note.
/// "Ask for this pickup" stays grey until the three required answers are in.
class CustomerExtraPickupScreen extends StatefulWidget {
  const CustomerExtraPickupScreen({
    super.key,
    required this.info,
    required this.onSubmit,
    this.onSent,
  });

  final CustomerExtraPickupContext info;

  /// Sends the request; the form shows a spinner until it answers.
  final Future<void> Function(CustomerExtraPickup request) onSubmit;

  /// Called once [onSubmit] has answered and the spinner is gone, with the
  /// form's own context: the place to show "Request sent".
  final void Function(BuildContext context)? onSent;

  @override
  State<CustomerExtraPickupScreen> createState() =>
      _CustomerExtraPickupScreenState();
}

class _CustomerExtraPickupScreenState extends State<CustomerExtraPickupScreen> {
  static const _noteMax = 150;

  /// What a size pill fills in, and the range it stands for.
  static const _sizes = <(String, double)>[
    ('small', 25),
    ('medium', 100),
    ('large', 250),
  ];

  final _kg = TextEditingController();
  final _note = TextEditingController();
  DateTime? _date;
  var _dateOpen = false;
  var _time = const CustomerTimeWindow();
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
    return value == null || value <= 0 || value > 100000 ? null : value;
  }

  /// The pill the typed weight falls in.
  String? get _size {
    final kg = _kgValue;
    if (kg == null) return null;
    return kg < 50
        ? 'small'
        : kg <= 200
        ? 'medium'
        : 'large';
  }

  bool get _valid => _date != null && _time.isComplete && _kgValue != null;

  void _why(DateTime day) {
    final l10n = CustomerLocalizations.of(context);
    final info = widget.info;
    final date = CustomerFormat.day(context, day);
    final reason = day.isBefore(DateUtils.dateOnly(info.today))
        ? l10n.dayPast(date)
        : day.isAfter(info.lastDay)
        ? l10n.dayTooFar(date)
        : info.closedDays.contains(day)
        ? l10n.dayClosed(date)
        : l10n.dayPaused(date);
    AppSnackbar.show(context, title: l10n.dayNotAvailable, message: reason);
  }

  Future<void> _submit() async {
    final date = _date, kg = _kgValue;
    if (date == null || kg == null || !_time.isComplete || _saving) return;
    final (start, end) = _time.window;
    final note = _note.text.trim();
    setState(() => _saving = true);
    try {
      await widget.onSubmit(
        CustomerExtraPickup(
          date: date,
          windowStart: start,
          windowEnd: end,
          expectedQtyKg: kg,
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
    final info = widget.info;
    final days = info.scheduleDays;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: CustomerLayout.pageMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: DashboardPageHeader(
                    title: l10n.extraPickup,
                    subtitle: days == null || days.isEmpty
                        ? info.pickupPointName
                        : l10n.usualDays(info.pickupPointName, days),
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    key: const Key('customer-extra-pickup-scroll'),
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DashboardFieldLabel(l10n.dateLabel),
                        const SizedBox(height: 8),
                        DashboardPickerBox(
                          key: const Key('customer-extra-date'),
                          value: _date == null
                              ? l10n.chooseDate
                              : CustomerFormat.day(context, _date!),
                          placeholder: _date == null,
                          icon: 'assets/icons/tasks/calendar.svg',
                          onTap: () => setState(() => _dateOpen = !_dateOpen),
                        ),
                        if (_dateOpen) ...[
                          const SizedBox(height: 8),
                          DashboardDatePicker(
                            today: info.today,
                            lastDate: info.lastDay,
                            closedDays: info.closedDays,
                            blockedDays: info.pausedDays,
                            onDisabledTap: _why,
                            selected: _date,
                            note: l10n.dateNote,
                            cancelLabel: l10n.cancel,
                            doneLabel: l10n.done,
                            previousIcon: SharedIcons.monthPrev,
                            nextIcon: SharedIcons.monthNext,
                            onCancel: () => setState(() => _dateOpen = false),
                            onDone: (day) => setState(() {
                              _date = day;
                              _dateOpen = false;
                            }),
                          ),
                        ],
                        const SizedBox(height: 24),
                        CustomerTimeWindowField(
                          value: _time,
                          onChanged: (time) => setState(() => _time = time),
                        ),
                        const SizedBox(height: 24),
                        DashboardFieldLabel(l10n.kgLabel),
                        const SizedBox(height: 8),
                        DashboardTextField(
                          key: const Key('customer-extra-kg'),
                          controller: _kg,
                          hint: l10n.kgHint,
                          maxLength: 8,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          formatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d{0,6}(\.\d{0,1})?'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            for (final (size, kg) in _sizes) ...[
                              if (size != _sizes.first.$1)
                                const SizedBox(width: 8),
                              Expanded(
                                child: _SizePill(
                                  key: Key('customer-extra-size-$size'),
                                  label: switch (size) {
                                    'small' => l10n.sizeSmall,
                                    'medium' => l10n.sizeMedium,
                                    _ => l10n.sizeLarge,
                                  },
                                  selected: _size == size,
                                  onTap: () => _kg.text = kg.toStringAsFixed(0),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.sizeNote,
                          style: AppTextStyles.mediumSH9_12.copyWith(
                            height: 17 / 12,
                            color: AppColors.neutral600,
                          ),
                        ),
                        const SizedBox(height: 24),
                        DashboardFieldLabel(l10n.noteLabel, required: false),
                        const SizedBox(height: 8),
                        DashboardTextArea(
                          key: const Key('customer-extra-note'),
                          controller: _note,
                          hint: l10n.noteHint,
                          height: 104,
                          maxLength: _noteMax,
                          footnote: l10n.noteCount(
                            _note.text.characters.length,
                            _noteMax,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: _saving
                      ? const SizedBox(
                          height: 52,
                          child: Center(
                            child: SizedBox.square(
                              dimension: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.primary500,
                              ),
                            ),
                          ),
                        )
                      : _valid
                      ? DashboardButton(
                          key: const Key('customer-extra-submit'),
                          label: l10n.askForPickup,
                          radius: 12,
                          onPressed: _submit,
                        )
                      // Solid grey with white words until the form is
                      // filled, as designed.
                      : Semantics(
                          button: true,
                          enabled: false,
                          child: Container(
                            key: const Key('customer-extra-submit'),
                            constraints: const BoxConstraints(minHeight: 52),
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppColors.neutral400,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              l10n.askForPickup,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.boldH7_16.copyWith(
                                color: AppColors.neutral50,
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small / Medium / Large: 46 high, green when the typed weight is in it.
class _SizePill extends StatelessWidget {
  const _SizePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.primary500 : AppColors.neutral50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: selected ? AppColors.primary500 : AppColors.cool400,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 46),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style:
                    (selected
                            ? AppTextStyles.semiboldH9_14
                            : AppTextStyles.mediumSH8_14)
                        .copyWith(
                          color: selected
                              ? AppColors.neutral50
                              : AppColors.cool800,
                        ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
