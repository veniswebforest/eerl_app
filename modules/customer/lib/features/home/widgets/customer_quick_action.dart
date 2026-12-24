import 'package:customer/core/customer_assets.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// One row of Home's quick actions: a tinted icon, the title with an optional
/// badge, one line saying what it does, and a chevron.
class CustomerQuickAction extends StatelessWidget {
  const CustomerQuickAction({
    super.key,
    required this.icon,
    required this.iconBackground,
    required this.title,
    required this.hint,
    required this.onTap,
    this.badge,
  });

  final String icon;
  final Color iconBackground;
  final String title;
  final String hint;
  final VoidCallback onTap;

  /// "3 waiting"; hidden when null.
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          DashboardIconBox(icon: icon, background: iconBackground),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The badge drops under a long title instead of pushing it.
                Wrap(
                  spacing: 8,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.semiboldH8_16.copyWith(
                        height: 22 / 16,
                        color: AppColors.neutral950,
                      ),
                    ),
                    if (badge != null) ...[
                      // Waiting is the app's one pending colour.
                      Container(
                        key: const Key('customer-requests-badge'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppStatusColors.pendingSoft,
                          borderRadius: BorderRadius.circular(48),
                        ),
                        child: Text(
                          badge!,
                          style: AppTextStyles.semiboldH10_12.copyWith(
                            color: AppStatusColors.pendingText,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  hint,
                  style: AppTextStyles.mediumSH8_14.copyWith(
                    color: AppColors.neutral700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SvgPicture.asset(CustomerAssets.chevron, width: 20, height: 20),
        ],
      ),
    );
  }
}
