import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

enum DashboardButtonVariant { filled, outlined }

/// Green button of the dashboard cards: filled or outlined.
class DashboardButton extends StatelessWidget {
  const DashboardButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = DashboardButtonVariant.filled,
    this.height = 52,
    this.radius = 14,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
    this.textStyle = AppTextStyles.boldH7_16,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final DashboardButtonVariant variant;

  /// Minimum height; the button grows with a larger system font.
  final double height;
  final double radius;
  final EdgeInsetsGeometry padding;
  final TextStyle textStyle;

  /// Optional 14px SVG asset before the label.
  final String? icon;

  /// Whether the button fills the width offered to it.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final outlined = variant == DashboardButtonVariant.outlined;
    final foreground = outlined ? AppColors.primary500 : AppColors.neutral50;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          SvgPicture.asset(icon!, width: 14, height: 14),
          const SizedBox(width: 4),
        ],
        Text(label, maxLines: 1, style: textStyle.copyWith(color: foreground)),
      ],
    );
    return Material(
      color: outlined ? AppColors.neutral50 : AppColors.primary500,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: outlined
            ? const BorderSide(color: AppColors.primary500)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Padding(
            padding: padding,
            child: Center(
              widthFactor: expand ? null : 1,
              heightFactor: 1,
              // Long translations shrink instead of overflowing.
              child: FittedBox(fit: BoxFit.scaleDown, child: content),
            ),
          ),
        ),
      ),
    );
  }
}
