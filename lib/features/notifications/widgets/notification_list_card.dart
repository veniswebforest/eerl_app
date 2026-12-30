import 'package:flutter/material.dart';
import 'package:eerl_app/features/notifications/model/notification_destination.dart';

import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';

class NotificationListCard extends StatelessWidget {
  const NotificationListCard({
    super.key,
    required this.items,
    required this.timeFor,
    this.onTap,
  });

  final List<NotificationModel> items;
  final String Function(String createdAt) timeFor;
  final ValueChanged<NotificationModel>? onTap;

  @override
  Widget build(BuildContext context) => Container(
    // An unread tile's tint keeps to the card's rounded corners.
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [HomeStyles.cardShadow],
    ),
    child: Column(
      children: [
        for (var index = 0; index < items.length; index++) ...[
          _NotificationTile(
            item: items[index],
            time: timeFor(items[index].createdAt),
            onTap: onTap == null ? null : () => onTap!(items[index]),
          ),
          if (index != items.length - 1)
            const Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: AppColors.cool200,
            ),
        ],
      ],
    ),
  );
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.time, this.onTap});

  final NotificationModel item;
  final String time;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final type = item.type.toUpperCase();
    final bad = NotificationDestination.isBadNews(item);
    final colors = bad
        ? (AppColors.red500, AppColors.red50)
        : _iconColors(type);
    final unread = item.readAt == null;
    return InkWell(
      onTap: onTap,
      child: Container(
        key: ValueKey('notification-tile-${item.id}'),
        // Unread stands out: a tint, a bold title and a dot.
        color: unread ? AppColors.primary50 : null,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                // On the unread tint the light green square would vanish.
                color: unread && !bad ? AppColors.neutral50 : colors.$2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SvgPicture.asset(
                    bad
                        ? 'assets/icons/wallet/status_flagged.svg'
                        : _iconAsset(type),
                    width: 24,
                    height: 24,
                    colorFilter: ColorFilter.mode(colors.$1, BlendMode.srcIn),
                  ),
                  if (type == 'OFFLINE')
                    Transform.rotate(
                      angle: -.72,
                      child: Container(
                        width: 29,
                        height: 2,
                        decoration: BoxDecoration(
                          color: colors.$1,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (item.otherRole &&
                      item.forRoleName?.trim().isNotEmpty == true) ...[
                    Text(
                      context.l10n.notificationForRole(item.forRoleName!),
                      key: ValueKey('notification-role-${item.id}'),
                      style: AppTextStyles.mediumSH9_12.copyWith(
                        color: AppColors.secondary700,
                      ),
                    ),
                    const SizedBox(height: 5),
                  ],
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style:
                              (unread
                                      ? AppTextStyles.semiboldH8_16
                                      : AppTextStyles.mediumSH7_16)
                                  .copyWith(
                                    color: unread
                                        ? AppColors.neutral950
                                        : AppColors.neutral700,
                                  ),
                        ),
                      ),
                      if (unread)
                        Container(
                          key: ValueKey('notification-unread-${item.id}'),
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(left: 8, top: 6),
                          decoration: const BoxDecoration(
                            color: AppColors.primary500,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.body ?? '',
                    style: AppTextStyles.regularB7_14.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    time,
                    style: AppTextStyles.mediumSH9_12.copyWith(
                      color: AppColors.primary500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _iconAsset(String type) => switch (type) {
    'OFFLINE' => 'assets/icons/home/online.svg',
    'TRANSFER_REJECTED' => 'assets/icons/wallet/status_flagged.svg',
    'PRICE_REQUEST_DECIDED' =>
      'assets/icons/home/supervisor/drawer/tasks_requests.svg',
    _ => 'assets/icons/wallet/status_verified.svg',
  };

  (Color, Color) _iconColors(String type) => switch (type) {
    'OFFLINE' => (AppColors.neutral600, AppColors.neutral100),
    'TRANSFER_REJECTED' => (AppColors.red500, AppColors.red50),
    _ => (AppColors.primary500, AppColors.primary50),
  };
}
