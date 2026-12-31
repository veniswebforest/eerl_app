import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/widgets/customer_date_field.dart';
import 'package:customer/core/widgets/customer_form_page.dart';
import 'package:customer/core/widgets/customer_submit_button.dart';
import 'package:customer/features/extra_pickup/widgets/customer_time_window_field.dart';
import 'package:customer/features/schedule/model/customer_schedule.dart';
import 'package:customer/features/schedule/widgets/customer_schedule_widgets.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_labeled_dropdown.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_choice_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// What the schedule forms need to know about the pickup point.
class CustomerScheduleContext {
  const CustomerScheduleContext({
    required this.today,
    required this.pickupPointName,
    this.scheduleSummary,
    this.scheduleWeekdays = const {},
    this.closedDays = const {},
    this.pausedDays = const {},
  });

  final DateTime today;
  final String pickupPointName;
  final String? scheduleSummary;

  /// 1 = Monday … 7 = Sunday.
  final Set<int> scheduleWeekdays;
  final Set<DateTime> closedDays;
  final Set<DateTime> pausedDays;

  DateTime get lastDay => DateTime(today.year, today.month, today.day + 60);
}

/// CS-M03 Change schedule: how often, the days, the time, from when, and
/// why. "Send request" stays grey until every required answer is in.
class CustomerChangeScheduleScreen extends StatefulWidget {
  const CustomerChangeScheduleScreen({
    super.key,
    required this.info,
    required this.onSubmit,
    this.onSent,
  });

  final CustomerScheduleContext info;
  final Future<void> Function(CustomerScheduleChange request) onSubmit;

  /// Called once [onSubmit] has answered, with the form's own context.
  final void Function(BuildContext context)? onSent;

  @override
  State<CustomerChangeScheduleScreen> createState() =>
      _CustomerChangeScheduleScreenState();
}

