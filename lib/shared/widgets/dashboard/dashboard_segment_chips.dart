import 'package:flutter/material.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

/// Two or three large chips switching a list: green when selected, grey
/// otherwise.
class DashboardSegmentChips extends StatelessWidget {
  const DashboardSegmentChips({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Semantics(
              selected: i == selectedIndex,
              button: true,
              child: Material(
                color: i == selectedIndex
                    ? AppColors.primary500
                    : AppColors.cool200,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: Key('dashboard-segment-$i'),
                  onTap: () => onSelected(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      labels[i],
                      style: AppTextStyles.mediumSH8_14.copyWith(
                        color: i == selectedIndex
                            ? AppColors.neutral50
                            : AppColors.neutral700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
