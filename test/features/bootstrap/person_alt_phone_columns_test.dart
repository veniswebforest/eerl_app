import 'package:eerl_app/core/constants/app_constants.dart';
import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// 23 Dec 2026 docs: a ragpicker or MRF person may have no mobile, and a
/// second number with whose it is. Before version 20 a download carrying
/// `alt_phone` stopped the whole sync with UNKNOWN_COLUMN.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'person_alt_phone_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      AppConstants.accessTokenKey: 'alt-phone-token',
    });
    await database.clearDatabaseOnLogout();
    await database.insert(DatabaseTables.centers, {
      'id': 'center-1',
      'name': 'Center One',
    });
    await database.setSyncMeta('active_center_id', 'center-1');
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

  test('a download with no mobile and a second number is stored', () async {
    await bootstrap({
      'ragpickers': {
        'replace': [
          {
            'id': 'rag-1',
            'number': 'AAN-RPK-0002',
            'center_id': 'center-1',
            'name': 'Ramesh Kumar',
            'phone': null,
            'alt_phone': '9876500011',
            'alt_phone_relation': 'SON',
            'id_number': null,
            'photo_url': null,
            'zone_id': null,
            'is_active': 1,
          },
        ],
      },
      'mrf_people': {
        'replace': [
          {
            'id': 'mrf-1',
            'number': 'AAN-MRF-0002',
            'center_id': 'center-1',
            'name': 'Sunil Patel',
            'phone': null,
            'alt_phone': '+919876500012',
            'alt_phone_relation': 'WIFE',
            'id_number': null,
            'photo_url': null,
            'zone_id': null,
            'is_active': 1,
            'role': 'LABOUR',
          },
        ],
      },
    });
    final ragpicker = (await database.query(DatabaseTables.ragpickers)).single;
    expect(ragpicker['phone'], isNull);
    expect(ragpicker['alt_phone'], '9876500011');
    expect(ragpicker['alt_phone_relation'], 'SON');
    final person = (await database.query(DatabaseTables.mrfPeople)).single;
    expect(person['alt_phone'], '+919876500012');
    expect(person['alt_phone_relation'], 'WIFE');

    // The models and the lists still read a person with no mobile.
    final models = await EerlLocalRepository.instance.getRagpickers(
      centerId: 'center-1',
    );
    expect(models.single.phone, isNull);
  });

  test('a server without the columns leaves them empty', () async {
    await bootstrap({
      'ragpickers': {
        'replace': [
          {
            'id': 'rag-1',
            'center_id': 'center-1',
            'name': 'Ramesh Kumar',
            'phone': '9876500010',
            'is_active': 1,
          },
        ],
      },
    });
    final ragpicker = (await database.query(DatabaseTables.ragpickers)).single;
    expect(ragpicker['alt_phone'], isNull);
    expect(ragpicker['alt_phone_relation'], isNull);
  });

  test('editing a ragpicker on the phone keeps the second number', () async {
    await database.insert(DatabaseTables.ragpickers, {
      'id': 'rag-1',
      'number': 'AAN-RPK-0002',
      'center_id': 'center-1',
      'name': 'Ramesh Kumar',
      'phone': '9876500010',
      'alt_phone': '9876500011',
      'alt_phone_relation': 'SON',
      'is_active': 1,
      'sync_state': 'synced',
    });
    await EerlLocalRepository.instance.saveRagpicker(
      const RagpickerModel(
        id: 'rag-1',
        number: 'AAN-RPK-0002',
        centerId: 'center-1',
        name: 'Ramesh Kumar Yadav',
        phone: '9876500010',
        isActive: true,
        syncState: 'synced',
      ),
    );
    final ragpicker = (await database.query(DatabaseTables.ragpickers)).single;
    expect(ragpicker['name'], 'Ramesh Kumar Yadav');
    expect(ragpicker['alt_phone'], '9876500011');
    expect(ragpicker['alt_phone_relation'], 'SON');
  });

  test(
    'a version 19 database gains the columns and keeps its people',
    () async {
      await database.closeForTesting();
      await deleteDatabase(path);
      final old = await openDatabase(
        path,
        version: 19,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE ragpickers (id TEXT PRIMARY KEY, center_id TEXT NOT '
            'NULL, name TEXT NOT NULL, phone TEXT, is_active INTEGER NOT NULL, '
            "sync_state TEXT NOT NULL DEFAULT 'synced')",
          );
          await db.execute(
            'CREATE TABLE mrf_people (id TEXT PRIMARY KEY, center_id TEXT NOT '
            'NULL, name TEXT NOT NULL, phone TEXT, is_active INTEGER NOT NULL, '
            "role TEXT NOT NULL, sync_state TEXT NOT NULL DEFAULT 'synced')",
          );
          await db.insert('ragpickers', {
            'id': 'kept',
            'center_id': 'center-1',
            'name': 'Kept Person',
            'phone': '9876500010',
            'is_active': 1,
          });
        },
      );
      await old.close();
      await database.database;
      for (final table in const ['ragpickers', 'mrf_people']) {
        final columns = await database.rawQuery('PRAGMA table_info($table)');
        expect(
          columns.map((c) => c['name']),
          containsAll(['alt_phone', 'alt_phone_relation']),
          reason: table,
        );
      }
      final kept = (await database.query(DatabaseTables.ragpickers)).single;
      expect(kept['id'], 'kept');
      expect(kept['alt_phone'], isNull);
      await database.closeForTesting();
      await deleteDatabase(path);
    },
  );
}
