import 'package:flutter/material.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_tap_area.dart';

/// One pill of a [DashboardFilterChips] row.
class DashboardFilterChip {
  const DashboardFilterChip({
    required this.key,
    required this.label,
    required this.count,
  });

  final Key key;
  final String label;
  final int count;
}

/// Pill tabs with a count, scrolling sideways; the selected one is green.
class DashboardFilterChips extends StatelessWidget {
  const DashboardFilterChips({
    super.key,
    required this.chips,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<DashboardFilterChip> chips;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            _Chip(
              chip: chips[i],
              selected: i == selectedIndex,
              onTap: () => onSelected(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.chip,
    required this.selected,
    required this.onTap,
  });

  final DashboardFilterChip chip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final labelColor = selected ? AppColors.neutral50 : AppColors.neutral900;
    final countColor = selected ? AppColors.neutral50 : AppColors.captionGrey;
    return Semantics(
      selected: selected,
      button: true,
      child: DashboardTapArea(
        onTap: onTap,
        child: Material(
          color: selected ? AppColors.primary500 : AppColors.neutral50,
          shape: StadiumBorder(
            side: selected
                ? BorderSide.none
                : const BorderSide(color: AppColors.chipBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: chip.key,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    chip.label,
                    style: AppTextStyles.semiboldH10_12.copyWith(
                      color: labelColor,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${chip.count}',
                    style: AppTextStyles.boldH9_12.copyWith(color: countColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
