import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/utils/map_launcher.dart';
import 'package:pickup_supervisor/features/route_detail/data/route_detail_live_data.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_models.dart';
import 'package:pickup_supervisor/features/stop_detail/view/stop_detail_screen.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _today = '2026-10-22';

/// PS-M04 Stop detail · Collected (Sorted) from SQLite: the record, each
/// item with its amount, and the KG / PCS totals (Figma 7028:6789).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;
  late OutboundLiveSession session;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'stop_detail_collected_live.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
    await BootstrapDatabaseApplier(database: db).apply(
      BootstrapData.fromJson({
        'cursor': 'c-1',
        'tables': {
          'pickup_trips': {
            'upserts': [
              {
                'id': 't-1',
                'route_id': 'r-1',
                'route_name': 'Adajan Morning',
                'trip_date': _today,
                'supervisor_id': 'u-sup',
                'warehouse_id': 'w-1',
                'warehouse_name': 'Udhna Warehouse',
                'shift_id': 'sh-1',
                'shift_name': 'Morning',
                'shift_start': '08:00',
                'shift_end': '12:00',
                'vehicle_kind': 'OWN',
                'vehicle_plate': 'GJ-05-BX-1234',
                'driver_id': 'u-drv',
                'driver_name': 'Vikram Singh',
                'status': 'ON_ROUTE',
                'trip_stops': [
                  {
                    'id': 'st-1',
                    'trip_id': 't-1',
                    'stop_order': 1,
                    'source_id': 's-1',
                    'status': 'COLLECTED',
                    'due_date': _today,
                    'source_name': 'ABC Textile Mills',
                    'source_address': 'U 9, 10, Siddhgiri Tower, Adajan',
                    'contact_name': 'Rakesh Shah',
                    'contact_role': 'Store manager',
                    'contact_phone': '98765 43214',
                    'material_mode': 'SORTED',
                    'item_ids': <String>[],
                    'entry_id': 'e-1',
                    'outcome': 'COLLECTED',
                    'entry_method': 'DRIVER',
                    'recorded_by_name': 'Vikram Singh',
                    'recorded_at': '2026-10-22T03:12:00.000Z',
                    'entered_at': '2026-10-22T03:13:00.000Z',
                    'entry_lat': 21.1959,
                    'entry_lng': 72.7933,
                    'distance_m': 18,
                    'gps_matched': 1,
                    'picked_by_hand': 0,
                    'entry_note':
                        'Front gate was closed, collected from the side entrance.',
                    'voice_url': 'https://files.example/voice.m4a',
                    'entry_lines': [
                      {
                        'item_id': 'i-1',
                        'item_name': 'PET Bottles',
                        'quantity': 270,
                        'unit': 'KG',
                        'photo_url': 'https://files.example/pet.jpg',
                      },
                      {
                        'item_id': 'i-2',
                        'item_name': 'HDPE Rigid',
                        'quantity': 80,
                        'unit': 'KG',
                      },
                      {
                        'item_id': 'i-3',
                        'item_name': 'E-Waste',
                        'quantity': 25,
                        'unit': 'PCS',
                      },
                    ],
                    'photo_urls': [
                      'https://files.example/pet.jpg',
                      'https://files.example/scale.jpg',
                    ],
                  },
                ],
              },
            ],
          },
        },
      }),
    );
    session = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: 'u-sup', name: 'Kiran Patel'),
      database: db,
      clock: OutboundClock(now: () => DateTime.utc(2026, 10, 22, 5)),
    );
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  testWidgets('a collected Sorted stop shows its whole record', (tester) async {
    tester.view.physicalSize = const Size(375, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final l10n = lookupDriverLocalizations(const Locale('en'));
    final trip = await tester.runAsync(
      () => LiveTripDetail.load(session, 't-1', l10n),
    );
    final stop = trip!.stops.single;
    expect(stop.status, StopStatus.collected);
    // The pieces line shows in the title and its own total.
    expect(stop.amountKg, '350');
    expect(stop.amountPcs, '25');
    final record = stop.record!;
    expect(record.items.map((i) => i.name), [
      'PET Bottles',
      'HDPE Rigid',
      'E-Waste',
    ]);
    // The scale photo saved right after the PET photo belongs to PET.
    expect(record.items.first.photos, [
      'https://files.example/pet.jpg',
      'https://files.example/scale.jpg',
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: StopDetailScreen(
          stop: stop,
          summary: trip.summary,
          tripState: trip.state,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Collected · 350 kg + 25 pcs'), findsOneWidget);
    expect(find.text('8:42 am · Thu 22 Oct 2026'), findsOneWidget);
    expect(
      find.text('By Vikram Singh (driver), in the app · 8:43 am'),
      findsOneWidget,
    );
    expect(find.text('Entered in the app'), findsOneWidget);
    expect(
      find.text('21.1959° N, 72.7933° E · 18 m from the pickup point'),
      findsOneWidget,
    );
    expect(find.text('Location matched'), findsOneWidget);
    expect(find.textContaining('Front gate was closed'), findsOneWidget);
    expect(find.byKey(const Key('stop-detail-voice-play')), findsOneWidget);
    expect(find.text('270.00'), findsOneWidget);
    expect(find.text('80.00'), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
    expect(find.text('350.00 KG.'), findsOneWidget);
    expect(find.text('25 PCS'), findsOneWidget);
    // No sample data on a live stop.
    expect(find.textContaining('Nisha Mehta'), findsNothing);

    // View on map opens the entry's GPS point.
    final opened = <Uri>[];
    MapLauncher.launcher = (uri) async {
      opened.add(uri);
      return true;
    };
    addTearDown(() => MapLauncher.launcher = (_) async => false);
    await tester.ensureVisible(find.byKey(const Key('stop-detail-view-map')));
    await tester.tap(find.byKey(const Key('stop-detail-view-map')));
    await tester.pump();
    expect(opened.single.toString(), contains('21.1959'));
  });
}
