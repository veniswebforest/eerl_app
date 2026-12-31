import 'package:eerl_app/shared/widgets/app_pull_to_refresh.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/role_switcher/widgets/active_role_switch_card.dart';
import 'package:eerl_app/shared/widgets/app_online_status_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_action_grid.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_count_tile.dart';
import 'package:customer/core/widgets/customer_info_note.dart';
import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/customer_layout.dart';
import 'package:customer/core/widgets/customer_period_chips.dart';
import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/features/home/widgets/customer_collection_card.dart';
import 'package:customer/features/home/widgets/customer_milestone_card.dart';
import 'package:customer/features/home/widgets/customer_next_pickup_card.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_unread_bell.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

/// CS-M01 Home. The working day and the new user's first day are the same
/// screen with different [data].
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({
    super.key,
    required this.data,
    required this.onOpenNotifications,
    required this.onOpenProfile,
    required this.onOpenCollection,
    required this.onShareMilestone,
    required this.onOpenPickups,
    required this.onOpenNextPickup,
    required this.onExtraPickup,
    required this.onChangeSchedule,
    required this.onPause,
    required this.onOpenRequests,
    required this.onRecommend,
    this.onOpenPastPickups,
    this.pendingCount = 0,
    this.onSync,
    this.onRefresh,
    required this.onComplaint,
  });

  final CustomerHomeData data;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenProfile;

  /// Opens My collection on the period picked on Home.
  final ValueChanged<CustomerPeriod> onOpenCollection;
  final VoidCallback onShareMilestone;
  final VoidCallback onOpenPickups;

  /// The Next pickup card: opens that pickup.
  final VoidCallback onOpenNextPickup;
  final VoidCallback onExtraPickup;
  final VoidCallback onChangeSchedule;
  final VoidCallback onPause;
  final VoidCallback onOpenRequests;
  final VoidCallback onRecommend;

  /// Opens My pickups on Past; [onOpenPickups] when left out.
  final VoidCallback? onOpenPastPickups;

  /// What waits in the outbox, for the online card; Sync Now sends it.
  final int pendingCount;
  final Future<void> Function()? onSync;

  /// Pull down on Home: send what waits, then download (`/bootstrap`).
  final Future<void> Function()? onRefresh;
  final VoidCallback onComplaint;

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  var _period = CustomerPeriod.month;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final data = widget.data;
    final locale = Localizations.localeOf(context).toString();
    final subtitle = [
      DateFormat('EEE d MMM', locale).format(data.today),
      ?data.scheduleDays,
      ?data.area,
    ].where((part) => part.isNotEmpty).join(' · ');
    final milestone = data.milestone;
    // The summary counts what the two tabs of My pickups list.
    final today = DateUtils.dateOnly(data.today);
    final upcoming = data.pickups
        .where((p) => p.state.isUpcoming && !p.date.isBefore(today))
        .length;
    final past = data.pickups.length - upcoming;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: AppColors.backgroundColor,
        child: Stack(
          // The whole screen, also when the page is shorter than it (a tall
          // phone, a tablet): the wash stays at the foot of the screen and
          // no bare block is left under the page.
          fit: StackFit.expand,
          children: [
            // The soft green wash at the foot of the screen, behind the page.
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 140,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      AppColors.headerGradientMiddle,
                      AppColors.backgroundColor,
                    ],
                  ),
                ),
              ),
            ),
            AppPullToRefresh(
              onRefresh: widget.onRefresh,
              child: SingleChildScrollView(
                key: const PageStorageKey<String>('customer-home-scroll'),
                child: Column(
                  children: [
                    DashboardHeaderPanel(
                      child: _centered(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Header(
                              title: data.pickupPointName,
                              subtitle: subtitle,
                              unread: data.hasUnreadNotifications,
                              onBell: widget.onOpenNotifications,
                              onProfile: widget.onOpenProfile,
                            ),
                            const SizedBox(height: 16),
                            // Only when the login holds more than one role.
                            const ActiveRoleSwitchCard(
                              role: DashboardUserRole.source,
                            ),
                            // The same online card, words and Sync Now rule
                            // as every role.
                            AppOnlineStatusCard(
                              pendingCount: widget.pendingCount,
                              onSyncNow: widget.onSync,
                              syncKey: const Key('customer-home-sync-now'),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.summaryTitle,
                              style: AppTextStyles.semiboldH7_18.copyWith(
                                color: AppColors.neutral950,
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Each count opens the list it counted.
                            DashboardCountRow(
                              tiles: [
                                DashboardCountTile(
                                  key: const Key('customer-tile-upcoming'),
                                  icon: CustomerAssets.calendar,
                                  iconColor: AppColors.secondary500,
                                  background: AppColors.secondary100,
                                  label: l10n.summaryUpcoming,
                                  value: '$upcoming',
                                  valueColor: AppColors.secondary500,
                                  onTap: widget.onOpenPickups,
                                ),
                                DashboardCountTile(
                                  key: const Key('customer-tile-past'),
                                  icon: CustomerAssets.truck,
                                  iconColor: AppColors.primary600,
                                  background: AppColors.primary100,
                                  label: l10n.summaryPast,
                                  value: '$past',
                                  valueColor: AppColors.primary600,
                                  onTap:
                                      widget.onOpenPastPickups ??
                                      widget.onOpenPickups,
                                ),
                                DashboardCountTile(
                                  key: const Key('customer-tile-waiting'),
                                  icon: SharedIcons.clockLarge,
                                  iconColor: AppStatusColors.pendingText,
                                  background: AppStatusColors.pendingSoft,
                                  label: l10n.summaryWaiting,
                                  value: '${data.waitingRequests}',
                                  valueColor: AppStatusColors.pendingText,
                                  onTap: widget.onOpenRequests,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.myCollection,
                              style: AppTextStyles.semiboldH7_18.copyWith(
                                color: AppColors.neutral950,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomerPeriodChips(
                                    periods: const [
                                      CustomerPeriod.today,
                                      CustomerPeriod.week,
                                      CustomerPeriod.month,
                                      CustomerPeriod.year,
                                    ],
                                    selected: _period,
                                    onSelected: (period) =>
                                        setState(() => _period = period),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _Link(
                                  key: const Key('customer-see-details'),
                                  label: l10n.seeDetails,
                                  style: AppTextStyles.semiboldH10_12,
                                  onTap: () => widget.onOpenCollection(_period),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            CustomerCollectionCard(
                              collection: data.collection(_period),
                              onTap: () => widget.onOpenCollection(_period),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        4,
                        20,
                        MediaQuery.paddingOf(context).bottom + 32,
                      ),
                      child: _centered(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (milestone != null) ...[
                              CustomerMilestoneCard(
                                milestone: milestone,
                                onShare: widget.onShareMilestone,
                              ),
                              const SizedBox(height: 16),
                            ],
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.nextPickup,
                                    style: AppTextStyles.semiboldH7_18.copyWith(
                                      color: AppColors.neutral950,
                                    ),
                                  ),
                                ),
                                _Link(
                                  key: const Key('customer-all-pickups'),
                                  label: l10n.allPickups,
                                  style: AppTextStyles.boldH7_16,
                                  onTap: widget.onOpenPickups,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            CustomerNextPickupCard(
                              pickup: data.nextPickup,
                              lastPickup: data.lastPickup,
                              today: data.today,
                              onTap: widget.onOpenNextPickup,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.quickActions,
                              style: AppTextStyles.semiboldH7_18.copyWith(
                                color: AppColors.neutral950,
                              ),
                            ),
                            const SizedBox(height: 10),
                            // The modules as a compact icon grid: three to a
                            // row on a phone, all six in one row on a tablet.
                            LayoutBuilder(
                              builder: (context, box) => DashboardActionGrid(
                                columns: box.maxWidth >= 560 ? 6 : 3,
                                items: [
                                  if (widget.data.extraAllowed)
                                    DashboardActionItem(
                                      key: const Key(
                                        'customer-action-extra-pickup',
                                      ),
                                      label: l10n.extraPickup,
                                      icon: CustomerAssets.extraPickup,
                                      color: AppColors.secondary500,
                                      onTap: widget.onExtraPickup,
                                    ),
                                  DashboardActionItem(
                                    key: const Key('customer-action-schedule'),
                                    label: l10n.changeScheduleTitle,
                                    icon: CustomerAssets.schedule,
                                    color: AppColors.purple,
                                    onTap: widget.onChangeSchedule,
                                  ),
                                  DashboardActionItem(
                                    key: const Key('customer-action-pause'),
                                    label: l10n.pausePickups,
                                    icon: CustomerAssets.pause,
                                    color: AppColors.orange,
                                    onTap: widget.onPause,
                                  ),
                                  DashboardActionItem(
                                    key: const Key('customer-action-requests'),
                                    label: l10n.myRequests,
                                    icon: SharedIcons.clockLarge,
                                    color: AppStatusColors.pendingText,
                                    badge: data.waitingRequests,
                                    onTap: widget.onOpenRequests,
                                  ),
                                  DashboardActionItem(
                                    key: const Key('customer-action-recommend'),
                                    label: l10n.recommendBusiness,
                                    icon: CustomerAssets.requests,
                                    color: AppColors.primary600,
                                    onTap: widget.onRecommend,
                                  ),
                                  DashboardActionItem(
                                    key: const Key('customer-action-complaint'),
                                    label: l10n.complaint,
                                    icon: CustomerAssets.complaint,
                                    color: AppColors.red600,
                                    onTap: widget.onComplaint,
                                  ),
                                ],
                              ),
                            ),
                            if (!widget.data.extraAllowed) ...[
                              const SizedBox(height: 10),
                              CustomerInfoNote(
                                key: const Key('customer-extra-call'),
                                text: l10n.extraCallSupervisor,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // The status bar keeps its own strip: the page scrolls under it
            // instead of through the clock and the battery.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MediaQuery.paddingOf(context).top,
              child: const IgnorePointer(
                child: ColoredBox(
                  key: Key('customer-home-status-strip'),
                  color: AppColors.headerGradientTop,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _centered(Widget child) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: CustomerLayout.pageMaxWidth),
      child: child,
    ),
  );
}

/// The pickup point's name with the day, the schedule and the area under it;
/// the bell and the profile button on the right.
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.unread,
    required this.onBell,
    required this.onProfile,
  });

  final String title;
  final String subtitle;
  final bool unread;
  final VoidCallback onBell;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                // A long name wraps to two lines before it is cut.
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.semiboldH6_20.copyWith(
                  color: AppColors.primary950,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.mediumSH9_12.copyWith(
                  color: AppColors.neutral600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Semantics(
          button: true,
          label: l10n.notifications,
          child: InkWell(
            key: const Key('customer-home-bell'),
            onTap: onBell,
            customBorder: const CircleBorder(),
            child: AppUnreadBell(background: AppColors.cool50, unread: unread),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: l10n.profile,
          child: Material(
            color: AppColors.cool50,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const Key('customer-home-profile'),
              onTap: onProfile,
              child: SizedBox.square(
                dimension: 45,
                child: Center(
                  child: SvgPicture.asset(
                    CustomerAssets.profile,
                    width: 28,
                    height: 28,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A green text link ("See details", "All pickups") with a 44 px tap area.
class _Link extends StatelessWidget {
  const _Link({
    super.key,
    required this.label,
    required this.style,
    required this.onTap,
  });

  final String label;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: style.copyWith(color: AppColors.primary500),
          ),
        ),
      ),
    );
  }
}
