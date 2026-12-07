import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

/// Body of a success popup: tick, title, one message and its buttons. The
/// popup frame around it already pads 16.
class DashboardSuccessPopup extends StatelessWidget {
  const DashboardSuccessPopup({
    super.key,
    required this.tick,
    required this.title,
    required this.message,
    required this.actions,
  });

  /// SVG asset key of the 64px tick.
  final String tick;
  final String title;
  final String message;

  /// Buttons, top to bottom.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Figma pads 20 × 24.
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: SvgPicture.asset(tick, width: 64, height: 64)),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.boldH6_20.copyWith(
              fontSize: 22,
              height: 1.366,
              color: AppColors.neutral950,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.mediumSH8_14.copyWith(
              height: 20 / 14,
              color: AppColors.neutral600,
            ),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            actions[i],
          ],
        ],
      ),
    );
  }
}
