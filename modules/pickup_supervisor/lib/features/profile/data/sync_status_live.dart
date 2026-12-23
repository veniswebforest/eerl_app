import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/profile/data/supervisor_profile_live_data.dart';

/// What the Sync dialog shows, read from SQLite: the outbox and the last
/// sync (`sync_meta`).
class SyncStatusLive {
  const SyncStatusLive({
    required this.waiting,
    required this.failed,
    required this.lastSynced,
  });

  /// Changes still to send (`queued` or `sending`).
  final int waiting;

  /// Changes the server refused (`failed`); they stay until retried.
  final int failed;

  /// "27 Nov 2026, 09:30 PM" (IST), or empty when never synced.
  final String lastSynced;

  /// Everything on the phone has reached the server.
  bool get allSent => waiting == 0 && failed == 0;

  /// Every change not on the server yet, as the logout warning counts it.
  int get notSent => waiting + failed;

  static Future<SyncStatusLive> load(OutboundLiveSession session) async {
    final row = await session.queries.syncStatus();
    return SyncStatusLive(
      waiting: (row['waiting'] as num?)?.toInt() ?? 0,
      failed: (row['failed'] as num?)?.toInt() ?? 0,
      lastSynced: formatSessionExpiry(row['last_synced_at'] as String?),
    );
  }
}
