import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_text_styles.dart';

/// Small pill with an optional 14px icon, e.g. "Waiting".
class DashboardStatusChip extends StatelessWidget {
  const DashboardStatusChip({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    this.iconColor,
  });

  final String label;
  final Color background;
  final Color foreground;

  /// SVG asset key.
  final String? icon;

  /// Draws [icon] in this colour; as drawn when null.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(48),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            SvgPicture.asset(
              icon!,
              width: 14,
              height: 14,
              colorFilter: iconColor == null
                  ? null
                  : ColorFilter.mode(iconColor!, BlendMode.srcIn),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            maxLines: 1,
            style: AppTextStyles.semiboldH10_12.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}
