import 'package:flutter/material.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';

/// The status colours every list uses for its left strip, so the same word
/// has the same colour on every screen.
abstract final class StatusAccentColors {
  /// Waiting, pending, awaiting response, in progress.
  static const pending = AppStatusColors.pending;

  /// Approved, verified, completed, resolved, active.
  static const done = AppColors.primary500;

  /// Rejected, declined, missed.
  static const rejected = AppColors.red600;

  /// Cancelled, closed without action, offline, deactivated, draft.
  static const inactive = AppColors.neutral400;

  /// On the way, dispatched.
  static const moving = AppColors.secondary500;
}

/// A coloured strip down the left edge of a card, in its status colour, so
/// a list can be read at a glance. Wrap the card's outermost widget (the one
/// whose bounds are the card): the strip is painted over it, clipped to
/// [radius], and the card's own shadow, border and layout stay as they are.
class StatusAccent extends StatelessWidget {
  const StatusAccent({
    super.key,
    required this.color,
    required this.child,
    this.radius = 12,
    this.width = 4,
  });

  final Color color;
  final Widget child;
  final double radius;
  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _StripPainter(color, radius, width),
    child: child,
  );
}

class _StripPainter extends CustomPainter {
  const _StripPainter(this.color, this.radius, this.width);

  final Color color;
  final double radius;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, size.height),
      Paint()..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      old.color != color || old.radius != radius || old.width != width;
}
