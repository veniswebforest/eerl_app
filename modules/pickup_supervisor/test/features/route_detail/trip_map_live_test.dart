import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pickup_supervisor/features/route_detail/view/route_detail_screen.dart';
import 'package:pickup_supervisor/features/route_detail/widgets/route_detail_map_widgets.dart';
import 'package:pickup_supervisor/features/stop_detail/view/stop_detail_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _me = 'u-sup';
const _today = '2026-11-27';

/// Trip details → Map: the stops' and warehouse's pins from SQLite, the
/// lines in visiting order back to the warehouse, a pin opening its stop.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'trip_map_live_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 200; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      if (i > 10 && find.byType(CircularProgressIndicator).evaluate().isEmpty) {
        return;
      }
    }
  }

  Map<String, Object?> stop(
    String id,
    int order, {
    String status = 'PLANNED',
    double? lat,
    double? lng,
  }) => {
    'id': id,
    'trip_id': 't-1',
    'stop_order': order,
    'source_id': 's-$id',
    'status': status,
    'due_date': _today,
    'source_name': 'Shop $id',
    'source_address': 'Ring Road',
    'lat': lat,
    'lng': lng,
    'material_mode': 'MIXED',
  };

  Map<String, Object?> pickup(String id, int order) => {
    'id': id,
    'source_id': 's-$id',
    'origin': 'SCHEDULE',
    'status': 'PLANNED',
    'scheduled_for': _today,
    'slot_index': 0,
    'due_date': _today,
    'pickup_supervisor_id': _me,
    'source_name': 'Shop $id',
    'trip_id': 't-1',
    'stop_order': order,
  };

  testWidgets('the trip map draws the stops, the warehouse and the lines', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // No platform map in tests: a stand-in keeps the GoogleMap to look at.
    RouteDetailTripMap.mapBuilder = (map) => _MapStandIn(map);
    addTearDown(() => RouteDetailTripMap.mapBuilder = (map) => map);

    await tester.runAsync(() async {
      await BootstrapDatabaseApplier(database: db).apply(
        BootstrapData.fromJson({
          'cursor': 'c-1',
          'tables': {
            'warehouses': {
              'replace': [
                {
                  'id': 'w-1',
                  'name': 'Sachin',
                  'code': 'SCH',
                  'lat': 21.0800,
                  'lng': 72.8800,
                },
              ],
            },
            'warehouse_shifts': {
              'replace': [
                {
                  'id': 'sh-1',
                  'warehouse_id': 'w-1',
                  'name': 'Morning',
                  'start_time': '06:00',
                  'end_time': '14:00',
                },
              ],
            },
            'pickup_routes': {
              'upserts': [
                {
                  'id': 'r-1',
                  'name': 'Route A',
                  'supervisor_id': _me,
                  'warehouse_id': 'w-1',
                  'shift_id': 'sh-1',
                  'vehicle_kind': 'OWN',
                  'is_active': true,
                  'pickup_route_stops': [
                    {'id': 'rs-1', 'source_id': 's-p-1', 'stop_order': 1},
                    {'id': 'rs-2', 'source_id': 's-p-2', 'stop_order': 2},
                    {'id': 'rs-3', 'source_id': 's-p-3', 'stop_order': 3},
                  ],
                },
              ],
            },
            'pickup_trips': {
              'upserts': [
                {
                  'id': 't-1',
                  'route_id': 'r-1',
                  'route_name': 'Route A',
                  'trip_date': _today,
                  'supervisor_id': _me,
                  'warehouse_id': 'w-1',
                  'warehouse_name': 'Sachin',
                  'shift_id': 'sh-1',
                  'shift_name': 'Morning',
                  'shift_start': '06:00',
                  'shift_end': '14:00',
                  'vehicle_kind': 'OWN',
                  'vehicle_plate': 'GJ05AB1234',
                  'driver_id': 'u-drv',
                  'driver_name': 'Ravi',
                  'status': 'ON_ROUTE',
                  'started_at': '2026-11-27T02:35:00Z',
                  'trip_stops': [
                    stop(
                      'p-1',
                      1,
                      status: 'NOT_COLLECTED',
                      lat: 21.1700,
                      lng: 72.8300,
                    ),
                    stop('p-2', 2, lat: 21.1800, lng: 72.8100),
                    stop('p-3', 3, lat: 21.1900, lng: 72.8000),
                  ],
                },
              ],
            },
            'due_pickups': {
              'upserts': [pickup('p-1', 1), pickup('p-2', 2), pickup('p-3', 3)],
            },
          },
        }),
      );
      session = OutboundLiveSession.forTesting(
        actor: const OutboundActor(id: _me, name: 'Kiran Patel'),
        database: db,
        clock: OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4, 0)),
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            OutboundLiveScope(session: session, child: child!),
        home: const RouteDetailScreen(tripId: 't-1'),
      ),
    );
    await settle(tester);

    await tester.tap(find.byKey(const Key('route-detail-view-1')));
    await settle(tester);

    expect(find.byKey(const Key('route-detail-live-map')), findsOneWidget);
    final map = tester.widget<_MapStandIn>(find.byType(_MapStandIn)).map;
    final markers = {for (final m in map.markers) m.markerId.value: m};
    expect(
      markers.keys,
      unorderedEquals(['warehouse', 'stop-1', 'stop-2', 'stop-3']),
    );
    expect(markers['warehouse']!.position, const LatLng(21.08, 72.88));
    expect(markers['stop-2']!.position, const LatLng(21.18, 72.81));
    // The numbered pins and the "W" box are drawn, not Google's default pin.
    for (final m in markers.values) {
      expect(m.icon, isA<BytesMapBitmap>(), reason: m.markerId.value);
    }
    // The next stop sits on top of the others.
    expect(
      markers['stop-2']!.zIndexInt,
      greaterThan(markers['stop-3']!.zIndexInt),
    );
    expect(find.byKey(const Key('route-detail-add-sources')), findsNothing);

    // Solid: warehouse → stop 1 (recorded); dashed: stop 1 → 2 → 3 → warehouse.
    final lines = {for (final l in map.polylines) l.polylineId.value: l};
    expect(lines.keys, unorderedEquals(['done', 'to-go']));
    expect(lines['done']!.points, const [
      LatLng(21.08, 72.88),
      LatLng(21.17, 72.83),
    ]);
    expect(lines['done']!.patterns, isEmpty);
    expect(lines['to-go']!.points, const [
      LatLng(21.17, 72.83),
      LatLng(21.18, 72.81),
      LatLng(21.19, 72.80),
      LatLng(21.08, 72.88),
    ]);
    expect(lines['to-go']!.patterns, isNotEmpty);

    // Stop 2 is the next stop: its distance from stop 1 (0 kg, recorded).
    expect(find.textContaining('Next: 2 · Shop p-2'), findsOneWidget);

    // Street map by default; the switch turns on satellite imagery.
    expect(map.mapType, MapType.normal);
    await tester.tap(find.byKey(const Key('trip-map-type-satellite')));
    await tester.pump();
    expect(
      tester.widget<_MapStandIn>(find.byType(_MapStandIn)).map.mapType,
      MapType.hybrid,
    );
    await tester.tap(find.byKey(const Key('trip-map-type-map')));
    await tester.pump();
    expect(
      tester.widget<_MapStandIn>(find.byType(_MapStandIn)).map.mapType,
      MapType.normal,
    );

    // Tapping a pin opens the same stop screen as the list.
    markers['stop-3']!.onTap!();
    await settle(tester);
    expect(find.byType(StopDetailScreen), findsOneWidget);
    expect(find.textContaining('Shop p-3'), findsWidgets);
  });
}

/// Stands in for the platform map view in widget tests.
class _MapStandIn extends StatelessWidget {
  const _MapStandIn(this.map);

  final GoogleMap map;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
