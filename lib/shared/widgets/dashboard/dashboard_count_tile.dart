import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

import 'dashboard_card.dart';

/// A Home's summary: its counts side by side in one row, all the same
/// height however many lines their labels take.
class DashboardCountRow extends StatelessWidget {
  const DashboardCountRow({super.key, required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, tile) in tiles.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: tile),
          ],
        ],
      ),
    );
  }
}

/// One count: icon, number and a short label, stacked so three or four fit
/// a row. The whole tile opens the list it counted.
class DashboardCountTile extends StatelessWidget {
  const DashboardCountTile({
    super.key,
    required this.icon,
    required this.background,
    required this.label,
    required this.value,
    required this.valueColor,
    this.iconColor,
    this.onTap,
  });

  /// SVG asset key.
  final String icon;
  final Color background;
  final String label;
  final String value;
  final Color valueColor;

  /// Draws [icon] in this colour; as drawn when null.
  final Color? iconColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
      radius: 14,
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgPicture.asset(
              icon,
              width: 18,
              height: 18,
              colorFilter: iconColor == null
                  ? null
                  : ColorFilter.mode(iconColor!, BlendMode.srcIn),
            ),
          ),
          const SizedBox(height: 4),
          // A weight is longer than a count: it shrinks, it is never cut.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: AppTextStyles.boldH6_20.copyWith(color: valueColor),
            ),
          ),
          const SizedBox(height: 2),
          // A short label sits in the middle of the room a longer one takes,
          // so the icons and figures of the row stay level.
          Expanded(
            child: Center(
              child: Text(
                label,
                maxLines: 3,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.mediumSH9_12.copyWith(
                  color: AppColors.neutral900,
                  height: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
