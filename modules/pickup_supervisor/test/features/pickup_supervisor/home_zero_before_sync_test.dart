import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/utils/driver_connectivity.dart';
import 'package:pickup_supervisor/features/driver/view/driver_home_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_home_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Signed in but nothing synced yet (the app's live scope has no session):
/// the homes show zeros, never the design's sample data.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late String path;

  // An empty database: no signed-in user stored yet.
  setUpAll(() async {
    DriverConnectivity.isOnline = () async => true;
    DriverConnectivity.changes = () => const Stream<void>.empty();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'home_zero_before_sync.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await AppDatabase.instance.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> open(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(375, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    OutboundLiveLoading.covered = true;
    addTearDown(() => OutboundLiveLoading.covered = false);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => OutboundLiveScope(child: child!),
        home: home,
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('supervisor home', (tester) async {
    await open(tester, const PickupSupervisorHomeScreen());
    expect(find.text('00'), findsWidgets);
    for (final sample in ['03', '02', '01']) {
      expect(find.text(sample), findsNothing, reason: sample);
    }
    expect(find.textContaining('Vikram'), findsNothing);
    expect(find.textContaining('Adajan'), findsNothing);
  });

  testWidgets('driver home', (tester) async {
    await open(tester, const DriverHomeScreen());
    expect(find.textContaining('Vikram'), findsNothing);
    expect(find.textContaining('Adajan'), findsNothing);
    expect(find.textContaining('Suresh'), findsNothing);
    expect(find.textContaining('Kiran'), findsNothing);
  });
}
