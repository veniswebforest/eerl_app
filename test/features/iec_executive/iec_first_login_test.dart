import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:iec_executive/features/live/iec_live_data.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/view/iec_log_visit_screen.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// 2026-11-27 10:00 IST.
final _clock = OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4, 30));

/// The app's shape on a first login: the shell is up before the session,
/// which appears only after the first /bootstrap.
class _Host extends StatefulWidget {
  const _Host({super.key});

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  final _shell = GlobalKey();
  OutboundLiveSession? session;

  void open(OutboundLiveSession opened) => setState(() => session = opened);

  @override
  Widget build(BuildContext context) {
    final shell = IecDashboardShell(key: _shell, live: true);
    final opened = session;
    return opened == null
        ? shell
        : OutboundLiveScope(session: opened, child: shell);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession live;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'iec_first_login_test.db');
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
    await db.insert('cities', {'id': 'c1', 'name': 'Surat'});
    await db.insert('areas', {
      'id': 'a1',
      'city_id': 'c1',
      'name': 'Adajan',
      'pin_codes': '["395009"]',
    });
    await db.insert('source_categories', {'id': 'k1', 'name': 'Hotel'});
    live = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: 'u-iec', name: 'Nisha', phone: '900'),
      database: db,
      clock: _clock,
    );
    await IecLiveData.saveNewVisit(
      live,
      IecVisitResult(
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
      ),
    );
  });

  testWidgets('the shell reads the database when the session appears', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final host = GlobalKey<_HostState>();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: _Host(key: host),
      ),
    );
    await tester.pumpAndSettle();
    final lead = find.text('Hotel Sagar', skipOffstage: false);
    expect(lead, findsNothing);

    // The first /bootstrap ended: the session opens, with no sync after it.
    host.currentState!.open(live);
    // Each query answers in real time, then the read goes on at the next pump.
    for (var i = 0; i < 100 && lead.evaluate().isEmpty; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }
    await tester.pumpAndSettle();
    expect(lead, findsWidgets);
  });
}
