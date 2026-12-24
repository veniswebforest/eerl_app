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

/// Home's "Milestone reached" card: the trophy between two soft amber glows,
/// the thank-you line and Share.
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
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    SvgPicture.asset(
                      CustomerAssets.trophy,
                      width: 81,
                      height: 83,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.milestoneReached,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.semiboldH7_18.copyWith(
                        color: AppColors.neutral950,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.milestoneThanks(milestone.reached),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.mediumSH8_14.copyWith(
                        color: AppColors.neutral700,
                      ),
                    ),
                    const SizedBox(height: 8),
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
      ),
    );
  }
}
