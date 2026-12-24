import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/customer_layout.dart';
import 'package:customer/core/widgets/customer_period_chips.dart';
import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/features/home/widgets/customer_collection_card.dart';
import 'package:customer/features/home/widgets/customer_milestone_card.dart';
import 'package:customer/features/home/widgets/customer_next_pickup_card.dart';
import 'package:customer/features/home/widgets/customer_quick_action.dart';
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: AppColors.backgroundColor,
        child: Stack(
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
            SingleChildScrollView(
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
                          const SizedBox(height: 24),
                          Text(
                            l10n.myCollection,
                            style: AppTextStyles.semiboldH7_18.copyWith(
                              color: AppColors.neutral950,
                            ),
                          ),
                          const SizedBox(height: 16),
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
                          const SizedBox(height: 16),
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
                            const SizedBox(height: 24),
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
                          const SizedBox(height: 16),
                          CustomerNextPickupCard(
                            pickup: data.nextPickup,
                            lastPickup: data.lastPickup,
                            today: data.today,
                            onTap: widget.onOpenNextPickup,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            l10n.quickActions,
                            style: AppTextStyles.semiboldH7_18.copyWith(
                              color: AppColors.neutral950,
                            ),
                          ),
                          const SizedBox(height: 16),
                          CustomerQuickAction(
                            key: const Key('customer-action-extra-pickup'),
                            icon: CustomerAssets.extraPickup,
                            iconBackground: AppColors.secondary100,
                            title: l10n.extraPickup,
                            hint: l10n.extraPickupHint,
                            onTap: widget.onExtraPickup,
                          ),
                          const SizedBox(height: 16),
                          // Change schedule and Pause pickups each have
                          // their own row, so either is one tap from Home.
                          CustomerQuickAction(
                            key: const Key('customer-action-schedule'),
                            icon: CustomerAssets.schedule,
                            iconBackground: AppColors.purpleLight,
                            title: l10n.changeScheduleTitle,
                            hint: l10n.changeScheduleBody,
                            onTap: widget.onChangeSchedule,
                          ),
                          const SizedBox(height: 16),
                          CustomerQuickAction(
                            key: const Key('customer-action-pause'),
                            icon: CustomerAssets.pause,
                            iconBackground: AppColors.orangeLight,
                            title: l10n.pausePickups,
                            hint: l10n.pausePickupsBody,
                            onTap: widget.onPause,
                          ),
                          const SizedBox(height: 16),
                          CustomerQuickAction(
                            key: const Key('customer-action-requests'),
                            icon: CustomerAssets.requests,
                            iconBackground: AppColors.primary50,
                            title: l10n.myRequests,
                            hint: l10n.myRequestsHint,
                            badge: data.waitingRequests > 0
                                ? l10n.waitingCount(data.waitingRequests)
                                : null,
                            onTap: widget.onOpenRequests,
                          ),
                          const SizedBox(height: 16),
                          CustomerQuickAction(
                            key: const Key('customer-action-recommend'),
                            icon: CustomerAssets.requests,
                            iconBackground: AppColors.primary50,
                            title: l10n.recommendBusiness,
                            hint: l10n.recommendBusinessHint,
                            onTap: widget.onRecommend,
                          ),
                          const SizedBox(height: 16),
                          CustomerQuickAction(
                            key: const Key('customer-action-complaint'),
                            icon: CustomerAssets.complaint,
                            iconBackground: AppColors.red100,
                            title: l10n.complaint,
                            hint: l10n.complaintHint,
                            onTap: widget.onComplaint,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.semiboldH6_20.copyWith(
                  color: AppColors.primary950,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 1,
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
