import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

import 'dashboard_button.dart';

/// Inline month calendar for one day from [today] onwards. Past days are
/// grey; "Done" hands the chosen day back.
class DashboardDatePicker extends StatefulWidget {
  const DashboardDatePicker({
    super.key,
    required this.today,
    this.lastDate,
    this.closedDays = const {},
    this.blockedDays = const {},
    this.onDisabledTap,
    this.rangeStart,
    this.rangeEnd,
    required this.selected,
    required this.note,
    required this.cancelLabel,
    required this.doneLabel,
    required this.previousIcon,
    required this.nextIcon,
    required this.onCancel,
    required this.onDone,
  });

  final DateTime today;

  /// Days after this are grey too.
  final DateTime? lastDate;

  /// Days that cannot be picked and carry a red dot (the warehouse is
  /// closed). Date only.
  final Set<DateTime> closedDays;

  /// Other days that cannot be picked (pickups are paused). Date only.
  final Set<DateTime> blockedDays;

  /// A tap on a grey day of the shown month, so the screen can say why.
  final ValueChanged<DateTime>? onDisabledTap;

  /// The other end of a range being picked: the days between it and the
  /// picked day are tinted, and it is filled like the picked day. Give the
  /// start while picking the end, or the end while picking the start.
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final DateTime? selected;

  /// Line under the grid.
  final String note;
  final String cancelLabel;
  final String doneLabel;

  /// SVG asset keys of the 24px month arrows.
  final String previousIcon;
  final String nextIcon;
  final VoidCallback onCancel;
  final ValueChanged<DateTime> onDone;

  @override
  State<DashboardDatePicker> createState() => _DashboardDatePickerState();
}

class _DashboardDatePickerState extends State<DashboardDatePicker> {
  late final DateTime _today = DateUtils.dateOnly(widget.today);
  late DateTime? _picked = widget.selected;
  late DateTime _month = DateTime(
    (widget.selected ?? _today).year,
    (widget.selected ?? _today).month,
  );

  void _move(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final first = DateTime(
      _month.year,
      _month.month,
      2 - _month.weekday, // The Monday on or before the 1st.
    );
    final weeks =
        ((_month.weekday -
                    1 +
                    DateUtils.getDaysInMonth(_month.year, _month.month)) /
                7)
            .ceil();
    final canGoBack = _month.isAfter(DateTime(_today.year, _today.month));
    DateTime day(int i) => DateTime(first.year, first.month, first.day + i);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cool400),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat('MMMM yyyy', locale).format(_month),
                  style: AppTextStyles.semiboldH8_16.copyWith(
                    color: AppColors.primary500,
                  ),
                ),
              ),
              _arrow(
                'dashboard-month-previous',
                widget.previousIcon,
                canGoBack ? () => _move(-1) : null,
              ),
              const SizedBox(width: 8),
              _arrow(
                'dashboard-month-next',
                widget.nextIcon,
                widget.lastDate == null ||
                        _month.isBefore(
                          DateTime(
                            widget.lastDate!.year,
                            widget.lastDate!.month,
                          ),
                        )
                    ? () => _move(1)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    DateFormat('E', locale).format(day(i)),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: AppTextStyles.mediumSH9_12.copyWith(
                      color: AppColors.captionGrey,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (var week = 0; week < weeks; week++)
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(child: _cell(day(week * 7 + i))),
              ],
            ),
          const SizedBox(height: 8),
          Text(
            widget.note,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.neutral600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DashboardButton(
                  key: const Key('dashboard-date-cancel'),
                  label: widget.cancelLabel,
                  variant: DashboardButtonVariant.neutral,
                  height: 44,
                  radius: 12,
                  onPressed: widget.onCancel,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DashboardButton(
                  key: const Key('dashboard-date-done'),
                  label: widget.doneLabel,
                  height: 44,
                  radius: 12,
                  onPressed: _picked == null
                      ? null
                      : () => widget.onDone(_picked!),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _arrow(String key, String icon, VoidCallback? onTap) => InkResponse(
    key: Key(key),
    onTap: onTap,
    radius: 18,
    child: Opacity(
      opacity: onTap == null ? 0.3 : 1,
      child: SvgPicture.asset(icon, width: 24, height: 24),
    ),
  );

  Widget _cell(DateTime day) {
    final inMonth = day.month == _month.month;
    final last = widget.lastDate;
    final closed = inMonth && widget.closedDays.contains(day);
    final enabled =
        inMonth &&
        !day.isBefore(_today) &&
        (last == null || !day.isAfter(last)) &&
        !closed &&
        !widget.blockedDays.contains(day);
    final onDisabledTap = widget.onDisabledTap;
    final picked = _picked;
    final from = widget.rangeStart ?? (widget.rangeEnd == null ? null : picked);
    final to = widget.rangeEnd ?? (widget.rangeStart == null ? null : picked);
    final end =
        inMonth &&
        (DateUtils.isSameDay(day, widget.rangeStart) ||
            DateUtils.isSameDay(day, widget.rangeEnd));
    final between =
        inMonth &&
        from != null &&
        to != null &&
        day.isAfter(from) &&
        day.isBefore(to);
    final selected = (enabled && DateUtils.isSameDay(day, picked)) || end;
    final today = inMonth && DateUtils.isSameDay(day, _today);
    return GestureDetector(
      key: enabled ? Key('dashboard-day-${day.month}-${day.day}') : null,
      behavior: HitTestBehavior.opaque,
      onTap: enabled
          ? () => setState(() => _picked = day)
          : inMonth && onDisabledTap != null
          ? () => onDisabledTap(day)
          : null,
      child: SizedBox(
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (between)
              const Positioned.fill(
                top: 2,
                bottom: 2,
                child: ColoredBox(color: AppColors.primary50),
              ),
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.primary500 : null,
                border: today && !selected
                    ? Border.all(color: AppColors.primary500)
                    : null,
              ),
              child: Text(
                '${day.day}',
                style:
                    (selected
                            ? AppTextStyles.boldH7_16.copyWith(fontSize: 14)
                            : AppTextStyles.mediumSH8_14)
                        .copyWith(
                          color: selected
                              ? AppColors.neutral50
                              : between
                              ? AppColors.primary500
                              : enabled
                              ? AppColors.neutral950
                              : AppColors.calendarMuted,
                        ),
              ),
            ),
            if (closed)
              const Positioned(
                bottom: 5,
                child: SizedBox.square(
                  key: Key('dashboard-day-closed-dot'),
                  dimension: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.red500,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
