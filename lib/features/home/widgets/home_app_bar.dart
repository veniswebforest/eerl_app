import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_dimensions.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/features/notifications/widgets/app_notification_bell.dart';
import 'home_assets.dart';

/// Top app bar for the home screen.
/// Shows welcome text, date/zone, calendar, and notification icons.
class HomeAppBar extends StatelessWidget {
  const HomeAppBar({
    super.key,
    this.onWalletTap,
    this.showWalletAction = true,
    this.centerCode,
  });

  final VoidCallback? onWalletTap;
  final bool showWalletAction;
  final String? centerCode;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final today = DateFormat('EEE, dd MMM', locale).format(DateTime.now());
    final normalizedCenterCode = centerCode?.trim();
    final dateAndCenter = normalizedCenterCode?.isNotEmpty == true
        ? '$today · $normalizedCenterCode'
        : today;

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppScreenHeaderMetrics.height,
      ),
      child: Row(
        children: [
          Builder(
            builder: (context) => InkWell(
              key: const Key('home-menu-button'),
              onTap: () => Scaffold.of(context).openDrawer(),
              borderRadius: BorderRadius.circular(8),
              child: SvgPicture.asset(HomeAssets.menu, width: 28, height: 28),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.welcomeBack,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.semiboldH6_20.copyWith(
                    color: AppColors.primary950,
                    // Within the header's 45, as AppScreenHeader's title.
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  dateAndCenter,
                  key: const Key('home-today-date'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: AppColors.neutral600,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          if (showWalletAction) ...[
            const SizedBox(width: 8),
            InkWell(
              onTap: onWalletTap,
              borderRadius: BorderRadius.circular(25),
              child: Container(
                width: 45,
                height: 45,
                decoration: const BoxDecoration(
                  color: AppColors.cool50,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: SvgPicture.asset(
                    HomeAssets.calendar,
                    width: 24,
                    height: 24,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(width: 8),
          const AppNotificationBell(
            key: Key('home-notification-button'),
            background: AppColors.cool50,
          ),
        ],
      ),
    );
  }
}
