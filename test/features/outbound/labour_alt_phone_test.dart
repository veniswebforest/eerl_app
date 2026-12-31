import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/free_staff_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Outbound doc: a labourer's alternative number with whose it is (23 Dec
/// 2026), stored from version 24; and who is free for a trip, asked online.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'labour_alt_phone_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  test('a download stores a labourer\'s second number', () async {
    await BootstrapDatabaseApplier(database: database).apply(
      BootstrapData.fromJson({
        'cursor': 'c-1',
        'tables': {
          'warehouses': {
            'replace': [
              {'id': 'w-1', 'name': 'Sachin', 'code': 'SCH'},
            ],
          },
          'warehouse_labour': {
            'replace': [
              {
                'id': 'l-1',
                'warehouse_id': 'w-1',
                'name': 'Ramesh Vasava',
                'phone': null,
                'alt_phone': '9876500011',
                'alt_phone_relation': 'SON',
              },
            ],
          },
        },
      }),
    );
    final row = (await database.query('warehouse_labour')).single;
    expect(row['phone'], isNull);
    expect(row['alt_phone'], '9876500011');
    expect(row['alt_phone_relation'], 'SON');
  });

  test('a version 23 phone gains the columns and keeps its labour', () async {
    await database.closeForTesting();
    await deleteDatabase(path);
    final old = await openDatabase(
      path,
      version: 23,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE warehouse_labour (id TEXT PRIMARY KEY, number TEXT, '
          'warehouse_id TEXT NOT NULL, name TEXT NOT NULL, phone TEXT, '
          'id_number TEXT, photo_url TEXT, id_proof_url TEXT, '
          'is_active INTEGER NOT NULL DEFAULT 1)',
        );
        await db.insert('warehouse_labour', {
          'id': 'kept',
          'warehouse_id': 'w-1',
          'name': 'Kept Person',
        });
      },
    );
    await old.close();
    final kept = (await database.query('warehouse_labour')).single;
    expect(kept['id'], 'kept');
    expect(kept.containsKey('alt_phone'), isTrue);
    expect(kept['alt_phone_relation'], isNull);
  });

  group('free staff', () {
    final paths = <String>[];
    FreeStaffService service(Object? body, {int status = 200}) =>
        FreeStaffService(
          accessToken: () async => 'token',
          client: MockClient((request) async {
            paths.add(request.url.path);
            return http.Response(
              body is String ? body : jsonEncode(body),
              status,
            );
          }),
        );

    test('reads the ids of the free drivers and labour', () async {
      final free = await service({
        'data': {
          'vehicles': [
            {'id': 'v-1'},
          ],
          'drivers': [
            {'userId': 'u-1', 'name': 'Ravi'},
          ],
          'labour': [
            {'id': 'l-1', 'name': 'Mohan'},
          ],
        },
      }).fetch('t-1');
      expect(paths.last, endsWith('/mobile/pickup-trips/t-1/free-staff'));
      expect(free!.driverIds, {'u-1'});
      expect(free.labourIds, {'l-1'});
    });

    test('nothing when refused or not understood', () async {
      expect(await service({}, status: 404).fetch('t-1'), isNull);
      expect(await service('not json').fetch('t-1'), isNull);
      final odd = await service({
        'data': {'drivers': 'none'},
      }).fetch('t-1');
      expect(odd!.driverIds, isNull);
      expect(odd.labourIds, isNull);
    });
  });
}
