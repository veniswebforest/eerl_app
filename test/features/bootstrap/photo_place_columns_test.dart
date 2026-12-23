import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// 23 Dec 2026 docs: `collections.photo_away` from the server, and when and
/// where each photo was taken (phone only). Before version 19 a download
/// carrying `photo_away` stopped the whole sync with UNKNOWN_COLUMN.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'photo_place_columns_test.db');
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

  Map<String, Object?> collection({int? photoAway}) => {
    'id': 'col-1',
    'center_id': 'center-1',
    'agent_id': 'agent-1',
    'agent_name': 'Amit Sharma',
    'channel': 'D2D',
    'status': 'SUBMITTED',
    'slip_number': 'AAN-261223-01-001',
    'paid_by': 'CASH',
    'takes_payment': 1,
    'total_amount': 250,
    'handover_photo_urls': '[]',
    'weight_gap': 0,
    'photo_away': ?photoAway,
    'updated_at': '2026-12-23T05:00:00.000Z',
  };

  test('a download with photo_away is stored', () async {
    await bootstrap({
      'collections': {
        'upserts': [collection(photoAway: 1)],
      },
    });
    final row = (await database.query(DatabaseTables.collections)).single;
    expect(row['photo_away'], 1);

    await bootstrap({
      'collections': {
        'upserts': [collection(photoAway: 0)],
      },
    });
    final again = (await database.query(DatabaseTables.collections)).single;
    expect(again['photo_away'], 0);
  });

  test('a server without photo_away keeps 0', () async {
    await bootstrap({
      'collections': {
        'upserts': [collection()],
      },
    });
    final row = (await database.query(DatabaseTables.collections)).single;
    expect(row['photo_away'], 0);
  });

  test('a photo keeps when and where it was taken', () async {
    await database.insert(DatabaseTables.photos, {
      'id': 'photo-1',
      'owner_table': 'collection_items',
      'owner_id': 'line-1',
      'field': 'item',
      'purpose': 'COLLECTION_LINE',
      'content_type': 'image/jpeg',
      'local_path': '/tmp/p.jpg',
      'status': 'local',
      'created_at': '2026-12-23T05:10:00.000Z',
      'captured_at': '2026-12-23T05:10:00.000Z',
      'gps_lat': 21.1704,
      'gps_lng': 72.8301,
      'gps_accuracy_m': 12.5,
    });
    final row = (await database.query(DatabaseTables.photos)).single;
    expect(row['captured_at'], '2026-12-23T05:10:00.000Z');
    expect(row['gps_lat'], 21.1704);
    expect(row['gps_lng'], 72.8301);
    expect(row['gps_accuracy_m'], 12.5);
  });

  test('a version 18 database gains the columns, rows kept', () async {
    await database.closeForTesting();
    await deleteDatabase(path);
    final old = await openDatabase(
      path,
      version: 18,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE sync_meta (key TEXT PRIMARY KEY, value TEXT)',
        );
        await db.execute(
          'CREATE TABLE collections (id TEXT PRIMARY KEY, '
          'updated_at TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE photos (id TEXT PRIMARY KEY, status TEXT NOT NULL, '
          'created_at TEXT NOT NULL)',
        );
        await db.insert('collections', {
          'id': 'kept',
          'updated_at': '2026-12-01T00:00:00.000Z',
        });
        await db.insert('photos', {
          'id': 'queued',
          'status': 'local',
          'created_at': '2026-12-01T00:00:00.000Z',
        });
      },
    );
    await old.close();
    await database.database;
    final kept = (await database.query(DatabaseTables.collections)).single;
    expect(kept['id'], 'kept');
    expect(kept['photo_away'], 0);
    final queued = (await database.query(DatabaseTables.photos)).single;
    expect(queued['id'], 'queued');
    expect(queued['captured_at'], isNull);
    expect(queued['gps_lat'], isNull);
    expect(queued['gps_lng'], isNull);
    expect(queued['gps_accuracy_m'], isNull);
    // No scope reset for this change.
    expect(
      await database.getSyncMeta('centre_settings_refetch_required'),
      isNull,
    );
    await database.closeForTesting();
    await deleteDatabase(path);
  });
}
