import 'dart:async';

import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/features/dashboard/provider/dashboard_navigation_provider.dart';
import 'package:eerl_app/features/notifications/service/unread_notification_count.dart';
import 'package:eerl_app/shared/widgets/app_unread_bell.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// The bell of every Collection Agent and Supervisor header: the active
/// role's unread count (nothing at 0), and a tap opens Notifications.
class AppNotificationBell extends StatefulWidget {
  const AppNotificationBell({super.key, this.background = AppColors.cool200});

  /// Grey on the page background; pass `cool50` on a green header.
  final Color background;

  @override
  State<AppNotificationBell> createState() => _AppNotificationBellState();
}

class _AppNotificationBellState extends State<AppNotificationBell> {
  final _count = UnreadNotificationCount.instance;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Read again on a role switch too: the count is the active role's.
    context.watch<DashboardNavigationProvider?>();
    unawaited(_count.refresh());
  }

  Future<void> _open() async {
    await context.push<void>(AppRoutes.notifications);
    await _count.refresh();
  }

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: _open,
    customBorder: const CircleBorder(),
    child: ValueListenableBuilder<int>(
      valueListenable: _count,
      builder: (_, count, _) =>
          AppUnreadBell(background: widget.background, count: count),
    ),
  );
}
