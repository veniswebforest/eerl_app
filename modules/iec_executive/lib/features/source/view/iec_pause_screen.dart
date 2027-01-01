import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_confirmation_dialog.dart';
import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_choice_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/widgets/iec_save.dart';
import 'package:iec_executive/core/widgets/iec_save_button.dart';
import 'package:iec_executive/features/source/model/iec_plan_words.dart';
import 'package:iec_executive/features/source/model/iec_source_detail.dart';
import 'package:iec_executive/features/source/model/iec_source_plan.dart';
import 'package:iec_executive/features/source/widgets/iec_plan_parts.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';

/// What the pause form did: [pause] saved, or taken away when [ended].
typedef IecPauseChange = ({IecPause pause, bool ended});

/// Asks before a pause under way ends, or one not begun is taken away.
Future<bool> askIecEndPause(
  BuildContext context, {
  required IecSourceDetail source,
  required IecSourcePlan plan,
  required IecPause pause,
}) {
  final l10n = IecLocalizations.of(context);
  final begun = pause.covers(plan.today);
  final next = _nextPickup(l10n, plan, pause);
  return AppConfirmationDialog.show(
    context: context,
    dialogKey: const Key('iec-end-pause-question'),
    title: begun ? l10n.resumeTitle : l10n.removePauseTitle,
    message: !begun
        ? l10n.removePauseMessage(source.name)
        : next == null
        ? l10n.resumeMessagePlain(source.name)
        : l10n.resumeMessage(source.name, next),
    // The dialog's buttons are narrow: its title says what is asked.
    cancelLabel: l10n.keepIt,
    confirmLabel: begun ? l10n.resumeShort : l10n.removeShort,
    confirmColor: begun ? AppColors.primary500 : AppColors.red600,
    cancelButtonKey: const Key('iec-keep-pause'),
    confirmButtonKey: const Key('iec-confirm-end-pause'),
  );
}

/// Says that the pickups go on again, with the next one.
Future<void> showIecResumedPopup(
  BuildContext context, {
  required IecSourceDetail source,
  required IecSourcePlan plan,
  required IecPause pause,
}) {
  final l10n = IecLocalizations.of(context);
  final next = _nextPickup(l10n, plan, pause);
  return showIecPlanSavedPopup(
    context,
    id: 'pickups-resumed',
    title: l10n.resumedTitle,
    message: next == null
        ? l10n.resumedMessagePlain(source.name)
        : l10n.resumedMessage(source.name, next),
  );
}

/// "Fri 23 Oct, 8–10 am": the first pickup once [pause] is gone.
String? _nextPickup(IecLocalizations l10n, IecSourcePlan plan, IecPause pause) {
  if (!plan.knowsPickupDays) return null;
  final day = plan.nextPickup(plan.today, except: pause.id);
  if (day == null) return null;
  final slots = plan.scheduleOn(day)?.schedule?.slots ?? const [];
  return [
    IecPlanWords(l10n).day(day),
    if (slots.isNotEmpty) IecPlanWords.window(slots.first.$1, slots.first.$2),
  ].join(', ');
}

/// IEC-M03 Pause Pickups, and Change the Pause when [pause] is given: one
/// under way keeps its first day and can be ended; one not begun can be
/// taken away.
class IecPauseScreen extends StatefulWidget {
  const IecPauseScreen({
    super.key,
    required this.source,
    required this.plan,
    this.pause,
    this.onSave,
    this.onEnd,
  });

  final IecSourceDetail source;
  final IecSourcePlan plan;
  final IecPause? pause;

  /// Save before the screen says so; left out on sample data.
  final Future<void> Function(IecPause pause)? onSave;
  final Future<void> Function(IecPause pause)? onEnd;

  @override
  State<IecPauseScreen> createState() => _IecPauseScreenState();
}

class _IecPauseScreenState extends State<IecPauseScreen> with IecSaver {
  final _note = TextEditingController();
  DateTime? _from;
  DateTime? _to;

