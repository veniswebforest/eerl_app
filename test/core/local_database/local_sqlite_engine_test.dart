import 'dart:io';

import 'package:eerl_app/core/local_database/local_sqlite_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The `sqflite` plugin as the engine switch sees it: only its databases
/// folder is read.
class _PluginFolder implements DatabaseFactory {
  _PluginFolder(this.path);

  final String path;

  @override
  Future<String> getDatabasesPath() async => path;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('Only the databases folder is read');
}

/// A bundled SQLite whose library does not load on the phone.
class _BrokenBundled implements DatabaseFactory {
  bool folderChanged = false;

  @override
  Future<Database> openDatabase(String path, {OpenDatabaseOptions? options}) =>
      throw StateError('libsqlite3.so not found');

  @override
  Future<void> setDatabasesPath(String path) async => folderChanged = true;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('Not used');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory phoneFolder;
  DatabaseFactory? factoryBefore;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    factoryBefore = databaseFactoryOrNull;
    phoneFolder = await Directory.systemTemp.createTemp('eerl_sqlite_engine_');
  });

  tearDown(() async {
    databaseFactoryOrNull = factoryBefore;
    if (await phoneFolder.exists()) await phoneFolder.delete(recursive: true);
  });

  test('the bundled SQLite runs the SQL old Android SQLite refuses', () async {
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    addTearDown(db.close);

    final version =
        (await db.rawQuery('SELECT sqlite_version() AS v')).first['v']!
            as String;
    final parts = version.split('.').map(int.parse).toList();
    // 3.38: the JSON functions are part of SQLite itself.
    expect(
      parts[0] > 3 || (parts[0] == 3 && parts[1] >= 38),
      isTrue,
      reason: 'bundled SQLite is $version',
    );

    // The upsert of `my_centers`, the statement Android 10 stopped on
    // (`near "ON": syntax error`): SQLite 3.24.
    await db.execute('''
      CREATE TABLE my_centers (
        center_id TEXT PRIMARY KEY, is_primary INTEGER, agent_number INTEGER,
        slip_date TEXT, slip_last_count INTEGER
      )''');
    const upsert = '''
      INSERT INTO my_centers (
        center_id, is_primary, agent_number, slip_date, slip_last_count
      ) VALUES (?, ?, ?, ?, ?)
      ON CONFLICT (center_id) DO UPDATE SET
        is_primary = excluded.is_primary,
        agent_number = excluded.agent_number,
        slip_last_count = CASE
          WHEN excluded.slip_date IS NULL
            THEN my_centers.slip_last_count
          WHEN my_centers.slip_date IS NULL
            THEN excluded.slip_last_count
          WHEN my_centers.slip_date = excluded.slip_date
            THEN MAX(my_centers.slip_last_count, excluded.slip_last_count)
          WHEN my_centers.slip_date > excluded.slip_date
            THEN my_centers.slip_last_count
          ELSE excluded.slip_last_count
        END,
        slip_date = CASE
          WHEN excluded.slip_date IS NULL
            THEN my_centers.slip_date
          WHEN my_centers.slip_date IS NULL
            THEN excluded.slip_date
          ELSE MAX(my_centers.slip_date, excluded.slip_date)
        END''';
    await db.rawInsert(upsert, ['c1', 1, 5, '2027-01-01', 4]);
    await db.rawInsert(upsert, ['c1', 0, 6, '2027-01-01', 2]);
    expect(await db.query('my_centers'), [
      {
        'center_id': 'c1',
        'is_primary': 0,
        'agent_number': 6,
        'slip_date': '2027-01-01',
        'slip_last_count': 4,
      },
    ]);

    // `COUNT(*) FILTER`: SQLite 3.30.
    await db.execute('CREATE TABLE due_pickups (status TEXT)');
    for (final status in ['COLLECTED', 'COLLECTED', 'PLANNED', 'CANCELLED']) {
      await db.insert('due_pickups', {'status': status});
    }
    expect(
      await db.rawQuery('''
        SELECT
          COUNT(*) FILTER (WHERE status = 'COLLECTED') AS collected,
          COUNT(*) FILTER (WHERE status NOT IN ('CANCELLED')) AS planned
        FROM due_pickups'''),
      [
        {'collected': 2, 'planned': 3},
      ],
    );

    // `json_each` and `json_extract`: in the phone's SQLite from Android 14.
    await db.execute('CREATE TABLE trip_stops (entry_lines TEXT)');
    await db.insert('trip_stops', {
      'entry_lines':
          '[{"unit":"KG","quantity":2.5},{"unit":"KG","quantity":4},'
          '{"unit":"PCS","quantity":3}]',
    });
    expect(
      await db.rawQuery(r'''
        SELECT json_extract(l.value, '$.unit') AS unit,
          SUM(json_extract(l.value, '$.quantity')) AS total
        FROM trip_stops s, json_each(s.entry_lines) l
        GROUP BY unit ORDER BY unit'''),
      [
        {'unit': 'KG', 'total': 6.5},
        {'unit': 'PCS', 'total': 3},
      ],
    );
  });

  test(
    "the switch keeps the phone's databases folder and the file in it",
    () async {
      // A database the installed app already has, in the phone's folder.
      final existingPath = p.join(phoneFolder.path, 'eerl_local.db');
      final existing = await databaseFactoryFfi.openDatabase(existingPath);
      await existing.execute('CREATE TABLE outbox (id TEXT PRIMARY KEY)');
      await existing.insert('outbox', {'id': 'unsent-1'});
      await existing.close();

      final bundled = createDatabaseFactoryFfi();
      final switched = await LocalSqliteEngine.switchToBundled(
        pluginFactory: _PluginFolder(phoneFolder.path),
        bundledFactory: bundled,
      );

      expect(switched, isTrue);
      expect(identical(databaseFactory, bundled), isTrue);
      // What `AppDatabase` and the item image cache ask for.
      expect(await getDatabasesPath(), phoneFolder.path);

      final db = await openDatabase(
        p.join(await getDatabasesPath(), 'eerl_local.db'),
      );
      addTearDown(db.close);
      expect(db.path, existingPath);
      expect(await db.query('outbox'), [
        {'id': 'unsent-1'},
      ]);
    },
  );

  test(
    'a bundled SQLite that does not load leaves the plugin in use',
    () async {
      final broken = _BrokenBundled();
      final switched = await LocalSqliteEngine.switchToBundled(
        pluginFactory: _PluginFolder(phoneFolder.path),
        bundledFactory: broken,
      );

      expect(switched, isFalse);
      expect(broken.folderChanged, isFalse);
      expect(identical(databaseFactoryOrNull, factoryBefore), isTrue);
    },
  );
}
