import 'package:flutter/painting.dart';

/// The one set of colours for a PENDING status in every role and module:
/// waiting, pending, awaiting approval or response, in progress, follow-up
/// due, unassigned, open. Use these, not a yellow or orange of your own, so
/// "pending" looks the same on every list, chip, banner and detail screen.
///
/// | Use                                   | Colour            |
/// | ------------------------------------- | ----------------- |
/// | List card strip, dot, progress, icon  | [pending]         |
/// | Text or icon on a pending background  | [pendingText]     |
/// | Chip / badge / pill background        | [pendingSoft]     |
/// | Banner / card / section background    | [pendingSurface]  |
/// | Border of a pending card or banner    | [pendingBorder]   |
///
/// [pendingText] on [pendingSoft] is 4.9:1 and on white 5.4:1, so the words
/// stay readable (WCAG AA); it is amber, not the reddish orange some screens
/// used, so a waiting item is never mistaken for a rejected one.
abstract final class AppStatusColors {
  /// Strips, dots, progress bars, outline icons on white: bright amber.
  static const Color pending = Color(0xFFF9AE00);

  /// Words and icons that say "pending", on white or a pending background.
  static const Color pendingText = Color(0xFF9A5B00);

  /// Behind a pending chip, badge or pill.
  static const Color pendingSoft = Color(0xFFFFF2C6);

  /// Behind a pending banner, card or section.
  static const Color pendingSurface = Color(0xFFFFFBEB);

  /// Around a pending banner or card.
  static const Color pendingBorder = Color(0x59F9AE00);
}
