import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A pickup point's GSTIN and PAN on the phone, and its photos after an edit.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    path = p.join(await getDatabasesPath(), 'source_tax_numbers_test.db');
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDown(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<Map<String, Object?>> row() async =>
      (await db.query('outbound_sources')).single;

  test('version 25 adds the two columns and keeps the row', () async {
    // The app's own database as version 24 left it.
    await db.insert('outbound_sources', {
      'id': 's-1',
      'name': 'Old Cafe',
      'status': 'ACTIVE',
    });
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(path);
    final old = await openDatabase(path);
    await old.execute('ALTER TABLE outbound_sources DROP COLUMN gstin');
    await old.execute('ALTER TABLE outbound_sources DROP COLUMN pan');
    await old.setVersion(24);
    await old.close();

    expect(await row(), containsPair('name', 'Old Cafe'));
    expect((await row()).keys, containsAll(['gstin', 'pan']));
    expect(
      (await db.rawQuery('PRAGMA user_version')).single['user_version'],
      AppDatabase.databaseVersion,
    );
  });

  test('the numbers are saved; an edit keeps the photos it sends', () async {
    final session = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: 'u-iec', name: 'Nisha', phone: '900'),
      database: db,
      clock: OutboundClock(now: () => DateTime.utc(2026, 12, 28, 4, 30)),
    );
    Future<void> save({String? gstin, List<String> photos = const []}) =>
        session.writes.saveSource(
          id: 's-1',
          row: {
            'name': 'Fresh Bakery',
            'material_mode': 'MIXED',
            'contact_name': 'Asha',
            'contact_phone': '9876543210',
            'gstin': gstin,
            'pan': gstin?.substring(2, 12),
          },
          body: {
            'name': 'Fresh Bakery',
            'materialMode': 'MIXED',
            if (photos.isNotEmpty) 'photoUrls': photos,
          },
        );

    await save();
    expect((await row())['gstin'], isNull);
    await save(
      gstin: '24ABCDE1234F1Z5',
      photos: ['https://example.test/a.jpg'],
    );
    expect((await row())['gstin'], '24ABCDE1234F1Z5');
    expect((await row())['pan'], 'ABCDE1234F');
    expect(jsonDecode('${(await row())['photo_urls']}'), [
      'https://example.test/a.jpg',
    ]);
  });
}
