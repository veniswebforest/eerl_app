import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/live/iec_live_notifications.dart';
import 'package:iec_executive/features/profile/model/iec_profile.dart';
import 'package:iec_executive/features/profile/view/iec_notifications_screen.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The IEC's notifications on the phone's own data.
// 2026-12-25 10:00 IST.
final _clock = OutboundClock(now: () => DateTime.utc(2026, 12, 25, 4, 30));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    await initializeDateFormatting();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'iec_live_notifications_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  OutboundLiveSession session() => OutboundLiveSession.forTesting(
    actor: const OutboundActor(id: 'u-iec', name: 'Nisha Mehta', phone: '900'),
    database: db,
    clock: _clock,
  );

  Future<void> note(
    String id,
    String type,
    String title,
    String body,
    String link,
    String at, {
    String? role = 'IEC',
    String? readAt,
  }) => db.insert('notifications', {
    'id': id,
    'type': type,
    'title': title,
    'body': body,
    'deep_link': link,
    'role': role,
    'created_at': at,
    'read_at': readAt,
  });

  setUp(() async {
    await db.clearDatabaseOnLogout();
    // 03:10 UTC is 8:40 am in India, today.
    await note(
      'n-lead',
      'LEAD_RECOMMENDED',
      'New lead from a customer',
      'Shree Sai Dairy recommends Fresh Bakery, Adajan.',
      'eerl://source-leads/l-1',
      '2026-12-25T03:10:00.000Z',
    );
    await note(
      'n-ask',
      'OUTBOUND_REQUEST_RAISED',
      'New complaint',
      'Riverside Cafe: missed pickup.',
      'eerl://outbound-requests/r-1',
      '2026-12-25T02:00:00.000Z',
    );
    // 19:00 UTC on the 24th is already the 25th in India.
    await note(
      'n-yes',
      'SOURCE_APPROVED',
      'Source approved',
      'Shree Sai Dairy is approved.',
      'eerl://outbound-sources/s-1',
      '2026-12-24T19:00:00.000Z',
      readAt: '2026-12-24T19:30:00.000Z',
    );
    await note(
      'n-no',
      'SOURCE_REJECTED',
      'Source not approved',
      'Hotel Sagar: no agreement.',
      'eerl://outbound-sources/s-2',
      '2026-12-23T06:00:00.000Z',
    );
    await note(
      'n-declined',
      'OUTBOUND_REQUEST_DECIDED',
      'Request declined',
      'Your request for a pause was declined: no.',
      'eerl://outbound-requests/r-2',
      '2026-12-22T06:00:00.000Z',
    );
    await note(
      'n-issue',
      'ISSUE_ESCALATED',
      'Issue escalated',
      'Riverside Cafe: gate locked.',
      'eerl://trip-issues/i-1',
      '2026-12-21T06:00:00.000Z',
    );
    await note(
      'n-extra',
      'PICKUP_REQUEST_DECIDED',
      'Extra pickup accepted',
      'Riverside Cafe, 27 Dec.',
      'eerl://due-pickups/x-1',
      '2026-12-20T06:00:00.000Z',
    );
    // Another role's notification is not the IEC's.
    await note(
      'n-ps',
      'ISSUE_RAISED',
      'Issue raised',
      'Ravi: gate locked.',
      'eerl://trip-issues/i-2',
      '2026-12-25T03:00:00.000Z',
      role: 'PICKUP_SUPERVISOR',
    );
    // An older one with no role is left out too.
    await note(
      'n-old',
      'ISSUE_ESCALATED',
      'Older notification',
      'No role on it.',
      'eerl://trip-issues/i-3',
      '2026-12-25T03:05:00.000Z',
      role: null,
    );
  });

  test('today and earlier, with the colour and what each opens', () async {
    final data = await IecLiveNotifications.load(session(), locale: 'en');
    expect(data.today.map((n) => n.id), ['n-lead', 'n-ask', 'n-yes']);
    expect(data.earlier.map((n) => n.id), [
      'n-no',
      'n-declined',
      'n-issue',
      'n-extra',
    ]);
    final byId = {
      for (final n in [...data.today, ...data.earlier]) n.id: n,
    };

    final lead = byId['n-lead']!;
    expect(lead.title, 'New lead from a customer');
    expect(lead.message, 'Shree Sai Dairy recommends Fresh Bakery, Adajan.');
    expect(lead.kind, IecNoteKind.due);
    expect(lead.target, IecNoteTarget.lead);
    expect(lead.recordId, 'l-1');
    expect(lead.time, '8:40 AM');
    expect(lead.unread, isTrue);

    expect(byId['n-ask']!.target, IecNoteTarget.inbox);
    expect(byId['n-ask']!.kind, IecNoteKind.due);

    final approved = byId['n-yes']!;
    expect(approved.kind, IecNoteKind.done);
    expect(approved.target, IecNoteTarget.source);
    expect(approved.recordId, 's-1');
    expect(approved.unread, isFalse);

    expect(byId['n-no']!.kind, IecNoteKind.rejected);
    expect(byId['n-no']!.target, IecNoteTarget.registrations);
    expect(byId['n-no']!.time, '23 Dec');

    expect(byId['n-declined']!.kind, IecNoteKind.rejected);
    expect(byId['n-declined']!.target, IecNoteTarget.myRequests);

    // Not on an IEC's phone: the words stay in the list.
    expect(byId['n-issue']!.target, IecNoteTarget.none);
    expect(byId['n-extra']!.target, IecNoteTarget.none);
    expect(byId['n-extra']!.kind, IecNoteKind.done);
  });

  test('a tapped notification is read on the phone and queued', () async {
    final live = session();
    final first = await IecLiveNotifications.load(live, locale: 'en');
    await IecLiveNotifications.markRead(live, first.today.first);

    final row = (await db.rawQuery(
      "SELECT read_at, sync_state FROM notifications WHERE id = 'n-lead'",
    )).single;
    expect(row['read_at'], isNotNull);
    expect(row['sync_state'], 'pending');
    expect((await db.rawQuery('SELECT * FROM outbox')).length, 1);
    final again = await IecLiveNotifications.load(live, locale: 'en');
    expect(again.today.first.unread, isFalse);

    // One already read queues nothing more.
    await IecLiveNotifications.markRead(live, again.today.first);
    expect((await db.rawQuery('SELECT * FROM outbox')).length, 1);
  });

  testWidgets('the screen hands a tapped note to the host, even one that '
      'opens nothing', (tester) async {
    final tapped = <String?>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          IecLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: IecNotificationsScreen(
          notifications: const IecNotifications(
            today: [
              IecNote(
                id: 'n-1',
                kind: IecNoteKind.due,
                title: 'New lead from a customer',
                message: 'Shree Sai Dairy recommends Fresh Bakery.',
                time: '8:40 AM',
                target: IecNoteTarget.lead,
                recordId: 'l-1',
                unread: true,
              ),
              IecNote(
                id: 'n-2',
                kind: IecNoteKind.due,
                title: 'Issue escalated',
                message: 'Riverside Cafe: gate locked.',
                time: '8:00 AM',
              ),
            ],
          ),
          onOpen: (note) => tapped.add(note.id),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('New lead from a customer'));
    await tester.tap(find.text('Issue escalated'));
    expect(tapped, ['n-1', 'n-2']);
  });
}
