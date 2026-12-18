import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

class ProfileActionCard extends StatelessWidget {
  const ProfileActionCard({
    super.key,
    this.icon,
    this.iconData,
    this.arrowIcon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
    this.destructive = false,
  }) : assert((icon == null) != (iconData == null), 'Give one icon');

  /// An SVG, or [iconData].
  final String? icon;
  final IconData? iconData;
  final String? arrowIcon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  /// In place of the arrow, e.g. a switch.
  final Widget? trailing;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final accent = destructive ? AppColors.red600 : AppColors.primary500;
    return Material(
      color: AppColors.neutral50,
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      shadowColor: const Color(0x26000000),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: destructive ? AppColors.red50 : AppColors.primary50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: icon == null
                    ? Icon(iconData, size: 22, color: accent)
                    : SvgPicture.asset(icon!, width: 24, height: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.semiboldH8_16.copyWith(
                        color: destructive ? accent : AppColors.neutral950,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppTextStyles.mediumSH8_14.copyWith(
                        color: AppColors.neutral600,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else if (onTap != null && arrowIcon != null)
                SvgPicture.asset(arrowIcon!, width: 24, height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
