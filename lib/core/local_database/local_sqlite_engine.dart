import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;

import '../logging/app_logger.dart';

/// Which SQLite the local database runs on (1 Jan 2027).
///
/// The `sqflite` plugin uses the phone's own SQLite, and on Android that one
/// is as old as the Android version: 3.9 on Android 7, 3.22 on Android 9 and
/// 10, 3.28 on Android 11, 3.32 on Android 12 and 13. The docs' SQL needs
/// more than that: the upsert (`ON CONFLICT ... DO UPDATE`, SQLite 3.24),
/// `COUNT(*) FILTER` (3.30) and the JSON functions (`json_each`,
/// `json_extract`, in the phone's SQLite only from Android 14). So the first
/// sync stopped with `near "ON": syntax error` on Android 10 and older.
///
/// On Android the app therefore opens its database with the SQLite that is
/// built into the app (`package:sqlite3`, through `sqflite_common_ffi`): the
/// same, current SQLite on every Android version, and the one `flutter test`
/// already runs on. The queries, the schema and the migrations are unchanged,
/// and so is the database file: it stays in the phone's databases folder, so
/// an installed app keeps its data (and its unsent changes) after the update.
///
/// iOS keeps the plugin and its own SQLite, which already runs this SQL.
abstract final class LocalSqliteEngine {
  static Future<void>? _ready;

  /// Picks the engine once, before the database is opened. Safe to call any
  /// number of times.
  static Future<void> ensureReady() => _ready ??= _select();

  static Future<void> _select() async {
    if (!Platform.isAndroid) return;
    await switchToBundled(
      pluginFactory: databaseFactorySqflitePlugin,
      bundledFactory: databaseFactoryFfi,
    );
  }

  /// Makes [bundledFactory] the factory behind `openDatabase()` and
  /// `getDatabasesPath()`, keeping the databases folder of [pluginFactory].
  ///
  /// Returns false, leaving the plugin in place, when the bundled SQLite
  /// cannot be used on this phone: the app then behaves as it did before.
  @visibleForTesting
  static Future<bool> switchToBundled({
    required DatabaseFactory pluginFactory,
    required DatabaseFactory bundledFactory,
  }) async {
    try {
      // Read from the plugin before the switch: the bundled engine has no
      // folder of its own on a phone, and the database file (and the item
      // images beside it) must stay where an installed app already has them.
      final databasesPath = await pluginFactory.getDatabasesPath();
      sqfliteFfiInit();
      final version = await _sqliteVersion(bundledFactory);
      await bundledFactory.setDatabasesPath(databasesPath);
      // The plain setter: `databaseFactory =` prints a long "changing the
      // default factory" warning at every start, which is what is meant here.
      databaseFactoryOrNull = bundledFactory;
      AppLogger.diagnostic('SQLITE_ENGINE', 'Bundled SQLite $version in use');
      return true;
    } catch (error) {
      AppLogger.error(
        'SQLITE_ENGINE',
        "Bundled SQLite is not available, using the phone's own: $error",
      );
      return false;
    }
  }

  /// Also proves that the bundled library loads on this phone.
  static Future<String> _sqliteVersion(DatabaseFactory factory) async {
    final probe = await factory.openDatabase(
      inMemoryDatabasePath,
      // Its own connection: never the in-memory database someone else holds.
      options: OpenDatabaseOptions(singleInstance: false),
    );
    try {
      final rows = await probe.rawQuery('SELECT sqlite_version() AS version');
      return rows.first['version']! as String;
    } finally {
      await probe.close();
    }
  }
}
