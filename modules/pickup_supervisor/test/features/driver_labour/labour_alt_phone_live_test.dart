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
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_add_route_flow.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A labourer's alternative number with whose it is (outbound doc, 23 Dec
/// 2026): the form, the route form's Add labour popup, the list and the
/// information screen.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;
  final calls = <Map>[];
  http.Response? answer;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'labour_alt_live.db');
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
        calls.add(jsonDecode(request.body) as Map);
        return answer ?? http.Response('{}', 200);
      }),
    );
    await BootstrapDatabaseApplier(database: db).apply(
      BootstrapData.fromJson({
        'cursor': 'c-1',
        'tables': {
          'warehouses': {
            'replace': [
              {'id': 'w-1', 'name': 'Udhna Warehouse', 'code': 'UDH'},
            ],
          },
          'outbound_vehicles': {
            'replace': [
              {
                'id': 'v-1',
                'warehouse_id': 'w-1',
                'plate_number': 'GJ05AB1234',
                'type_name': 'Tempo',
                'capacity_kg': 1500,
              },
            ],
          },
          'warehouse_labour': {
            'replace': [
              {
                'id': 'l-1',
                'warehouse_id': 'w-1',
                'number': 'UDH-LAB-0001',
                'name': 'Mohan',
                'phone': '98250 12458',
                'alt_phone': '98765 00011',
                'alt_phone_relation': 'SON',
              },
              {
                'id': 'l-2',
                'warehouse_id': 'w-1',
                'number': 'UDH-LAB-0002',
                'name': 'Sohan',
                'alt_phone': '98765 00022',
                'alt_phone_relation': 'FRIEND',
              },
            ],
          },
        },
      }),
    );
  });

  setUp(() {
    calls.clear();
    answer = null;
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

  Future<void> open(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(360, 1800);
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

  Future<void> tap(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.pump();
  }

  testWidgets('add: whose number is asked, then both are sent', (tester) async {
    await open(
      tester,
      const DriverLabourFormScreen(kind: DriverLabourKind.labour),
    );
    await type(tester, 'driver-labour-name', 'Rohan Shah');
    expect(find.byKey(const Key('labour-alt-relation')), findsNothing);

    // The labourer's own number is not a second one.
    await type(tester, 'driver-labour-mobile', '9825012458');
    await type(tester, 'labour-alt-number', '+91 98250 12458');
    await tap(tester, 'driver-labour-form-save');
    expect(
      find.text(
        'The alternative number is the same as their mobile. '
        'Enter a different one.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Say whose the alternative number is (son, wife…).'),
      findsOneWidget,
    );
    expect(calls, isEmpty);

    await type(tester, 'labour-alt-number', '98765');
    expect(find.text('Enter a number of 10 to 15 digits.'), findsOneWidget);
    await type(tester, 'labour-alt-number', '98765 00011');
    await tap(tester, 'labour-alt-relation');
    await tester.tap(find.text('Friend or neighbour'));
    await settle(tester);
    expect(find.byKey(const Key('labour-alt-relation-error')), findsNothing);
    await tap(tester, 'driver-labour-form-save');
    expect(calls.single['phone'], '9825012458');
    expect(calls.single['altPhone'], '98765 00011');
    expect(calls.single['altPhoneRelation'], 'FRIEND');
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
  });

  testWidgets('add without one sends neither key; a driver has no field', (
    tester,
  ) async {
    await open(
      tester,
      const DriverLabourFormScreen(kind: DriverLabourKind.labour),
    );
    await type(tester, 'driver-labour-name', 'Rohan Shah');
    // Typed and emptied again: whose number goes with it.
    await type(tester, 'labour-alt-number', '98765 00011');
    await type(tester, 'labour-alt-number', '');
    expect(find.byKey(const Key('labour-alt-relation')), findsNothing);
    await tap(tester, 'driver-labour-form-save');
    expect(calls.single.keys, isNot(contains('phone')));
    expect(calls.single.keys, isNot(contains('altPhone')));
    expect(calls.single.keys, isNot(contains('altPhoneRelation')));
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);

    await tester.pumpWidget(const SizedBox());
    await open(
      tester,
      const DriverLabourFormScreen(kind: DriverLabourKind.driver),
    );
    expect(find.byKey(const Key('labour-alt-number')), findsNothing);
  });

  testWidgets('the server\'s refusal shows under the number', (tester) async {
    answer = http.Response(
      jsonEncode({
        'error': {
          'code': 'SAME_AS_MOBILE',
          'message': 'Same as the mobile.',
          'details': [
            {'field': 'altPhone'},
          ],
        },
      }),
      422,
    );
    await open(
      tester,
      const DriverLabourFormScreen(kind: DriverLabourKind.labour),
    );
    await type(tester, 'driver-labour-name', 'Rohan Shah');
    await type(tester, 'labour-alt-number', '98765 00011');
    await tap(tester, 'labour-alt-relation');
    await tester.tap(find.text('Son'));
    await settle(tester);
    await tap(tester, 'driver-labour-form-save');
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    // The toast has gone; the message stays under the field until it changes.
    expect(find.text('Same as the mobile.'), findsOneWidget);
    await type(tester, 'labour-alt-number', '98765 00012');
    expect(find.text('Same as the mobile.'), findsNothing);
  });

  testWidgets('list, information and edit show and remove it', (tester) async {
    await open(
      tester,
      const DriverLabourDirectoryScreen(initialKind: DriverLabourKind.labour),
    );
    // Under the own number, or in its place when there is none.
    expect(find.text('98250 12458'), findsOneWidget);
    expect(find.text('98765 00011 · Son'), findsOneWidget);
    expect(find.text('98765 00022 · Friend or neighbour'), findsOneWidget);
    expect(find.text('No phone number'), findsNothing);

    await tap(tester, 'driver-labour-person-0');
    expect(find.byKey(const Key('labour-call-mobile')), findsOneWidget);
    expect(find.byKey(const Key('labour-call-alternative')), findsOneWidget);
    expect(find.text('Alternative number'), findsOneWidget);

    await tap(tester, 'driver-labour-edit');
    expect(find.text('Son'), findsOneWidget);
    // No ID number on file: an empty box, not the screens' dash.
    expect(find.text('—'), findsNothing);
    await type(tester, 'driver-labour-mobile', '');
    await type(tester, 'labour-alt-number', '');
    await tap(tester, 'driver-labour-form-save');
    // Cleared numbers go empty; the relationship goes with its number.
    expect(calls.single['phone'], '');
    expect(calls.single['altPhone'], '');
    expect(calls.single.keys, isNot(contains('altPhoneRelation')));
    // The information screen shows it as saved: a dash and no second row.
    expect(find.byKey(const Key('labour-call-mobile')), findsNothing);
    expect(find.byKey(const Key('labour-call-alternative')), findsNothing);
    expect(find.text('—'), findsWidgets);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
  });

  testWidgets('route form: the list shows it and Add labour sends it', (
    tester,
  ) async {
    await open(
      tester,
      const PickupSupervisorAddRouteAssignmentScreen(
        routeName: 'Route Z',
        warehouse: 'Udhna Warehouse',
        shift: 'Morning',
        warehouseId: 'w-1',
        shiftId: 'sh-1',
      ),
    );
    await tap(tester, 'add-route-labour');
    expect(find.text('98765 00011 · Son'), findsOneWidget);
    expect(find.text('98765 00022 · Friend or neighbour'), findsOneWidget);

    // Nobody by that name: Add, for the route's warehouse.
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('add-route-labour')),
        matching: find.byType(EditableText),
      ),
      'Rohan',
    );
    await settle(tester);
    await tap(tester, 'labour-option-add');
    expect(find.text('Add labour to Udhna Warehouse'), findsOneWidget);
    await type(tester, 'add-person-name', 'Rohan Shah');
    await type(tester, 'labour-alt-number', '98765 00033');
    await tap(tester, 'save-add-person');
    expect(calls, isEmpty);
    expect(find.byKey(const Key('labour-alt-relation-error')), findsOneWidget);
    await tap(tester, 'labour-alt-relation');
    await tester.ensureVisible(find.text('Wife'));
    await tester.tap(find.text('Wife'));
    await settle(tester);
    await tap(tester, 'save-add-person');
    expect(calls.single['warehouseId'], 'w-1');
    expect(calls.single['altPhone'], '98765 00033');
    expect(calls.single['altPhoneRelation'], 'WIFE');
    expect(find.byKey(const Key('add-labour-dialog')), findsNothing);
    expect(find.text('Rohan Shah'), findsWidgets);
  });
}
