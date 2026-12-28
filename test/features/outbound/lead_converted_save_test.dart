import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Registering a lead that is a source already updates that source: the
/// server refuses a second one with `422 LEAD_CONVERTED`.
final _clock = OutboundClock(now: () => DateTime.utc(2026, 12, 28, 4, 30));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'lead_converted_save_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  setUp(() async {
    await db.clearDatabaseOnLogout();
    await db.insert('source_leads', {
      'id': 'l-1',
      'name': 'Fresh Bakery',
      'status': 'INTERESTED',
    });
  });

  OutboundLiveSession session() => OutboundLiveSession.forTesting(
    actor: const OutboundActor(id: 'u-iec', name: 'Nisha Mehta', phone: '900'),
    database: db,
    clock: _clock,
  );

  Future<void> register(String id, {String name = 'Fresh Bakery'}) =>
      session().writes.saveSource(
        id: id,
        row: {
          'name': name,
          'material_mode': 'MIXED',
          'contact_name': 'Asha',
          'contact_phone': '9876543210',
          'lead_id': 'l-1',
        },
        body: {'name': name, 'materialMode': 'MIXED', 'leadId': 'l-1'},
      );

  Future<List<Map<String, Object?>>> sources() =>
      db.rawQuery('SELECT id, name, lead_id FROM outbound_sources ORDER BY id');

  Future<List<Map<String, Object?>>> outbox() => db.rawQuery(
    "SELECT path, entity_id, body FROM outbox WHERE entity = 'outbound_sources' ORDER BY seq",
  );

  test(
    'the first registration of a lead is a new source with its leadId',
    () async {
      await register('s-new');
      expect((await sources()).single['id'], 's-new');
      final sent = (await outbox()).single;
      expect(sent['path'], '/outbound-sources/s-new');
      expect(jsonDecode(sent['body']! as String)['leadId'], 'l-1');
      expect(
        (await db.rawQuery(
          "SELECT status, converted_source_id FROM source_leads WHERE id = 'l-1'",
        )).single,
        {'status': 'CONVERTED', 'converted_source_id': 's-new'},
      );
    },
  );

  test('a lead the server already made a source updates that source', () async {
    // As a download brings it: the lead converted, its source on the phone.
    await register('s-old');
    await db.delete('outbox');
    await db.rawUpdate("UPDATE outbound_sources SET sync_state = 'synced'");

    // Register as source again, from the lead, with a new id.
    await register('s-again', name: 'Fresh Bakery & Cafe');

    final rows = await sources();
    expect(rows.single['id'], 's-old');
    expect(rows.single['name'], 'Fresh Bakery & Cafe');
    final sent = (await outbox()).single;
    expect(sent['path'], '/outbound-sources/s-old');
    expect(sent['entity_id'], 's-old');
    final body = jsonDecode(sent['body']! as String) as Map;
    expect(body.containsKey('leadId'), isFalse);
    expect(body['name'], 'Fresh Bakery & Cafe');
    expect(
      (await db.rawQuery(
        "SELECT converted_source_id FROM source_leads WHERE id = 'l-1'",
      )).single['converted_source_id'],
      's-old',
    );
  });

  test('known only from the lead row (its source is not on the phone)', () async {
    await db.rawUpdate(
      "UPDATE source_leads SET status = 'CONVERTED', converted_source_id = 's-srv'",
    );
    await register('s-again');
    expect((await sources()).single['id'], 's-srv');
    final sent = (await outbox()).single;
    expect(sent['path'], '/outbound-sources/s-srv');
    expect(
      (jsonDecode(sent['body']! as String) as Map).containsKey('leadId'),
      isFalse,
    );
  });
}
