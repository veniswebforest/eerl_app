import 'dart:io';
import 'dart:ui' as ui;

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/role_switcher/view/role_switcher_screen.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Set with `--dart-define=OUT=<dir>` to also save PNGs of the screen.
const _outDir = String.fromEnvironment('OUT');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  late String databasePath;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    databasePath = p.join(
      await getDatabasesPath(),
      'role_switcher_screen_test.db',
    );
    AppDatabase.setDatabasePathForTesting(databasePath);
    await deleteDatabase(databasePath);
    if (_outDir.isNotEmpty) {
      final loader = FontLoader('Manrope');
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
        loader.addFont(rootBundle.load('assets/font/Manrope-$w.ttf'));
      }
      await loader.load();
    }
  });

  setUp(() => database.clearDatabaseOnLogout());

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(databasePath);
  });

  Future<void> seed() async {
    for (final (key, name) in [
      ('COLLECTION_AGENT', 'Collection Agent'),
      ('SUPERVISOR', 'Collection Supervisor'),
      ('DRIVER', 'Driver'),
      ('PICKUP_SUPERVISOR', 'Pickup Supervisor'),
    ]) {
      await database.insert(DatabaseTables.myRoles, {
        'role_key': key,
        'role_name': name,
        'modules': '[]',
      });
    }
    await database.insert(DatabaseTables.centers, {
      'id': 'c1',
      'name': 'TS-3 Bhestan MRF',
    });
    await database.insert(DatabaseTables.myCenters, {
      'center_id': 'c1',
      'is_primary': 1,
    });
  }

  DashboardUserRole? picked;

  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    picked = null;
    await tester.runAsync(seed);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('rb'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(fontFamily: 'Manrope'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  key: const Key('open'),
                  onPressed: () async {
                    picked = await Navigator.of(context).push(
                      MaterialPageRoute<DashboardUserRole>(
                        builder: (_) => const RoleSwitcherScreen(
                          initialRole: DashboardUserRole.collectionAgent,
                        ),
                      ),
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
    // The roles come from the local database; give it real time to answer.
    for (
      var i = 0;
      i < 20 && find.text('Collection Agent').evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<void> snap(WidgetTester tester, String name) async {
    if (_outDir.isEmpty) return;
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('rb')),
      );
      final image = await boundary.toImage(pixelRatio: 0.8);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_outDir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('lists every role and returns the one picked', (tester) async {
    await pump(tester, const Size(390, 844));
    await snap(tester, 'role_phone');

    for (final name in [
      'Collection Agent',
      'Collection Supervisor',
      'Driver',
      'Pickup Supervisor',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('TS-3 Bhestan MRF'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('DRIVER')));
    await tester.pumpAndSettle();
    await snap(tester, 'role_phone_driver');

    await tester.tap(find.byKey(const Key('role-switcher-submit')));
    await tester.pumpAndSettle();
    expect(find.byType(RoleSwitcherScreen), findsNothing);
    expect(picked, DashboardUserRole.driver);
  });

  testWidgets('fits a small phone', (tester) async {
    await pump(tester, const Size(320, 568));
    await snap(tester, 'role_small');
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('role-switcher-submit')), findsOneWidget);
  });

  testWidgets('fits a tablet', (tester) async {
    await pump(tester, const Size(1024, 768));
    await snap(tester, 'role_tablet');
    expect(tester.takeException(), isNull);
  });
}
