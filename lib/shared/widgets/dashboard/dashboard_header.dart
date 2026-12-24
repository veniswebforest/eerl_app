import 'package:eerl_app/shared/widgets/app_unread_bell.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

/// Mint gradient panel with rounded bottom corners behind a dashboard's top
/// content. It runs under the status bar.
class DashboardHeaderPanel extends StatelessWidget {
  const DashboardHeaderPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 18,
        20,
        20,
      ),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.headerGradientTop,
            AppColors.headerGradientMiddle,
            AppColors.cool50,
          ],
          stops: [0, .138, 1],
        ),
      ),
      child: child,
    );
  }
}

/// Dashboard app bar: menu, title with subtitle, notification bell.
class DashboardAppBar extends StatelessWidget {
  const DashboardAppBar({
    super.key,
    this.menuIcon,
    this.menuLabel,
    this.onMenuTap,
    required this.title,
    required this.subtitle,
    this.notificationIcon,
    this.notificationUnread,
    required this.notificationLabel,
    required this.onNotificationTap,
  });

  /// SVG asset keys; the bell asset carries its own unread dot.
  final String? menuIcon;
  final String? notificationIcon;

  /// Given in place of [notificationIcon]: draws the shared bell, with the
  /// red dot when true.
  final bool? notificationUnread;
  final String? menuLabel;
  final String notificationLabel;
  final String title;
  final String subtitle;
  final VoidCallback? onMenuTap;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // A role with no drawer (the Customer) leaves the menu out.
        if (menuIcon != null) ...[
          Semantics(
            button: true,
            label: menuLabel,
            child: InkWell(
              key: const Key('dashboard-menu-button'),
              onTap: onMenuTap,
              borderRadius: BorderRadius.circular(8),
              child: SvgPicture.asset(menuIcon!, width: 28, height: 28),
            ),
          ),
          const SizedBox(width: 16),
        ],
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
          label: notificationLabel,
          child: InkWell(
            key: const Key('dashboard-notification-button'),
            onTap: onNotificationTap,
            customBorder: const CircleBorder(),
            // The shared bell has no background or dot of its own.
            child:
                notificationUnread != null ||
                    notificationIcon == SharedIcons.notificationUnread
                ? AppUnreadBell(
                    background: AppColors.cool50,
                    unread: notificationUnread ?? true,
                  )
                : SvgPicture.asset(notificationIcon!, width: 45, height: 45),
          ),
        ),
      ],
    );
  }
}
