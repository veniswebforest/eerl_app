import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/outbound/data/outbound_answer_warning.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/app_unread_bell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:iec_executive/features/dashboard/model/iec_tab.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The whole IEC app on a phone's database: each count opens its own list,
/// and what is open follows the data.
// 2026-12-25 10:00 IST, a Friday.
final _clock = OutboundClock(now: () => DateTime.utc(2026, 12, 25, 4, 30));
const _me = 'u-iec';

Finder _key(String key) => find.byKey(Key(key));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession live;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'iec_live_shell_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> lead(
    String id,
    String name, {
    required String created,
    String? followUp,
    String status = 'FOLLOW_UP',
  }) => db.insert('source_leads', {
    'id': id,
    'name': name,
    'status': status,
    'contact_name': 'Suresh',
    'contact_phone': '9825000001',
    'address': 'Ring Road, Surat',
    'next_follow_up_on': followUp,
    'created_at': created,
    'updated_at': created,
  });

  Future<void> source(String id, String name, String status) =>
      db.insert('outbound_sources', {
        'id': id,
        'name': name,
        'status': status,
        'material_mode': 'MIXED',
        'registered_by_id': _me,
        'registered_by_name': 'Nisha',
        'iec_owner_id': _me,
        'contact_name': 'Test Contact',
        'contact_phone': '9876543240',
        'submitted_at': '2026-12-24T06:00:00.000Z',
        'updated_at': '2026-12-24T06:00:00.000Z',
      });

  Future<void> complaint(String id) => db.insert('outbound_requests', {
    'id': id,
    'kind': 'COMPLAINT',
    'raised_by_id': 'u-source',
    'raised_by_name': 'Riverside Cafe',
    'raised_as': 'SOURCE',
    'send_to': 'IEC',
    'assignee_id': _me,
    'source_id': 's-1',
    'source_name': 'Riverside Cafe',
    'details': 'Nobody came.',
    'reason': 'MISSED_PICKUP',
    'status': 'WAITING',
    'raised_at': '2026-12-24T12:35:12.000Z',
  });

  setUp(() async {
    OutboundAnswerWarning.refused.value = null;
    await db.clearDatabaseOnLogout();
    await db.setSyncMeta(
      'last_bootstrap_at',
      DateTime.now()
          .subtract(const Duration(minutes: 25))
          .toUtc()
          .toIso8601String(),
    );
    await lead('l-new', 'New Bakery', created: '2026-12-22T06:00:00.000Z');
    await lead(
      'l-due',
      'Due Hotel',
      created: '2026-12-10T06:00:00.000Z',
      followUp: '2026-12-25',
    );
    await source('s-1', 'Riverside Cafe', 'ACTIVE');
    await source('s-wait', 'Waiting Store', 'PENDING_APPROVAL');
    await source('s-no', 'Rejected Store', 'REJECTED');
    await complaint('r-1');
    live = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: _me, name: 'Nisha', phone: '900'),
      database: db,
      clock: _clock,
    );
  });

  tearDown(() => OutboundAnswerWarning.refused.value = null);

  /// The database answers in real time: pumps until [until] shows.
  Future<void> wait(WidgetTester tester, bool Function() until) async {
    for (var i = 0; i < 150 && !until(); i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    await tester.pumpAndSettle();
    expect(until(), isTrue);
  }

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(375, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OutboundLiveScope(
          session: live,
          child: const IecDashboardShell(live: true),
        ),
      ),
    );
    await wait(
      tester,
      () =>
          find.text('Waiting Store', skipOffstage: false).evaluate().isNotEmpty,
    );
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// The tile's figure is how many rows its list shows, and which.
  Future<void> tileOpens(
    WidgetTester tester,
    String tile, {
    required List<String> shown,
    required List<String> hidden,
  }) async {
    await tap(tester, _key('bottom-nav-home'));
    expect(
      find.descendant(of: _key(tile), matching: find.text('${shown.length}')),
      findsOneWidget,
      reason: tile,
    );
    await tap(tester, _key(tile));
    // The filter it opened with is in full sight.
    final chip = find.byWidgetPredicate(
      (w) => w is Semantics && (w.properties.selected ?? false),
    );
    for (final one in chip.evaluate()) {
      final box = one.renderObject! as RenderBox;
      expect(box.localToGlobal(Offset.zero).dx, greaterThanOrEqualTo(0));
      expect(
        box.localToGlobal(Offset(box.size.width, 0)).dx,
        lessThanOrEqualTo(375),
        reason: tile,
      );
    }
    for (final name in shown) {
      expect(find.text(name), findsOneWidget, reason: '$tile: $name');
    }
    for (final name in hidden) {
      expect(find.text(name), findsNothing, reason: '$tile: $name');
    }
  }

  testWidgets('each count on Home opens the rows it counted', (tester) async {
    await pump(tester);
    await tileOpens(
      tester,
      'iec-tile-new-leads',
      shown: ['New Bakery'],
      hidden: ['Due Hotel'],
    );
    await tileOpens(
      tester,
      'iec-tile-follow-ups',
      shown: ['Due Hotel'],
      hidden: ['New Bakery'],
    );
    await tileOpens(
      tester,
      'iec-tile-waiting-approval',
      shown: ['Waiting Store'],
      hidden: ['Rejected Store', 'Riverside Cafe'],
    );
    await tileOpens(
      tester,
      'iec-tile-rejected',
      shown: ['Rejected Store'],
      hidden: ['Waiting Store', 'Riverside Cafe'],
    );
    // The bottom bar leaves the list as it was.
    await tap(tester, _key('bottom-nav-home'));
    await tap(tester, _key('bottom-nav-${IecTab.myRegistrations.pageKey}'));
    expect(find.text('Rejected Store'), findsOneWidget);
    expect(find.text('Waiting Store'), findsNothing);
  });

  testWidgets('a refused approval is told, once', (tester) async {
    await pump(tester);
    OutboundAnswerWarning.refused.value = 'Decline it with a reply.';
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Decline it with a reply.'), findsOneWidget);
    expect(OutboundAnswerWarning.refused.value, isNull);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('the bell follows what is unread', (tester) async {
    await pump(tester);
    bool dot() => tester
        .widgetList<AppUnreadBell>(
          find.byType(AppUnreadBell, skipOffstage: false),
        )
        .any((bell) => bell.unread);
    expect(dot(), isFalse);
    await tester.runAsync(() async {
      await db.insert('notifications', {
        'id': 'n-1',
        'type': 'SOURCE_APPROVED',
        'title': 'Approved',
        'body': 'Approved',
        'role': 'IEC',
        'created_at': '2026-12-25T03:00:00.000Z',
      });
      live.changes.value++;
    });
    await wait(tester, dot);
  });

  testWidgets('an open Inbox follows the data, and opens once', (tester) async {
    await pump(tester);
    final open = _key('iec-open-inbox');
    await tester.ensureVisible(open);
    await tester.pumpAndSettle();
    // Two taps before the first read has answered.
    await tester.tap(open);
    await tester.tap(open);
    final inbox = _key('iec-inbox-screen');
    await wait(tester, () => inbox.evaluate().isNotEmpty);
    expect(inbox, findsOneWidget);

    Finder count(String text) => find.descendant(
      of: _key('iec-inbox-tab-complaints'),
      matching: find.textContaining(text),
    );
    expect(count('1'), findsOneWidget);
    await tester.runAsync(() async {
      await complaint('r-2');
      live.changes.value++;
    });
    await wait(tester, () => count('2').evaluate().isNotEmpty);

    Navigator.of(tester.element(inbox)).pop();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('iec-inbox-screen'), skipOffstage: false),
      findsNothing,
    );
  });

  testWidgets('Sync status says how long ago the last sync really was', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, _key('dashboard-menu-button'));
    await tap(tester, _key('iec-drawer-sync-status'));
    await wait(
      tester,
      () => find.textContaining('25 min').evaluate().isNotEmpty,
    );
    expect(find.textContaining('25 min'), findsWidgets);
    expect(find.textContaining('2 min ago'), findsNothing);
  });
}
