import 'package:flutter/material.dart';

/// Gives a small pill the least height a finger needs (44) without drawing
/// it any larger: the strip above and below it answers the tap too.
class DashboardTapArea extends StatelessWidget {
  const DashboardTapArea({super.key, required this.onTap, required this.child});

  static const double minHeight = 44;

  final VoidCallback onTap;

  /// The pill, with its own ink for a tap right on it.
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: minHeight),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    ),
  );
}
