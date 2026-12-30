import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_remote_service.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_repository.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The 30 Dec 2026 docs entry: the Wallet's "today" by the office's day,
/// rejected collections left out of the counts, the Verification search, a
/// key the phone does not know, and a centre that is closed for now.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  final local = EerlLocalDataSource(database: database);
  late String path;

  // IST days, as the server writes them.
  String day(int daysAgo) => DateTime.now()
      .toUtc()
      .add(const Duration(hours: 5, minutes: 30))
      .subtract(Duration(days: daysAgo))
      .toIso8601String()
      .substring(0, 10);

  /// Noon in India, [daysAgo] days ago.
  String noon(int daysAgo) => '${day(daysAgo)}T06:30:00.000Z';

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'dec30_docs_test.db');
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
    await database.setSyncMeta('user_id', 'agent-1');
  });

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> download(Map<String, Object?> tables, {String cursor = 'c-1'}) =>
      BootstrapDatabaseApplier(
        database: database,
      ).apply(BootstrapData.fromJson({'cursor': cursor, 'tables': tables}));

  Map<String, Object?> entry(
    String id,
    String kind,
    double amount, {
    required String createdAt,
    String? countsOn,
    String? expense,
    String? collection,
  }) => {
    'id': id,
    'center_id': 'center-1',
    'kind': kind,
    'amount': amount,
    'note': null,
    'collection_id': collection,
    'expense_id': expense,
    'confirmed_at': null,
    'created_at': createdAt,
    'counts_on': ?countsOn,
  };

  group('part 1: the Wallet\'s today', () {
    Future<(double, double, double)> today(
      List<Map<String, Object?>> rows,
    ) async {
      await download({
        'wallet_entries': {'upserts': rows},
      });
      final wallet = await local.getWalletSummary(centerId: 'center-1');
      return (wallet.cashIn, wallet.paidOut, wallet.spent);
    }

    test('the download stores the day an entry counts on', () async {
      await today([
        entry('a', 'TOP_UP', 377, createdAt: noon(0), countsOn: day(-1)),
      ]);
      final row = (await database.query(DatabaseTables.walletEntries)).single;
      expect(row['counts_on'], day(-1));
    });

    test('money after the day was closed counts tomorrow, not today', () async {
      expect(
        await today([
          entry('a', 'TOP_UP', 377, createdAt: noon(0), countsOn: day(-1)),
          entry('b', 'TOP_UP', 100, createdAt: noon(0), countsOn: day(0)),
        ]),
        (100, 0, 0),
      );
    });

    test('an expense of yesterday synced today: by its counting day', () async {
      // Yesterday still open: it counts on yesterday.
      expect(
        await today([
          entry(
            'a',
            'EXPENSE',
            -500,
            createdAt: noon(0),
            countsOn: day(1),
            expense: 'e-1',
          ),
        ]),
        (0, 0, 0),
      );
      // Yesterday closed: it counts today although it was made yesterday.
      expect(
        await today([
          entry(
            'b',
            'EXPENSE',
            -200,
            createdAt: noon(1),
            countsOn: day(0),
            expense: 'e-2',
          ),
        ]),
        (0, 0, 200),
      );
    });

    test('a refund counts only with a payment that counts today', () async {
      expect(
        await today([
          entry(
            'pay-old',
            'COLLECTION_PAYMENT',
            -1000,
            createdAt: noon(2),
            countsOn: day(2),
            collection: 'c-1',
          ),
          entry(
            'back-old',
            'COLLECTION_REVERSAL',
            1000,
            createdAt: noon(0),
            countsOn: day(0),
            collection: 'c-1',
          ),
          entry(
            'pay-new',
            'COLLECTION_PAYMENT',
            -300,
            createdAt: noon(1),
            countsOn: day(0),
            collection: 'c-2',
          ),
          entry(
            'back-new',
            'COLLECTION_REVERSAL',
            300,
            createdAt: noon(0),
            countsOn: day(0),
            collection: 'c-2',
          ),
          entry(
            'pay-3',
            'COLLECTION_PAYMENT',
            -50,
            createdAt: noon(0),
            countsOn: day(0),
            collection: 'c-3',
          ),
        ]),
        (0, 50, 0),
      );
    });

    test('a row without the day counts on the IST day it was made', () async {
      expect(
        await today([
          entry('a', 'TOP_UP', 40, createdAt: noon(0)),
          entry('b', 'TOP_UP', 70, createdAt: noon(1)),
        ]),
        (40, 0, 0),
      );
    });

    test('every call says which docs this build has', () async {
      late Uri asked;
      final service = BootstrapRemoteService(
        appBuildProvider: () async => '1.0.0+36',
        client: MockClient((request) async {
          asked = request.url;
          return http.Response('{"data":{"cursor":"c","tables":{}}}', 200);
        }),
      );
      try {
        await service.fetchBootstrap(accessToken: 't', since: 'c-0');
      } on Object {
        // Only the address matters here.
      }
      expect(asked.queryParameters['schema'], '20261230');
      expect(asked.queryParameters['appBuild'], '1.0.0+36');
      expect(asked.queryParameters['since'], 'c-0');
    });

    test('a version 22 phone gains the column and keeps its rows', () async {
      await database.closeForTesting();
      await deleteDatabase(path);
      final old = await openDatabase(
        path,
        version: 22,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE sync_meta (key TEXT PRIMARY KEY, value TEXT)',
          );
          await db.execute(
            'CREATE TABLE wallet_entries (id TEXT PRIMARY KEY, '
            'center_id TEXT NOT NULL, kind TEXT NOT NULL, amount REAL NOT '
            'NULL, note TEXT, collection_id TEXT, expense_id TEXT, '
            'confirmed_at TEXT, created_at TEXT NOT NULL, '
            "sync_state TEXT NOT NULL DEFAULT 'synced')",
          );
          await db.insert('wallet_entries', {
            'id': 'kept',
            'center_id': 'center-1',
            'kind': 'TOP_UP',
            'amount': 10,
            'created_at': noon(0),
          });
        },
      );
      await old.close();
      final row = (await database.query(DatabaseTables.walletEntries)).single;
      expect(row['id'], 'kept');
      expect(row.containsKey('counts_on'), isTrue);
      expect(row['counts_on'], isNull);
      await database.closeForTesting();
      await deleteDatabase(path);
    });
  });

  test('a key the phone has no column for is skipped, not fatal', () async {
    await download({
      // A reference table, a balance and a record table.
      'vehicles': {
        'replace': [
          {'id': 'v-9', 'plate_number': 'GJ05', 'is_active': 1, 'from_2027': 1},
        ],
      },
      'center_balances': {
        'upserts': [
          {
            'center_id': 'center-1',
            'balance': 25,
            'updated_at': noon(0),
            'from_2027': 'x',
          },
        ],
      },
      'wallet_entries': {
        'upserts': [
          {
            ...entry('a', 'TOP_UP', 5, createdAt: noon(0), countsOn: day(0)),
            'from_2027': 1,
          },
        ],
      },
    }, cursor: 'c-2');
    final balance = (await database.query(
      DatabaseTables.centerBalances,
    )).single;
    expect(balance['balance'], 25);
    expect(
      (await database.query(DatabaseTables.vehicles)).single['plate_number'],
      'GJ05',
    );
    expect(
      (await database.query(DatabaseTables.walletEntries)).single['amount'],
      5,
    );
    // Stored whole: the next download goes on from here.
    expect(await database.getSyncMeta('cursor'), 'c-2');
  });

  Future<void> collection(
    String id,
    String status, {
    Map<String, Object?> more = const {},
  }) => database.insert(DatabaseTables.collections, {
    'id': id,
    'center_id': 'center-1',
    'agent_id': 'agent-1',
    'agent_name': 'Amit Sharma',
    'channel': 'D2D',
    'status': status,
    'collected_at': DateTime.now().toUtc().toIso8601String(),
    'updated_at': DateTime.now().toUtc().toIso8601String(),
    'sync_state': 'synced',
    ...more,
  });

  test('part 2: a rejected collection is in neither count', () async {
    await database.insert(DatabaseTables.items, {
      'id': 'pet',
      'name': 'PET',
      'category_name': 'Plastic',
      'material_type': 'PLASTIC',
      'unit_code': 'KG',
      'unit_name': 'Kilogram',
    });
    await database.insert(DatabaseTables.centerPeople, {
      'user_id': 'agent-1',
      'center_id': 'center-1',
      'name': 'Amit Sharma',
      'phone': '9876543210',
      'is_agent': 1,
    });
    for (final (id, status, qty) in const [
      ('ok', 'SUBMITTED', 10.0),
      ('approved', 'APPROVED', 5.0),
      ('no', 'REJECTED', 100.0),
    ]) {
      await collection(id, status);
      await database.insert(DatabaseTables.collectionItems, {
        'id': 'line-$id',
        'collection_id': id,
        'item_id': 'pet',
        'qty': qty,
        'verified_qty': qty,
        'sort_order': 0,
      });
    }

    final home = await local.getAgentHomeSummary();
    expect(home.collectedKg, 15);
    // It is still there to be corrected.
    expect(home.toFix, 1);
    final agent = (await local.getAgentStatus(centerId: 'center-1')).single;
    expect(agent.collectionsToday, 2);
  });

  group('part 3: the Verification search', () {
    setUp(() async {
      await database.insert(DatabaseTables.vehicles, {
        'id': 'v-1',
        'plate_number': 'GJ05AB1234',
        'is_active': 1,
      });
      for (final status in ['SUBMITTED', 'APPROVED']) {
        await collection(
          '$status-1',
          status,
          more: {
            'slip_number': 'AAN-261230-01-001',
            'reference_number': 'RC-000246',
            'vehicle_id': 'v-1',
            'given_by_name': 'Ramesh Patel',
          },
        );
        await collection(
          '$status-2',
          status,
          more: {
            'slip_number': 'AAN-261230-02-007',
            'agent_name': 'Vikram Singh',
            'channel': 'RAMP',
            'handed_over_by': 'Sunita Ben',
          },
        );
      }
    });

    for (final pending in [true, false]) {
      final status = pending ? 'SUBMITTED' : 'APPROVED';
      for (final (text, found) in const [
        ('01-001', '1'),
        ('rc-0002', '1'),
        ('vikram', '2'),
        ('SUNITA', '2'),
        ('ramesh', '1'),
        (' ab123 ', '1'),
      ]) {
        test('"$text" in ${pending ? 'Pending' : 'Processed'}', () async {
          final rows = await local.getVerificationCollections(
            pending: pending,
            search: text,
          );
          expect(rows.map((row) => row.id), ['$status-$found']);
        });
      }
    }

    test('an empty box shows all; an unknown word none', () async {
      Future<int> count(String text) async =>
          (await local.getVerificationCollections(
            pending: true,
            search: text,
          )).length;
      expect(await count('  '), 2);
      expect(await count('zzz'), 0);
    });
  });

  group('part 8: a centre that is closed for now', () {
    const sentence =
        'Udhna Transfer Station is closed for now (suspended). You can use '
        'the app again when your office reopens it.';
    http.Response closed() => http.Response(
      jsonEncode({
        'error': {
          'code': 'NO_CENTER_ASSIGNED',
          'message': sentence,
          'details': [
            {
              'field': 'center',
              'code': 'CENTRE_NOT_ACTIVE',
              'message': 'Udhna Transfer Station',
            },
          ],
        },
      }),
      409,
    );

    test('the sentence is the server\'s, not the detail\'s name', () async {
      final service = BootstrapRemoteService(
        appBuildProvider: () async => '',
        client: MockClient((_) async => closed()),
      );
      await expectLater(
        service.fetchBootstrap(accessToken: 't'),
        throwsA(
          isA<BootstrapApiException>()
              .having((e) => e.message, 'message', sentence)
              .having((e) => e.code, 'code', 'NO_CENTER_ASSIGNED')
              .having((e) => e.endsSession, 'endsSession', isFalse),
        ),
      );
    });

    test('kept until a download works again; no new sign-in', () async {
      var open = false;
      Object? broken;
      var signedOut = 0;
      final gateway = _Gateway(() async {
        if (broken case final Object error) throw error;
        if (!open) {
          throw const BootstrapApiException(
            message: sentence,
            code: 'NO_CENTER_ASSIGNED',
            statusCode: 409,
          );
        }
        return BootstrapResponse.fromJson({
          'data': {'cursor': 'c-9', 'hasMore': false, 'tables': {}},
        });
      });
      final sync = BootstrapSyncService.forTesting(
        gateway: gateway,
        database: database,
        accessTokenProvider: () async => 'token',
        onSessionExpired: () async => signedOut++,
      );
      Future<void> run() =>
          sync.triggerBootstrap(trigger: BootstrapTrigger.pullToRefresh);

      expect(sync.downloadProblem, isNull);
      await run();
      expect(sync.downloadProblem?.message, sentence);
      expect(sync.sessionExpired, isFalse);
      expect(signedOut, 0);

      // While the next try runs it is still true.
      final during = <String?>[];
      sync.addListener(() {
        if (sync.isSyncing) during.add(sync.downloadProblem?.message);
      });
      open = true;
      await run();
      expect(during.first, sentence);
      expect(sync.downloadProblem, isNull);
      expect(sync.revision, 1);

      // Anything else that fails is a problem too, in the app's own words.
      broken = StateError('could not store');
      await run();
      expect(sync.downloadProblem, isNotNull);
      expect(sync.downloadProblem!.message, isNull);
    });

    test('me.setup at sign-in', () {
      BootstrapMe me(Object? setup) =>
          BootstrapMe.fromJson({'roles': [], 'centers': [], 'setup': setup});
      expect(me({'complete': false, 'issue': sentence}).setupIssue, sentence);
      expect(me({'complete': true, 'issue': null}).setupIssue, isNull);
      expect(me(null).setupIssue, isNull);
    });
  });
}

class _Gateway implements BootstrapGateway {
  _Gateway(this.answer);

  final Future<BootstrapResponse> Function() answer;

  @override
  Future<BootstrapResponse> fetch({
    required String accessToken,
    String? since,
  }) => answer();
}
