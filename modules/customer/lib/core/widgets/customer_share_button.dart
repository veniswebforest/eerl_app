import 'package:customer/core/customer_assets.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The amber "Share" pill of a milestone. [large] is the Home card's (16 px
/// icon, 14 px text); otherwise My collection's (14 px icon, 12 px text).
class CustomerMilestoneShareButton extends StatelessWidget {
  const CustomerMilestoneShareButton({
    super.key,
    required this.onTap,
    this.large = false,
  });

  final VoidCallback onTap;
  final bool large;

  /// The milestone pill's own amber outline.
  static const _border = Color(0xFFE0A200);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.neutral50,
      shape: const StadiumBorder(side: BorderSide(color: _border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: large ? 14 : 12,
            vertical: 6,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                CustomerAssets.share,
                width: large ? 16 : 14,
                height: large ? 16 : 14,
              ),
              const SizedBox(width: 6),
              Text(
                CustomerLocalizations.of(context).share,
                style:
                    (large ? AppTextStyles.boldH8_14 : AppTextStyles.boldH9_12)
                        .copyWith(color: AppColors.amberDeep),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The green outlined "Share" button in My collection's header.
class CustomerShareButton extends StatelessWidget {
  const CustomerShareButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.neutral50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.primary500),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                CustomerAssets.share,
                width: 16,
                height: 16,
                colorFilter: SharedIcons.tint(AppColors.primary500),
              ),
              const SizedBox(width: 6),
              Text(
                CustomerLocalizations.of(context).share,
                style: AppTextStyles.boldH9_12.copyWith(
                  color: AppColors.primary500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
