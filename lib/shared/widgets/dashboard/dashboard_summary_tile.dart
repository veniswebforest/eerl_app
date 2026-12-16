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

/// Two tiles per row (four on a tablet); tiles of one row share the taller
/// height.
class DashboardSummaryGrid extends StatelessWidget {
  const DashboardSummaryGrid({super.key, required this.items});

  final List<DashboardSummaryItem> items;

  @override
  Widget build(BuildContext context) {
    // Two to a row on a phone; on a tablet's full width, four.
    return LayoutBuilder(
      builder: (context, constraints) {
        final perRow = constraints.maxWidth >= 600 ? 4 : 2;
        return Column(
          children: [
            for (var i = 0; i < items.length; i += perRow) ...[
              if (i > 0) const SizedBox(height: 8),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = i; j < i + perRow; j++) ...[
                      if (j > i) const SizedBox(width: 8),
                      Expanded(
                        child: j < items.length
                            ? _SummaryTile(items[j])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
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
