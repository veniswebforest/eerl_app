import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The "start something" card at the top of My visits and My registrations:
/// the action's icon in its colour, a title with a line under it, and the
/// button.
///
/// Wide enough (a tablet, a large phone lying down), it is one row with the
/// button beside the text. On a phone the button goes under the text at full
/// width, so the title and its line are never squeezed into a narrow column
/// or cut off (long button labels, Hindi and Gujarati).
class IecActionRow extends StatelessWidget {
  const IecActionRow({
    super.key,
    required this.buttonKey,
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.onPressed,
  });

  final Key buttonKey;

  /// SVG asset key, drawn in [color] on a 12% tint of it.
  final String icon;
  final Color color;
  final String title;
  final String description;
  final String buttonLabel;
  final VoidCallback onPressed;

  /// Below this inner width the button goes under the text.
  static const double _rowWidth = 420;

  @override
  Widget build(BuildContext context) {
    final iconBox = Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SvgPicture.asset(
        icon,
        width: 24,
        height: 24,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      ),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.semiboldH8_16.copyWith(
            color: AppColors.neutral950,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          description,
          style: AppTextStyles.mediumSH9_12.copyWith(
            color: AppColors.neutral700,
          ),
        ),
      ],
    );
    Widget button() => DashboardButton(
      key: buttonKey,
      label: buttonLabel,
      onPressed: onPressed,
      height: 44,
      radius: 10,
    );

    return DashboardCard(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final header = Row(
            children: [
              iconBox,
              const SizedBox(width: 10),
              Expanded(child: text),
            ],
          );
          if (constraints.maxWidth < _rowWidth) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [header, const SizedBox(height: 10), button()],
            );
          }
          return Row(
            children: [
              Expanded(child: header),
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 140, maxWidth: 220),
                child: button(),
              ),
            ],
          );
        },
      ),
    );
  }
}
