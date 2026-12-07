import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_choice_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/register_source/widgets/iec_register_parts.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

const _gap = SizedBox(height: 16);

class IecScheduleSection extends StatelessWidget {
  const IecScheduleSection({super.key, required this.draft});

  final IecSourceDraft draft;

  static String patternLabel(IecLocalizations l10n, IecPickupPattern p) =>
      switch (p) {
        IecPickupPattern.weekly => l10n.patternWeekly,
        IecPickupPattern.oneTime => l10n.patternOneTime,
        IecPickupPattern.daily => l10n.patternDaily,
        IecPickupPattern.onCall => l10n.patternOnCall,
      };

  static String _category(IecLocalizations l10n, IecPickupPattern p) =>
      switch (p) {
        IecPickupPattern.weekly => l10n.categoryWeekly,
        IecPickupPattern.oneTime => l10n.patternOneTime,
        IecPickupPattern.daily => l10n.patternDaily,
        IecPickupPattern.onCall => l10n.patternOnCall,
      };

  static String _windowLabel(IecLocalizations l10n, IecTimeWindow w) =>
      switch (w) {
        IecTimeWindow.anyTime => l10n.windowAnyTime,
        IecTimeWindow.morning => l10n.windowMorning,
        IecTimeWindow.afternoon => l10n.windowAfternoon,
        IecTimeWindow.evening => l10n.windowEvening,
        IecTimeWindow.custom => l10n.windowChoose,
      };

  Future<void> _pickTime(
    BuildContext context,
    TimeOfDay? current,
    ValueChanged<TimeOfDay> onPicked,
  ) async {
    final time = await showTimePicker(
      context: context,
      initialTime: current ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (time != null) draft.update(() => onPicked(time));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final pattern = draft.pattern;
    final oneTime = pattern == IecPickupPattern.oneTime;
    final next = draft.nextPickups();
    final day = DateFormat('EEE d MMM', locale);
    final end = DateTime(
      draft.today.year,
      draft.today.month,
      draft.today.day + iecEventMaxDays,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IecSectionHeading(l10n.scheduleSection),
        _gap,
        IecDropdown<IecPickupPattern>(
          id: 'source-pattern',
          label: l10n.pickupPatternLabel,
          hint: l10n.select,
          values: IecPickupPattern.values,
          value: pattern,
          labelOf: (p) => patternLabel(l10n, p),
          expanded: draft.open == 'pattern',
          onToggle: () => draft.toggle('pattern'),
          onSelected: (p) => draft.update(() {
            draft.pattern = p;
            draft.open = null;
          }),
        ),
        if (pattern != null) ...[
          const SizedBox(height: 8),
          Text(
            l10n.categoryFromSchedule(_category(l10n, pattern)),
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.primary500,
            ),
          ),
        ],
        if (pattern == IecPickupPattern.weekly) ...[
          _gap,
          IecField(
            label: l10n.daysLabel,
            child: _Days(draft: draft),
          ),
        ],
        if (oneTime) ...[
          _gap,
          IecDateRow(
            id: 'date',
            label: l10n.dateLabel,
            hint: l10n.selectDate,
            value: draft.startsOn,
            today: draft.today,
            lastDate: end,
            onPicked: (d) => draft.update(() => draft.startsOn = d),
          ),
        ],
        _gap,
        IecField(
          label: l10n.timeWindowLabel,
          child: DashboardChoiceChips<IecTimeWindow?>(
            selected: draft.window,
            onSelected: (w) => draft.update(() => draft.window = w),
            choices: [
              for (final w in IecTimeWindow.values) (w, _windowLabel(l10n, w)),
            ],
          ),
        ),
        if (draft.window == IecTimeWindow.custom) ...[
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: IecField(
                  label: l10n.fromLabel,
                  child: DashboardPickerBox(
                    value: draft.windowFrom?.format(context) ?? l10n.select,
                    onTap: () => _pickTime(
                      context,
                      draft.windowFrom,
                      (t) => draft.windowFrom = t,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: IecField(
                  label: l10n.timeToLabel,
                  child: DashboardPickerBox(
                    value: draft.windowTo?.format(context) ?? l10n.select,
                    onTap: () => _pickTime(
                      context,
                      draft.windowTo,
                      (t) => draft.windowTo = t,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
        if (pattern != null && !oneTime) ...[
          _gap,
          IecDateRow(
            id: 'start',
            label: l10n.startingFromLabel,
            hint: l10n.selectDate,
            value: draft.startsOn,
            today: draft.today,
            onPicked: (d) => draft.update(() => draft.startsOn = d),
          ),
        ],
        // A temporary event point has an end, at most 60 days on.
        if (draft.isEvent) ...[
          _gap,
          IecDateRow(
            id: 'event-end',
            label: l10n.endDateLabel,
            hint: l10n.selectDate,
            value: draft.eventEndsOn,
            today: draft.startsOn ?? draft.today,
            lastDate: end,
            onPicked: (d) => draft.update(() => draft.eventEndsOn = d),
          ),
        ],
        if (pattern != null && !oneTime) ...[
          _gap,
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.allowExtraTitle,
                      style: AppTextStyles.semiboldH9_14.copyWith(
                        color: AppColors.neutral950,
                      ),
                    ),
                    Text(
                      l10n.allowExtraHelp,
                      style: AppTextStyles.mediumSH9_12.copyWith(
                        color: AppColors.neutral600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Switch(
                key: const Key('iec-source-extra'),
                value: draft.allowsExtra,
                activeThumbColor: AppColors.neutral50,
                activeTrackColor: AppColors.primary500,
                onChanged: (on) => draft.update(() => draft.allowsExtra = on),
              ),
            ],
          ),
        ],
        if (next.isNotEmpty) ...[
          _gap,
          IecSummaryBox(
            caption: oneTime ? l10n.pickupCaption : l10n.nextPickupsCaption,
            text: oneTime
                ? l10n.onePickup(
                    [
                      day.format(next.first),
                      if (draft.window != null)
                        _windowLabel(l10n, draft.window!),
                    ].join(', '),
                  )
                : next.map(day.format).join(' · '),
          ),
        ],
      ],
    );
  }
}

/// Seven round day toggles, Sunday first.
class _Days extends StatelessWidget {
  const _Days({required this.draft});

  final IecSourceDraft draft;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final weekday in [7, 1, 2, 3, 4, 5, 6])
          Flexible(
            child: _day(
              weekday,
              // 1 January 2024 was a Monday.
              DateFormat('EEEEE', locale).format(DateTime(2024, 1, weekday)),
            ),
          ),
      ],
    );
  }

  Widget _day(int weekday, String letter) {
    final selected = draft.days.contains(weekday);
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        key: Key('iec-source-day-$weekday'),
        onTap: () => draft.update(
          () => selected ? draft.days.remove(weekday) : draft.days.add(weekday),
        ),
        child: Container(
          width: 41,
          height: 41,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? AppColors.primary500 : AppColors.cool300,
          ),
          child: Text(
            letter,
            style: AppTextStyles.mediumSH7_16.copyWith(
              color: selected ? AppColors.neutral50 : AppColors.neutral900,
            ),
          ),
        ),
      ),
    );
  }
}
