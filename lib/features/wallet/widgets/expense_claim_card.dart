import 'package:flutter/material.dart';
import 'package:eerl_app/shared/widgets/status_accent.dart';

import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'wallet_assets.dart';

enum ExpenseClaimStatus { pending, verified, flagged }

class ExpenseClaimCard extends StatelessWidget {
  const ExpenseClaimCard({
    super.key,
    required this.title,
    required this.date,
    required this.amount,
    required this.statusLabel,
    required this.status,
    required this.onTap,
  });

  final String title;
  final String date;
  final String amount;
  final String statusLabel;
  final ExpenseClaimStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = _statusStyle(status);
    return StatusAccent(
      // Pending amber, verified green, flagged red: as its chip.
      color: status == ExpenseClaimStatus.pending
          ? AppStatusColors.pending
          : style.foreground,
      radius: 12,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [HomeStyles.cardShadow],
            ),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.semiboldH8_16.copyWith(
                          color: AppColors.neutral950,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        date,
                        style: AppTextStyles.mediumSH8_14.copyWith(
                          color: AppColors.neutral800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            amount,
                            style: AppTextStyles.semiboldH8_16.copyWith(
                              color: style.foreground,
                            ),
                          ),
                          Container(
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.sizeOf(context).width - 104,
                            ),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: style.background,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SvgPicture.asset(
                                  style.icon,
                                  width: 20,
                                  height: 20,
                                  colorFilter:
                                      status == ExpenseClaimStatus.pending
                                      ? const ColorFilter.mode(
                                          AppStatusColors.pendingText,
                                          BlendMode.srcIn,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    statusLabel,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.semiboldH10_12
                                        .copyWith(color: style.foreground),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: SvgPicture.asset(
                    WalletAssets.openDetails,
                    width: 24,
                    height: 24,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _ExpenseStatusStyle _statusStyle(ExpenseClaimStatus status) {
    return switch (status) {
      ExpenseClaimStatus.pending => const _ExpenseStatusStyle(
        icon: WalletAssets.statusPending,
        foreground: AppStatusColors.pendingText,
        background: AppStatusColors.pendingSoft,
      ),
      ExpenseClaimStatus.verified => const _ExpenseStatusStyle(
        icon: WalletAssets.statusVerified,
        foreground: AppColors.primary500,
        background: AppColors.primary100,
      ),
      ExpenseClaimStatus.flagged => const _ExpenseStatusStyle(
        icon: WalletAssets.statusFlagged,
        foreground: AppColors.red600,
        background: AppColors.red50,
      ),
    };
  }
}

class _ExpenseStatusStyle {
  const _ExpenseStatusStyle({
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final String icon;
  final Color foreground;
  final Color background;
}
