import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/outbound/route_sync_trail.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The route trail records what Bootstrap and a scope reset did to
/// `pickup_routes`, without changing what they do.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'route_sync_trail_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> apply(Map<String, Object?> tables, {bool full = false}) =>
      BootstrapDatabaseApplier(database: db).apply(
        BootstrapData.fromJson({'cursor': 'c', 'full': full, 'tables': tables}),
      );

  test('upserts, server deletes and a scope reset are noted', () async {
    await apply({
      'pickup_routes': {
        'upserts': [
          {
            'id': 'r-1',
            'name': 'Route A',
            'supervisor_id': 'u',
            'warehouse_id': 'w',
            'shift_id': 's',
            'vehicle_kind': 'OWN',
            'is_active': true,
          },
        ],
      },
    }, full: true);
    // A page without routes changes nothing and is not noted.
    await apply({});
    await apply({
      'pickup_routes': {
        'deletes': ['r-1'],
      },
    });
    // Behaviour is unchanged: the server's delete still applies.
    expect(await db.query('pickup_routes'), isEmpty);
    await db.scopeReset();

    final trail = await RouteSyncTrail.read(await db.database);
    expect(trail.map((e) => e['event']), [
      'bootstrap',
      'bootstrap',
      'scope_reset',
    ]);
    expect(trail[0], containsPair('full', true));
    expect(trail[0], containsPair('upserts', 1));
    expect(trail[0], containsPair('after', 1));
    expect(trail[1], containsPair('deletes', 1));
    expect(trail[1]['deletedIds'], ['r-1']);
    expect(trail[1], containsPair('before', 1));
    expect(trail[1], containsPair('after', 0));
    expect(trail.every((e) => e['at'] != null), isTrue);
  });
}
