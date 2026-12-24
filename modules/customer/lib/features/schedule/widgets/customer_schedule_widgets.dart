import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The schedule in force, in a light green card at the top of a request.
class CustomerCurrentScheduleCard extends StatelessWidget {
  const CustomerCurrentScheduleCard({super.key, required this.summary});

  final String summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        border: Border.all(color: AppColors.primary500),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox.square(
                dimension: 10,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primary500,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  CustomerLocalizations.of(context).currentSchedule,
                  style: AppTextStyles.semiboldH9_14.copyWith(
                    color: AppColors.primary500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            summary,
            style: AppTextStyles.mediumSH8_14.copyWith(
              color: AppColors.neutral700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Round day pills, Monday first: green when picked, grey otherwise.
/// [numbers] gives 1–31 for a monthly schedule instead of the weekdays.
class CustomerDayPills extends StatelessWidget {
  const CustomerDayPills({
    super.key,
    required this.selected,
    required this.onChanged,
    this.numbers = false,
  });

  /// Weekdays 1–7 (Monday = 1), or dates 1–31.
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;
  final bool numbers;

  /// The unpicked pill's grey.
  static const _idle = Color(0xFFD5DDE2);

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    // 5 Jan 2026 is a Monday.
    String name(int day) => numbers
        ? '$day'
        : DateFormat('E', locale).format(DateTime(2026, 1, 4 + day));
    final days = [for (var d = 1; d <= (numbers ? 31 : 7); d++) d];
    Widget pill(int day) {
      final on = selected.contains(day);
      return Semantics(
        selected: on,
        button: true,
        child: Material(
          color: on ? AppColors.primary500 : _idle,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('customer-day-$day'),
            onTap: () => onChanged(
              on ? ({...selected}..remove(day)) : {...selected, day},
            ),
            child: SizedBox.square(
              dimension: 40,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Text(
                      name(day),
                      maxLines: 1,
                      style: AppTextStyles.mediumSH9_12.copyWith(
                        color: on ? AppColors.neutral50 : AppColors.neutral900,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (numbers) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final day in days) pill(day)],
      );
    }
    // Seven pills share the row; they close up on a narrow phone.
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [for (final day in days) Flexible(child: pill(day))],
    );
  }
}

/// A 52 high row with a radio: light green with a green border when picked.
class CustomerRadioRow extends StatelessWidget {
  const CustomerRadioRow({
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
        color: selected ? AppColors.primary50 : AppColors.neutral50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? AppColors.primary500 : AppColors.cool400,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.neutral50,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.neutral400),
                  ),
                  child: selected
                      ? const SizedBox.square(
                          dimension: 12,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.primary500,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: AppTextStyles.regularB7_14.copyWith(
                      color: AppColors.neutral950,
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