class _CustomerChangeScheduleScreenState
    extends State<CustomerChangeScheduleScreen> {
  static const _noteMax = 150;

  final _note = TextEditingController();
  CustomerSchedulePattern? _pattern;
  var _patternOpen = false;
  var _weekdays = <int>{};
  var _monthDays = <int>{};
  var _time = const CustomerTimeWindow();
  DateTime? _date;
  var _dateOpen = false;
  CustomerChangeReason? _reason;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _note.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _oneTime => _pattern == CustomerSchedulePattern.oneTime;

  bool get _valid {
    final pattern = _pattern;
    if (pattern == null || _date == null || _reason == null) return false;
    if (!_time.isComplete) return false;
    if (pattern.needsWeekdays && _weekdays.isEmpty) return false;
    if (pattern.needsMonthDays && _monthDays.isEmpty) return false;
    return true;
  }

  String _patternLabel(CustomerLocalizations l10n, CustomerSchedulePattern p) =>
      switch (p) {
        CustomerSchedulePattern.daily => l10n.patternDaily,
        CustomerSchedulePattern.weekdays => l10n.patternWeekdays,
        CustomerSchedulePattern.alternate => l10n.patternAlternate,
        CustomerSchedulePattern.weekly => l10n.patternWeekly,
        CustomerSchedulePattern.biWeekly => l10n.patternBiWeekly,
        CustomerSchedulePattern.monthly => l10n.patternMonthly,
        CustomerSchedulePattern.oneTime => l10n.patternOneTime,
      };

  /// "Mon 26, Tue 27, Wed 28 Oct": the month once, at the end, when the days
  /// share it.
  String? _nextPickups() {
    final pattern = _pattern, date = _date;
    if (pattern == null || date == null || _oneTime) return null;
    final days = CustomerScheduleChange.nextPickups(
      pattern: pattern,
      weekdays: _weekdays,
      monthDays: _monthDays,
      startsOn: date,
      count: 6,
    );
    if (days.isEmpty) return null;
    final locale = Localizations.localeOf(context).toString();
    final sameMonth = days.every((d) => d.month == days.first.month);
    final parts = [
      for (final day in days)
        sameMonth && day != days.last
            ? DateFormat('EEE d', locale).format(day)
            : DateFormat('EEE d MMM', locale).format(day),
    ];
    return CustomerLocalizations.of(context).nextPickups(parts.join(', '));
  }

  Future<void> _submit() async {
    final pattern = _pattern, date = _date, reason = _reason;
    if (pattern == null || date == null || reason == null || _saving) return;
    final (start, end) = _time.window;
    final note = _note.text.trim();
    setState(() => _saving = true);
    try {
      await widget.onSubmit(
        CustomerScheduleChange(
          pattern: pattern,
          weekdays: pattern.needsWeekdays ? _weekdays : const {},
          monthDays: pattern.needsMonthDays ? _monthDays : const {},
          windowStart: start,
          windowEnd: end,
          startsOn: date,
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
    final pattern = _pattern;
    final summary = info.scheduleSummary;
    final next = _nextPickups();
    const gap = SizedBox(height: 24);
    return CustomerFormPage(
      title: l10n.changeScheduleTitle,
      subtitle: info.pickupPointName,
      scrollKey: const Key('customer-change-schedule-scroll'),
      button: CustomerSubmitButton(
        buttonKey: const Key('customer-schedule-submit'),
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
        AppLabeledDropdown(
          label: l10n.howOften,
          hint: l10n.choose,
          requiredField: true,
          options: [
            for (final p in CustomerSchedulePattern.values)
              _patternLabel(l10n, p),
          ],
          selectedIndex: pattern?.index ?? -1,
          expanded: _patternOpen,
          selectorKey: const Key('customer-schedule-pattern'),
          optionKeyPrefix: 'customer-schedule-pattern',
          onToggle: () => setState(() => _patternOpen = !_patternOpen),
          onSelected: (i) => setState(() {
            _pattern = CustomerSchedulePattern.values[i];
            _patternOpen = false;
          }),
        ),
        if (_oneTime) ...[
          const SizedBox(height: 8),
          Text(
            l10n.oneTimeNote,
            style: AppTextStyles.mediumSH9_12.copyWith(
              height: 17 / 12,
              color: AppColors.neutral600,
            ),
          ),
        ],
        if (pattern != null && pattern.needsWeekdays) ...[
          gap,
          DashboardFieldLabel(l10n.daysLabel),
          const SizedBox(height: 8),
          CustomerDayPills(
            selected: _weekdays,
            onChanged: (days) => setState(() => _weekdays = days),
          ),
        ],
        if (pattern != null && pattern.needsMonthDays) ...[
          gap,
          DashboardFieldLabel(l10n.datesLabel),
          const SizedBox(height: 8),
          CustomerDayPills(
            numbers: true,
            selected: _monthDays,
            onChanged: (days) => setState(() => _monthDays = days),
          ),
        ],
        if (_oneTime) ...[gap, _dateField(l10n, l10n.dateLabel)],
        gap,
        CustomerTimeWindowField(
          value: _time,
          onChanged: (time) => setState(() => _time = time),
        ),
        if (pattern != null && !_oneTime) ...[
          gap,
          _dateField(l10n, l10n.startsFrom),
          if (next != null) ...[
            const SizedBox(height: 8),
            Text(
              next,
              key: const Key('customer-schedule-next'),
              style: AppTextStyles.mediumSH9_12.copyWith(
                height: 17 / 12,
                color: AppColors.primary500,
              ),
            ),
          ],
        ],
        gap,
        DashboardFieldLabel(l10n.reasonForChange),
        const SizedBox(height: 8),
        DashboardChoiceChips<CustomerChangeReason?>(
          keyPrefix: 'customer-change-reason',
          minHeight: 44,
          checkIcon: CustomerAssets.check,
          selected: _reason,
          onSelected: (reason) => setState(() => _reason = reason),
          choices: [
            (CustomerChangeReason.hoursChanged, l10n.reasonHoursChanged),
            (CustomerChangeReason.moreWaste, l10n.reasonMoreWaste),
            (CustomerChangeReason.lessWaste, l10n.reasonLessWaste),
            (CustomerChangeReason.other, l10n.reasonOther),
          ],
        ),
        const SizedBox(height: 16),
        DashboardFieldLabel(l10n.noteLabel, required: false),
        const SizedBox(height: 8),
        DashboardTextArea(
          key: const Key('customer-schedule-note'),
          controller: _note,
          hint: l10n.addNote,
          height: 88,
          maxLength: _noteMax,
        ),
      ],
    );
  }

  Widget _dateField(CustomerLocalizations l10n, String label) {
    final info = widget.info;
    return CustomerDateField(
      id: 'schedule-date',
      label: label,
      value: _date,
      open: _dateOpen,
      today: info.today,
      lastDate: info.lastDay,
      closedDays: info.closedDays,
      pausedDays: info.pausedDays,
      onToggle: () => setState(() => _dateOpen = !_dateOpen),
      onPicked: (day) => setState(() {
        _date = day;
        _dateOpen = false;
      }),
    );
  }
}
