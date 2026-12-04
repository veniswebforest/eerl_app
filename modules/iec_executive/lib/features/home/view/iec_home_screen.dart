import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/features/home/widgets/home_assets.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_contact_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_header.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_sync_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_coming_soon.dart';
import 'package:iec_executive/features/dashboard/model/iec_tab.dart';
import 'package:iec_executive/features/home/model/iec_home_data.dart';
import 'package:iec_executive/features/home/widgets/iec_quick_actions.dart';
import 'package:iec_executive/features/home/widgets/iec_todays_summary.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

/// IEC-M01 Home. The working day and the first day are the same screen with
/// different [data].
class IecHomeScreen extends StatelessWidget {
  const IecHomeScreen({super.key, required this.data, required this.onOpenTab});

  final IecHomeData data;
  final ValueChanged<IecTab> onOpenTab;

  /// Keeps the cards readable on tablets and in landscape.
  static const _maxContentWidth = 560.0;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final date = DateFormat('EEE d MMM yyyy', locale).format(data.today);
    final head = data.collectionHead;
    void comingSoon() => showIecComingSoon(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: AppColors.backgroundColor,
        child: SingleChildScrollView(
          key: const PageStorageKey<String>('iec-home-scroll'),
          // The bar floats over the page; its height arrives as padding.
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + 32,
          ),
          child: Column(
            children: [
              DashboardHeaderPanel(
                child: _centered(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DashboardAppBar(
                        menuIcon: HomeAssets.menu,
                        menuLabel: l10n.openMenu,
                        onMenuTap: comingSoon,
                        title: l10n.welcomeBack,
                        subtitle: '$date · ${data.areas.join(', ')}',
                        notificationIcon: data.hasUnreadNotifications
                            ? IecAssets.notificationUnread
                            : IecAssets.notification,
                        notificationLabel: l10n.notifications,
                        onNotificationTap: comingSoon,
                      ),
                      const SizedBox(height: 24),
                      DashboardSyncCard(
                        icon: IecAssets.online,
                        title: l10n.onlineStatus,
                        subtitle: data.minutesSinceSync == 0
                            ? l10n.lastSyncedJustNow
                            : l10n.lastSyncedMinutes(data.minutesSinceSync),
                        actionLabel: l10n.syncNow,
                        onAction: comingSoon,
                      ),
                      const SizedBox(height: 24),
                      IecTodaysSummary(data: data, onOpenTab: onOpenTab),
                      if (head != null) ...[
                        const SizedBox(height: 24),
                        DashboardContactCard(
                          caption: l10n.collectionHead,
                          name: head.name,
                          phone: head.phone,
                          callIcon: IecAssets.call,
                          callLabel: l10n.call,
                          onCall: comingSoon,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: _centered(IecQuickActions(data: data)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _centered(Widget child) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxContentWidth),
      child: child,
    ),
  );
}
