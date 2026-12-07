import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

enum DashboardButtonVariant {
  filled,
  filledDanger,
  neutral,
  outlined,
  outlinedDanger,

  /// Grey: not available yet. Not faded when it has no action.
  muted,
}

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
    this.iconSize = 14,
    this.trailingIcon,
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

  /// Optional SVG asset before the label, [iconSize] wide.
  final String? icon;
  final double iconSize;

  /// Optional 20px SVG asset after the label.
  final String? trailingIcon;

  /// Whether the button fills the width offered to it.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final outlined =
        variant == DashboardButtonVariant.outlined ||
        variant == DashboardButtonVariant.outlinedDanger;
    final (background, foreground) = switch (variant) {
      DashboardButtonVariant.filled => (
        AppColors.primary500,
        AppColors.neutral50,
      ),
      DashboardButtonVariant.filledDanger => (
        AppColors.red600,
        AppColors.neutral50,
      ),
      DashboardButtonVariant.neutral => (
        AppColors.cool200,
        AppColors.neutral950,
      ),
      DashboardButtonVariant.outlined => (
        AppColors.neutral50,
        AppColors.primary500,
      ),
      DashboardButtonVariant.outlinedDanger => (
        AppColors.neutral50,
        AppColors.red600,
      ),
      DashboardButtonVariant.muted => (
        AppColors.mutedFill,
        AppColors.mutedText,
      ),
    };
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          SvgPicture.asset(icon!, width: iconSize, height: iconSize),
          const SizedBox(width: 4),
        ],
        Text(label, maxLines: 1, style: textStyle.copyWith(color: foreground)),
        if (trailingIcon != null) ...[
          const SizedBox(width: 8),
          SvgPicture.asset(
            trailingIcon!,
            width: 20,
            height: 20,
            colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
          ),
        ],
      ],
    );
    // A button without an action is shown faded.
    final button = Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: outlined ? BorderSide(color: foreground) : BorderSide.none,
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
    final faded = onPressed == null && variant != DashboardButtonVariant.muted;
    return faded ? Opacity(opacity: 0.5, child: button) : button;
  }
}
