import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

/// The round bell of a header. The SVG holds only the bell; the round
/// [background] and the red dot ([unread]) are drawn here, so one file serves
/// the grey header and the near-white one, with and without unread
/// notifications. With a [count] the number takes the dot's place.
class AppUnreadBell extends StatelessWidget {
  const AppUnreadBell({
    super.key,
    this.background = AppColors.cool200,
    this.size = 45,
    this.unread = true,
    this.count,
  });

  final Color background;
  final double size;

  /// Shows the red dot. Not used with a [count].
  final bool unread;

  /// How many are unread, shown as a number (`99+` at most); nothing at 0.
  final int? count;

  @override
  Widget build(BuildContext context) {
    // The dot's place on the 45 px drawing: centre (36, 5.5), radius 5.
    final scale = size / 45;
    final count = this.count;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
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
          if (count != null && count > 0)
            Positioned(
              right: -2,
              top: -3,
              child: Container(
                key: const Key('unread-bell-count'),
                constraints: const BoxConstraints(minWidth: 20),
                height: 20,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.red500,
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  textScaler: TextScaler.noScaling,
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
              ),
            )
          else if (count == null && unread)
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
