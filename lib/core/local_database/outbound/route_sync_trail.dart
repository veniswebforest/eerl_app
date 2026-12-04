import 'dart:convert';

import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/core/local_database/outbound/outbound_tables.dart';
import 'package:sqflite/sqflite.dart';

/// A diagnostic trail of what changed `pickup_routes` on this phone: each
/// Bootstrap page that carried the table (or changed its row count) and each
/// scope reset. It only records; syncing behaves as before.
///
/// The last [_keep] entries stay in `sync_meta` under [key] as JSON, so they
/// can be read from the database after the app was closed. A logout clears it.
abstract final class RouteSyncTrail {
  static const key = 'diag_route_sync_trail';
  static const _keep = 60;

  static Future<int> count(DatabaseExecutor db) async {
    try {
      final rows = await db.rawQuery(
        'SELECT COUNT(*) AS n FROM ${OutboundTables.pickupRoutes}',
      );
      return (rows.single['n'] as num?)?.toInt() ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Appends [entry] with the time. Never throws: a trail that cannot be
  /// written must not stop a sync.
  static Future<void> add(
    DatabaseExecutor db,
    Map<String, Object?> entry,
  ) async {
    try {
      final entries = await read(db)
        ..add({'at': DateTime.now().toUtc().toIso8601String(), ...entry});
      if (entries.length > _keep) {
        entries.removeRange(0, entries.length - _keep);
      }
      await db.insert(DatabaseTables.syncMeta, {
        'key': key,
        'value': jsonEncode(entries),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (_) {
      // Diagnostic only.
    }
  }

  static Future<List<Map<String, Object?>>> read(DatabaseExecutor db) async {
    try {
      final rows = await db.query(
        DatabaseTables.syncMeta,
        columns: const ['value'],
        where: 'key = ?',
        whereArgs: const [key],
        limit: 1,
      );
      if (rows.isEmpty) return [];
      return [
        for (final item in jsonDecode(rows.single['value']! as String) as List)
          Map<String, Object?>.from(item as Map),
      ];
    } catch (_) {
      return [];
    }
  }
}
