import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/request/model/iec_request_outcome.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:eerl_app/core/utils/phone_dialer.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_page_header.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_status_chip.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_layout.dart';
import 'package:iec_executive/core/iec_navigation.dart';
import 'package:iec_executive/core/widgets/iec_save.dart';
import 'package:iec_executive/features/inbox/data/iec_inbox_mock_data.dart';
import 'package:iec_executive/features/inbox/widgets/iec_request_kind_title.dart';
import 'package:iec_executive/features/request/view/iec_request_screen.dart';
import 'package:iec_executive/features/source/model/iec_plan_words.dart';
import 'package:iec_executive/features/source/model/iec_source_detail.dart';
import 'package:iec_executive/features/source/model/iec_source_plan.dart';
import 'package:iec_executive/features/source/view/iec_cancel_pickup_screen.dart';
import 'package:iec_executive/features/source/view/iec_change_schedule_screen.dart';
import 'package:iec_executive/features/source/view/iec_pause_screen.dart';
import 'package:iec_executive/features/source/view/iec_payment_terms_screen.dart';
import 'package:iec_executive/features/source/widgets/iec_plan_parts.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

/// IEC-M03 Source Detail. Opens from My pickup points and from an approved
/// registration; back returns there.
class IecSourceDetailScreen extends StatefulWidget {
  const IecSourceDetailScreen({
    super.key,
    required this.source,
    this.onCancelPickup,
    this.onDecide,
    this.onSaveSchedule,
    this.onSavePause,
    this.onEndPause,
    this.onSaveTerms,
  });

  final IecSourceDetail source;

  /// Save a pickup the pickup point called off, and a decision on what it
  /// sent (in the main app). Left out on sample data.
  final Future<void> Function(
    IecPickupRow pickup,
    IecCancelReason reason,
    String? note,
  )?
  onCancelPickup;
  final Future<void> Function(
    IecInboxRequest request,
    IecRequestOutcome outcome,
    String? reply,
  )?
  onDecide;

  /// Save a new schedule, a pause (new or changed), the end of one and new
  /// payment terms. Left out on sample data: the page then keeps the change
  /// itself.
  final Future<void> Function(IecSchedule schedule)? onSaveSchedule;
  final Future<void> Function(IecPause pause)? onSavePause;
  final Future<void> Function(IecPause pause)? onEndPause;
  final Future<void> Function(IecPaymentTerms terms, DateTime from)?
  onSaveTerms;

  @override
  State<IecSourceDetailScreen> createState() => _IecSourceDetailScreenState();
}

