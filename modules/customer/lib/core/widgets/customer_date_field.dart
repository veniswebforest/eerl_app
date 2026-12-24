import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/customer_format.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_date_picker.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';

/// A date field of a Customer form: the label, the box, and the shared date
/// picker under it while open. Grey days say why when tapped.
class CustomerDateField extends StatelessWidget {
  const CustomerDateField({
    super.key,
    required this.id,
    required this.label,
    required this.value,
    required this.open,
    required this.onToggle,
    required this.onPicked,
    required this.today,
    this.firstDate,
    this.lastDate,
    this.closedDays = const {},
    this.pausedDays = const {},
    this.rangeStart,
    this.rangeEnd,
    this.note,
  });

  /// Keys the box `customer-<id>`.
  final String id;
  final String label;
  final DateTime? value;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<DateTime> onPicked;
  final DateTime today;

  /// The first day that can be picked, when later than [today].
  final DateTime? firstDate;
  final DateTime? lastDate;
  final Set<DateTime> closedDays;
  final Set<DateTime> pausedDays;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;

  /// The line under the grid; the usual one when left out.
  final String? note;

  void _why(BuildContext context, DateTime day) {
    final l10n = CustomerLocalizations.of(context);
    final date = CustomerFormat.day(context, day);
    final first = firstDate ?? today;
    final last = lastDate;
    final reason = day.isBefore(DateUtils.dateOnly(first))
        ? l10n.dayPast(date)
        : last != null && day.isAfter(last)
        ? l10n.dayTooFar(date)
        : closedDays.contains(day)
        ? l10n.dayClosed(date)
        : l10n.dayPaused(date);
    AppSnackbar.show(context, title: l10n.dayNotAvailable, message: reason);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final value = this.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardFieldLabel(label),
        const SizedBox(height: 8),
        DashboardPickerBox(
          key: Key('customer-$id'),
          value: value == null
              ? l10n.chooseDate
              : CustomerFormat.day(context, value),
          placeholder: value == null,
          icon: CustomerAssets.dateField,
          onTap: onToggle,
        ),
        if (open) ...[
          const SizedBox(height: 8),
          DashboardDatePicker(
            today: firstDate ?? today,
            lastDate: lastDate,
            closedDays: closedDays,
            blockedDays: pausedDays,
            onDisabledTap: (day) => _why(context, day),
            rangeStart: rangeStart,
            rangeEnd: rangeEnd,
            selected: value,
            note: note ?? l10n.dateNote,
            cancelLabel: l10n.cancel,
            doneLabel: l10n.done,
            previousIcon: SharedIcons.monthPrev,
            nextIcon: SharedIcons.monthNext,
            onCancel: onToggle,
            onDone: onPicked,
          ),
        ],
      ],
    );
  }
}
