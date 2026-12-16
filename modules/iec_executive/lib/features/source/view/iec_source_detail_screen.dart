import 'package:eerl_app/core/utils/phone_dialer.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_page_header.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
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
  const IecSourceDetailScreen({super.key, required this.source});

  final IecSourceDetail source;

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
    final outcome = await pushIecScreen<Object>(
      context,
      (_) => IecRequestScreen(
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
    const gap = SizedBox(height: 16);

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DashboardPageHeader(
              title: source.name,
              subtitle: l10n.activeSince(
                source.number,
                DateFormat('d MMM yyyy', locale).format(source.activeSince),
              ),
              onBack: () => Navigator.of(context).maybePop(),
            ),
            gap,
            DashboardCard(
              radius: 12,
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
              // Active pickup point: a green strip, as its chip.
              accent: AppColors.primary500,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      DashboardStatusChip(
                        label: l10n.active,
                        icon: IecAssets.activeStatus,
                        background: AppColors.primary50,
                        foreground: AppColors.primary500,
                      ),
                      for (final tag in [source.category, source.materialMode])
                        DashboardStatusChip(
                          label: tag,
                          background: AppColors.tagNeutral,
                          foreground: AppColors.neutral700,
                        ),
                      DashboardStatusChip(
                        label: source.area,
                        background: AppColors.secondary100,
                        foreground: AppColors.areaBlue,
                      ),
                    ],
                  ),
                  _field(l10n.materialSection, source.material),
                  _field(l10n.scheduleSection, source.schedule),
                  _field(l10n.routeAndVehicle, source.route),
                  _field(
                    l10n.agreementTillLabel,
                    DateFormat(
                      'd MMM yyyy',
                      locale,
                    ).format(source.agreementTill),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: _field(l10n.paymentSection, source.payment),
                      ),
                      InkWell(
                        onTap: comingSoon,
                        child: Text(
                          l10n.edit,
                          style: AppTextStyles.semiboldH9_14.copyWith(
                            color: AppColors.linkGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            gap,
            DashboardCard(
              radius: 12,
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _person(
                    l10n.personSection,
                    '${source.contactName} · ${source.contactRole}',
                    source.contactPhone,
                    () => PhoneDialer.call(context, source.contactPhone),
                  ),
                  const SizedBox(height: 12),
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
              decoration: BoxDecoration(
                color: AppColors.primary50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.askedBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.collectedIn(
                      DateFormat('MMMM', locale).format(source.month),
                    ),
                    style: _grey.copyWith(color: AppColors.neutral700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    source.planned == 0
                        ? '${source.collectedKg} · '
                              '${l10n.pickupsCount(source.collected)}'
                        : '${source.collectedKg} · ${l10n.pickupsOf(source.collected, source.planned)}',
                    style: AppTextStyles.boldH6_20.copyWith(
                      fontSize: 18,
                      color: AppColors.neutral950,
                    ),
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
                              color: AppColors.amberDeep,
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
                                Text(row.detail, style: _grey),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Center(
                            child: DashboardStatusChip(
                              label: l10n.statusWaiting,
                              icon: IecAssets.waiting,
                              background: AppColors.amberLight,
                              foreground: AppColors.amberDeep,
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
                  ? () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.noPickupsPlanned)),
                    )
                  : _cancelPickup,
            ),
          ],
        ),
      ),
    );
  }

  static final _caption = AppTextStyles.mediumSH9_12.copyWith(
    color: AppColors.captionGrey,
  );
  static final _grey = AppTextStyles.mediumSH9_12.copyWith(
    color: AppColors.neutral600,
  );
  static final _strong = AppTextStyles.semiboldH9_14.copyWith(
    color: AppColors.neutral950,
  );

  Widget _field(String label, String value) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: _caption),
        Text(value, style: _strong),
      ],
    ),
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
            Text(caption, style: _caption),
            Text(name, style: _strong),
            const SizedBox(height: 2),
            Text(phone, style: _grey.copyWith(color: AppColors.neutral700)),
          ],
        ),
      ),
      DashboardButton(
        label: IecLocalizations.of(context).call,
        icon: IecAssets.call,
        height: 28,
        radius: 8,
        expand: false,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        textStyle: AppTextStyles.boldH9_12,
        onPressed: onCall,
      ),
    ],
  );

  /// A titled card. Pickups are parted by a line above each; requests only
  /// by space.
  /// A titled card. Pickups are parted by a line above each; requests only
  /// by space.
  Widget _list(
    String title,
    List<Widget> rows,
    String empty, {
    bool separated = true,
  }) => DashboardCard(
    radius: 12,
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: AppTextStyles.semiboldH8_16.copyWith(
            color: AppColors.neutral600,
          ),
        ),
        if (!separated || rows.isEmpty) const SizedBox(height: 8),
        if (rows.isEmpty) ...[
          if (separated) const Divider(height: 1, color: AppColors.tagNeutral),
          if (separated) const SizedBox(height: 10),
          Text(
            empty,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.neutral700,
            ),
          ),
        ],
        for (final (i, row) in rows.indexed)
          if (separated)
            Container(
              padding: EdgeInsets.only(
                top: 10,
                bottom: i == rows.length - 1 ? 0 : 10,
              ),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.tagNeutral)),
              ),
              child: row,
            )
          else ...[
            if (i > 0) const SizedBox(height: 8),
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
