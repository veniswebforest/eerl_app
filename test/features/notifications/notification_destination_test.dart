import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/notifications/model/notification_destination.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// QA report, App 23 (29 Dec 2026): a tap on a notification opened nothing.
/// The server's links are `eerl://collections/<id>` and the like.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'notification_destination.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  setUp(() async {
    await database.clearDatabaseOnLogout();
    await database.insert(DatabaseTables.centers, {
      'id': 'center-1',
      'name': 'Center One',
    });
    await database.setSyncMeta('active_center_id', 'center-1');
    await database.insert(DatabaseTables.collections, {
      'id': 'collection-1',
      'center_id': 'center-1',
      'agent_id': 'agent-1',
      'agent_name': 'Amit Sharma',
      'channel': 'D2D',
      'status': 'REJECTED',
      'handover_photo_urls': '[]',
      'updated_at': '2026-12-30T05:00:00.000Z',
      'sync_state': 'synced',
    });
  });

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  NotificationModel note(String? link) => NotificationModel(
    id: 'n-1',
    type: 'COLLECTION_VERIFIED',
    title: 'Collection rejected',
    deepLink: link,
    otherRole: false,
    createdAt: '2026-12-30T08:00:00.000Z',
    syncState: 'synced',
  );

  test('a collection link opens that slip: the agent\'s page, or the '
      'supervisor\'s', () async {
    final agent = await NotificationDestination.of(
      note('eerl://collections/collection-1'),
      supervisor: false,
    );
    expect(agent?.route, AppRoutes.collectionDetail);
    expect(agent?.extra, 'collection-1');

    final supervisor = await NotificationDestination.of(
      note('eerl://collections/collection-1'),
      supervisor: true,
    );
    expect(supervisor?.route, AppRoutes.verificationDetail);
    expect(supervisor?.extra, 'collection-1');
  });

  test('a record the phone does not hold opens its list', () async {
    final missing = await NotificationDestination.of(
      note('eerl://collections/not-here'),
      supervisor: false,
    );
    expect(missing?.route, AppRoutes.collectionRecords);
    expect(missing?.extra, isNull);

    final transfer = await NotificationDestination.of(
      note('eerl://transfers/not-here'),
      supervisor: false,
    );
    expect(transfer?.route, AppRoutes.transferRequests);
  });

  // Seen on the phone, 30 Dec 2026: "Task done" comes without a link.
  test('no link: the list its type belongs to', () async {
    const done = NotificationModel(
      id: 'n-2',
      type: 'TASK_COMPLETED',
      title: 'Task done',
      otherRole: false,
      createdAt: '2026-12-30T08:00:00.000Z',
      syncState: 'synced',
    );
    expect(
      (await NotificationDestination.of(done, supervisor: true))?.route,
      AppRoutes.supervisorTasks,
    );
    expect(
      (await NotificationDestination.of(done, supervisor: false))?.route,
      AppRoutes.tasks,
    );
  });

  test(
    'the phone\'s own path still opens; an unknown one opens nothing',
    () async {
      expect(
        (await NotificationDestination.of(
          note('/tasks'),
          supervisor: false,
        ))?.route,
        AppRoutes.tasks,
      );
      // A slip's notice without a link: the agent's Records.
      expect(
        (await NotificationDestination.of(
          note(null),
          supervisor: false,
        ))?.route,
        AppRoutes.collectionRecords,
      );
      expect(
        await NotificationDestination.of(
          note('eerl://something-new/1'),
          supervisor: false,
        ),
        isNull,
      );
    },
  );
}
