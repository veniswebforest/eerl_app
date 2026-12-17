import 'package:flutter/widgets.dart';

import 'dart:math' as math;

/// How wide a Driver page's content is, for the space the screen gives it.
///
/// The Driver screens were designed for phones. On a phone the page is the
/// phone's width (never wider than 480, as before). On an iPad or a tablet
/// the page uses the full width standing up (portrait) and stops at
/// [pageMaxWidth], centred, lying down (landscape), so cards, buttons and
/// forms do not stretch across the whole screen.
abstract final class DriverLayout {
  /// From this width the screen is treated as a tablet.
  static const tabletFrom = 600.0;

  /// Page width on a phone, as the screens were designed.
  static const phoneMax = 480.0;

  static double pageWidth(double available) {
    if (available >= tabletFrom) return math.min(available, pageMaxWidth);
    return math.min(available, phoneMax);
  }

  /// How wide any module page (Driver or Pickup Supervisor) may grow: the
  /// full width of a tablet standing up, centred at this width lying down.
  /// Phones are narrower, so they look as before. One place to change it.
  static const double pageMaxWidth = 840;

  /// Sheets from the bottom stop at this width on a tablet, centred.
  static const double sheetMaxWidth = 640;

  /// Dialogs and toasts stop at this width on a tablet.
  static const double popupMaxWidth = 560;

  static bool isTablet(double available) => available >= tabletFrom;

  /// Centres [child] at the page width: a header or a bottom button bar then
  /// lines up with the page under it on a tablet lying down.
  static Widget centered(Widget child, {double maxWidth = pageMaxWidth}) =>
      Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );

  /// A whole page body (header, lists, empty states) at the page width,
  /// centred and starting at the top. Its background, drawn
  /// behind it, still reaches both screen edges. Phones and a tablet
  /// standing up are narrower than [maxWidth], so they look as before.
  static Widget page(Widget child, {double maxWidth = pageMaxWidth}) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}
