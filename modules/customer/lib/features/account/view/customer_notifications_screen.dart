import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/customer_format.dart';
import 'package:customer/core/widgets/customer_form_page.dart';
import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pickup_supervisor/core/widgets/module_empty_state.dart';

/// CS-M04 Notifications: today's, then the earlier ones, newest first. A
/// notification opens what it is about.
class CustomerNotificationsScreen extends StatelessWidget {
  const CustomerNotificationsScreen({
    super.key,
    required this.notices,
    required this.now,
    required this.onOpen,
  });

  final List<CustomerNotice> notices;
  final DateTime now;
  final ValueChanged<CustomerNotice> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final sorted = [...notices]..sort((a, b) => b.at.compareTo(a.at));
    final today = sorted.where((n) => DateUtils.isSameDay(n.at, now)).toList();
    final earlier = sorted
        .where((n) => !DateUtils.isSameDay(n.at, now))
        .toList();
    if (sorted.isEmpty) {
      return CustomerFormPage(
        title: l10n.notificationsTitle,
        subtitle: '',
        scrollable: false,
        children: [
          ModuleEmptyState(
            expand: true,
            illustration: const RequestsEmptyIllustration(),
            title: l10n.noNotificationsTitle,
            message: l10n.noNotificationsBody,
          ),
        ],
      );
    }
    return CustomerFormPage(
      title: l10n.notificationsTitle,
      subtitle: '',
      scrollKey: const Key('customer-notifications'),
      children: [
        for (final (name, group) in [
          (l10n.noticeToday, today),
          (l10n.noticeEarlier, earlier),
        ])
          if (group.isNotEmpty) ...[
            if (group == earlier && today.isNotEmpty)
              const SizedBox(height: 16),
            Text(
              name,
              style: AppTextStyles.semiboldH7_18.copyWith(
                color: AppColors.neutral950,
              ),
            ),
            const SizedBox(height: 10),
            DashboardCard(
              radius: 14,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final notice in group) ...[
                    if (notice != group.first)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        indent: 16,
                        endIndent: 16,
                        color: AppColors.cool400,
                      ),
                    _NoticeRow(
                      notice: notice,
                      now: now,
                      onTap: () => onOpen(notice),
                    ),
                  ],
                ],
              ),
            ),
          ],
      ],
    );
  }
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({
    required this.notice,
    required this.now,
    required this.onTap,
  });

  final CustomerNotice notice;
  final DateTime now;
  final VoidCallback onTap;

  /// "Just now", "10 min ago", "Yesterday, 9:12 am", "Tue 20 Oct, 4:30 pm".
  String _when(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final at = notice.at;
    final clock = CustomerFormat.clock(context, TimeOfDay.fromDateTime(at));
    final minutes = now.difference(at).inMinutes;
    if (DateUtils.isSameDay(at, now)) {
      if (minutes < 1) return l10n.justNow;
      if (minutes < 60) return l10n.minutesAgo(minutes);
      return clock;
    }
    final days = DateUtils.dateOnly(now).difference(DateUtils.dateOnly(at));
    if (days.inDays == 1) return l10n.yesterdayAt(clock);
    return l10n.whenComma(CustomerFormat.day(context, at), clock);
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color, background) = switch (notice.kind) {
      CustomerNoticeKind.pickup => (
        CustomerAssets.extraPickup,
        AppColors.secondary500,
        AppColors.secondary100,
      ),
      CustomerNoticeKind.held => (
        // Skipped or declined: the shared "missed" red, as in My pickups.
        CustomerAssets.pause,
        AppColors.red600,
        AppColors.red50,
      ),
      CustomerNoticeKind.done => (
        CustomerAssets.checkCircle,
        AppColors.primary500,
        AppColors.primary50,
      ),
    };
    return InkWell(
      key: Key('customer-notice-${notice.id}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // A slim bar in the notice's colour, as on every role's list.
            Container(
              width: 4,
              height: 40,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(4),
                ),
              ),
            ),
            Container(
              width: 40,
              height: 40,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SvgPicture.asset(
                icon,
                colorFilter: SharedIcons.tint(color),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notice.title,
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notice.body,
                    style: AppTextStyles.mediumSH9_12.copyWith(
                      height: 17 / 12,
                      color: AppColors.neutral700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _when(context),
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
}
