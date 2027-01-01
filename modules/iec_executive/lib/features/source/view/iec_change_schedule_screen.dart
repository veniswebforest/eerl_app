import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_choice_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/widgets/iec_save.dart';
import 'package:iec_executive/core/widgets/iec_save_button.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/source/model/iec_plan_words.dart';
import 'package:iec_executive/features/source/model/iec_source_detail.dart';
import 'package:iec_executive/features/source/model/iec_source_plan.dart';
import 'package:iec_executive/features/source/widgets/iec_plan_parts.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// IEC-M03 Change Schedule. Pops the new schedule once it is saved.
class IecChangeScheduleScreen extends StatefulWidget {
  const IecChangeScheduleScreen({
    super.key,
    required this.source,
    required this.plan,
    this.onSave,
  });

  final IecSourceDetail source;
  final IecSourcePlan plan;

  /// Saves before the popup says so; left out on sample data.
  final Future<void> Function(IecSchedule schedule)? onSave;

  @override
  State<IecChangeScheduleScreen> createState() =>
      _IecChangeScheduleScreenState();
}

class _Slot {
  _Slot([this.from, this.to]);

  TimeOfDay? from;
  TimeOfDay? to;
}

class _IecChangeScheduleScreenState extends State<IecChangeScheduleScreen>
    with IecSaver {
  static const _presets = {
    IecTimeWindow.morning: ('08:00', '12:00'),
    IecTimeWindow.afternoon: ('12:00', '16:00'),
    IecTimeWindow.evening: ('16:00', '19:00'),
  };

  IecSchedulePattern? _pattern;
  final _weekdays = <int>{};
  final _dates = <int>{};
  IecTimeWindow? _window;
  var _slots = [_Slot()];
  DateTime? _startsOn;
  DateTime? _endsOn;
  var _nextWorkingDay = false;
  var _allowsExtra = true;
  var _more = false;

  /// The field whose list or calendar is open.
  String? _open;

  IecSourcePlan get _plan => widget.plan;

  @override
  void initState() {
    super.initState();
    // The form starts as the schedule in force; only its first day is asked.
    final now = _plan.scheduleNow?.schedule;
    if (now == null) return;
    _pattern = now.pattern;
    _weekdays.addAll(now.weekdays);
    _dates.addAll(now.monthDays);
    _nextWorkingDay = now.nextWorkingDay;
    _allowsExtra = now.allowsExtra;
    if (now.pattern != IecSchedulePattern.oneTime) _endsOn = now.endsOn;
    if (now.slots.isEmpty) {
      if (now.pattern != IecSchedulePattern.onCall) {
        _window = IecTimeWindow.anyTime;
      }
      return;
    }
    final preset = now.slots.length > 1
        ? null
        : _presets.entries.where((e) => e.value == now.slots.first).firstOrNull;
    _window = preset?.key ?? IecTimeWindow.custom;
    _slots = [
      for (final (start, end) in now.slots) _Slot(_time(start), _time(end)),
    ];
  }

  static TimeOfDay _time(String hhmm) {
    final parts = hhmm.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts.first) ?? 0,
      minute: int.tryParse(parts.last) ?? 0,
    );
  }

  static String _hhmm(TimeOfDay t) =>
      '${'${t.hour}'.padLeft(2, '0')}:${'${t.minute}'.padLeft(2, '0')}';

  static int _minutes(TimeOfDay t) => t.hour * 60 + t.minute;

  bool get _oneTime => _pattern == IecSchedulePattern.oneTime;
  bool get _needsTime =>
      _pattern != null && _pattern != IecSchedulePattern.onCall;

  bool _ends(_Slot slot) =>
      slot.from != null &&
      slot.to != null &&
      _minutes(slot.to!) <= _minutes(slot.from!);

  /// Two times that share a minute.
  bool get _overlap {
    final filled = [
      for (final slot in _slots)
        if (slot.from != null && slot.to != null && !_ends(slot)) slot,
    ]..sort((a, b) => _minutes(a.from!) - _minutes(b.from!));
    for (var i = 1; i < filled.length; i++) {
      if (_minutes(filled[i].from!) < _minutes(filled[i - 1].to!)) return true;
    }
    return false;
  }

  DateTime? _after(DateTime? day, int days) =>
      day == null ? null : DateTime(day.year, day.month, day.day + days);

  /// The end is not after the start, or too late for an event point.
  String? _endError(IecLocalizations l10n) {
    final start = _startsOn, end = _endsOn;
    if (_oneTime || start == null || end == null) return null;
    final late = end.isAfter(_after(start, iecEventMaxDays)!);
    if (_plan.isEvent && (late || !end.isAfter(start))) {
      return l10n.endDateInvalid;
    }
    return end.isAfter(start) ? null : l10n.endBeforeStart;
  }

  /// The schedule as filled in; null while something is missing or wrong.
  IecSchedule? _schedule(IecLocalizations l10n) {
    final pattern = _pattern, start = _startsOn, window = _window;
    if (pattern == null || start == null || _endError(l10n) != null) {
      return null;
    }
    if (pattern.needsWeekdays && _weekdays.isEmpty) return null;
    if (pattern.needsMonthDays && _dates.isEmpty) return null;
    if (_plan.isEvent && !_oneTime && _endsOn == null) return null;
    final slots = <(String, String)>[];
    if (_needsTime) {
      if (window == null) return null;
      if (window == IecTimeWindow.custom) {
        if (_overlap) return null;
        for (final slot in _slots) {
          if (slot.from == null || slot.to == null || _ends(slot)) return null;
          slots.add((_hhmm(slot.from!), _hhmm(slot.to!)));
        }
        slots.sort((a, b) => a.$1.compareTo(b.$1));
      } else if (_presets[window] case final preset?) {
        slots.add(preset);
      }
    }
    return IecSchedule(
      pattern: pattern,
      startsOn: start,
      weekdays: pattern.needsWeekdays ? {..._weekdays} : const {},
      monthDays: pattern.needsMonthDays ? {..._dates} : const {},
      slots: slots,
      endsOn: _oneTime ? null : _endsOn,
      nextWorkingDay: _nextWorkingDay,
      allowsExtra: _allowsExtra,
    );
  }

  /// The next days with a pickup, leaving out the pauses.
  List<DateTime> _nextPickups(IecSchedule schedule) {
    final found = <DateTime>[];
    for (var i = 0; i < 400 && found.length < 5; i++) {
      final day = _after(schedule.startsOn, i)!;
      if (schedule.happensOn(day) && !_plan.pauses.any((p) => p.covers(day))) {
        found.add(day);
      }
    }
    return found;
  }

  void _toggle(String field) =>
      setState(() => _open = _open == field ? null : field);

  Future<void> _save(IecSchedule schedule) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = IecLocalizations.of(context);
    final save = widget.onSave;
    final saved = await saveFirst(
      save == null ? null : () => save(schedule),
      failedTitle: l10n.scheduleNotSaved,
    );
    if (!saved || !mounted) return;
    final source = widget.source;
    final supervisor = source.supervisorName.isEmpty
        ? l10n.pickupSupervisor
        : source.supervisorName;
    await showIecPlanSavedPopup(
      context,
      id: 'schedule-changed',
      title: l10n.scheduleChangedTitle,
      message: schedule.startsOn.isAfter(_plan.today)
          ? l10n.scheduleChangedLater(
              source.name,
              IecPlanWords(l10n).day(schedule.startsOn),
              supervisor,
            )
          : l10n.scheduleChangedToday(source.name, supervisor),
    );
    if (mounted) Navigator.of(context).pop(schedule);
  }

  String _patternLabel(IecLocalizations l10n, IecSchedulePattern pattern) =>
      switch (pattern) {
        IecSchedulePattern.daily => l10n.patternDaily,
        IecSchedulePattern.weekdays => l10n.patternWeekdays,
        IecSchedulePattern.alternate => l10n.patternAlternate,
        IecSchedulePattern.weekly => l10n.patternWeekly,
        IecSchedulePattern.biWeekly => l10n.patternBiWeekly,
        IecSchedulePattern.monthly => l10n.patternMonthly,
        IecSchedulePattern.onCall => l10n.patternOnCall,
        IecSchedulePattern.oneTime => l10n.patternOneTime,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final words = IecPlanWords(l10n);
    final pattern = _pattern;
    final schedule = _schedule(l10n);
    final changed = schedule != null && _plan.isScheduleChange(schedule);
    final replaced = changed ? _plan.plannedAfter(schedule.startsOn) : null;
    final next = changed ? _nextPickups(schedule) : const <DateTime>[];

    return IecPlanPage(
      key: const Key('iec-change-schedule-screen'),
      title: l10n.changeSchedule,
      subtitle: widget.source.name,
      actions: [
        IecSaveButton(
          saving: saving,
          button: DashboardButton(
            key: const Key('iec-save-schedule'),
            label: l10n.saveSchedule,
            radius: 12,
            onPressed: changed ? () => _save(schedule) : null,
          ),
        ),
      ],
      children: [
        if (_plan.scheduleNow case final now? when now.summary.isNotEmpty)
          IecNowCard(
            caption: l10n.scheduleNow,
            text: IecPlanWords.easyTimes(now.summary),
            planned: [
              for (final version in _plan.schedulesToCome)
                words.planned(
                  version.from,
                  IecPlanWords.easyTimes(version.summary),
                ),
            ],
          ),
        IecDropdown<IecSchedulePattern>(
          id: 'schedule-pattern',
          label: l10n.howOftenLabel,
          hint: l10n.select,
          // The server does not take an event pickup point on call.
          values: [
            for (final p in IecSchedulePattern.values)
              if (p != IecSchedulePattern.onCall || !_plan.isEvent) p,
          ],
          value: pattern,
          labelOf: (p) => _patternLabel(l10n, p),
          expanded: _open == 'pattern',
          onToggle: () => _toggle('pattern'),
          onSelected: (p) => setState(() {
            _pattern = p;
            _open = null;
          }),
        ),
        if (pattern?.needsWeekdays ?? false)
          IecField(
            label: l10n.daysLabel,
            child: IecDayPills.weekdays(
              id: 'schedule-day',
              selected: _weekdays,
              onTap: (day) => setState(
                () => _weekdays.remove(day) ? null : _weekdays.add(day),
              ),
            ),
          ),
        if (pattern?.needsMonthDays ?? false)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IecField(
                label: l10n.datesLabel,
                child: IecDayPills.dates(
                  id: 'schedule-date',
                  dates: 31,
                  lastDay: l10n.lastDay,
                  selected: _dates,
                  onTap: (day) => setState(
                    () => _dates.remove(day) ? null : _dates.add(day),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              _help(l10n.monthDaysNote),
            ],
          ),
        if (_needsTime) _times(l10n),
        if (pattern != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IecPlanDateField(
                id: 'schedule-start',
                label: _oneTime ? l10n.dateLabel : l10n.startingFromLabel,
                value: _startsOn,
                today: _plan.today,
                open: _open == 'start',
                onToggle: () => _toggle('start'),
                note: _oneTime ? l10n.pastDaysNote : l10n.scheduleDateNote,
                onPicked: (day) => setState(() {
                  _startsOn = day;
                  _open = null;
                }),
              ),
              if (_oneTime) ...[
                const SizedBox(height: 6),
                _help(l10n.oneTimePlanNote),
              ],
            ],
          ),
        // An event pickup point cannot go on without an end.
        if (_plan.isEvent && pattern != null && !_oneTime) _end(l10n),
        if (pattern != null) _options(l10n, words),
        if (changed) ...[
          IecPreviewCard(
            key: const Key('iec-schedule-preview'),
            caption: l10n.newScheduleFrom(words.day(schedule.startsOn)),
            text: IecPlanWords.easyTimes(words.schedule(schedule)),
            detail: next.isEmpty || _oneTime
                ? null
                : l10n.nextPickupsOn(words.days(next).join(', ')),
          ),
          IecAmberNote(
            [
              if (replaced != null)
                l10n.replacesPlanned(words.day(replaced.from)),
              l10n.scheduleKeepsNote,
            ].join(' '),
          ),
        ],
      ],
    );
  }

  Widget _help(String text) => Text(
    text,
    style: AppTextStyles.mediumSH9_12.copyWith(color: AppColors.neutral600),
  );

  Widget _times(IecLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      IecField(
        label: l10n.timeWindowLabel,
        child: DashboardChoiceChips<IecTimeWindow?>(
          keyPrefix: 'iec-schedule-time',
          checkIcon: IecAssets.choiceCheck,
          minHeight: 44,
          selected: _window,
          onSelected: (window) => setState(() => _window = window),
          choices: [
            (IecTimeWindow.anyTime, l10n.windowAnyTime),
            (IecTimeWindow.morning, l10n.windowMorning),
            (IecTimeWindow.afternoon, l10n.windowAfternoon),
            (IecTimeWindow.evening, l10n.windowEvening),
            (IecTimeWindow.custom, l10n.windowChoose),
          ],
        ),
      ),
      if (_window == IecTimeWindow.custom) ...[
        for (final (i, slot) in _slots.indexed) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _clock(l10n, 'from-$i', l10n.fromLabel, slot.from, (t) {
                  slot.from = t;
                }),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _clock(l10n, 'to-$i', l10n.timeToLabel, slot.to, (t) {
                  slot.to = t;
                }),
              ),
              if (_slots.length > 1)
                IconButton(
                  key: Key('iec-schedule-remove-$i'),
                  tooltip: l10n.removeTime,
                  constraints: const BoxConstraints.tightFor(
                    width: 44,
                    height: 55,
                  ),
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.red600,
                  ),
                  onPressed: () => setState(() => _slots.removeAt(i)),
                ),
            ],
          ),
          if (_ends(slot)) IecFieldError(l10n.endTimeInvalid),
        ],
        if (_overlap) IecFieldError(l10n.timesOverlap),
        if (_slots.length < iecMaxSlots)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const Key('iec-schedule-add-time'),
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: EdgeInsets.zero,
                foregroundColor: AppColors.linkGreen,
                textStyle: AppTextStyles.semiboldH9_14,
              ),
              onPressed: () => setState(() => _slots.add(_Slot())),
              child: Text(l10n.addAnotherTime),
            ),
          ),
      ],
    ],
  );

  Widget _clock(
    IecLocalizations l10n,
    String id,
    String label,
    TimeOfDay? time,
    ValueChanged<TimeOfDay> onPicked,
  ) => IecField(
    label: label,
    required: false,
    compact: true,
    child: DashboardPickerBox(
      key: Key('iec-schedule-$id'),
      value: time == null
          ? l10n.select
          : IecPlanWords.clock(time.hour, time.minute),
      placeholder: time == null,
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: time ?? const TimeOfDay(hour: 9, minute: 0),
        );
        if (picked != null && mounted) setState(() => onPicked(picked));
      },
    ),
  );

  Widget _end(IecLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      IecPlanDateField(
        id: 'schedule-end',
        label: _plan.isEvent ? l10n.endsOnLabel : l10n.endsOnOptional,
        required: _plan.isEvent,
        hint: _plan.isEvent ? null : l10n.noEndDate,
        value: _endsOn,
        today: _plan.today,
        firstDate: _after(_startsOn ?? _plan.today, 1),
        lastDate: _plan.isEvent
            ? _after(_startsOn ?? _plan.today, iecEventMaxDays)
            : null,
        open: _open == 'end',
        onToggle: () => _toggle('end'),
        note: l10n.endBeforeStart,
        error: _endError(l10n),
        onPicked: (day) => setState(() {
          _endsOn = day;
          _open = null;
        }),
      ),
      if (_endsOn != null && !_plan.isEvent)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            key: const Key('iec-schedule-no-end'),
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              padding: EdgeInsets.zero,
              foregroundColor: AppColors.linkGreen,
              textStyle: AppTextStyles.semiboldH9_14,
            ),
            onPressed: () => setState(() => _endsOn = null),
            child: Text(l10n.removeEndDate),
          ),
        ),
    ],
  );

  /// The end, warehouse holidays and extra pickups: folded, with what they
  /// say now on the card. Something wrong inside opens it.
  Widget _options(IecLocalizations l10n, IecPlanWords words) {
    final open = _more || (!_plan.isEvent && _endError(l10n) != null);
    return DetailSectionCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: GestureDetector(
              key: const Key('iec-schedule-more'),
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _more = !_more),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.moreOptions,
                            style: AppTextStyles.semiboldH9_14.copyWith(
                              color: AppColors.neutral950,
                            ),
                          ),
                          const SizedBox(height: 2),
                          _help(
                            [
                              if (_endsOn != null && !_oneTime)
                                l10n.endsOnDay(words.day(_endsOn!)),
                              _nextWorkingDay
                                  ? l10n.holidaysNextDay
                                  : l10n.holidaysSkip,
                              _allowsExtra
                                  ? l10n.extraAllowed
                                  : l10n.extraNotAllowed,
                            ].join(' · '),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      open
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.neutral900,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (open) ...[
            const SizedBox(height: 14),
            if (!_plan.isEvent && !_oneTime) ...[
              _end(l10n),
              const SizedBox(height: 14),
            ],
            IecField(
              label: l10n.onHoliday,
              required: false,
              child: DashboardChoiceChips<bool>(
                keyPrefix: 'iec-schedule-holiday',
                checkIcon: IecAssets.choiceCheck,
                minHeight: 44,
                selected: _nextWorkingDay,
                onSelected: (next) => setState(() => _nextWorkingDay = next),
                choices: [
                  (false, l10n.holidaySkip),
                  (true, l10n.holidayNextDay),
                ],
              ),
            ),
            const SizedBox(height: 14),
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
                      _help(l10n.planExtraHelp),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Switch(
                  key: const Key('iec-schedule-extra'),
                  value: _allowsExtra,
                  activeThumbColor: AppColors.neutral50,
                  activeTrackColor: AppColors.primary500,
                  onChanged: (on) => setState(() => _allowsExtra = on),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