  /// Null until it is chosen.
  bool? _untilResumed;
  IecPauseReason? _reason;
  String? _noteError;
  String? _open;

  IecSourcePlan get _plan => widget.plan;
  IecPause? get _old => widget.pause;

  /// Its first day stays (the server says so too).
  bool get _begun => _old != null && !_old!.from.isAfter(_plan.today);
  bool get _underWay => _old?.covers(_plan.today) ?? false;

  @override
  void initState() {
    super.initState();
    if (_old case final old?) {
      _from = old.from;
      _to = old.to;
      _untilResumed = old.to == null;
      final (reason, note) = IecPauseReason.read(old.reason);
      _reason = reason;
      _note.text = note;
    }
    _note.addListener(_typed);
  }

  void _typed() => setState(() {
    if (_note.text.trim().length >= 3) _noteError = null;
  });

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// A pause already there on these days.
  IecPause? get _clash {
    final from = _from;
    if (from == null) return null;
    final to = _untilResumed == true ? null : _to ?? from;
    return _plan.pauses
        .where((p) => p.id != _old?.id && p.overlaps(from, to))
        .firstOrNull;
  }

  /// The pause as filled in; null while something is missing.
  IecPause? get _pause {
    final from = _from, until = _untilResumed, reason = _reason;
    if (from == null || until == null || reason == null) return null;
    if (!until && _to == null) return null;
    return IecPause(
      id: _old?.id,
      from: from,
      to: until ? null : _to,
      reason: reason.withNote(_note.text),
    );
  }

  bool _changed(IecPause pause) {
    final old = _old;
    return old == null ||
        old.from != pause.from ||
        old.to != pause.to ||
        old.reason != pause.reason;
  }

  void _toggle(String field) =>
      setState(() => _open = _open == field ? null : field);

