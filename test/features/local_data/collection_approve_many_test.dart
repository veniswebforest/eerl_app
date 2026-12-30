import 'dart:convert';

import 'package:eerl_app/core/constants/app_constants.dart';
import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/bootstrap/service/outgoing_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Supervisor, SUP-M02 (the docs of 18 Dec 2026; the user's request of
/// 30 Dec): several waiting collections are decided together.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  final repository = EerlLocalRepository.instance;
  late String databasePath;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    databasePath = p.join(
      await getDatabasesPath(),
      'collection_approve_many_test.db',
    );
    AppDatabase.setDatabasePathForTesting(databasePath);
    await deleteDatabase(databasePath);
  });

  Future<void> collection(String id, {String status = 'SUBMITTED'}) =>
      database.insert(DatabaseTables.collections, {
        'id': id,
        'center_id': 'center-1',
        'agent_id': 'agent-1',
        'agent_name': 'Agent One',
        'channel': 'D2D',
        'status': status,
        'handover_photo_urls': '[]',
        'updated_at': '2026-12-30T05:00:00.000Z',
        'sync_state': 'synced',
      });

  Future<Map<String, Object?>> row(String id) async => (await database.query(
    DatabaseTables.collections,
    where: 'id = ?',
    whereArgs: [id],
  )).single;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      AppConstants.accessTokenKey: 'supervisor-token',
    });
    await database.clearDatabaseOnLogout();
    await database.insert(DatabaseTables.centers, {
      'id': 'center-1',
      'name': 'Center One',
    });
    await database.setSyncMeta('active_center_id', 'center-1');
    await database.setSyncMeta('user_id', 'supervisor-1');
    await database.setSyncMeta('user_name', 'Supervisor One');
    await database.setSyncMeta('cursor', '6161.f20261230');
    await collection('c-1');
    await collection('c-2');
    await collection('c-3');
    await collection('c-done', status: 'APPROVED');
  });

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(databasePath);
  });

  OutgoingSyncService sender(MockClient client) => OutgoingSyncService(
    database: database,
    client: client,
    internetAccessChecker: () async => true,
  );

  test('several are approved on the phone and queued as one call', () async {
    final count = await repository.approveCollections([
      'c-1',
      'c-2',
      'c-done', // decided already: left out
      'c-1', // ticked twice: once
    ]);

    expect(count, 2);
    for (final id in ['c-1', 'c-2']) {
      final saved = await row(id);
      expect(saved['status'], 'APPROVED');
      expect(saved['verified_by_name'], 'Supervisor One');
      expect(saved['sync_state'], 'pending');
    }
    expect((await row('c-3'))['status'], 'SUBMITTED');
    expect((await row('c-done'))['sync_state'], 'synced');

    final outbox = (await database.query(DatabaseTables.outbox)).single;
    expect(outbox['method'], 'POST');
    expect(outbox['path'], '/collections/approve');
    expect(outbox['kind'], 'approve_many');
    expect(jsonDecode(outbox['body']! as String), {
      'ids': ['c-1', 'c-2'],
    });
  });

  test('one alone goes as a single approve', () async {
    expect(await repository.approveCollections(['c-3']), 1);
    final outbox = (await database.query(DatabaseTables.outbox)).single;
    expect(outbox['path'], '/collections/c-3/approve');
    expect(outbox['kind'], 'approve');
  });

  test('when the call lands every id it carried is synced, a skipped one '
      'too', () async {
    await repository.approveCollections(['c-1', 'c-2']);
    final calls = <String>[];
    await sender(
      MockClient((request) async {
        calls.add('${request.method} ${request.url.path}');
        expect(jsonDecode(request.body), {
          'ids': ['c-1', 'c-2'],
        });
        return http.Response(
          jsonEncode({
            'data': {
              'approved': [
                {'id': 'c-1', 'slipNumber': 'TST-261230-01-001'},
              ],
              'skipped': [
                {'id': 'c-2', 'code': 'NOT_PENDING', 'message': 'Already.'},
              ],
            },
          }),
          200,
        );
      }),
    ).drain();

    expect(calls.single, endsWith('/collections/approve'));
    expect(await database.query(DatabaseTables.outbox), isEmpty);
    expect((await row('c-1'))['sync_state'], 'synced');
    expect((await row('c-2'))['sync_state'], 'synced');
  });

  test('a server without the call (404): the same approvals go one by '
      'one', () async {
    await repository.approveCollections(['c-1', 'c-2']);
    final calls = <String>[];
    await sender(
      MockClient((request) async {
        final path = request.url.path.split('/mobile').last;
        calls.add('${request.method} $path');
        if (path.endsWith('/collections/approve')) {
          return http.Response(
            jsonEncode({
              'error': {'code': 'NOT_FOUND', 'message': 'Not found'},
            }),
            404,
          );
        }
        return http.Response(jsonEncode({'data': <String, Object?>{}}), 200);
      }),
    ).drain();

    expect(calls.first, endsWith('/collections/approve'));
    expect(calls.skip(1).map((call) => call.split('/collections/').last), [
      'c-1/approve',
      'c-2/approve',
    ]);
    expect(await database.query(DatabaseTables.outbox), isEmpty);
    expect((await row('c-1'))['status'], 'APPROVED');
    expect((await row('c-1'))['sync_state'], 'synced');
    expect((await row('c-2'))['sync_state'], 'synced');
  });

  test('refused (403): it waits in Sync Data, and Discard keeps the '
      'collections', () async {
    await repository.approveCollections(['c-1', 'c-2']);
    final service = sender(
      MockClient(
        (_) async => http.Response(
          jsonEncode({
            'error': {'code': 'FORBIDDEN', 'message': 'Not permitted.'},
          }),
          403,
        ),
      ),
    );
    await service.drain();

    final failed = (await database.query(DatabaseTables.outbox)).single;
    expect(failed['status'], 'failed');
    expect((await row('c-1'))['sync_state'], 'failed');
    expect((await row('c-2'))['sync_state'], 'failed');

    expect(await service.discardFailedItem(failed['seq']! as int), isTrue);
    expect(await database.query(DatabaseTables.outbox), isEmpty);
    // The agents' slips are still there; the full download corrects them.
    expect((await row('c-1'))['sync_state'], 'synced');
    expect((await row('c-2'))['sync_state'], 'synced');
    expect(await database.getSyncMeta('cursor'), '');
  });

  test('several are rejected with the same reasons, each with its own '
      'call', () async {
    final count = await repository.rejectCollections(
      ['c-1', 'c-2', 'c-done'],
      'Weight Mismatch',
      remarks: 'Weighed again.',
    );

    expect(count, 2);
    expect((await row('c-1'))['status'], 'REJECTED');
    expect((await row('c-2'))['rejection_reason'], 'Weight Mismatch');
    expect((await row('c-done'))['status'], 'APPROVED');
    final paths = (await database.query(
      DatabaseTables.outbox,
    )).map((item) => item['path']).toList();
    expect(paths, ['/collections/c-1/reject', '/collections/c-2/reject']);
  });
}
