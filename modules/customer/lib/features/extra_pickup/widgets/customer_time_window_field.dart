import 'package:customer/core/customer_format.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_choice_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';

/// What the time pills offer.
enum CustomerTimeChoice { anyTime, morning, afternoon, evening, custom }

/// The picked pickup time: any time, or a window.
class CustomerTimeWindow {
  const CustomerTimeWindow({this.choice, this.from, this.to});

  /// Null until a pill is tapped.
  final CustomerTimeChoice? choice;

  /// Only for [CustomerTimeChoice.custom].
  final TimeOfDay? from;
  final TimeOfDay? to;

  static const _presets = {
    CustomerTimeChoice.morning: ('08:00', '12:00'),
    CustomerTimeChoice.afternoon: ('12:00', '16:00'),
    CustomerTimeChoice.evening: ('16:00', '19:00'),
  };

  static String _hhmm(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}';

  static int _minutes(TimeOfDay t) => t.hour * 60 + t.minute;

  /// A custom window whose end is not after its start.
  bool get wrongOrder =>
      choice == CustomerTimeChoice.custom &&
      from != null &&
      to != null &&
      _minutes(to!) <= _minutes(from!);

  /// A pill is picked, and a custom window has both times in order.
  bool get isComplete => switch (choice) {
    null => false,
    CustomerTimeChoice.custom => from != null && to != null && !wrongOrder,
    _ => true,
  };

  /// `HH:MM` start and end; both null for any time.
  (String?, String?) get window => switch (choice) {
    CustomerTimeChoice.custom when from != null && to != null => (
      _hhmm(from!),
      _hhmm(to!),
    ),
    null ||
    CustomerTimeChoice.anyTime ||
    CustomerTimeChoice.custom => (null, null),
    final preset => _presets[preset]!,
  };

  CustomerTimeWindow copyWith({
    CustomerTimeChoice? choice,
    TimeOfDay? from,
    TimeOfDay? to,
  }) => CustomerTimeWindow(
    choice: choice ?? this.choice,
    from: from ?? this.from,
    to: to ?? this.to,
  );
}

/// The pickup time: five pills, and From / To boxes under them once "Choose
/// times" is picked.
class CustomerTimeWindowField extends StatelessWidget {
  const CustomerTimeWindowField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final CustomerTimeWindow value;
  final ValueChanged<CustomerTimeWindow> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    String preset(CustomerTimeChoice choice) {
      final (start, end) = CustomerTimeWindow._presets[choice]!;
      return CustomerFormat.window(context, start, end)!;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardFieldLabel(l10n.timeLabel),
        const SizedBox(height: 10),
        DashboardChoiceChips<CustomerTimeChoice?>(
          keyPrefix: 'customer-time',
          minHeight: 44,
          selected: value.choice,
          onSelected: (choice) => onChanged(value.copyWith(choice: choice)),
          choices: [
            (CustomerTimeChoice.anyTime, l10n.anyTime),
            (
              CustomerTimeChoice.morning,
              l10n.timeMorning(preset(CustomerTimeChoice.morning)),
            ),
            (
              CustomerTimeChoice.afternoon,
              l10n.timeAfternoon(preset(CustomerTimeChoice.afternoon)),
            ),
            (
              CustomerTimeChoice.evening,
              l10n.timeEvening(preset(CustomerTimeChoice.evening)),
            ),
            (CustomerTimeChoice.custom, l10n.chooseTimes),
          ],
        ),
        if (value.choice == CustomerTimeChoice.custom) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _TimeBox(
                  key: const Key('customer-time-from'),
                  label: l10n.timeFrom,
                  time: value.from,
                  initial: const TimeOfDay(hour: 11, minute: 0),
                  onPicked: (time) => onChanged(value.copyWith(from: time)),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: _TimeBox(
                  key: const Key('customer-time-to'),
                  label: l10n.timeTo,
                  time: value.to,
                  initial: const TimeOfDay(hour: 12, minute: 0),
                  onPicked: (time) => onChanged(value.copyWith(to: time)),
                ),
              ),
            ],
          ),
          if (value.wrongOrder) ...[
            const SizedBox(height: 6),
            Text(
              l10n.timeOrderError,
              key: const Key('customer-time-error'),
              style: AppTextStyles.mediumSH9_12.copyWith(
                color: AppColors.red500,
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _TimeBox extends StatelessWidget {
  const _TimeBox({
    super.key,
    required this.label,
    required this.time,
    required this.initial,
    required this.onPicked,
  });

  final String label;
  final TimeOfDay? time;
  final TimeOfDay initial;
  final ValueChanged<TimeOfDay> onPicked;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final time = this.time;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.mediumSH8_14.copyWith(
            fontSize: 13,
            color: AppColors.neutral600,
          ),
        ),
        const SizedBox(height: 6),
        Material(
          color: AppColors.neutral50,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: AppColors.cool400),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: time ?? initial,
              );
              if (picked != null) onPicked(picked);
            },
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 46),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                time == null ? l10n.chooseTime : _clock(l10n, time),
                style: AppTextStyles.regularB7_14.copyWith(
                  color: time == null
                      ? AppColors.cool500
                      : AppColors.neutral950,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// "11:00 am".
  static String _clock(CustomerLocalizations l10n, TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    return '$hour:${time.minute.toString().padLeft(2, '0')} '
        '${time.hour < 12 ? l10n.timeAm : l10n.timePm}';
  }
}
