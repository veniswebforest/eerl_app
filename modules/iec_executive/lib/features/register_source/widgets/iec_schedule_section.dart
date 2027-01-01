import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/register_source/widgets/iec_register_parts.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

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
    DateTime after(DateTime from, int days) =>
        DateTime(from.year, from.month, from.day + days);
    final start = draft.startsOn;
    final startError = draft.startPassed ? l10n.dateHasPassed : null;

    return IecFormSection(
      icon: Icons.calendar_month_outlined,
      title: l10n.scheduleSection,
      complete: draft.scheduleComplete,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IecChipField<IecPickupPattern>(
              id: 'source-pattern',
              label: l10n.pickupPatternLabel,
              // The server does not take an event pickup point on call.
              values: [
                for (final p in IecPickupPattern.values)
                  if (p != IecPickupPattern.onCall ||
                      !(draft.live && draft.isEvent))
                    p,
              ],
              value: pattern,
              labelOf: (p) => patternLabel(l10n, p),
              onSelected: (p) => draft.update(() => draft.pattern = p),
            ),
            if (pattern != null) ...[
              const SizedBox(height: 6),
              Text(
                l10n.categoryFromSchedule(_category(l10n, pattern)),
                style: AppTextStyles.mediumSH9_12.copyWith(
                  color: AppColors.primary600,
                ),
              ),
            ],
          ],
        ),
        if (pattern == IecPickupPattern.weekly)
          IecField(
            label: l10n.daysLabel,
            compact: true,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: _Days(draft: draft),
              ),
            ),
          ),
        if (oneTime)
          IecDateRow(
            id: 'date',
            label: l10n.dateLabel,
            hint: l10n.selectDate,
            value: draft.startsOn,
            today: draft.today,
            lastDate: after(draft.today, iecEventMaxDays),
            error: startError,
            onPicked: (d) => draft.update(() => draft.startsOn = d),
          ),
        // An on-call pickup point has no fixed time.
        if (draft.needsWindow)
          IecChipField<IecTimeWindow>(
            id: 'source-window',
            label: l10n.timeWindowLabel,
            values: IecTimeWindow.values,
            value: draft.window,
            labelOf: (w) => _windowLabel(l10n, w),
            onSelected: (w) => draft.update(() => draft.window = w),
          ),
        if (draft.needsWindow && draft.window == IecTimeWindow.custom)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: IecField(
                  label: l10n.fromLabel,
                  compact: true,
                  child: DashboardPickerBox(
                    compact: true,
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
                  compact: true,
                  error: draft.windowInvalid ? l10n.endTimeInvalid : null,
                  child: DashboardPickerBox(
                    compact: true,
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
        if (pattern != null && !oneTime)
          IecDateRow(
            id: 'start',
            label: l10n.startingFromLabel,
            hint: l10n.selectDate,
            value: draft.startsOn,
            today: draft.today,
            error: startError,
            onPicked: (d) => draft.update(() => draft.startsOn = d),
          ),
        // A temporary event point has an end, at most 60 days on; a one-time
        // pickup ends the same day.
        if (draft.needsEventEnd)
          IecDateRow(
            id: 'event-end',
            label: l10n.endDateLabel,
            hint: l10n.selectDate,
            value: draft.eventEndsOn,
            // The day after the start is the first that can be chosen.
            today: after(start ?? draft.today, 1),
            lastDate: after(start ?? draft.today, iecEventMaxDays),
            error: draft.eventEndInvalid ? l10n.endDateInvalid : null,
            onPicked: (d) => draft.update(() => draft.eventEndsOn = d),
          ),
        if (pattern != null && !oneTime)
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
        if (next.isNotEmpty)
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
          Expanded(
            child: _day(
              weekday,
              // 1 January 2024 was a Monday.
              DateFormat('EEEEE', locale).format(DateTime(2024, 1, weekday)),
              // A screen reader says the whole day: two days share "T".
              DateFormat('EEEE', locale).format(DateTime(2024, 1, weekday)),
            ),
          ),
      ],
    );
  }

  void _toggle(int weekday) => draft.update(
    () => draft.days.contains(weekday)
        ? draft.days.remove(weekday)
        : draft.days.add(weekday),
  );

  Widget _day(int weekday, String letter, String name) {
    final selected = draft.days.contains(weekday);
    return Semantics(
      selected: selected,
      button: true,
      label: name,
      excludeSemantics: true,
      onTap: () => _toggle(weekday),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        key: Key('iec-source-day-$weekday'),
        onTap: () => _toggle(weekday),
        child: SizedBox(
          height: 44,
          // Shrinks on a narrow phone, so the circles never touch.
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.primary500 : AppColors.cool200,
                ),
                child: Text(
                  letter,
                  style: AppTextStyles.semiboldH9_14.copyWith(
                    color: selected
                        ? AppColors.neutral50
                        : AppColors.neutral900,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
