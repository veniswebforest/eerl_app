import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/core/providers/network_provider.dart';
import 'package:eerl_app/core/router/app_route_data.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/core/theme/app_theme.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/collection/model/collection_entry_state.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/dashboard/provider/dashboard_navigation_provider.dart';
import 'package:eerl_app/features/home/view/home_screen.dart';
import 'package:eerl_app/features/home/widgets/collection_drafts.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/records/model/records_view_flag.dart';
import 'package:eerl_app/features/records/view/records_tab_screen.dart';
import 'package:eerl_app/features/records/widgets/collection_draft_card.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The agent's drafts on Home and in Records › Drafts, on the phone's own
/// data. No sync runs in these tests: what is saved must show without one.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  final repository = EerlLocalRepository.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'collection_drafts_display.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> addDraft(
    String id,
    String channel, {
    int daysAgo = 0,
    String center = 'center-1',
    Map<String, Object?> more = const {},
  }) => database.insert(DatabaseTables.collections, {
    'id': id,
    'center_id': center,
    'agent_id': 'agent-1',
    'agent_name': 'Agent One',
    'channel': channel,
    'status': 'DRAFT',
    'updated_at': DateTime.now()
        .toUtc()
        .subtract(Duration(days: daysAgo))
        .toIso8601String(),
    'sync_state': 'pending',
    ...more,
  });

  setUp(() async {
    // The phone parts Home asks for: a connection, and no location.
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (_) async => ['wifi'],
    );
    for (final name in const [
      'dev.fluttercommunity.plus/connectivity_status',
      'flutter.baseflow.com/geolocator_service_updates',
      'flutter.baseflow.com/geolocator_service_updates_android',
      'flutter.baseflow.com/geolocator_service_updates_apple',
    ]) {
      messenger.setMockMethodCallHandler(
        MethodChannel(name),
        (_) async => null,
      );
    }
    SharedPreferences.setMockInitialValues({});
    await database.clearDatabaseOnLogout();
    for (final (id, name) in const [
      ('center-1', 'Vesu Collection Centre'),
      ('center-2', 'Udhna Centre'),
    ]) {
      await database.insert(DatabaseTables.centers, {'id': id, 'name': name});
      await database.insert(DatabaseTables.myCenters, {
        'center_id': id,
        'is_primary': id == 'center-1' ? 1 : 0,
      });
    }
    await repository.selectCenter('center-1');
    await database.setSyncMeta('user_id', 'agent-1');
    await database.setSyncMeta('active_role', 'AGENT');
    for (final (id, unit) in const [('pet', 'KG'), ('can', 'PCS')]) {
      await database.insert(DatabaseTables.items, {
        'id': id,
        'name': id,
        'category_name': 'Plastic',
        'material_type': 'PLASTIC',
        'unit_code': unit,
        'unit_name': unit,
      });
    }
    await database.insert(DatabaseTables.vehicles, {
      'id': 'vehicle-1',
      'center_id': 'center-1',
      'plate_number': 'GJ 05 AB 1234',
      'is_active': 1,
    });
  });

  Future<void> addLines(String collectionId) async {
    for (final (index, line) in const [('pet', 12.5), ('can', 40.0)].indexed) {
      await database.insert(DatabaseTables.collectionItems, {
        'id': '$collectionId-$index',
        'collection_id': collectionId,
        'item_id': line.$1,
        'qty': line.$2,
        'sort_order': index,
      });
    }
  }

  /// Lets the real database answer: each of its steps needs real time, then a
  /// frame before the next one starts.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 40));
    }
  }

  AddCollectionRouteData? opened;

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(390, 1400),
    Locale locale = const Locale('en'),
  }) async {
    opened = null;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => screen),
        GoRoute(
          path: AppRoutes.addCollection,
          builder: (_, state) {
            opened = state.extra as AddCollectionRouteData?;
            return const Scaffold(body: Text('form'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiProvider(
        key: UniqueKey(),
        providers: [
          ChangeNotifierProvider(
            create: (_) => DashboardNavigationProvider(
              initialRole: DashboardUserRole.collectionAgent,
              initialPageKey: 'home',
            ),
          ),
          ChangeNotifierProvider.value(value: BootstrapSyncService.instance),
          ChangeNotifierProvider(
            create: (_) =>
                NetworkProvider(internetAccessChecker: () async => true),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await settle(tester);
  }

  const home = Scaffold(body: SingleChildScrollView(child: CollectionDrafts()));
  const tab = RecordsTabScreen(initialView: RecordsViewFlag.drafts);
  final cards = find.byType(CollectionDraftCard);
  Finder inCard(String text) =>
      find.descendant(of: cards, matching: find.text(text));

  for (final (channel, type) in const [
    ('D2D', CollectionType.d2d),
    ('MRF', CollectionType.mrfStation),
    ('RAMP', CollectionType.ramp),
  ]) {
    testWidgets('Continue on Home opens that $channel draft', (tester) async {
      await tester.runAsync(() => addDraft('draft-$channel', channel));
      await show(tester, const HomeScreen());
      final button = find.byKey(const Key('continue-draft-collection'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await settle(tester);

      expect(opened?.collectionId, 'draft-$channel');
      expect(opened?.initialType, type);
      // No sample items: the form reads the draft's own lines.
      expect(opened?.initialSelectedItems, isEmpty);
    });
  }

  testWidgets('Continue in Records opens the same draft', (tester) async {
    await tester.runAsync(() => addDraft('draft-1', 'RAMP'));
    await show(tester, tab);
    await tester.tap(find.text('Continue'));
    await settle(tester);

    expect(opened?.collectionId, 'draft-1');
    expect(opened?.initialType, CollectionType.ramp);
  });

  testWidgets('the card says the type, whose it is and what is on it', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addDraft(
        'd2d',
        'D2D',
        more: {'vehicle_id': 'vehicle-1', 'given_by_name': 'Ramesh Patel'},
      );
      await addLines('d2d');
    });
    for (final screen in [home, tab]) {
      await show(tester, screen);
      expect(cards, findsOneWidget);
      expect(inCard('D2D'), findsOneWidget);
      expect(inCard('GJ 05 AB 1234 · Ramesh Patel'), findsOneWidget);
      expect(inCard('12.50kg / 40pcs'), findsOneWidget);
      expect(inCard('2 items'), findsOneWidget);
      expect(inCard('Vesu Collection Centre'), findsOneWidget);
    }
  });

  testWidgets('MRF and Ramp show their names, not the stored code', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addDraft('mrf', 'MRF');
      await addDraft('ramp', 'RAMP', more: {'handed_over_by': 'Sunita Ben'});
    });
    await show(tester, tab);
    expect(inCard('MRF Station'), findsOneWidget);
    expect(inCard('Ramp'), findsOneWidget);
    expect(inCard('Sunita Ben'), findsOneWidget);
    expect(inCard('MRF'), findsNothing);
    expect(inCard('RAMP'), findsNothing);
  });

  testWidgets('a draft older than 7 days is still in the tab', (tester) async {
    await tester.runAsync(() async {
      await addDraft('new', 'D2D');
      await addDraft('old', 'RAMP', daysAgo: 30);
    });
    await show(tester, home);
    expect(
      find.descendant(
        of: find.byKey(const Key('collection-drafts-count')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    await show(tester, tab);
    expect(cards, findsNWidgets(2));

    // A date the agent picks still narrows them, and All brings them back.
    Future<void> pick(String key) async {
      await tester.tap(find.byKey(const Key('records-date-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(key)));
      await tester.tap(find.byKey(const Key('records-apply-filter')));
      await tester.pumpAndSettle();
    }

    await pick('records-date-today');
    expect(inCard('D2D'), findsOneWidget);
    expect(cards, findsOneWidget);
    await pick('records-date-all');
    expect(cards, findsNWidgets(2));

    // History keeps its three dates.
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('records-date-filter')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('records-date-all')), findsNothing);
  });

  for (final (name, screen) in [('Home', home), ('Records', tab)]) {
    testWidgets(
      '$name shows a saved, discarded or other-centre draft at once',
      (tester) async {
        await tester.runAsync(
          () => addDraft('far', 'RAMP', center: 'center-2'),
        );
        await show(tester, screen);
        expect(cards, findsNothing);

        await tester.runAsync(
          () => repository.saveCollection(
            collection: CollectionModel(
              id: 'saved',
              centerId: 'center-1',
              agentId: 'agent-1',
              agentName: 'Agent One',
              channel: 'D2D',
              status: 'DRAFT',
              givenByName: 'Ramesh Patel',
              handoverPhotoUrls: const [],
              updatedAt: DateTime.now().toUtc().toIso8601String(),
              syncState: 'pending',
            ),
            items: const [],
            submit: false,
          ),
        );
        await settle(tester);
        expect(inCard('Ramesh Patel'), findsOneWidget);

        await tester.runAsync(() => repository.discardDraft('saved'));
        await settle(tester);
        expect(cards, findsNothing);

        await tester.runAsync(() => repository.selectCenter('center-2'));
        await settle(tester);
        expect(inCard('Ramp'), findsOneWidget);
      },
    );
  }

  for (final width in [320.0, 390.0, 1024.0]) {
    for (final language in ['en', 'gu', 'hi']) {
      testWidgets('no overflow at $width in $language', (tester) async {
        await tester.runAsync(() async {
          await addDraft(
            'long',
            'MRF',
            more: {
              'vehicle_id': 'vehicle-1',
              'given_by_name': 'Rameshchandra Bhikhabhai Prajapati',
            },
          );
          await addLines('long');
        });
        for (final screen in [home, tab]) {
          await show(
            tester,
            screen,
            size: Size(width, 900),
            locale: Locale(language),
          );
          expect(cards, findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      });
    }
  }
}
