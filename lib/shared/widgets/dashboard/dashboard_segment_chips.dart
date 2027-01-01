import 'package:flutter/material.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_tap_area.dart';

/// Two or three large chips switching a list: green when selected, grey
/// otherwise. A list that opens on a later chip shows that chip in full.
class DashboardSegmentChips extends StatefulWidget {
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
  State<DashboardSegmentChips> createState() => _DashboardSegmentChipsState();
}

class _DashboardSegmentChipsState extends State<DashboardSegmentChips> {
  final _selected = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.selectedIndex == 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _selected.currentContext;
      if (chip == null || !chip.mounted) return;
      // Only this row moves, not the page it is on.
      Scrollable.of(
        chip,
      ).position.ensureVisible(chip.findRenderObject()!, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) {
    final DashboardSegmentChips(:labels, :selectedIndex, :onSelected) = widget;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Semantics(
              key: i == selectedIndex ? _selected : null,
              selected: i == selectedIndex,
              button: true,
              child: DashboardTapArea(
                onTap: () => onSelected(i),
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
            ),
          ],
        ],
      ),
    );
  }
}
