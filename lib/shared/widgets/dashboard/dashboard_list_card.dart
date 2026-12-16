import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

import 'dashboard_card.dart';

/// A tappable list card: a title row (title, status chip, chevron) over a
/// name, a detail line and a footer line.
class DashboardListCard extends StatelessWidget {
  const DashboardListCard({
    super.key,
    required this.title,
    required this.status,
    required this.chevron,
    required this.name,
    required this.detail,
    required this.footer,
    required this.onTap,
    this.accent,
  });

  /// The status colour, as a strip down the left edge.
  final Color? accent;

  final String title;

  /// Usually a [DashboardStatusChip].
  final Widget status;

  /// SVG asset key of the 18px chevron.
  final String chevron;
  final String name;
  final String detail;
  final String footer;
  final VoidCallback onTap;

  // Figma sizes (15 and 13 px) sit between the project's text styles.
  static const _line = 1.366;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      radius: 12,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      accent: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.semiboldH9_14.copyWith(
                    fontSize: 15,
                    height: _line,
                    color: AppColors.neutral950,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              status,
              const SizedBox(width: 8),
              SvgPicture.asset(chevron, width: 18, height: 18),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: AppTextStyles.mediumSH9_12.copyWith(
              fontSize: 13,
              height: _line,
              color: AppColors.neutral900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            detail,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.neutral600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            footer,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.captionGrey,
            ),
          ),
        ],
      ),
    );
  }
}
