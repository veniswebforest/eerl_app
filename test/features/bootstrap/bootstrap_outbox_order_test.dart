import 'dart:io';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_remote_service.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_repository.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/bootstrap/service/item_image_cache_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  late String databasePath;
  late Directory imageDirectory;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    databasePath = p.join(
      await getDatabasesPath(),
      'bootstrap_outbox_order_test.db',
    );
    AppDatabase.setDatabasePathForTesting(databasePath);
    await deleteDatabase(databasePath);
    imageDirectory = await Directory.systemTemp.createTemp(
      'bootstrap_outbox_order_',
    );
  });

  setUp(() => database.clearDatabaseOnLogout());

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(databasePath);
    await imageDirectory.delete(recursive: true);
  });

  // QA report, App 1 (29 Dec 2026): one record the server refused stopped
  // every download for good. The docs: mark it failed, show the message,
  // carry on with the rest.
  test('a refused outbox row does not stop Bootstrap', () async {
    await _insertOutbox(database, status: 'failed');
    final gateway = _RecordingGateway();
    final service = _service(
      database,
      gateway,
      imageDirectory,
      beforeBootstrap: () async {},
    );

    await service.triggerBootstrap(trigger: BootstrapTrigger.localMutation);

    expect(gateway.fetchCount, 1);
    // It stays in the queue until the person retries or discards it.
    expect(await database.query(DatabaseTables.outbox), hasLength(1));
  });

  test('nor does a change queued behind it for the same record', () async {
    await _insertOutbox(database, status: 'failed');
    await _insertOutbox(database, status: 'queued');
    final gateway = _RecordingGateway();
    final service = _service(
      database,
      gateway,
      imageDirectory,
      beforeBootstrap: () async {},
    );

    await service.triggerBootstrap(trigger: BootstrapTrigger.localMutation);

    expect(gateway.fetchCount, 1);
  });

  test('a change that can still be sent holds Bootstrap back', () async {
    await _insertOutbox(database, status: 'failed');
    await _insertOutbox(database, status: 'queued', entityId: 'request-2');
    final gateway = _RecordingGateway();
    final service = _service(
      database,
      gateway,
      imageDirectory,
      beforeBootstrap: () async {},
    );

    await service.triggerBootstrap(trigger: BootstrapTrigger.localMutation);

    expect(gateway.fetchCount, 0);
  });

  test('calls Bootstrap only after outgoing sync empties the queue', () async {
    await _insertOutbox(database, status: 'queued');
    final events = <String>[];
    final gateway = _RecordingGateway(onFetch: () => events.add('bootstrap'));
    final service = _service(
      database,
      gateway,
      imageDirectory,
      beforeBootstrap: () async {
        events.add('outbox');
        await database.delete(DatabaseTables.outbox);
      },
    );

    await service.triggerBootstrap(trigger: BootstrapTrigger.localMutation);

    expect(events, ['outbox', 'bootstrap']);
    expect(gateway.fetchCount, 1);
    expect(await database.query(DatabaseTables.outbox), isEmpty);
  });

  test('app open sends every outbox API before Bootstrap', () async {
    await _insertOutbox(database, status: 'queued');
    await _insertOutbox(database, status: 'failed');
    final events = <String>[];
    final gateway = _RecordingGateway(onFetch: () => events.add('bootstrap'));
    final service = _service(
      database,
      gateway,
      imageDirectory,
      beforeBootstrap: () async {
        final rows = await database.query(
          DatabaseTables.outbox,
          orderBy: 'seq ASC',
        );
        for (final row in rows) {
          events.add('outbox');
          await database.delete(
            DatabaseTables.outbox,
            where: 'seq = ?',
            whereArgs: [row['seq']],
          );
        }
      },
    );

    await service.triggerBootstrap(trigger: BootstrapTrigger.appOpen);

    expect(events, ['outbox', 'outbox', 'bootstrap']);
    expect(gateway.fetchCount, 1);
  });

  // QA report, App 5 and 35: the office switches phone access off. The docs
  // (1 Dec 2026): show the server's message, keep the outbox, go to sign-in.
  test('"access switched off" from Bootstrap ends the session and keeps the '
      'server\'s sentence', () async {
    var cleared = 0;
    final service = BootstrapSyncService.forTesting(
      gateway: _RefusingGateway(),
      database: database,
      itemImageCache: ItemImageCacheService(
        database: database,
        directoryProvider: () async => imageDirectory,
      ),
      accessTokenProvider: () async => 'test-token',
      onSessionExpired: () async => cleared++,
    );

    await service.triggerBootstrap(trigger: BootstrapTrigger.appResume);

    expect(service.sessionExpired, isTrue);
    expect(cleared, 1);
    expect(service.takeSessionEndMessage(), _accessOffMessage);
    // Given once.
    expect(service.takeSessionEndMessage(), isNull);
  });

  test('the same answer to a queued change ends the session too, and the '
      'change stays', () async {
    await _insertOutbox(database, status: 'queued');
    var cleared = 0;
    final gateway = _RecordingGateway();
    final service = BootstrapSyncService.forTesting(
      gateway: gateway,
      database: database,
      itemImageCache: ItemImageCacheService(
        database: database,
        directoryProvider: () async => imageDirectory,
      ),
      accessTokenProvider: () async => 'test-token',
      onSessionExpired: () async => cleared++,
      outboxSessionRefusal: () => const BootstrapApiException(
        message: _accessOffMessage,
        code: 'ACCOUNT_SUSPENDED',
        statusCode: 403,
      ),
    );

    await service.triggerBootstrap(trigger: BootstrapTrigger.localMutation);

    expect(gateway.fetchCount, 0);
    expect(service.sessionExpired, isTrue);
    expect(cleared, 1);
    expect(service.takeSessionEndMessage(), _accessOffMessage);
    expect(await database.query(DatabaseTables.outbox), hasLength(1));
  });

  test('refuses logout reset while an outbox row remains', () async {
    await _insertOutbox(database, status: 'failed');
    final service = _service(database, _RecordingGateway(), imageDirectory);

    await expectLater(service.clearForLogout(), throwsStateError);

    expect(await database.query(DatabaseTables.outbox), hasLength(1));
  });
}

