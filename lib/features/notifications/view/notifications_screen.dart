import 'dart:async';

import 'package:flutter/material.dart';
import 'package:eerl_app/features/home/model/role_modules.dart';
import 'package:eerl_app/features/notifications/model/notification_destination.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/router/role_home_navigation.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/features/notifications/service/unread_notification_count.dart';
import 'package:eerl_app/shared/widgets/custom_app_bar.dart';
import 'package:go_router/go_router.dart';
import '../widgets/empty_notifications_view.dart';
import '../widgets/notification_list_card.dart';
import 'package:eerl_app/core/theme/app_layout.dart';
import 'package:eerl_app/shared/widgets/app_load_error_view.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    this.hasNotifications = true,
    this.initialNotificationId,
  });

  final bool hasNotifications;
  final String? initialNotificationId;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final LocalQueryController<List<NotificationModel>> _controller;
  int _bootstrapRevision = -1;
  DashboardUserRole? _switchedRole;

  @override
  void initState() {
    super.initState();
    _controller = LocalQueryController(
      EerlLocalRepository.instance.getNotifications,
    )..load();
    if (widget.initialNotificationId?.trim().isNotEmpty == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_handleInitialPushTap(widget.initialNotificationId!.trim()));
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final revision = BootstrapSyncService.instance.revision;
    if (_bootstrapRevision >= 0 && revision != _bootstrapRevision) {
      _controller.load();
    }
    _bootstrapRevision = revision;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.backgroundColor,
    appBar: CustomAppBar(
      title: context.l10n.notificationTitle,
      backIconAsset: 'assets/icons/records/back.svg',
      actions: [
        ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final unread =
                widget.hasNotifications &&
                (_controller.data ?? const <NotificationModel>[]).any(
                  (item) => item.readAt == null,
                );
            if (!unread) return const SizedBox.shrink();
            return TextButton(
              key: const Key('notifications-mark-all-read'),
              onPressed: _markAllRead,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary600,
                textStyle: AppTextStyles.semiboldH9_14,
              ),
              child: Text(context.l10n.notificationMarkAllRead),
            );
          },
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppLayout.pageMaxWidth),
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              if (_controller.isLoading && !_controller.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              if (_controller.error != null) {
                return _LoadError(onRetry: _controller.load);
              }
              final items = widget.hasNotifications
                  ? (_controller.data ?? const <NotificationModel>[])
                  : const <NotificationModel>[];
              return items.isEmpty
                  ? EmptyNotificationsView(
                      title: context.l10n.notificationEmptyTitle,
                      message: context.l10n.notificationEmptyMessage,
                    )
                  : _NotificationList(items: items, onTap: _openNotification);
            },
          ),
        ),
      ),
    ),
  );

  Future<void> _handleInitialPushTap(String notificationId) async {
    await BootstrapSyncService.instance.triggerBootstrap(
      trigger: BootstrapTrigger.pullToRefresh,
    );
    final item = await EerlLocalRepository.instance.getNotification(
      notificationId,
    );
    await _controller.load();
    if (!mounted || item == null) return;
    await _openNotification(item);
  }

  Future<void> _openNotification(NotificationModel item) async {
    if (item.otherRole && !await _confirmRoleSwitch(item)) return;
    if (item.readAt == null) {
      await EerlLocalRepository.instance.markNotificationRead(item.id);
      unawaited(UnreadNotificationCount.instance.refresh());
      unawaited(BootstrapSyncService.instance.triggerAfterLocalMutation());
      await _controller.load();
    }
    if (!mounted) return;
    final switchedRole = _switchedRole;
    _switchedRole = null;
    final roleKey =
        switchedRole?.syncMetaKey ??
        await EerlLocalRepository.instance.getActiveRoleKey();
    final destination = await NotificationDestination.of(
      item,
      supervisor: RoleModules.supervisorRoleKeys.contains(
        roleKey?.trim().toUpperCase(),
      ),
    );
    if (!mounted) return;
    if (switchedRole != null) {
      final router = GoRouter.of(context);
      goToRoleHome(context, switchedRole);
      if (destination != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          router.push(destination.route, extra: destination.extra);
        });
      }
      return;
    }
    if (destination != null) {
      await context.push<Object?>(destination.route, extra: destination.extra);
      if (mounted) await _controller.load();
    }
  }

  /// Every unread notification of this role, in one tap.
  Future<void> _markAllRead() async {
    final marked = await EerlLocalRepository.instance
        .markActiveRoleNotificationsRead();
    if (marked == 0) return;
    unawaited(UnreadNotificationCount.instance.refresh());
    unawaited(BootstrapSyncService.instance.triggerAfterLocalMutation());
    await _controller.load();
  }

  Future<bool> _confirmRoleSwitch(NotificationModel item) async {
    final roleKey = item.role?.trim().toUpperCase();
    if (roleKey == null || roleKey.isEmpty) return true;
    final roleName = item.forRoleName?.trim().isNotEmpty == true
        ? item.forRoleName!.trim()
        : roleKey;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.notificationSwitchRoleTitle),
        content: Text(context.l10n.notificationSwitchRoleMessage(roleName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.roleSwitchAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return false;
    final role = DashboardUserRoleX.fromKey(roleKey);
    await AppDatabase.instance.setSyncMeta('active_role', role.syncMetaKey);
    if (!mounted) return false;
    _switchedRole = role;
    return true;
  }
}

class _NotificationList extends StatelessWidget {
  const _NotificationList({required this.items, required this.onTap});

  final List<NotificationModel> items;
  final ValueChanged<NotificationModel> onTap;

  @override
  Widget build(BuildContext context) {
    final today = <NotificationModel>[];
    final earlier = <NotificationModel>[];
    final now = DateTime.now();
    for (final item in items) {
      final created = DateTime.tryParse(item.createdAt)?.toLocal();
      if (created != null &&
          created.year == now.year &&
          created.month == now.month &&
          created.day == now.day) {
        today.add(item);
      } else {
        earlier.add(item);
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        if (today.isNotEmpty) ...[
          _sectionLabel(context.l10n.notificationToday),
          const SizedBox(height: 10),
          _card(context, today),
          const SizedBox(height: 24),
        ],
        if (earlier.isNotEmpty) ...[
          _sectionLabel(context.l10n.notificationEarlier),
          const SizedBox(height: 10),
          _card(context, earlier),
        ],
      ],
    );
  }

  Widget _sectionLabel(String label) => Text(
    label,
    style: AppTextStyles.semiboldH9_14.copyWith(color: AppColors.neutral950),
  );

  Widget _card(BuildContext context, List<NotificationModel> items) =>
      NotificationListCard(items: items, timeFor: _formatTime, onTap: onTap);

  String _formatTime(String value) {
    final parsed = DateTime.tryParse(value)?.toLocal();
    return parsed == null
        ? value
        : DateFormat('dd MMM yyyy, hh:mm a').format(parsed);
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => AppLoadErrorView(onRetry: onRetry);
}
