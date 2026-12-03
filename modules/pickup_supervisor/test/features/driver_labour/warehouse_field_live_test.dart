import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver_labour/data/driver_labour_live_data.dart';
import 'package:pickup_supervisor/features/driver_labour/model/driver_labour_person.dart';
import 'package:pickup_supervisor/features/driver_labour/view/driver_labour_directory_screen.dart';
import 'package:pickup_supervisor/features/driver_labour/view/driver_labour_form_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Add New Driver / Labour, live: Warehouse * lists the phone's warehouses
/// and is sent as `warehouseId`; with only one it is plain text. The list is
/// one across warehouses, each row with its code and warehouse.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;
  final calls = <(String, Map)>[];

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'warehouse_field_live.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
    session = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: 'u-sup', name: 'Kiran Patel'),
      database: db,
      clock: OutboundClock(now: () => DateTime.utc(2026, 12, 3, 6)),
    );
    WarehousePersonApi.create = () => WarehousePersonApi(
      token: () async => 'token',
      client: MockClient((request) async {
        calls.add((request.url.path, jsonDecode(request.body) as Map));
        return http.Response('{}', 200);
      }),
    );
  });

  tearDownAll(() async {
    WarehousePersonApi.create = WarehousePersonApi.new;
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> seed(List<(String, String)> warehouses) async {
    await BootstrapDatabaseApplier(database: db).apply(
      BootstrapData.fromJson({
        'cursor': 'c-1',
        'tables': {
          'warehouses': {
            'replace': [
              for (final (id, name) in warehouses)
                {'id': id, 'name': name, 'code': name.substring(0, 3)},
            ],
          },
          'warehouse_labour': {
            'replace': [
              {
                'id': 'l-1',
                'warehouse_id': warehouses.first.$1,
                'number': 'UDH-LAB-0001',
                'name': 'Mohan',
              },
            ],
          },
        },
      }),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(375, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: home,
      ),
    );
    await settle(tester);
  }

  testWidgets('add a labourer to a chosen warehouse', (tester) async {
    await tester.runAsync(
      () => seed([('w-1', 'Udhna Warehouse'), ('w-2', 'Sachin Warehouse')]),
    );
    calls.clear();
    await open(
      tester,
      const DriverLabourFormScreen(kind: DriverLabourKind.labour),
    );
    await tester.enterText(
      find.byKey(const Key('driver-labour-name')),
      'Rohan Shah',
    );
    await tester.tap(find.byKey(const Key('driver-labour-form-save')));
    await settle(tester);
    // No warehouse yet: asked, nothing sent.
    expect(
      find.byKey(const Key('driver-labour-warehouse-error')),
      findsOneWidget,
    );
    expect(calls, isEmpty);

    await tester.tap(find.byKey(const Key('driver-labour-warehouse')));
    await settle(tester);
    // By name: Sachin first, then Udhna.
    expect(find.text('Udhna Warehouse'), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('driver-labour-warehouse-option-0')),
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('driver-labour-form-save')));
    await settle(tester);
    expect(calls.single.$1, startsWith('/api/v1/mobile/warehouse-labour/'));
    expect(calls.single.$2['warehouseId'], 'w-2');
    expect(calls.single.$2['name'], 'Rohan Shah');
  });

  testWidgets('one warehouse: plain text; the list shows it', (tester) async {
    await tester.runAsync(() => seed([('w-1', 'Udhna Warehouse')]));
    await open(
      tester,
      const DriverLabourFormScreen(kind: DriverLabourKind.driver),
    );
    expect(find.byKey(const Key('driver-labour-warehouse')), findsNothing);
    expect(
      find.byKey(const Key('driver-labour-warehouse-text')),
      findsOneWidget,
    );
    expect(find.text('Udhna Warehouse'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await open(
      tester,
      const DriverLabourDirectoryScreen(initialKind: DriverLabourKind.labour),
    );
    expect(find.text('UDH-LAB-0001'), findsOneWidget);
    expect(find.text('Udhna Warehouse'), findsOneWidget);
  });
}
