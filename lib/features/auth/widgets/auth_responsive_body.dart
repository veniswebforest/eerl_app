import 'package:flutter/material.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';

/// Lays out a sign-in screen (Login, OTP) for any phone or tablet.
///
/// * Phone (shorter side under [tabletFrom], in either orientation): the
///   form fills the width as designed (at most [maxFormWidth], centred, so a
///   phone lying down does not stretch the fields), scrolls when the screen
///   is short (small phones, landscape, keyboard open), and [footer] stays
///   at the bottom.
/// * Tablet: the form sits in a card of at most [maxFormWidth], centred on
///   the screen both ways, with [footer] inside the card under the form, so
///   fields and buttons keep a phone-like size instead of stretching across
///   the iPad. It still scrolls when the keyboard takes the room.
class AuthResponsiveBody extends StatelessWidget {
  const AuthResponsiveBody({
    super.key,
    required this.child,
    this.footer,
    this.phonePadding = const EdgeInsets.fromLTRB(20, 26, 20, 24),
  });

  /// From this shorter side the screen is treated as a tablet, so a phone
  /// turned sideways stays a phone.
  static const double tabletFrom = 600;

  /// The card's width on a tablet.
  static const double maxFormWidth = 480;

  /// True on a tablet-sized screen.
  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide >= tabletFrom;

  final Widget child;
  final Widget? footer;
  final EdgeInsets phonePadding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (isTablet(context)) return _tablet(context, constraints);
        final scroll = SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: footer == null
              ? phonePadding
              : phonePadding.copyWith(bottom: 0),
          child: _narrow(child),
        );
        if (footer == null) return scroll;
        return Column(
          children: [
            Expanded(child: scroll),
            Padding(
              padding: EdgeInsets.fromLTRB(
                phonePadding.left,
                12,
                phonePadding.right,
                24,
              ),
              child: _narrow(footer!),
            ),
          ],
        );
      },
    );
  }

  static Widget _narrow(Widget child) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxFormWidth),
      child: child,
    ),
  );

  Widget _tablet(BuildContext context, BoxConstraints constraints) {
    final isDark = context.isDarkMode;
    return SingleChildScrollView(
      key: const Key('auth-tablet-layout'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxFormWidth),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.neutral900 : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark ? AppColors.neutral800 : AppColors.primary100,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 32,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 36, 32, 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [child, ?footer],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
