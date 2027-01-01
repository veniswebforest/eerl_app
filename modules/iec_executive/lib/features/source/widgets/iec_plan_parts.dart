import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_date_picker.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_page_header.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_success_popup.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_layout.dart';
import 'package:iec_executive/features/source/model/iec_plan_words.dart';
import 'package:iec_executive/features/visits/widgets/iec_lead_page.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';

/// A form about one pickup point: its header, its fields 16 apart, and its
/// buttons pinned under them.
class IecPlanPage extends StatelessWidget {
  const IecPlanPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.actions,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      bottomNavigationBar: IecBottomBar(children: actions),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, padding.top + 18, 20, 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: IecLayout.pageMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DashboardPageHeader(
                  title: title,
                  subtitle: subtitle,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                for (final child in children) ...[
                  const SizedBox(height: 16),
                  child,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What holds now, on a white card: a caption, the sentence, and what is
/// already planned after it.
class IecNowCard extends StatelessWidget {
  const IecNowCard({
    super.key,
    required this.caption,
    required this.text,
    this.planned = const [],
  });

  final String caption;
  final String text;
  final List<String> planned;

  @override
  Widget build(BuildContext context) => DetailSectionCardShell(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(caption, style: _caption),
        const SizedBox(height: 3),
        Text(text, style: _strong),
        for (final line in planned) IecPlannedLine(line),
      ],
    ),
  );
}

final _caption = AppTextStyles.mediumSH9_12.copyWith(
  color: AppColors.neutral600,
);
final _strong = AppTextStyles.semiboldH9_14.copyWith(
  height: 20 / 14,
  color: AppColors.neutral950,
);

/// "From Mon 26 Oct: …" in green, under what holds until then.
class IecPlannedLine extends StatelessWidget {
  const IecPlannedLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      text,
      style: AppTextStyles.mediumSH9_12.copyWith(
        height: 17 / 12,
        color: AppColors.linkGreen,
      ),
    ),
  );
}

/// What saving will do, on a pale green card with a green border.
class IecPreviewCard extends StatelessWidget {
  const IecPreviewCard({
    super.key,
    required this.caption,
    required this.text,
    this.detail,
  });

  final String caption;
  final String text;
  final String? detail;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: AppColors.primary50,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.primary200),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(caption, style: _caption),
        const SizedBox(height: 3),
        Text(text, style: _strong),
        if (detail != null) ...[
          const SizedBox(height: 3),
          Text(detail!, style: _caption.copyWith(height: 17 / 12)),
        ],
      ],
    ),
  );
}

/// Something to know before saving: amber, with the info icon.
class IecAmberNote extends StatelessWidget {
  const IecAmberNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.warnBackground,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.warnBorder),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SvgPicture.asset(IecAssets.info, width: 18, height: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.warnText,
            ),
          ),
        ),
      ],
    ),
  );
}

/// A day, in a box that opens the calendar right under it.
class IecPlanDateField extends StatefulWidget {
  const IecPlanDateField({
    super.key,
    required this.id,
    required this.label,
    required this.value,
    required this.today,
    required this.open,
    required this.onToggle,
    required this.onPicked,
    required this.note,
    this.firstDate,
    this.lastDate,
    this.rangeStart,
    this.rangeEnd,
    this.hint,
    this.required = true,
    this.error,
  });

  /// Names the keys: `iec-<id>` for the box, `iec-<id>-calendar`.
  final String id;
  final String label;
  final DateTime? value;
  final DateTime today;

  /// The first day that can be picked; today when left out.
  final DateTime? firstDate;
  final DateTime? lastDate;

  /// The other end, when two fields make a range.
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<DateTime> onPicked;

  /// Line under the calendar's days.
  final String note;
  final String? hint;
  final bool required;
  final String? error;

  @override
  State<IecPlanDateField> createState() => _IecPlanDateFieldState();
}

class _IecPlanDateFieldState extends State<IecPlanDateField> {
  final _calendar = GlobalKey();

