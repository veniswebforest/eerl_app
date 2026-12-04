import 'package:flutter/material.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

import 'dashboard_card.dart';

/// Figures of one tile in a dashboard summary.
class DashboardSummaryItem {
  const DashboardSummaryItem({
    required this.key,
    required this.icon,
    required this.iconBackground,
    required this.label,
    required this.value,
    required this.valueColor,
    required this.onTap,
  });

  final Key key;

  /// SVG asset key.
  final String icon;
  final Color iconBackground;
  final String label;
  final String value;
  final Color valueColor;
  final VoidCallback onTap;
}

/// Two tiles per row; tiles of one row share the taller height.
class DashboardSummaryGrid extends StatelessWidget {
  const DashboardSummaryGrid({super.key, required this.items});

  final List<DashboardSummaryItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < items.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 8),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _SummaryTile(items[i])),
                const SizedBox(width: 8),
                Expanded(
                  child: i + 1 < items.length
                      ? _SummaryTile(items[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  _SummaryTile(this.item) : super(key: item.key);

  final DashboardSummaryItem item;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      onTap: item.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardIconBox(icon: item.icon, background: item.iconBackground),
          const SizedBox(height: 8),
          Text(
            item.label,
            style: AppTextStyles.semiboldH9_14.copyWith(
              color: AppColors.neutral900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.value,
            style: AppTextStyles.semiboldH7_18.copyWith(color: item.valueColor),
          ),
        ],
      ),
    );
  }
}
