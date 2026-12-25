import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/widgets/customer_share_button.dart';
import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Home's "Milestone reached" card, one compact row: the trophy, the
/// thank-you line and Share, on a soft amber glow.
class CustomerMilestoneCard extends StatelessWidget {
  const CustomerMilestoneCard({
    super.key,
    required this.milestone,
    required this.onShare,
  });

  final CustomerMilestone milestone;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final glow = AppStatusColors.pending.withValues(alpha: .22);
    final clear = AppStatusColors.pending.withValues(alpha: 0);
    return DecoratedBox(
      key: const Key('customer-milestone-card'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: dashboardCardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: DecoratedBox(
          decoration: const BoxDecoration(color: AppColors.neutral50),
          // The design's two blurred amber ellipses, one off each side edge.
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [glow, clear, clear, glow],
                stops: const [0, .42, .58, 1],
              ),
            ),
            // One compact row: the trophy, the words, then Share.
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  SvgPicture.asset(
                    CustomerAssets.trophy,
                    width: 44,
                    height: 45,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.milestoneReached,
                          style: AppTextStyles.semiboldH8_16.copyWith(
                            color: AppColors.neutral950,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.milestoneThanks(milestone.reached),
                          style: AppTextStyles.mediumSH9_12.copyWith(
                            color: AppColors.neutral700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  CustomerMilestoneShareButton(
                    key: const Key('customer-home-share-milestone'),
                    large: true,
                    onTap: onShare,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