BootstrapSyncService _service(
  AppDatabase database,
  BootstrapGateway gateway,
  Directory imageDirectory, {
  Future<void> Function()? beforeBootstrap,
}) => BootstrapSyncService.forTesting(
  gateway: gateway,
  database: database,
  itemImageCache: ItemImageCacheService(
    database: database,
    directoryProvider: () async => imageDirectory,
  ),
  accessTokenProvider: () async => 'test-token',
  internetAccessChecker: () async => true,
  beforeBootstrap: beforeBootstrap,
);

Future<void> _insertOutbox(
  AppDatabase database, {
  required String status,
  String entityId = 'request-1',
}) => database.insert(DatabaseTables.outbox, {
  'method': 'PUT',
  'path': '/cash-requests/$entityId',
  'entity': DatabaseTables.cashRequests,
  'entity_id': entityId,
  'kind': 'create',
  'status': status,
  'created_at': '2026-10-09T00:00:00.000Z',
});

const _accessOffMessage =
    'Your phone app access is switched off. Ask your office to switch it on.';

class _RefusingGateway implements BootstrapGateway {
  @override
  Future<BootstrapResponse> fetch({
    required String accessToken,
    String? since,
  }) async => throw const BootstrapApiException(
    message: _accessOffMessage,
    code: 'PHONE_ACCESS_OFF',
    statusCode: 403,
  );
}

class _RecordingGateway implements BootstrapGateway {
  _RecordingGateway({this.onFetch});

  final void Function()? onFetch;
  int fetchCount = 0;

  @override
  Future<BootstrapResponse> fetch({
    required String accessToken,
    String? since,
  }) async {
    fetchCount++;
    onFetch?.call();
    return const BootstrapResponse(
      data: BootstrapData(
        cursor: 'cursor-1',
        hasMore: false,
        full: false,
        serverTime: null,
        me: null,
        tables: {},
      ),
    );
  }
}