  Future<void> _save(IecPause pause) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = IecLocalizations.of(context);
    // "Other" says nothing without its words.
    if (_reason == IecPauseReason.other && _note.text.trim().length < 3) {
      setState(
        () => _noteError = _note.text.trim().isEmpty
            ? l10n.fieldRequired
            : l10n.noteTooShort,
      );
      return;
    }
    final save = widget.onSave;
    final saved = await saveFirst(
      save == null ? null : () => save(pause),
      failedTitle: l10n.pauseNotSaved,
    );
    if (!saved || !mounted) return;
    final words = IecPlanWords(l10n);
    if (_old != null) {
      _leave(
        (pause: pause, ended: false),
        l10n.pauseChangedTitle,
        words.range(pause.from, pause.to),
      );
      return;
    }
    final source = widget.source;
    final supervisor = source.supervisorName.isEmpty
        ? l10n.pickupSupervisor
        : source.supervisorName;
    final now = pause.covers(_plan.today);
    final again = _startsAgain(l10n, words, pause);
    await showIecPlanSavedPopup(
      context,
      id: 'pause-saved',
      title: now ? l10n.pickupsPausedTitle : l10n.pauseSavedTitle,
      message: pause.to == null
          ? now
                ? l10n.pauseSavedToday(source.name, supervisor)
                : l10n.pauseSavedOpen(
                    source.name,
                    words.day(pause.from),
                    supervisor,
                  )
          : [
              l10n.pauseSavedRange(
                source.name,
                words.range(pause.from, pause.to),
                supervisor,
              ),
              if (again != null) '$again.',
            ].join('\n'),
    );
    if (mounted) Navigator.of(context).pop((pause: pause, ended: false));
  }

  Future<void> _end() async {
    final old = _old!;
    final l10n = IecLocalizations.of(context);
    final yes = await askIecEndPause(
      context,
      source: widget.source,
      plan: _plan,
      pause: old,
    );
    if (!yes || !mounted) return;
    final end = widget.onEnd;
    final saved = await saveFirst(
      end == null ? null : () => end(old),
      failedTitle: l10n.pauseNotSaved,
    );
    if (!saved || !mounted) return;
    if (!_underWay) {
      _leave(
        (pause: old, ended: true),
        l10n.pauseRemovedTitle,
        IecPlanWords(l10n).range(old.from, old.to),
      );
      return;
    }
    await showIecResumedPopup(
      context,
      source: widget.source,
      plan: _plan,
      pause: old,
    );
    if (mounted) Navigator.of(context).pop((pause: old, ended: true));
  }

  /// Back to the page, which says what changed.
  void _leave(IecPauseChange change, String title, String message) {
    final overlay = AppTopNotification.overlayOf(context);
    Navigator.of(context).pop(change);
    ModuleToast.showOn(
      overlay,
      kind: ModuleToastKind.success,
      title: title,
      message: message,
    );
  }

  /// "Pickups start again on Fri 13 Nov", when the phone can tell.
  String? _startsAgain(
    IecLocalizations l10n,
    IecPlanWords words,
    IecPause pause,
  ) {
    final to = pause.to;
    if (to == null || !_plan.knowsPickupDays) return null;
    final next = _plan.nextPickup(
      DateTime(to.year, to.month, to.day + 1),
      except: pause.id,
    );
    return next == null ? null : l10n.pickupsStartAgain(words.day(next));
  }

  /// What saving does to the pickups.
  Widget _effect(IecLocalizations l10n, IecPlanWords words, IecPause pause) {
    final to = pause.to;
    final again = _startsAgain(l10n, words, pause);
    // The pickups already made that fall in the pause, extra ones too.
    final planned = [
      for (final row in widget.source.upcoming)
        if (pause.covers(row.date)) row,
    ];
    final String text;
    String? detail = again;
    if (_begun && to != null) {
      text = l10n.pauseEndsOn(words.day(to));
    } else if (to == null) {
      text = pause.covers(_plan.today)
          ? l10n.noPickupsFromToday
          : l10n.noPickupsFromUntilResumed(words.day(pause.from));
      detail = planned.isEmpty
          ? null
          : planned.length > 5
          ? l10n.pickupsCancelledCount('${planned.length}')
          : l10n.pickupsCancelled(
              [
                for (final row in planned)
                  row.state == IecPickupState.extra
                      ? '${words.day(row.date)} (${l10n.extra})'
                      : words.day(row.date),
              ].join(', '),
            );
    } else {
      final days = {
        if (_plan.knowsPickupDays) ..._plan.pickupDays(pause.from, to),
        for (final row in planned) row.date,
      }.toList()..sort();
      text = days.isEmpty && _plan.knowsPickupDays
          ? l10n.noneInPause
          : days.isEmpty || days.length > 6
          ? l10n.noPickupsInRange(words.range(pause.from, to))
          : l10n.noPickupsOn(words.list(words.days(days)));
    }
    return IecPreviewCard(
      key: const Key('iec-pause-effect'),
      caption: l10n.whatChanges,
      text: text,
      detail: detail,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final words = IecPlanWords(l10n);
    final old = _old;
    final pause = _pause;
    final clash = _clash;
    final ready = pause != null && clash == null && _changed(pause);
    final now = _plan.scheduleNow?.summary ?? '';

    return IecPlanPage(
      key: const Key('iec-pause-screen'),
      title: old == null ? l10n.kindPausePickups : l10n.changePauseTitle,
      subtitle: widget.source.name,
      actions: [
        IecSaveButton(
          saving: saving,
          button: DashboardButton(
            key: const Key('iec-save-pause'),
            label: old == null ? l10n.kindPausePickups : l10n.saveChanges,
            radius: 12,
            onPressed: ready ? () => _save(pause) : null,
          ),
        ),
        if (old != null) ...[
          const SizedBox(height: 10),
          DashboardButton(
            key: const Key('iec-end-pause'),
            label: _underWay ? l10n.resumePickups : l10n.removePause,
            variant: _underWay
                ? DashboardButtonVariant.outlined
                : DashboardButtonVariant.outlinedDanger,
            radius: 12,
            onPressed: saving ? null : _end,
          ),
        ],
      ],
      children: [
        if (old != null)
          IecNowCard(
            caption: _underWay ? l10n.pausedNow : l10n.pausePlanned,
            text: _underWay && old.to == null
                ? l10n.sinceUntilResumed(words.day(old.from))
                : words.range(old.from, old.to),
          )
        else if (now.isNotEmpty)
          IecNowCard(
            caption: l10n.scheduleNow,
            text: IecPlanWords.easyTimes(now),
          ),
        if (_begun)
          _lockedFrom(l10n, words)
        else
          IecPlanDateField(
            id: 'pause-from',
            label: l10n.fromLabel,
            value: _from,
            today: _plan.today,
            rangeEnd: _untilResumed == false ? _to : null,
            open: _open == 'from',
            onToggle: () => _toggle('from'),
            note: l10n.pauseDateNote,
            error: clash == null
                ? null
                : l10n.pauseOverlap(words.range(clash.from, clash.to)),
            onPicked: (day) => setState(() {
              _from = day;
              // An end before the new start is asked again.
              if (_to?.isBefore(day) ?? false) _to = null;
              _open = null;
            }),
          ),
        IecField(
          label: l10n.pauseUntilLabel,
          child: DashboardChoiceChips<bool?>(
            keyPrefix: 'iec-pause-until',
            checkIcon: IecAssets.choiceCheck,
            minHeight: 44,
            selected: _untilResumed,
            onSelected: (until) => setState(() {
              _untilResumed = until;
              if (_open == 'to') _open = null;
            }),
            choices: [(false, l10n.untilDate), (true, l10n.untilResumed)],
          ),
        ),
        if (_untilResumed == false)
          IecPlanDateField(
            id: 'pause-to',
            label: l10n.timeToLabel,
            value: _to,
            today: _plan.today,
            firstDate: _begun ? _plan.today : _from,
            rangeStart: _from,
            open: _open == 'to',
            onToggle: () => _toggle('to'),
            note: l10n.pauseDateNote,
            error: _begun && clash != null
                ? l10n.pauseOverlap(words.range(clash.from, clash.to))
                : null,
            onPicked: (day) => setState(() {
              _to = day;
              _open = null;
            }),
          ),
        IecField(
          label: l10n.reasonLabel,
          child: DashboardChoiceChips<IecPauseReason?>(
            keyPrefix: 'iec-pause-reason',
            checkIcon: IecAssets.choiceCheck,
            minHeight: 44,
            selected: _reason,
            onSelected: (reason) => setState(() {
              _reason = reason;
              _noteError = null;
            }),
            choices: [
              for (final reason in IecPauseReason.values)
                (reason, words.reason(reason)),
            ],
          ),
        ),
        IecField(
          label: _reason == IecPauseReason.other
              ? l10n.noteLabel
              : l10n.noteOptionalLabel,
          required: _reason == IecPauseReason.other,
          error: _noteError,
          child: DashboardTextArea(
            key: const Key('iec-pause-note'),
            controller: _note,
            hint: l10n.addNote,
            maxLength: 200,
            hasError: _noteError != null,
          ),
        ),
        if (ready) _effect(l10n, words, pause),
      ],
    );
  }

  Widget _lockedFrom(IecLocalizations l10n, IecPlanWords words) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      IecField(
        label: l10n.fromLabel,
        required: false,
        child: Container(
          key: const Key('iec-pause-from-locked'),
          constraints: const BoxConstraints(minHeight: 55),
          alignment: AlignmentDirectional.centerStart,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.mutedFill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.cool400),
          ),
          child: Text(
            words.day(_from!),
            style: AppTextStyles.regularB7_14.copyWith(
              color: AppColors.neutral600,
            ),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(
        l10n.pauseHasBegun,
        style: AppTextStyles.mediumSH9_12.copyWith(color: AppColors.neutral600),
      ),
    ],
  );
}
