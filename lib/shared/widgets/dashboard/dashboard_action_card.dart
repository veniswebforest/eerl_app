import 'package:flutter/material.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

import 'dashboard_button.dart';
import 'dashboard_card.dart';

/// One button of a [DashboardActionCard].
class DashboardAction {
  const DashboardAction({
    required this.key,
    required this.label,
    required this.onPressed,
    this.variant = DashboardButtonVariant.filled,
  });

  final Key key;
  final String label;
  final VoidCallback onPressed;
  final DashboardButtonVariant variant;
}

/// "Quick actions" card: icon and title, a line of description, then one
/// large button or two side by side.
class DashboardActionCard extends StatelessWidget {
  const DashboardActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.actions,
    this.iconBackground = AppColors.secondary100,
    this.compact = false,
  }) : assert(actions.length > 0);

  /// One row: icon, title and description, and the button beside them
  /// (single action only).
  final bool compact;

  /// SVG asset key.
  final String icon;
  final Color iconBackground;
  final String title;
  final String description;
  final List<DashboardAction> actions;

  @override
  Widget build(BuildContext context) {
    final single = actions.length == 1;
    if (compact && single) {
      final action = actions.first;
      return DashboardCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            DashboardIconBox(icon: icon, background: iconBackground),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.semiboldH8_16.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mediumSH9_12.copyWith(
                      color: AppColors.neutral700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 156),
              child: DashboardButton(
                key: action.key,
                label: action.label,
                onPressed: action.onPressed,
                variant: action.variant,
                height: 44,
                radius: 10,
              ),
            ),
          ],
        ),
      );
    }
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              DashboardIconBox(icon: icon, background: iconBackground),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.semiboldH7_18.copyWith(
                    color: AppColors.neutral950,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: AppTextStyles.mediumSH8_14.copyWith(
              color: AppColors.neutral700,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: DashboardButton(
                    key: actions[i].key,
                    label: actions[i].label,
                    onPressed: actions[i].onPressed,
                    variant: actions[i].variant,
                    height: single ? 52 : 44,
                    radius: single ? 14 : 10,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
