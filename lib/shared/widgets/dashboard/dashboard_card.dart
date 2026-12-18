import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';

/// Figma "Shadow 1" used by every dashboard card.
const List<BoxShadow> dashboardCardShadow = <BoxShadow>[
  BoxShadow(color: Color(0x1F000000), blurRadius: 5, offset: Offset(0, 2)),
];

/// White rounded card of a role dashboard. Tappable when [onTap] is given.
class DashboardCard extends StatelessWidget {
  const DashboardCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.radius = 16,
    this.onTap,
    this.color = AppColors.neutral50,
    this.accent,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color color;

  /// A status colour, drawn as a 4 px strip down the left edge so a list
  /// can be read at a glance (waiting amber, approved green …).
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: dashboardCardShadow,
      ),
      child: Material(
        color: color,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          // The content fills the card, so it can centre itself and the whole
          // card takes the tap.
          fit: StackFit.passthrough,
          children: [
            InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
            if (accent != null)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 4,
                child: ExcludeSemantics(child: ColoredBox(color: accent!)),
              ),
          ],
        ),
      ),
    );
  }
}

/// 40px tinted square (or circle) holding a 24px icon.
class DashboardIconBox extends StatelessWidget {
  const DashboardIconBox({
    super.key,
    required this.icon,
    required this.background,
    this.radius = 8,
  });

  /// SVG asset key.
  final String icon;
  final Color background;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: SvgPicture.asset(icon, width: 24, height: 24),
    );
  }
}
