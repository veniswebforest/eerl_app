import 'dart:math' as math;

/// How wide a Driver page's content is, for the space the screen gives it.
///
/// The Driver screens were designed for phones. On a phone the page is the
/// phone's width (never wider than 480, as before). On an iPad or a tablet
/// the page grows with the screen, so cards, buttons and forms use the room
/// instead of sitting in a narrow strip with wide empty sides: up to 720
/// standing (portrait) and 840 lying down (landscape). The page stays
/// centred, and the background fills the whole screen.
abstract final class DriverLayout {
  /// From this width the screen is treated as a tablet.
  static const tabletFrom = 600.0;

  /// Page width on a phone, as the screens were designed.
  static const phoneMax = 480.0;

  /// Page width on a tablet standing up, and on a wide one lying down.
  static const tabletMax = 720.0;
  static const wideMax = 840.0;

  /// From this width a tablet gets [wideMax].
  static const wideFrom = 1000.0;

  static double pageWidth(double available) {
    if (available >= wideFrom) return wideMax;
    if (available >= tabletFrom) return math.min(available, tabletMax);
    return math.min(available, phoneMax);
  }

  static bool isTablet(double available) => available >= tabletFrom;
}
