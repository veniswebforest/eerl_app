import 'package:flutter/material.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';

/// Header of a pushed role screen: green square back button, title and a
/// subtitle of up to two lines.
class DashboardPageHeader extends StatelessWidget {
  const DashboardPageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onBack,
    this.largeSubtitle = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback onBack;

  /// 14px subtitle (list screens) rather than 12px (detail screens).
  final bool largeSubtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppSquareBackButton(onTap: onBack),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.semiboldH6_20.copyWith(
                  color: AppColors.neutral950,
                ),
              ),
              SizedBox(height: largeSubtitle ? 4 : 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style:
                    (largeSubtitle
                            ? AppTextStyles.mediumSH8_14
                            : AppTextStyles.mediumSH9_12)
                        .copyWith(color: AppColors.neutral600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