  @override
  void didUpdateWidget(IecPlanDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open && !oldWidget.open) {
      // The calendar may open below the screen's edge.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final context = _calendar.currentContext;
        if (context == null) return;
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 250),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final value = widget.value;
    final first = widget.firstDate ?? widget.today;
    final selected = value == null || value.isBefore(first) ? null : value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IecField(
          label: widget.label,
          required: widget.required,
          error: widget.error,
          child: DashboardPickerBox(
            key: Key('iec-${widget.id}'),
            value: value == null
                ? widget.hint ?? l10n.selectDate
                : DateUtils.isSameDay(value, widget.today)
                ? l10n.todayDate(IecPlanWords(l10n).day(value))
                : IecPlanWords(l10n).dayWithYear(value, widget.today),
            placeholder: value == null,
            icon: IecAssets.calendar,
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
              widget.onToggle();
            },
          ),
        ),
        if (widget.open) ...[
          const SizedBox(height: 8),
          KeyedSubtree(
            key: _calendar,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: DashboardDatePicker(
                  key: Key('iec-${widget.id}-calendar'),
                  today: first,
                  lastDate: widget.lastDate,
                  selected: selected,
                  rangeStart: widget.rangeStart,
                  rangeEnd: widget.rangeEnd,
                  note: widget.note,
                  cancelLabel: l10n.cancel,
                  doneLabel: l10n.done,
                  previousIcon: IecAssets.monthPrev,
                  nextIcon: IecAssets.monthNext,
                  onCancel: widget.onToggle,
                  onDone: widget.onPicked,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Round day toggles, green when on: the weekdays in one row (Monday
/// first), or dates that wrap.
class IecDayPills extends StatelessWidget {
  const IecDayPills.weekdays({
    super.key,
    required this.id,
    required this.selected,
    required this.onTap,
  }) : dates = null,
       lastDay = null;

  /// 1 to [dates]; [lastDay] ends them with its own pill, for
  /// [lastDayValue].
  const IecDayPills.dates({
    super.key,
    required this.id,
    required this.selected,
    required this.onTap,
    required int this.dates,
    this.lastDay,
  });

  static const lastDayValue = -1;

  /// Names the keys: `iec-<id>-1`, …
  final String id;
  final Set<int> selected;
  final ValueChanged<int> onTap;
  final int? dates;
  final String? lastDay;

  @override
  Widget build(BuildContext context) {
    final words = IecPlanWords(IecLocalizations.of(context));
    if (dates == null) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Row(
          children: [
            for (var day = 1; day <= 7; day++)
              Expanded(child: Center(child: _pill(day, words.weekday(day)))),
          ],
        ),
      );
    }
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (var day = 1; day <= dates!; day++) _pill(day, '$day'),
        if (lastDay != null) _pill(lastDayValue, lastDay!, wide: true),
      ],
    );
  }

  Widget _pill(int day, String label, {bool wide = false}) {
    final on = selected.contains(day);
    final text = Text(
      label,
      maxLines: 1,
      style: AppTextStyles.mediumSH9_12.copyWith(
        color: on ? AppColors.neutral50 : AppColors.neutral900,
      ),
    );
    return Semantics(
      selected: on,
      button: true,
      child: GestureDetector(
        key: Key('iec-$id-$day'),
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(day),
        // 44 to tap, 40 to see.
        child: SizedBox(
          width: wide ? null : 44,
          height: 44,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: on ? AppColors.primary500 : AppColors.cool300,
                shape: wide ? const StadiumBorder() : const CircleBorder(),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: wide ? 14 : 3),
                child: Center(
                  widthFactor: wide ? 1 : null,
                  child: FittedBox(fit: BoxFit.scaleDown, child: text),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The popup after a save: what was saved, and the way back to the page.
Future<void> showIecPlanSavedPopup(
  BuildContext context, {
  required String id,
  required String title,
  required String message,
}) => showModulePopup<void>(
  context,
  builder: (_) => IecLocalizationScope(
    child: Builder(
      builder: (context) => DashboardSuccessPopup(
        key: Key('iec-$id-popup'),
        tick: IecAssets.successTick,
        title: title,
        message: message,
        actions: [
          DashboardButton(
            key: const Key('iec-back-to-source'),
            label: IecLocalizations.of(context).backToSource,
            radius: 12,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    ),
  ),
);
