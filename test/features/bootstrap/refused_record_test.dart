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

/// QA report, App 1 (29 Dec 2026): a record the server refuses must say
/// why, leave the rest of the queue moving, and be the person's to discard.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'refused_record_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      AppConstants.accessTokenKey: 'refused-test-token',
    });
    await db.clearDatabaseOnLogout();
    await db.setSyncMeta('cursor', '6161.f20261224');
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  OutgoingSyncService service(http.Client client) => OutgoingSyncService(
    database: db,
    client: client,
    internetAccessChecker: () async => true,
  );

  Future<void> vehicle(String id, String plate) => db.insert(
    DatabaseTables.vehicles,
    {'id': id, 'plate_number': plate, 'is_active': 1, 'sync_state': 'pending'},
  );

  Future<void> queueVehicle(String id, String plate) =>
      db.insert(DatabaseTables.outbox, {
        'method': 'PUT',
        'path': '/vehicles/$id',
        'body': jsonEncode({'plateNumber': plate}),
        'entity': DatabaseTables.vehicles,
        'entity_id': id,
        'kind': 'upsert',
        'status': 'queued',
        'attempts': 0,
        'created_at': '2026-12-30T05:00:00.000Z',
      });

  /// Refuses the vehicle whose number is taken, accepts the other.
  MockClient server(List<String> calls) => MockClient((request) async {
    calls.add('${request.method} ${request.url.path.split('/mobile').last}');
    if (request.url.path.endsWith('/vehicles/v-taken')) {
      return http.Response(
        jsonEncode({
          'error': {
            'code': 'INVALID_VEHICLE',
            'message': 'Some details of the vehicle need fixing.',
            'details': [
              {
                'field': 'plateNumber',
                'code': 'DUPLICATE_PLATE',
                'message': 'This vehicle number is already in use.',
              },
            ],
          },
        }),
        422,
      );
    }
    return http.Response(
      jsonEncode({
        'data': {'id': 'v-free', 'plateNumber': 'GJ-00-CL-0002'},
      }),
      200,
    );
  });

  test('a refused record keeps the server\'s reason and the next one is '
      'still sent', () async {
    await vehicle('v-taken', 'GJ-00-TT-0001');
    await vehicle('v-free', 'GJ-00-CL-0002');
    await queueVehicle('v-taken', 'GJ-00-TT-0001');
    await queueVehicle('v-free', 'GJ-00-CL-0002');
    final calls = <String>[];

    await service(server(calls)).drain();

    expect(calls, ['PUT /vehicles/v-taken', 'PUT /vehicles/v-free']);
    final failed = await EerlLocalRepository.instance.getFailedOutboxItems();
    expect(failed, hasLength(1));
    expect(failed.single.entityId, 'v-taken');
    expect(failed.single.errorCode, 'HTTP 422 DUPLICATE_PLATE');
    expect(
      failed.single.serverMessage,
      'This vehicle number is already in use.',
    );
    // Only the refused one is left in the queue.
    expect(await db.query(DatabaseTables.outbox), hasLength(1));
    final row = await db.query(
      DatabaseTables.vehicles,
      where: 'id = ?',
      whereArgs: ['v-taken'],
    );
    expect(row.single['sync_state'], 'failed');
  });

  test(
    'discard removes the refused change and asks for a full download',
    () async {
      await vehicle('v-taken', 'GJ-00-TT-0001');
      await queueVehicle('v-taken', 'GJ-00-TT-0001');
      // A later change of the same record waits behind the refused one.
      await queueVehicle('v-taken', 'GJ-00-TT-0009');
      final sync = service(server([]));
      await sync.drain();
      final failed = await EerlLocalRepository.instance.getFailedOutboxItems();

      expect(await sync.discardFailedItem(failed.single.seq), isTrue);

      expect(await db.query(DatabaseTables.outbox), isEmpty);
      expect(await db.query(DatabaseTables.vehicles), isEmpty);
      // No cursor: the next download is a full one, so a record the server
      // does have comes back in its version.
      expect(await db.getSyncMeta('cursor'), anyOf(isNull, isEmpty));
      // Not a refused item any more.
      expect(await sync.discardFailedItem(failed.single.seq), isFalse);
    },
  );

  test('the reason stays readable while a manual retry runs', () async {
    await vehicle('v-taken', 'GJ-00-TT-0001');
    await queueVehicle('v-taken', 'GJ-00-TT-0001');
    final sync = service(server([]));
    await sync.drain();

    await sync.retryAllAndDrain();

    final failed = await EerlLocalRepository.instance.getFailedOutboxItems();
    expect(
      failed.single.serverMessage,
      'This vehicle number is already in use.',
    );
  });

  // QA report, App 5 (29 Dec 2026): phone access switched off while a change
  // waits. The docs (1 Dec): not the record's fault; keep it, go to sign-in.
  test(
    '"access switched off" keeps the change queued and stops the queue',
    () async {
      await vehicle('v-1', 'GJ-00-CL-0001');
      await vehicle('v-2', 'GJ-00-CL-0002');
      await queueVehicle('v-1', 'GJ-00-CL-0001');
      await queueVehicle('v-2', 'GJ-00-CL-0002');
      final calls = <String>[];
      final sync = service(
        MockClient((request) async {
          calls.add(request.url.path.split('/mobile').last);
          return http.Response(
            jsonEncode({
              'error': {
                'code': 'ACCOUNT_SUSPENDED',
                'message':
                    'Your phone app access is switched off. Ask your office '
                    'to switch it on.',
                'details': [
                  {'field': 'canUseApp', 'code': 'PHONE_ACCESS_OFF'},
                ],
              },
            }),
            403,
          );
        }),
      );

      await sync.drain();

      // Only the first was tried; both still wait, neither is "refused".
      expect(calls, ['/vehicles/v-1']);
      final outbox = await db.query(DatabaseTables.outbox, orderBy: 'seq');
      expect(outbox.map((row) => row['status']), ['queued', 'queued']);
      expect(sync.sessionRefusal, isNotNull);
      expect(sync.sessionRefusal!.endsSession, isTrue);
      expect(
        sync.sessionRefusal!.message,
        startsWith('Your phone app access is switched off.'),
      );
    },
  );

  // QA report, App 17 (29 Dec 2026): after a lost reply nothing was tried
  // again for minutes on a good network. The wait is the docs' (30 s first),
  // and now something wakes the sender when it is over.
  test('a change that could not be sent wakes a sync when its wait is '
      'over', () async {
    await vehicle('v-late', 'GJ05LT0001');
    await queueVehicle('v-late', 'GJ05LT0001');
    // As after a lost reply: due again in two seconds.
    await db.update(DatabaseTables.outbox, {
      'attempts': 1,
      'next_attempt_at': DateTime.now()
          .toUtc()
          .add(const Duration(seconds: 2))
          .toIso8601String(),
    });
    final calls = <String>[];
    var woken = 0;
    final sender = service(server(calls))..onRetryDue = () => woken++;

    await sender.drain();
    expect(calls, isEmpty); // not due yet
    expect(woken, 0);

    await Future<void>.delayed(const Duration(seconds: 4));
    expect(woken, 1);

    // Nothing waiting: nothing is scheduled.
    await db.delete(DatabaseTables.outbox);
    await sender.drain();
    await Future<void>.delayed(const Duration(seconds: 2));
    expect(woken, 1);
  });

  // 30 Dec 2026, the user's rule: an entry in the outbox means auto sync is
  // on. These three had no retry time, so nothing woke the sender for them.
  group('auto sync stays on while the outbox has an entry', () {
    test('a change never tried (no network then) is tried again by itself, '
        'and the wait grows while nothing moves', () async {
      await vehicle('v-wait', 'GJ05WT0001');
      await queueVehicle('v-wait', 'GJ05WT0001');
      final calls = <String>[];
      var woken = 0;
      final sender =
          OutgoingSyncService(
              database: db,
              client: server(calls),
              internetAccessChecker: () async => false,
            )
            ..waitingRetry = const Duration(seconds: 1)
            ..waitingRetryLimit = const Duration(seconds: 3)
            ..onRetryDue = () => woken++;

      await sender.drain(); // offline: nothing is sent
      expect(calls, isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      expect(woken, 1);

      // Still offline: the next wait is twice as long.
      await sender.drain();
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      expect(woken, 1);
      await Future<void>.delayed(const Duration(milliseconds: 1000));
      expect(woken, 2);
      sender.onRetryDue = null;
      await sender.drain(); // cancels the timer
    });

    test('a run skipped before the outbox was looked at still arms the '
        'next one', () async {
      await vehicle('v-skip', 'GJ05SK0001');
      await queueVehicle('v-skip', 'GJ05SK0001');
      var woken = 0;
      final sender = service(server([]))
        ..waitingRetry = const Duration(seconds: 1)
        ..onRetryDue = () => woken++;

      // No drain ran (the sync was skipped): the run's end arms it.
      await sender.keepAutoSyncOn();
      // Asked again while armed: one timer, not two.
      await sender.keepAutoSyncOn();
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      expect(woken, 1);
    });

    test('a change the server refused is tried again by itself', () async {
      await vehicle('v-taken', 'GJ-00-TT-0001');
      await queueVehicle('v-taken', 'GJ-00-TT-0001');
      final calls = <String>[];
      var woken = 0;
      final sender = service(server(calls))
        ..refusedRetry = const Duration(seconds: 1)
        ..onRetryDue = () => woken++;

      await sender.drain();
      final outbox = await db.query(DatabaseTables.outbox);
      expect(outbox.single['status'], 'failed');
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      expect(woken, 1);

      // The next run sends it again.
      await sender.drain();
      expect(calls, ['PUT /vehicles/v-taken', 'PUT /vehicles/v-taken']);
      sender.onRetryDue = null;
      await sender.drain();
    });

    test('signed out: the outbox is kept and nothing is scheduled', () async {
      SharedPreferences.setMockInitialValues({});
      await vehicle('v-out', 'GJ05OT0001');
      await queueVehicle('v-out', 'GJ05OT0001');
      var woken = 0;
      final sender = service(server([]))
        ..waitingRetry = const Duration(seconds: 1)
        ..onRetryDue = () => woken++;

      await sender.drain();
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      expect(woken, 0);
      expect(await db.query(DatabaseTables.outbox), hasLength(1));
    });
  });
}
