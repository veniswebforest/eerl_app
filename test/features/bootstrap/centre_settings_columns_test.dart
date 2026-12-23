import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// 18 Dec 2026 docs: the new `center_channels` and `collections` columns.
/// Before version 18 a download carrying them stopped with UNKNOWN_COLUMN.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'centre_settings_columns_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  setUp(() async {
    await database.clearDatabaseOnLogout();
    await database.insert(DatabaseTables.centers, {
      'id': 'center-1',
      'name': 'Center One',
    });
  });

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> bootstrap(Map<String, Object?> tables) =>
      BootstrapDatabaseApplier(
        database: database,
      ).apply(BootstrapData.fromJson({'cursor': 'c-1', 'tables': tables}));

  Map<String, Object?> collection({
    Object? printCount = 0,
    String? paidBy = 'CASH',
    String? paidAt,
    int weightGap = 0,
    String updatedAt = '2026-12-18T05:00:00.000Z',
  }) => {
    'id': 'col-1',
    'center_id': 'center-1',
    'agent_id': 'agent-1',
    'agent_name': 'Amit Sharma',
    'channel': 'D2D',
    'status': 'SUBMITTED',
    'slip_number': 'AAN-261218-01-001',
    'paid_by': paidBy,
    'paid_at': paidAt,
    'print_count': printCount,
    'takes_payment': 1,
    'total_amount': 250,
    'handover_photo_urls': '[]',
    'weight_gap': weightGap,
    'updated_at': updatedAt,
  };

  test('a download with every new field is stored', () async {
    await bootstrap({
      'center_channels': {
        'replace': [
          {
            'center_id': 'center-1',
            'channel': 'D2D',
            'show_price': 1,
            'takes_payment': 1,
            'giver_name_required': 0,
            'photos_required': 0,
            'weight_gap_percent': 5.0,
          },
        ],
      },
      'collections': {
        'upserts': [
          collection(
            paidBy: 'UPI',
            paidAt: '2026-12-19T06:30:00.000Z',
            printCount: 2,
            weightGap: 1,
          ),
        ],
      },
    });
    final channel = (await database.query(
      DatabaseTables.centerChannels,
    )).single;
    expect(channel['giver_name_required'], 0);
    expect(channel['photos_required'], 0);
    expect(channel['weight_gap_percent'], 5.0);
    final row = (await database.query(DatabaseTables.collections)).single;
    expect(row['weight_gap'], 1);
    expect(row['paid_by'], 'UPI');
    expect(row['paid_at'], '2026-12-19T06:30:00.000Z');
    expect(row['print_count'], 2);
  });

  test('the print count is never lowered by a later download', () async {
    await bootstrap({
      'collections': {
        'upserts': [collection(printCount: 3)],
      },
    });
    await bootstrap({
      'collections': {
        'upserts': [
          collection(printCount: 1, updatedAt: '2026-12-19T05:00:00.000Z'),
        ],
      },
    });
    final row = (await database.query(DatabaseTables.collections)).single;
    expect(row['print_count'], 3);
    expect(row['updated_at'], '2026-12-19T05:00:00.000Z');
  });

  test('a server without the new fields keeps the defaults', () async {
    final old = collection()
      ..remove('weight_gap')
      ..remove('paid_at')
      ..remove('print_count');
    await bootstrap({
      'center_channels': {
        'replace': [
          {
            'center_id': 'center-1',
            'channel': 'MRF',
            'show_price': 0,
            'takes_payment': 0,
          },
        ],
      },
      'collections': {
        'upserts': [old],
      },
    });
    final channel = (await database.query(
      DatabaseTables.centerChannels,
    )).single;
    expect(channel['giver_name_required'], 1);
    expect(channel['photos_required'], 1);
    expect(channel['weight_gap_percent'], isNull);
    final row = (await database.query(DatabaseTables.collections)).single;
    expect(row['weight_gap'], 0);
    expect(row['paid_at'], isNull);
    expect(row['print_count'], 0);
  });

  test('a version 17 database gains the columns and one reset', () async {
    await database.closeForTesting();
    await deleteDatabase(path);
    final old = await openDatabase(
      path,
      version: 17,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE sync_meta (key TEXT PRIMARY KEY, value TEXT)',
        );
        await db.execute(
          'CREATE TABLE center_channels (center_id TEXT NOT NULL, '
          'channel TEXT NOT NULL, show_price INTEGER NOT NULL, '
          'takes_payment INTEGER NOT NULL, PRIMARY KEY (center_id, channel))',
        );
        await db.execute(
          'CREATE TABLE collections (id TEXT PRIMARY KEY, paid_by TEXT, '
          'updated_at TEXT NOT NULL)',
        );
        await db.insert('center_channels', {
          'center_id': 'center-1',
          'channel': 'D2D',
          'show_price': 1,
          'takes_payment': 1,
        });
        await db.insert('collections', {
          'id': 'kept',
          'paid_by': 'CASH',
          'updated_at': '2026-12-01T00:00:00.000Z',
        });
      },
    );
    await old.close();
    await database.database;
    final channelColumns = await database.rawQuery(
      'PRAGMA table_info(center_channels)',
    );
    expect(
      channelColumns.map((c) => c['name']),
      containsAll([
        'giver_name_required',
        'photos_required',
        'weight_gap_percent',
      ]),
    );
    final channel = (await database.query(
      DatabaseTables.centerChannels,
    )).single;
    expect(channel['giver_name_required'], 1);
    expect(channel['photos_required'], 1);
    final kept = (await database.query(DatabaseTables.collections)).single;
    expect(kept['id'], 'kept');
    expect(kept['weight_gap'], 0);
    expect(kept['paid_at'], isNull);
    expect(kept['print_count'], 0);
    expect(await database.getSyncMeta('centre_settings_refetch_required'), '1');
    await database.closeForTesting();
    await deleteDatabase(path);
  });
}
