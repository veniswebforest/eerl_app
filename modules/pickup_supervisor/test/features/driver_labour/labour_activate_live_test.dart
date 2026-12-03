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
import 'package:pickup_supervisor/features/driver_labour/view/driver_labour_detail_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Labour: Deactivate and Reactivate call `POST /warehouse-labour/{id}/…`
/// with no body, and the list shows the change; a
/// labourer on a route gets "Can't deactivate yet".
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;
  final calls = <(String, Map)>[];
  var refuse = false;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'labour_activate_live.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
    await BootstrapDatabaseApplier(database: db).apply(
      BootstrapData.fromJson({
        'cursor': 'c-1',
        'tables': {
          'warehouses': {
            'replace': [
              {'id': 'w-1', 'name': 'Udhna Warehouse', 'code': 'UDH'},
            ],
          },
          'warehouse_labour': {
            'replace': [
              {
                'id': 'l-1',
                'warehouse_id': 'w-1',
                'number': 'UDH-LAB-0001',
                'name': 'Mohan',
                'phone': '9000000005',
              },
            ],
          },
        },
      }),
    );
    session = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: 'u-sup', name: 'Kiran Patel'),
      database: db,
      clock: OutboundClock(now: () => DateTime.utc(2026, 11, 27, 6)),
    );
    WarehousePersonApi.create = () => WarehousePersonApi(
      token: () async => 'token',
      client: MockClient((request) async {
        calls.add((
          request.url.path,
          request.body.isEmpty ? {} : jsonDecode(request.body) as Map,
        ));
        if (refuse) {
          return http.Response(
            jsonEncode({
              'error': {
                'code': 'IN_USE',
                'message': 'On a route',
                'details': ['Route A'],
              },
            }),
            409,
          );
        }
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

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> openMohan(WidgetTester tester) async {
    tester.view.physicalSize = const Size(375, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final people = await tester.runAsync(() => LiveDriverLabour.load(session));
    final mohan = people!.labour.single;
    expect(mohan.warehouseId, 'w-1');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: DriverLabourDetailScreen(person: mohan),
      ),
    );
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));
    await settle(tester);
  }

  Future<int?> active() async =>
      (await db.query(
            'warehouse_labour',
            columns: ['is_active'],
            where: "id = 'l-1'",
          )).single['is_active']
          as int?;

  testWidgets('deactivate, then reactivate, a labourer', (tester) async {
    calls.clear();
    refuse = false;
    await openMohan(tester);
    await tap(tester, 'driver-labour-deactivate');
    await tap(tester, 'driver-labour-dialog-confirm');

    expect(calls.single.$1, '/api/v1/mobile/warehouse-labour/l-1/deactivate');
    // A labourer's deactivate takes no body.
    expect(calls.single.$2, isEmpty);
    expect(await tester.runAsync(active), 0);
    expect(find.byKey(const Key('driver-labour-reactive')), findsOneWidget);

    await tap(tester, 'driver-labour-reactive');
    await tap(tester, 'driver-labour-dialog-confirm');
    expect(calls.last.$1, '/api/v1/mobile/warehouse-labour/l-1/activate');
    expect(await tester.runAsync(active), 1);
    // Let the toasts close.
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('on a route: "Can\'t deactivate yet"', (tester) async {
    calls.clear();
    refuse = true;
    await openMohan(tester);
    await tap(tester, 'driver-labour-deactivate');
    await tap(tester, 'driver-labour-dialog-confirm');

    expect(find.text('Can’t deactivate yet'), findsOneWidget);
    expect(find.textContaining('Route A'), findsOneWidget);
    expect(await tester.runAsync(active), 1);
  });
}
