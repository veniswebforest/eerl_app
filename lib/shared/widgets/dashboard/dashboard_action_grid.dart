import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

import 'dashboard_card.dart';

/// One module of a Home's icon grid.
class DashboardActionItem {
  const DashboardActionItem({
    required this.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.badge = 0,
  });

  final Key key;
  final String label;

  /// SVG asset key, drawn in [color] on a 12% tint of it.
  final String icon;
  final Color color;
  final VoidCallback onTap;

  /// A count waiting behind this module (0 shows none).
  final int badge;
}

/// A Home's modules as a compact icon grid in one white card: [columns] to
/// a row, each an icon in its colour with its name under it.
class DashboardActionGrid extends StatelessWidget {
  const DashboardActionGrid({super.key, required this.items, this.columns = 4});

  final List<DashboardActionItem> items;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final rows = <List<DashboardActionItem>>[
      for (var i = 0; i < items.length; i += columns)
        items.sublist(
          i,
          i + columns > items.length ? items.length : i + columns,
        ),
    ];
    return DashboardCard(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      child: Column(
        children: [
          for (final row in rows)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final item in row) Expanded(child: _ActionTile(item)),
                // A short last row keeps the width of the others.
                for (var i = row.length; i < columns; i++)
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile(this.item);

  final DashboardActionItem item;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: item.badge > 0 ? '${item.label}, ${item.badge}' : item.label,
      excludeSemantics: true,
      child: InkWell(
        key: item.key,
        borderRadius: BorderRadius.circular(12),
        onTap: item.onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 6, 2, 8),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: SvgPicture.asset(
                      item.icon,
                      width: 24,
                      height: 24,
                      colorFilter: ColorFilter.mode(
                        item.color,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  if (item.badge > 0)
                    Positioned(
                      top: -4,
                      right: -6,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppStatusColors.pending,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.neutral50,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          item.badge > 99 ? '99+' : '${item.badge}',
                          style: AppTextStyles.semiboldH10_12.copyWith(
                            color: AppColors.neutral950,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                item.label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.mediumSH9_12.copyWith(
                  color: AppColors.neutral900,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
