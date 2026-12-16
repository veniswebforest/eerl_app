import 'package:flutter/widgets.dart';

/// How wide a screen's content may grow.
///
/// The screens were designed for phones. On a tablet the page uses the full
/// width standing up (portrait), and lying down (landscape) it stops at
/// [pageMaxWidth], centred, so form fields, lists and buttons do not stretch
/// across a 1180 px wide screen. Phones are narrower than any cap, so they
/// look exactly as before.
///
/// Every page reads its width from here, so the tablet look can be changed
/// in one place.
abstract final class AppLayout {
  static const double pageMaxWidth = 840;

  /// Sheets that slide up from the bottom stop at this width on a tablet,
  /// centred, like Material's own bottom sheets.
  static const double sheetMaxWidth = 640;

  /// Dialogs, toasts and top banners stop at this width on a tablet.
  static const double popupMaxWidth = 560;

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
}
