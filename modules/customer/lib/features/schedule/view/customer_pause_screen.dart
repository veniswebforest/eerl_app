import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/customer_format.dart';
import 'package:customer/core/widgets/customer_date_field.dart';
import 'package:customer/core/widgets/customer_form_page.dart';
import 'package:customer/core/widgets/customer_submit_button.dart';
import 'package:customer/features/schedule/model/customer_schedule.dart';
import 'package:customer/features/schedule/view/customer_change_schedule_screen.dart';
import 'package:customer/features/schedule/widgets/customer_schedule_widgets.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_choice_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// CS-M03 Pause pickups: from which day to which, and why. Under the dates
/// it says which pickups are called off and when they start again.
class CustomerPauseScreen extends StatefulWidget {
  const CustomerPauseScreen({
    super.key,
    required this.info,
    required this.onSubmit,
    this.onSent,
  });

  final CustomerScheduleContext info;
  final Future<void> Function(CustomerPause request) onSubmit;
  final void Function(BuildContext context)? onSent;

  @override
  State<CustomerPauseScreen> createState() => _CustomerPauseScreenState();
}

class _CustomerPauseScreenState extends State<CustomerPauseScreen> {
  final _note = TextEditingController();
  DateTime? _from;
  DateTime? _to;

  /// 'from', 'to' or null.
  String? _open;
  CustomerPauseReason? _reason;
  var _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _valid => _from != null && _to != null && _reason != null;

  /// "No pickups on Mon 9 and Wed 11 Nov. Pickups start again on Fri 13 Nov."
  String? _effect() {
    final from = _from, to = _to;
    if (from == null || to == null) return null;
    final l10n = CustomerLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final weekdays = widget.info.scheduleWeekdays;
    if (weekdays.isEmpty) return null;
    final off = CustomerPause.calledOff(from, to, weekdays);
    final again = CustomerPause.startsAgain(to, weekdays);
    final String first;
    if (off.isEmpty) {
      first = l10n.pauseNoneInRange;
    } else {
      final sameMonth = off.every((d) => d.month == off.last.month);
      final names = [
        for (final day in off)
          sameMonth && day != off.last
              ? DateFormat('EEE d', locale).format(day)
              : DateFormat('EEE d MMM', locale).format(day),
      ];
      first = l10n.pauseNoPickupsOn(
        names.length == 1
            ? names.single
            : l10n.listAnd(
                names.sublist(0, names.length - 1).join(', '),
                names.last,
              ),
      );
    }
    return again == null
        ? first
        : '$first ${l10n.pauseStartAgain(CustomerFormat.day(context, again))}';
  }

  Future<void> _submit() async {
    final from = _from, to = _to, reason = _reason;
    if (from == null || to == null || reason == null || _saving) return;
    final note = _note.text.trim();
    setState(() => _saving = true);
    try {
      await widget.onSubmit(
        CustomerPause(
          from: from,
          to: to,
          reason: reason,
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
    final summary = info.scheduleSummary;
    final effect = _effect();
    const gap = SizedBox(height: 24);
    return CustomerFormPage(
      title: l10n.pausePickups,
      subtitle: info.pickupPointName,
      scrollKey: const Key('customer-pause-scroll'),
      button: CustomerSubmitButton(
        buttonKey: const Key('customer-pause-submit'),
        label: l10n.sendRequest,
        enabled: _valid,
        saving: _saving,
        onPressed: _submit,
      ),
      children: [
        if (summary != null && summary.isNotEmpty) ...[
          CustomerCurrentScheduleCard(summary: summary),
          gap,
        ],
        CustomerDateField(
          id: 'pause-from',
          label: l10n.pauseFrom,
          value: _from,
          open: _open == 'from',
          today: info.today,
          rangeEnd: _to,
          note: effect ?? l10n.dateNote,
          onToggle: () =>
              setState(() => _open = _open == 'from' ? null : 'from'),
          onPicked: (day) => setState(() {
            _from = day;
            // The end cannot come before the start.
            if (_to != null && _to!.isBefore(day)) _to = null;
            _open = _to == null ? 'to' : null;
          }),
        ),
        gap,
        CustomerDateField(
          id: 'pause-to',
          label: l10n.pauseTo,
          value: _to,
          open: _open == 'to',
          today: info.today,
          firstDate: _from,
          rangeStart: _from,
          note: effect ?? l10n.dateNote,
          onToggle: () => setState(() => _open = _open == 'to' ? null : 'to'),
          onPicked: (day) => setState(() {
            _to = day;
            _open = null;
          }),
        ),
        if (effect != null && _open == null) ...[
          const SizedBox(height: 8),
          Text(
            effect,
            key: const Key('customer-pause-effect'),
            style: AppTextStyles.mediumSH9_12.copyWith(
              height: 17 / 12,
              color: AppColors.primary500,
            ),
          ),
        ],
        gap,
        DashboardFieldLabel(l10n.reasonForPause),
        const SizedBox(height: 8),
        DashboardChoiceChips<CustomerPauseReason?>(
          keyPrefix: 'customer-pause-reason',
          minHeight: 44,
          checkIcon: CustomerAssets.check,
          selected: _reason,
          onSelected: (reason) => setState(() => _reason = reason),
          choices: [
            (CustomerPauseReason.closed, l10n.reasonClosed),
            (CustomerPauseReason.festival, l10n.reasonFestival),
            (CustomerPauseReason.lessWaste, l10n.reasonLessWaste),
            (CustomerPauseReason.other, l10n.reasonOther),
          ],
        ),
        const SizedBox(height: 16),
        DashboardFieldLabel(l10n.noteLabel, required: false),
        const SizedBox(height: 8),
        DashboardTextArea(
          key: const Key('customer-pause-note'),
          controller: _note,
          hint: l10n.addNote,
          height: 72,
          maxLength: 150,
        ),
      ],
    );
  }
}
