import 'package:flutter/material.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

import 'dashboard_button.dart';
import 'dashboard_card.dart';

/// Connection state with the last sync time and the "Sync Now" action.
class DashboardSyncCard extends StatelessWidget {
  const DashboardSyncCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  /// SVG asset key.
  final String icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            DashboardIconBox(
              icon: icon,
              background: AppColors.primary50,
              radius: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.semiboldH8_16.copyWith(
                      color: AppColors.primary500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: AppTextStyles.mediumSH8_14.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: DashboardButton(
                key: const Key('dashboard-sync-button'),
                label: actionLabel,
                onPressed: onAction,
                height: 40,
                radius: 8,
                textStyle: AppTextStyles.boldH9_12,
                expand: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
