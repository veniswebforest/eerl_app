import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';

/// The round bell of a header. The SVG holds only the bell; the round
/// [background] and the red dot ([unread]) are drawn here, so one file serves
/// the grey header and the near-white one, with and without unread
/// notifications.
class AppUnreadBell extends StatelessWidget {
  const AppUnreadBell({
    super.key,
    this.background = AppColors.cool200,
    this.size = 45,
    this.unread = true,
  });

  final Color background;
  final double size;

  /// Shows the red dot.
  final bool unread;

  @override
  Widget build(BuildContext context) {
    // The dot's place on the 45 px drawing: centre (36, 5.5), radius 5.
    final scale = size / 45;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              SharedIcons.notificationUnread,
              width: size,
              height: size,
            ),
          ),
          if (unread)
            Positioned(
              left: 31 * scale,
              top: 0.5 * scale,
              child: Container(
                key: const Key('unread-bell-dot'),
                width: 10 * scale,
                height: 10 * scale,
                decoration: const BoxDecoration(
                  color: AppColors.red500,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
