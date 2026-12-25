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
import 'package:iec_executive/core/iec_coming_soon.dart';
import 'package:iec_executive/core/iec_navigation.dart';
import 'package:iec_executive/features/inbox/data/iec_inbox_mock_data.dart';
import 'package:iec_executive/features/request/view/iec_request_screen.dart';
import 'package:iec_executive/features/source/model/iec_source_detail.dart';
import 'package:iec_executive/features/source/view/iec_cancel_pickup_screen.dart';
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

  @override
  State<IecSourceDetailScreen> createState() => _IecSourceDetailScreenState();
}

class _IecSourceDetailScreenState extends State<IecSourceDetailScreen> {
  late final _upcoming = [...widget.source.upcoming];
  late final _recent = [...widget.source.recent];
  late final _waiting = [...widget.source.waiting];

  IecSourceDetail get _source => widget.source;

  Future<void> _cancelPickup() async {
    final cancelled = await pushIecScreen<IecPickupRow>(
      context,
      (_) => IecCancelPickupScreen(
        onSubmit: widget.onCancelPickup,
        source: IecSourceDetail(
          name: _source.name,
          number: _source.number,
          activeSince: _source.activeSince,
          area: _source.area,
          category: _source.category,
          materialMode: _source.materialMode,
          material: _source.material,
          schedule: _source.schedule,
          route: _source.route,
          agreementTill: _source.agreementTill,
          payment: _source.payment,
          contactName: _source.contactName,
          contactRole: _source.contactRole,
          contactPhone: _source.contactPhone,
          supervisorName: _source.supervisorName,
          supervisorPhone: _source.supervisorPhone,
          month: _source.month,
          collectedKg: _source.collectedKg,
          collected: _source.collected,
          planned: _source.planned,
          upcoming: _upcoming,
        ),
      ),
    );
    if (cancelled == null || !mounted) return;
    setState(() {
      _upcoming.remove(cancelled);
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
    // Changing the schedule, pausing and new payment terms have no frames yet.
    void comingSoon() => showIecComingSoon(context);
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
                  tone: source.paused
                      ? AppDetailTone.pending
                      : AppDetailTone.done,
                  title: source.paused ? l10n.statusPaused : l10n.active,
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
                      _field(l10n.scheduleSection, source.schedule),
                      // Not on the IEC's phone until the server sends it.
                      _field(l10n.routeAndVehicle, source.route),
                      _field(
                        l10n.paymentSection,
                        source.payment,
                        trailing: InkWell(
                          onTap: comingSoon,
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: Text(
                              l10n.edit,
                              style: AppTextStyles.semiboldH9_14.copyWith(
                                color: AppColors.linkGreen,
                              ),
                            ),
                          ),
                        ),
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
                _list(l10n.upcomingPickups, [
                  for (final row in _upcoming) _pickup(l10n, locale, row),
                ], l10n.noPickupsPlanned),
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
                                      row.requestIndex == 0
                                          ? l10n.requestScheduleChange
                                          : l10n.personSection,
                                      style: _strong,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      row.detail,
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
                gap,
                Row(
                  children: [
                    Expanded(
                      child: DashboardButton(
                        label: l10n.changeSchedule,
                        variant: DashboardButtonVariant.outlined,
                        radius: 12,
                        onPressed: comingSoon,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DashboardButton(
                        label: l10n.kindPausePickups,
                        variant: DashboardButtonVariant.outlined,
                        radius: 12,
                        onPressed: comingSoon,
                      ),
                    ),
                  ],
                ),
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
                  // With nothing planned it says so instead of opening the form.
                  onPressed: _upcoming.isEmpty
                      ? () => ModuleToast.show(
                          context,
                          kind: ModuleToastKind.info,
                          title: l10n.noPickupsPlannedTitle,
                          message: l10n.noPickupsPlanned,
                        )
                      : _cancelPickup,
                ),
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

  /// Label over value across the card; nothing when there is no value.
  Widget? _field(String label, String value, {Widget? trailing}) =>
      value.trim().isEmpty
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
    };
    // A weight or time is bold; a reason is a quiet line.
    final reason =
        row.state == IecPickupState.skipped ||
        row.state == IecPickupState.zeroKg ||
        row.state == IecPickupState.missed;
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
