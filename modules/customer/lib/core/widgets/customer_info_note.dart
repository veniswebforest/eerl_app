import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The pale amber note with an info sign: who checks a request, and what
/// stays the same meanwhile.
class CustomerInfoNote extends StatelessWidget {
  const CustomerInfoNote({
    super.key,
    required this.text,
    this.icon,
    this.svgIcon,
    this.bordered = true,
  });

  final String text;

  /// The info sign when left out.
  final IconData? icon;

  /// An SVG in place of [icon], drawn in the note's amber.
  final String? svgIcon;

  /// False for the plain note with no outline (a change that is waiting).
  final bool bordered;

  /// The note's own pale amber.
  static const _background = Color(0xFFFFF6DC);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _background,
        border: bordered ? Border.all(color: AppColors.warnBorder) : null,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (svgIcon != null)
            SvgPicture.asset(
              svgIcon!,
              width: 20,
              height: 20,
              colorFilter: SharedIcons.tint(AppColors.amberDeep),
            )
          else
            Icon(
              icon ?? Icons.info_outline_rounded,
              size: 20,
              color: AppColors.amberDeep,
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.mediumSH9_12.copyWith(
                height: 17 / 12,
                color: AppColors.amberDeep,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
