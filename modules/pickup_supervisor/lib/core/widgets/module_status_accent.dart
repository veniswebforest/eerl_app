import 'package:flutter/material.dart';

/// A coloured strip down the left edge of a card, in the colour of its
/// status (collected green, pending amber, missed red …), so a list can be
/// read at a glance. Put it inside the card's rounded decoration, around
/// its content; [radius] must match the card's corner radius.
class ModuleStatusAccent extends StatelessWidget {
  const ModuleStatusAccent({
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
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        children: [
          child,
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: width,
            child: ExcludeSemantics(child: ColoredBox(color: color)),
          ),
        ],
      ),
    );
  }
}

/// The small dot shown before a status filter's name, in that status's
/// colour, so a chip and the cards it filters match.
class ModuleStatusDot extends StatelessWidget {
  const ModuleStatusDot({super.key, required this.color, this.size = 8});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// The same strip painted over a whole card, so the card keeps its own
/// shadow and layout: wrap the card's outermost widget (its bounds are the
/// card) and give its corner [radius].
class ModuleStatusStrip extends StatelessWidget {
  const ModuleStatusStrip({
    super.key,
    required this.color,
    required this.child,
    this.radius = 12,
    this.width = 4,
  });

  final Color? color;
  final Widget child;
  final double radius;
  final double width;

  @override
  Widget build(BuildContext context) => color == null
      ? child
      : CustomPaint(
          foregroundPainter: _StripPainter(color!, radius, width),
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
