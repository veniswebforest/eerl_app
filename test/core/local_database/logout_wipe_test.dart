import 'package:eerl_app/core/constants/app_constants.dart';
import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/auth/data/auth_session_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Every table the app made, read from SQLite itself, so a table added later
/// and forgotten in the logout list fails this test.
Future<List<String>> _appTables(AppDatabase db) async {
  final rows = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type = 'table' "
    "AND name NOT LIKE 'sqlite_%' AND name <> 'android_metadata'",
  );
  return [for (final row in rows) '${row['name']}'];
}

/// One row with every required column filled.
Future<void> _fill(AppDatabase db, String table) async {
  final columns = await db.rawQuery('PRAGMA table_info("$table")');
  final row = <String, Object?>{};
  for (final column in columns) {
    final type = '${column['type']}'.toUpperCase();
    row['${column['name']}'] =
        type.contains('INT') || type.contains('REAL') || type.contains('NUM')
        ? 1
        : 'x';
  }
  await db.insert(table, row);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'logout_wipe_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  test('logout empties every table in the database', () async {
    final tables = await _appTables(db);
    expect(tables, isNotEmpty);
    for (final table in tables) {
      await _fill(db, table);
    }

    await db.clearDatabaseOnLogout();

    final left = <String, int>{};
    for (final table in tables) {
      final rows = await db.rawQuery('SELECT COUNT(*) AS n FROM "$table"');
      final count = (rows.single['n'] as num).toInt();
      if (count > 0) left[table] = count;
    }
    expect(left, isEmpty, reason: 'rows left after logout: $left');
  });

  test('logout removes every preference but the phone\'s own', () async {
    SharedPreferences.setMockInitialValues({
      AppConstants.localeKey: 'gu',
      AppConstants.themeKey: 'dark',
      AppConstants.accessTokenKey: 'token',
      AppConstants.sessionExpiresAtKey: '2026-12-31T00:00:00.000Z',
      'app_lock_enabled': true,
      'thermal_printer_label': 'Printer 1',
      'thermal_printer_settings': '{"paperMm":80}',
      'camera_recovered_image_path': '/tmp/a.jpg',
    });

    await AuthSessionStorage().clearAllOnLogout();

    final preferences = await SharedPreferences.getInstance();
    // Language, theme and how the phone's printer prints stay; the last
    // printer used by this person does not.
    expect(preferences.getKeys(), {
      AppConstants.localeKey,
      AppConstants.themeKey,
      'thermal_printer_settings',
    });
    expect(preferences.getString(AppConstants.localeKey), 'gu');
  });
}
