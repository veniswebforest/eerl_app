import 'dart:async';

import 'package:eerl_app/core/logging/app_logger.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:flutter/foundation.dart';

/// The active role's unread notifications: one figure for every bell of the
/// Collection Agent and Supervisor, so no two screens can disagree. Read again
/// after each sync, when a notification is read and when a bell appears.
class UnreadNotificationCount extends ValueNotifier<int> {
  UnreadNotificationCount._() : super(0) {
    _revision = BootstrapSyncService.instance.revision;
    BootstrapSyncService.instance.addListener(_afterSync);
  }

  static final UnreadNotificationCount instance = UnreadNotificationCount._();

  late int _revision;
  int _turn = 0;

  void _afterSync() {
    final revision = BootstrapSyncService.instance.revision;
    if (revision == _revision) return;
    _revision = revision;
    unawaited(refresh());
  }

  Future<void> refresh() async {
    final turn = ++_turn;
    try {
      final count = await EerlLocalRepository.instance
          .getActiveRoleUnreadNotificationCount();
      // A newer read (another role, one more read) wins.
      if (turn == _turn) value = count;
    } on Object catch (error) {
      AppLogger.error('NOTIFICATIONS', 'Unread count not read: $error');
    }
  }
}