class _IecSourceDetailScreenState extends State<IecSourceDetailScreen>
    with IecSaver {
  late var _upcoming = [...widget.source.upcoming];
  late var _recent = [...widget.source.recent];
  late var _waiting = [...widget.source.waiting];
  late var _plan = widget.source.plan;
  late var _paused = widget.source.paused;

  @override
  void didUpdateWidget(IecSourceDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Read again from the phone, e.g. after a cancel or a decision.
    if (oldWidget.source != widget.source) {
      _upcoming = [...widget.source.upcoming];
      _recent = [...widget.source.recent];
      _waiting = [...widget.source.waiting];
      _plan = widget.source.plan;
      _paused = widget.source.paused;
    }
  }

  IecSourceDetail get _source => widget.source;

  Future<void> _cancelPickup() async {
    final cancelled = await pushIecScreen<IecPickupRow>(
      context,
      (_) => IecCancelPickupScreen(
        onSubmit: widget.onCancelPickup,
        source: _source.copyWith(upcoming: _toCome),
      ),
    );
    if (cancelled == null || !mounted) return;
    setState(() {
      // Gone already when the phone's data was read again meanwhile.
      if (!_upcoming.remove(cancelled)) return;
      _recent.insert(
        0,
        IecPickupRow(
          date: cancelled.date,
          state: IecPickupState.cancelled,
          detail: cancelled.time ?? '',
        ),
      );
    });
  }

  /// The pickups to come that no pause takes away. The server cancels the
  /// others once it has the pause; until then they are only left out.
  List<IecPickupRow> get _toCome => [
    for (final row in _upcoming)
      if (!(_plan?.pauses.any((pause) => pause.covers(row.date)) ?? false)) row,
  ];

  /// What a form works on: the page as it shows now.
  IecSourceDetail get _shown => _source.copyWith(upcoming: _toCome);

  /// On sample data nothing is read again: the page keeps the new plan.
  void _keep(IecSourcePlan plan) => setState(() {
    _plan = plan;
    _paused = plan.pauseNow != null;
  });

  Future<void> _changeSchedule(IecSourcePlan plan) async {
    final l10n = IecLocalizations.of(context);
    final schedule = await pushIecScreen<IecSchedule>(
      context,
      (_) => IecChangeScheduleScreen(
        source: _shown,
        plan: plan,
        onSave: widget.onSaveSchedule,
      ),
    );
    if (schedule == null || !mounted || widget.onSaveSchedule != null) return;
    _keep(
      plan.copyWith(
        schedules: [
          for (final version in plan.schedules)
            if (version.from.isBefore(schedule.startsOn)) version,
          IecScheduleVersion(
            from: schedule.startsOn,
            summary: IecPlanWords(l10n).schedule(schedule),
            schedule: schedule,
          ),
        ],
      ),
    );
  }

  /// Pause pickups, or change the [pause] given.
  Future<void> _openPause(IecSourcePlan plan, [IecPause? pause]) async {
    final change = await pushIecScreen<IecPauseChange>(
      context,
      (_) => IecPauseScreen(
        source: _shown,
        plan: plan,
        pause: pause,
        onSave: widget.onSavePause,
        onEnd: widget.onEndPause,
      ),
    );
    if (change == null || !mounted || widget.onSavePause != null) return;
    _keep(
      plan.copyWith(
        pauses: [
          for (final other in plan.pauses)
            if (other != pause) other,
          if (!change.ended)
            IecPause(
              // Stands for the id the phone gives a saved one.
              id: change.pause.id ?? 'sample-${plan.pauses.length}',
              from: change.pause.from,
              to: change.pause.to,
              reason: change.pause.reason,
            ),
        ]..sort((a, b) => a.from.compareTo(b.from)),
      ),
    );
  }

  /// Resume pickups, straight from the page.
  Future<void> _resume(IecSourcePlan plan, IecPause pause) async {
    final l10n = IecLocalizations.of(context);
    final yes = await askIecEndPause(
      context,
      source: _source,
      plan: plan,
      pause: pause,
    );
    if (!yes || !mounted) return;
    final end = widget.onEndPause;
    final saved = await saveFirst(
      end == null ? null : () => end(pause),
      failedTitle: l10n.pauseNotSaved,
    );
    if (!saved || !mounted) return;
    if (end == null) {
      _keep(
        plan.copyWith(
          pauses: [
            for (final other in plan.pauses)
              if (other != pause) other,
          ],
        ),
      );
    }
    await showIecResumedPopup(
      context,
      source: _source,
      plan: plan,
      pause: pause,
    );
  }

  Future<void> _newTerms(IecSourcePlan plan) async {
    final version = await pushIecScreen<IecTermsVersion>(
      context,
      (_) => IecPaymentTermsScreen(
        source: _source,
        plan: plan,
        onSave: widget.onSaveTerms,
      ),
    );
    if (version == null || !mounted || widget.onSaveTerms != null) return;
    _keep(
      plan.copyWith(
        terms: [
          for (final other in plan.terms)
            if (!DateUtils.isSameDay(other.from, version.from)) other,
          version,
        ]..sort((a, b) => a.from.compareTo(b.from)),
      ),
    );
  }

  Future<void> _openRequest(IecWaitingRow row) async {
    final live = row.request;
    final decide = widget.onDecide;
    final outcome = await pushIecScreen<Object>(
      context,
      (_) => live != null
          // On the phone's data: the request itself, decided for real.
          ? IecRequestScreen(
              request: live,
              onDecide: decide == null
                  ? null
                  : (outcome, reply) => decide(live, outcome, reply),
            )
          : IecRequestScreen(
              request: IecInboxMockData.current.toApprove
                  .where((r) => r.sourceName == 'Shree Sai Dairy')
                  .elementAt(row.requestIndex),
            ),
    );
    if (outcome != null && mounted) setState(() => _waiting.remove(row));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final padding = MediaQuery.paddingOf(context);
    final source = _source;
    final words = IecPlanWords(l10n);
    final plan = _plan;
    // A pickup point that has ended is only read.
    final canChange = plan != null && plan.canChange;
    final pauseNow = plan?.pauseNow;
    final toCome = _toCome;
    // The page's own copy of a change made on sample data.
    final ownSchedule = widget.onSaveSchedule == null
        ? plan?.scheduleNow?.summary
        : null;
    final ownTerms = widget.onSaveTerms == null
        ? plan?.termsNow?.summary
        : null;
    const gap = SizedBox(height: 12);

    return Scaffold(
      key: const Key('iec-source-detail-screen'),
      backgroundColor: AppColors.backgroundColor,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          padding.top + 18,
          20,
          padding.bottom + 20,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: IecLayout.pageMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DashboardPageHeader(
                  title: source.name,
                  subtitle: source.activeSince == null
                      ? source.number
                      : l10n.activeSince(
                          source.number,
                          DateFormat(
                            'd MMM yyyy',
                            locale,
                          ).format(source.activeSince!),
                        ),
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                gap,
                // 1. Where it stands: active, and until when.
                AppDetailStatusBanner(
                  tone: _paused ? AppDetailTone.pending : AppDetailTone.done,
                  title: _paused ? l10n.statusPaused : l10n.active,
                  detailLabel: source.agreementTill == null
                      ? null
                      : l10n.agreementTillLabel,
                  detail: source.agreementTill == null
                      ? null
                      : DateFormat(
                          'd MMM yyyy',
                          locale,
                        ).format(source.agreementTill!),
                ),
                for (final pause in plan?.pauses ?? const <IecPause>[]) ...[
                  gap,
                  _pauseCard(
                    l10n,
                    words,
                    pause,
                    now: pause == pauseNow,
                    onChange: canChange ? () => _openPause(plan, pause) : null,
                  ),
                ],
                gap,
                // 2. This month's pickups, with the kind of source.
                AppDetailHero(
                  icon: Icons.local_shipping_outlined,
                  label: l10n.collectedIn(
                    DateFormat('MMMM', locale).format(source.month),
                  ),
                  // The weight leads where the phone has one.
                  value: [
                    if (source.collectedKg.trim().isNotEmpty)
                      source.collectedKg,
                    source.planned == 0
                        ? l10n.pickupsCount(source.collected)
                        : l10n.pickupsOf(source.collected, source.planned),
                  ].join(' · '),
                  chips: [
                    for (final (icon, label) in [
                      (Icons.event_repeat_outlined, source.category),
                      (Icons.recycling_rounded, source.materialMode),
                      (Icons.place_outlined, source.area),
                    ])
                      if (label.trim().isNotEmpty)
                        AppDetailChip(icon: icon, label: label),
                  ],
                ),
                gap,
                // 3. What is picked up, when and how it is paid.
                DetailSection(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _parted([
                      _field(l10n.materialSection, source.material),
                      _field(
                        l10n.scheduleSection,
                        IecPlanWords.easyTimes(ownSchedule ?? source.schedule),
                        planned: [
                          for (final version
                              in plan?.schedulesToCome ??
                                  const <IecScheduleVersion>[])
                            words.planned(
                              version.from,
                              IecPlanWords.easyTimes(version.summary),
                            ),
                        ],
                      ),
                      // Not on the IEC's phone until the server sends it.
                      _field(l10n.routeAndVehicle, source.route),
                      _field(
                        l10n.paymentSection,
                        // Without terms on the phone the link still has its
                        // place.
                        (ownTerms ?? source.payment).trim().isEmpty && canChange
                            ? l10n.noPayment
                            : ownTerms ?? source.payment,
                        planned: [
                          for (final version
                              in plan?.termsToCome ?? const <IecTermsVersion>[])
                            words.planned(version.from, version.summary),
                        ],
                        trailing: canChange
                            ? _link(
                                const Key('iec-edit-payment'),
                                l10n.edit,
                                () => _newTerms(plan),
                              )
                            : null,
                      ),
                    ]),
                  ),
                ),
                gap,
                // 4. Who to call.
                DetailSection(
                  child: Column(
                    children: [
                      _person(
                        l10n.personSection,
                        [
                          source.contactName,
                          source.contactRole,
                        ].where((part) => part.trim().isNotEmpty).join(' · '),
                        source.contactPhone,
                        () => PhoneDialer.call(context, source.contactPhone),
                      ),
                      const Divider(
                        height: 25,
                        thickness: 1,
                        color: AppColors.cool200,
                      ),
                      _person(
                        l10n.pickupSupervisor,
                        source.supervisorName,
                        source.supervisorPhone,
                        () => PhoneDialer.call(context, source.supervisorPhone),
                      ),
                    ],
                  ),
                ),
                gap,
                _list(
                  l10n.upcomingPickups,
                  [for (final row in toCome) _pickup(l10n, locale, row)],
                  _paused
                      ? [
                          l10n.noPickupsPaused,
                          if (pauseNow?.to case final to?
                              when plan!.knowsPickupDays)
                            if (plan.nextPickup(
                                  DateTime(to.year, to.month, to.day + 1),
                                )
                                case final next?)
                              '${l10n.pickupsStartAgain(words.day(next))}.',
                        ].join(' ')
                      : l10n.noPickupsPlanned,
                ),
                gap,
                _list(l10n.recentPickups, [
                  for (final row in _recent) _pickup(l10n, locale, row),
                ], l10n.noPickupsYet),
                gap,
                _list(
                  l10n.waitingForYou,
                  [
                    for (final row in _waiting)
                      InkWell(
                        onTap: () => _openRequest(row),
                        // A slim amber bar: the request waits for you.
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                width: 3,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  color: AppStatusColors.pending,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      row.request != null
                                          ? iecRequestKindTitle(
                                              l10n,
                                              row.request!.kind,
                                            )
                                          : row.requestIndex == 0
                                          ? l10n.requestScheduleChange
                                          : l10n.personSection,
                                      style: _strong,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      row.detail,
                                      // The request itself has all of it.
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                      style: _grey.copyWith(
                                        color: AppColors.neutral700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Center(
                                child: DashboardStatusChip(
                                  label: l10n.statusWaiting,
                                  icon: IecAssets.waiting,
                                  background: AppStatusColors.pendingSoft,
                                  foreground: AppStatusColors.pendingText,
                                ),
                              ),
                              const SizedBox(width: 8),
                              SvgPicture.asset(
                                IecAssets.listChevron,
                                width: 18,
                                height: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                  l10n.nothingWaiting,
                  separated: false,
                ),
                if (canChange) ...[
                  gap,
                  Row(
                    children: [
                      Expanded(
                        child: DashboardButton(
                          key: const Key('iec-change-schedule'),
                          label: l10n.changeSchedule,
                          variant: DashboardButtonVariant.outlined,
                          radius: 12,
                          onPressed: () => _changeSchedule(plan),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: pauseNow == null
                            ? DashboardButton(
                                key: const Key('iec-pause-pickups'),
                                label: l10n.kindPausePickups,
                                variant: DashboardButtonVariant.outlined,
                                radius: 12,
                                onPressed: () => _openPause(plan),
                              )
                            : DashboardButton(
                                key: const Key('iec-resume-pickups'),
                                label: l10n.resumePickups,
                                radius: 12,
                                onPressed: saving
                                    ? null
                                    : () => _resume(plan, pauseNow),
                              ),
                      ),
                    ],
                  ),
                ],
                // Nothing to call off while every pickup is paused.
                if (!_paused || toCome.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DashboardButton(
                    key: const Key('iec-cancel-for-source'),
                    label: l10n.cancelForSource,
                    icon: IecAssets.cancelPickup,
                    iconSize: 18,
                    variant: DashboardButtonVariant.outlinedDanger,
                    height: 50,
                    radius: 12,
                    textStyle: AppTextStyles.boldH7_16.copyWith(fontSize: 15),
                    // With nothing planned it says so instead of opening the
                    // form.
                    onPressed: toCome.isEmpty
                        ? () => ModuleToast.show(
                            context,
                            kind: ModuleToastKind.info,
                            title: l10n.noPickupsPlannedTitle,
                            message: l10n.noPickupsPlanned,
                          )
                        : _cancelPickup,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static final _label = AppTextStyles.mediumSH9_12.copyWith(
    color: AppColors.neutral500,
  );
  static final _grey = AppTextStyles.mediumSH9_12.copyWith(
    color: AppColors.neutral600,
  );
  static final _strong = AppTextStyles.semiboldH9_14.copyWith(
    color: AppColors.neutral950,
  );

  /// The blocks of a card, a line between each; a null one is left out.
  static List<Widget> _parted(List<Widget?> blocks) => [
    for (final (i, block) in blocks.nonNulls.indexed) ...[
      if (i > 0)
        const Divider(height: 25, thickness: 1, color: AppColors.cool200),
      block,
    ],
  ];

  Widget _link(Key key, String label, VoidCallback onTap) => InkWell(
    key: key,
    onTap: onTap,
    borderRadius: BorderRadius.circular(6),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          style: AppTextStyles.semiboldH9_14.copyWith(
            color: AppColors.linkGreen,
          ),
        ),
      ),
    ),
  );

  /// A pause under way or to come: its days, why, and the way to change it.
  Widget _pauseCard(
    IecLocalizations l10n,
    IecPlanWords words,
    IecPause pause, {
    required bool now,
    required VoidCallback? onChange,
  }) {
    final why = words.pauseReason(pause);
    final to = pause.to;
    return Container(
      key: Key(now ? 'iec-pause-now' : 'iec-pause-planned'),
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.warnBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warnBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  now ? l10n.statusPaused : l10n.pausePlanned,
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: AppColors.warnText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  !now
                      ? words.range(pause.from, to)
                      : to == null
                      ? l10n.sinceUntilResumed(words.day(pause.from))
                      : l10n.pausedTill(words.day(to)),
                  style: _strong,
                ),
                if (why.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(why, style: _grey.copyWith(color: AppColors.neutral700)),
                ],
              ],
            ),
          ),
          if (onChange != null) ...[
            const SizedBox(width: 8),
            _link(
              Key(now ? 'iec-change-pause-now' : 'iec-change-pause'),
              l10n.change,
              onChange,
            ),
          ],
        ],
      ),
    );
  }

  /// Label over value across the card, and what is planned after it;
  /// nothing when there is no value.
  Widget? _field(
    String label,
    String value, {
    Widget? trailing,
    List<String> planned = const [],
  }) => value.trim().isEmpty
      ? null
      : Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: _label),
                  const SizedBox(height: 3),
                  Text(value, style: _strong.copyWith(height: 20 / 14)),
                  for (final line in planned) IecPlannedLine(line),
                ],
              ),
            ),
            ?trailing,
          ],
        );

  Widget _person(
    String caption,
    String name,
    String phone,
    VoidCallback onCall,
  ) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(caption, style: _label),
            const SizedBox(height: 3),
            Text(name, style: _strong),
            if (phone.trim().isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                phone,
                style: AppTextStyles.regularB7_14.copyWith(
                  color: AppColors.neutral700,
                ),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(width: 8),
      DashboardButton(
        label: IecLocalizations.of(context).call,
        icon: IecAssets.call,
        height: 36,
        radius: 10,
        expand: false,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: AppTextStyles.boldH9_12,
        onPressed: onCall,
      ),
    ],
  );

  /// A titled card. Pickups are parted by a line above each; requests only
  /// by space.
  Widget _list(
    String title,
    List<Widget> rows,
    String empty, {
    bool separated = true,
  }) => DetailSection(
    title: title,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (rows.isEmpty)
          Text(
            empty,
            style: AppTextStyles.regularB7_14.copyWith(
              color: AppColors.neutral700,
            ),
          ),
        for (final (i, row) in rows.indexed) ...[
          if (i > 0)
            separated
                ? const Divider(
                    height: 21,
                    thickness: 1,
                    color: AppColors.cool200,
                  )
                : const SizedBox(height: 10),
          row,
        ],
      ],
    ),
  );

  Widget _pickup(IecLocalizations l10n, String locale, IecPickupRow row) {
    final (label, background, color, icon) = switch (row.state) {
      IecPickupState.scheduled => (
        l10n.stateScheduled,
        AppColors.mutedFill,
        AppColors.tagGreyDeep,
        null,
      ),
      IecPickupState.extra => (
        l10n.extraTag,
        AppColors.secondary100,
        AppColors.extraTagText,
        null,
      ),
      IecPickupState.collected => (
        l10n.stateCollected,
        AppColors.primary50,
        AppColors.primary500,
        IecAssets.activeStatus,
      ),
      IecPickupState.zeroKg => (
        l10n.stateZeroKg,
        AppColors.tagNeutral,
        AppColors.neutral700,
        null,
      ),
      IecPickupState.missed => (
        l10n.stateMissed,
        AppColors.red100,
        AppColors.red600,
        null,
      ),
      IecPickupState.skipped => (
        l10n.stateSkipped,
        AppColors.pendingLight,
        AppColors.pendingDeep,
        IecAssets.skippedPickup,
      ),
      IecPickupState.cancelled => (
        l10n.cancelledBySource,
        AppColors.red100,
        AppColors.red600,
        null,
      ),
      IecPickupState.calledOff => (
        l10n.stateCancelled,
        AppColors.mutedFill,
        AppColors.tagGreyDeep,
        null,
      ),
      IecPickupState.declined => (
        l10n.statusDeclined,
        AppColors.red100,
        AppColors.red600,
        null,
      ),
    };
    // A weight or time is bold; a reason is a quiet line.
    final reason =
        row.state == IecPickupState.skipped ||
        row.state == IecPickupState.zeroKg ||
        row.state == IecPickupState.missed ||
        row.state == IecPickupState.cancelled ||
        row.state == IecPickupState.calledOff ||
        row.state == IecPickupState.declined;
    // A slim bar in the status colour, as on the other status lists.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 3,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEE d MMM', locale).format(row.date),
                style: _strong,
              ),
              const SizedBox(height: 4),
              DashboardStatusChip(
                label: label,
                icon: icon,
                // The shared alert takes the chip's colour.
                iconColor: icon == IecAssets.skippedPickup ? color : null,
                background: background,
                foreground: color,
              ),
            ],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                row.detail,
                textAlign: TextAlign.end,
                style: reason
                    ? AppTextStyles.mediumSH9_12.copyWith(
                        color: AppColors.neutral700,
                      )
                    : AppTextStyles.boldH7_16.copyWith(
                        fontSize: 14,
                        color: AppColors.neutral950,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
