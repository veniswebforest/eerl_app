import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

/// Single choice among wrapping pills; the selected one is green with a tick.
class DashboardChoiceChips<T> extends StatelessWidget {
  const DashboardChoiceChips({
    super.key,
    required this.choices,
    required this.selected,
    required this.onSelected,
    this.checkIcon,
  });

  /// Value and label, in order.
  final List<(T, String)> choices;
  final T selected;
  final ValueChanged<T> onSelected;

  /// SVG asset key of the 14px tick; no tick when left out.
  final String? checkIcon;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (value, label) in choices)
          _Chip(
            label: label,
            selected: value == selected,
            checkIcon: checkIcon,
            onTap: () => onSelected(value),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.checkIcon,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final String? checkIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style =
        (selected ? AppTextStyles.semiboldH9_14 : AppTextStyles.mediumSH8_14)
            .copyWith(
              fontSize: 13,
              height: 1.366,
              color: selected ? AppColors.primary500 : AppColors.neutral900,
            );
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.primary50 : AppColors.neutral50,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.primary500 : AppColors.cool400,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            // 8px plus the 1px border.
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected && checkIcon != null) ...[
                  SvgPicture.asset(checkIcon!, width: 14, height: 14),
                  const SizedBox(width: 6),
                ],
                Flexible(child: Text(label, style: style)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
