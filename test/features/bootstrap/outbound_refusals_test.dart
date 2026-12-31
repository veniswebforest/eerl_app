import 'dart:convert';

import 'package:eerl_app/core/constants/app_constants.dart';
import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/bootstrap/service/outgoing_sync_service.dart';
import 'package:eerl_app/features/outbound/data/outbound_answer_warning.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Two refusals of outbound writes the outbox settles by itself.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'outbound_refusals_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      AppConstants.accessTokenKey: 'refusals-test-token',
    });
    await db.clearDatabaseOnLogout();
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

  Future<void> queue(
    String method,
    String path,
    String entity,
    String id,
    String kind,
    Map<String, Object?> body,
  ) => db.insert(DatabaseTables.outbox, {
    'method': method,
    'path': path,
    'body': jsonEncode(body),
    'entity': entity,
    'entity_id': id,
    'kind': kind,
    'status': 'queued',
    'attempts': 0,
    'created_at': '2026-12-28T05:00:00.000Z',
  });

  Future<void> source(String id, {String syncState = 'synced'}) =>
      db.insert('outbound_sources', {
        'id': id,
        'name': 'Fresh Bakery',
        'status': 'PENDING_APPROVAL',
        'material_mode': 'MIXED',
        'sync_state': syncState,
      });

  http.Response leadConverted() => http.Response(
    jsonEncode({
      'error': {
        'code': 'INVALID_SOURCE',
        'message': 'Some details of the source need fixing.',
        'details': [
          {
            'field': 'leadId',
            'code': 'LEAD_CONVERTED',
            'message': 'This lead is already a source.',
          },
        ],
      },
    }),
    422,
  );

  test('422 LEAD_CONVERTED: the registration becomes an update of the '
      'lead\'s source, and the duplicate goes', () async {
    await source('s-srv');
    await source('s-dup', syncState: 'pending');
    await db.insert('source_leads', {
      'id': 'l-1',
      'name': 'Fresh Bakery',
      'status': 'CONVERTED',
      'converted_source_id': 's-srv',
    });
    await queue(
      'PUT',
      '/outbound-sources/s-dup',
      'outbound_sources',
      's-dup',
      'source_save',
      {'name': 'Fresh Bakery & Cafe', 'leadId': 'l-1'},
    );

    final seen = <(String, Map<String, Object?>)>[];
    final client = MockClient((request) async {
      seen.add((
        request.url.path,
        jsonDecode(request.body) as Map<String, Object?>,
      ));
      // The second time the server is busy: the item stays queued.
      return request.url.path.endsWith('/s-dup')
          ? leadConverted()
          : http.Response('', 503);
    });
    await service(client).drain();
    await service(client).drain();

    expect(seen.first.$1, endsWith('/outbound-sources/s-dup'));
    final again = seen.where((r) => r.$1.endsWith('/outbound-sources/s-srv'));
    expect(again, isNotEmpty);
    expect(again.first.$2.containsKey('leadId'), isFalse);
    expect(again.first.$2['name'], 'Fresh Bakery & Cafe');
    // Never sent to the duplicate again.
    expect(seen.where((r) => r.$1.endsWith('/s-dup')), hasLength(1));

    final item = (await db.query(DatabaseTables.outbox)).single;
    expect(item['entity_id'], 's-srv');
    expect(item['path'], '/outbound-sources/s-srv');
    expect(item['status'], isNot('failed'));
    expect((await db.query('outbound_sources')).map((r) => r['id']), ['s-srv']);
  });

  test(
    '422 LEAD_CONVERTED with the source not known yet stays failed',
    () async {
      await source('s-dup', syncState: 'pending');
      await db.insert('source_leads', {
        'id': 'l-1',
        'name': 'Fresh Bakery',
        'status': 'INTERESTED',
      });
      await queue(
        'PUT',
        '/outbound-sources/s-dup',
        'outbound_sources',
        's-dup',
        'source_save',
        {'name': 'Fresh Bakery', 'leadId': 'l-1'},
      );
      await service(MockClient((_) async => leadConverted())).drain();
      final item = (await db.query(DatabaseTables.outbox)).single;
      expect(item['status'], 'failed');
      expect(item['entity_id'], 's-dup');
      expect(
        (await db.query('outbound_sources')).single['sync_state'],
        'failed',
      );
    },
  );

  test(
    'a saved extra pickup\'s warning is kept for the screen to show',
    () async {
      OutboundAnswerWarning.latest.value = null;
      await db.insert('source_pickups', {
        'id': 'x-1',
        'source_id': 's-1',
        'origin': 'EXTRA',
        'state': 'REQUESTED',
        'due_date': '2027-01-05',
        'scheduled_for': '2027-01-05',
        'skip_reasons': '[]',
        'weight_approved': 0,
        'photo_urls': '[]',
        'updated_at': '2026-12-31T05:00:00.000Z',
        'sync_state': 'pending',
      });
      await queue('PUT', '/due-pickups/x-1', 'source_pickups', 'x-1', 'extra', {
        'date': '2027-01-05',
      });
      await service(
        MockClient(
          (_) async => http.Response(
            jsonEncode({
              'data': {
                'id': 'x-1',
                'status': 'REQUESTED',
                'warning': 'Already has a pickup on Tue 5 Jan, 12:00–16:00.',
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
      ).drain();
      expect(await db.query(DatabaseTables.outbox), isEmpty);
      expect(
        OutboundAnswerWarning.latest.value,
        'Already has a pickup on Tue 5 Jan, 12:00–16:00.',
      );
      OutboundAnswerWarning.latest.value = null;
    },
  );

  test(
    '404 on an answer to a request escalated past me drops the answer',
    () async {
      await db.insert('outbound_requests', {
        'id': 'r-1',
        'kind': 'PAUSE_PICKUPS',
        'raised_by_id': 'u-src',
        'raised_by_name': 'Riverside Cafe',
        'raised_as': 'SOURCE',
        'send_to': 'IEC',
        'details': '',
        'status': 'APPROVED',
        'raised_at': '2026-12-20T06:00:00.000Z',
        'sync_state': 'pending',
      });
      await queue(
        'POST',
        '/outbound-requests/r-1/decide',
        'outbound_requests',
        'r-1',
        'decide',
        {'decision': 'APPROVE'},
      );
      await service(MockClient((_) async => http.Response('{}', 404))).drain();
      expect(await db.query(DatabaseTables.outbox), isEmpty);
      expect(
        (await db.query('outbound_requests')).single['sync_state'],
        'synced',
      );
    },
  );
}
