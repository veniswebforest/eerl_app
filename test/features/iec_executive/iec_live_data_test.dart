import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/live/iec_live_data.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/view/iec_log_visit_screen.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// 2026-11-27 10:00 IST.
final _clock = OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4, 30));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'iec_live_data_test.db');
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
    await db.setSyncMeta('outbound_collection_head_name', 'Arvind Desai');
    await db.insert('cities', {'id': 'c1', 'name': 'Surat'});
    await db.insert('areas', {
      'id': 'a1',
      'city_id': 'c1',
      'name': 'Adajan',
      'pin_codes': '["395009"]',
    });
    await db.insert('source_categories', {'id': 'k1', 'name': 'Hotel'});
  });

  OutboundLiveSession session() => OutboundLiveSession.forTesting(
    actor: const OutboundActor(id: 'u-iec', name: 'Nisha', phone: '900'),
    database: db,
    clock: _clock,
  );

  IecVisitResult visit() => IecVisitResult(
    lead: IecLead(
      name: 'Hotel Sagar',
      type: IecLeadType.other,
      contact: 'Vikram',
      mobile: '9825077881',
      address: 'Station Road, Surat',
      street: 'Station Road',
      area: 'Adajan',
      followUpOn: DateTime(2026, 11, 30),
      visits: [
        IecLeadVisit(
          date: DateTime(2026, 11, 27),
          state: IecLeadState.needsFollowUp,
          note: 'Come back Monday.',
        ),
      ],
    ),
    seeVisits: true,
    categoryId: 'k1',
    areaId: 'a1',
    lat: 21.19,
    lng: 72.79,
  );

  test('a logged visit is stored, queued and read back', () async {
    final live = session();
    await IecLiveData.saveNewVisit(live, visit());

    final outbox = await db.query(DatabaseTables.outbox, orderBy: 'seq');
    expect(outbox.map((row) => row['kind']), ['lead_save', 'visit']);
    final body = jsonDecode('${outbox.first['body']}') as Map;
    expect(body['categoryId'], 'k1');
    expect(body['areaId'], 'a1');
    expect(body['nextFollowUpOn'], '2026-11-30');

    final data = await IecLiveData.load(live);
    final lead = data.visits.leads.single;
    expect(lead.name, 'Hotel Sagar');
    expect(lead.categoryName, 'Hotel');
    expect(lead.area, 'Adajan');
    expect(lead.state, IecLeadState.needsFollowUp);
    expect(lead.followUpOn, DateTime(2026, 11, 30));
    expect(data.visits.knownMobiles['9825077881'], 'Hotel Sagar');
    expect(data.visits.categories.single.name, 'Hotel');
    expect(data.home.newLeadsThisWeek, 1);
    expect(data.home.collectionHead?.name, 'Arvind Desai');
  });

  test('closing a lead keeps the reason at the start of the note', () async {
    final live = session();
    await IecLiveData.saveNewVisit(live, visit());
    final lead = (await IecLiveData.load(live)).visits.leads.single;

    await IecLiveData.addVisit(
      live,
      lead.afterVisit(
        IecLeadVisit(
          date: DateTime(2026, 11, 27),
          state: IecLeadState.notInterested,
          note: 'Ask in March.',
        ),
      ),
      reason: 'Wants a better rate',
    );

    final last = (await db.query(DatabaseTables.outbox, orderBy: 'seq')).last;
    final body = jsonDecode('${last['body']}') as Map;
    expect(body['outcome'], 'NOT_INTERESTED');
    expect(body['note'], 'Wants a better rate. Ask in March.');
    final closed = (await IecLiveData.load(live)).visits.leads.single;
    expect(closed.closed, isTrue);
  });

  test('a lead keeps its pin; registered, it asks for no follow-up', () async {
    final live = session();
    final id = await IecLiveData.saveNewVisit(live, visit());
    var lead = (await IecLiveData.load(live)).visits.leads.single;
    expect((lead.id, lead.lat, lead.lng), (id, 21.19, 72.79));
    expect(lead.newThisWeek, isTrue);
    expect(lead.registered, isFalse);
    expect(lead.dueBy(DateTime(2026, 11, 30)), isTrue);

    await db.rawUpdate("UPDATE source_leads SET status = 'CONVERTED'");
    lead = (await IecLiveData.load(live)).visits.leads.single;
    expect(lead.registered, isTrue);
    expect(lead.dueBy(DateTime(2026, 11, 30)), isFalse);
  });

  test('new this week is the same rule as the count on Home', () async {
    final live = session();
    await IecLiveData.saveNewVisit(live, visit());
    // The Sunday before: last week.
    await db.rawUpdate(
      "UPDATE source_leads SET created_at = '2026-11-22T06:00:00.000Z'",
    );
    final data = await IecLiveData.load(live);
    expect(data.visits.leads.single.newThisWeek, isFalse);
    expect(data.home.newLeadsThisWeek, 0);
  });

  test('two areas of one name say their city; a lead shows its own', () async {
    await db.insert('cities', {'id': 'c2', 'name': 'Navsari'});
    await db.insert('areas', {
      'id': 'a2',
      'city_id': 'c2',
      'name': 'Adajan',
      'pin_codes': '[]',
    });
    final live = session();
    await IecLiveData.saveNewVisit(live, visit());
    final data = await IecLiveData.load(live);
    expect(
      data.visits.areas,
      containsAll(['Adajan, Surat', 'Adajan, Navsari']),
    );
    expect(data.visits.leads.single.area, 'Adajan, Surat');
  });

  test('the bell counts only this role\'s unread notifications', () async {
    final live = session();
    expect((await IecLiveData.load(live)).home.hasUnreadNotifications, isFalse);
    Future<void> note(String id, String role, {String? readAt}) =>
        db.insert('notifications', {
          'id': id,
          'type': 'SOURCE_APPROVED',
          'title': 'Approved',
          'body': 'Approved',
          'role': role,
          'created_at': '2026-11-27T03:00:00.000Z',
          'read_at': readAt,
        });
    await note('n-1', 'PICKUP_SUPERVISOR');
    await note('n-2', 'IEC', readAt: '2026-11-27T03:30:00.000Z');
    expect((await IecLiveData.load(live)).home.hasUnreadNotifications, isFalse);
    await note('n-3', 'IEC');
    expect((await IecLiveData.load(live)).home.unreadNotifications, 1);
  });
}
