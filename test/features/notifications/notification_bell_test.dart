import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/core/providers/app_lock_provider.dart';
import 'package:eerl_app/core/providers/locale_provider.dart';
import 'package:eerl_app/core/providers/network_provider.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/core/theme/app_theme.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/collection/view/collections_tab_screen.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/dashboard/provider/dashboard_navigation_provider.dart';
import 'package:eerl_app/features/home/view/home_screen.dart';
import 'package:eerl_app/features/notifications/service/unread_notification_count.dart';
import 'package:eerl_app/features/notifications/view/notifications_screen.dart';
import 'package:eerl_app/features/notifications/widgets/app_notification_bell.dart';
import 'package:eerl_app/features/profile/view/profile_screen.dart';
import 'package:eerl_app/features/records/view/records_tab_screen.dart';
import 'package:eerl_app/features/stock/view/facility_stock_screen.dart';
import 'package:eerl_app/features/verification/view/supervisor_verification_screen.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/app_unread_bell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The bell of the Collection Agent and Supervisor: the same count, tap and
/// place on every tab.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  late final counter = UnreadNotificationCount.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'notification_bell_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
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
    await database.insert(DatabaseTables.centers, {
      'id': 'center-1',
      'name': 'Center One',
    });
    await database.insert(DatabaseTables.myCenters, {
      'center_id': 'center-1',
      'is_primary': 1,
    });
    await database.setSyncMeta('active_center_id', 'center-1');
    await database.setSyncMeta('user_id', 'user-1');
    await database.setSyncMeta('user_name', 'Rahul');
    await database.setSyncMeta('active_role', 'AGENT');
    for (final (id, role) in const [
      ('a-1', 'AGENT'),
      ('a-2', 'AGENT'),
      ('s-1', 'SUPERVISOR'),
      ('old', null),
    ]) {
      await database.insert(DatabaseTables.notifications, {
        'id': id,
        'type': 'TASK',
        'title': 'Title $id',
        'body': 'Body',
        'role': role,
        'created_at': '2026-12-29T05:00:00.000Z',
        'sync_state': 'synced',
      });
    }
    counter.value = 0;
  });

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 40));
    }
  }

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    DashboardUserRole role = DashboardUserRole.collectionAgent,
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => screen),
        GoRoute(
          path: AppRoutes.notifications,
          builder: (_, _) => const NotificationsScreen(),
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
              initialRole: role,
              initialPageKey: 'home',
            ),
          ),
          ChangeNotifierProvider.value(value: BootstrapSyncService.instance),
          ChangeNotifierProvider(
            create: (_) =>
                NetworkProvider(internetAccessChecker: () async => true),
          ),
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
          ChangeNotifierProvider(create: (_) => AppLockProvider()),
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

  /// Every tab with a bell, by role.
  const tabs = <(String, Widget, DashboardUserRole)>[
    ('agent home', HomeScreen(), DashboardUserRole.collectionAgent),
    ('collections', CollectionsTabScreen(), DashboardUserRole.collectionAgent),
    ('records', RecordsTabScreen(), DashboardUserRole.collectionAgent),
    (
      'verification',
      Scaffold(body: SupervisorVerificationScreen()),
      DashboardUserRole.supervisor,
    ),
    ('agent profile', ProfileScreen(), DashboardUserRole.collectionAgent),
    ('supervisor home', HomeScreen(), DashboardUserRole.supervisor),
    (
      'stock',
      Scaffold(body: FacilityStockScreen()),
      DashboardUserRole.supervisor,
    ),
    (
      'supervisor profile',
      ProfileScreen(isSupervisor: true),
      DashboardUserRole.supervisor,
    ),
  ];
  final bell = find.byType(AppNotificationBell);
  final badge = find.byKey(const Key('unread-bell-count'));

  for (final size in const [Size(320, 640), Size(390, 844), Size(1024, 1366)]) {
    testWidgets('the bell keeps its place on every tab at ${size.width}', (
      tester,
    ) async {
      final places = <String, Rect>{};
      for (final (name, screen, role) in tabs) {
        await show(tester, screen, role: role, size: size);
        expect(bell, findsOneWidget, reason: name);
        places[name] = tester.getRect(bell);
        expect(tester.takeException(), isNull, reason: name);
      }
      expect(places.values.toSet(), hasLength(1), reason: '$places');
      expect(places.values.first.size, const Size(45, 45));
    });
  }

  testWidgets('the title starts at the same height on every tab', (
    tester,
  ) async {
    final tops = <String, double>{};
    for (final (name, screen, title) in const <(String, Widget, String)>[
      ('home', HomeScreen(), 'Welcome back!'),
      ('collections', CollectionsTabScreen(), 'Collections'),
      ('stock', Scaffold(body: FacilityStockScreen()), 'Stock'),
      ('profile', ProfileScreen(), 'User Profile'),
      ('records', RecordsTabScreen(), ''),
      ('verification', Scaffold(body: SupervisorVerificationScreen()), ''),
    ]) {
      await show(tester, screen);
      // The first 20 px text from the top is the title.
      final titles = find.byWidgetPredicate(
        (w) => w is Text && w.style?.fontSize == 20,
      );
      expect(titles, findsWidgets, reason: '$name $title');
      tops[name] = tester.getTopLeft(titles.first).dy;
    }
    final values = tops.values.toList()..sort();
    // The second line is 12 px on Home and 14 px elsewhere: a pixel at most.
    expect(values.last - values.first, lessThanOrEqualTo(1.5), reason: '$tops');
  });

  testWidgets('every bell shows the active role\'s unread count', (
    tester,
  ) async {
    for (final (name, screen, role) in tabs) {
      await tester.runAsync(
        () => database.setSyncMeta(
          'active_role',
          role == DashboardUserRole.supervisor ? 'SUPERVISOR' : 'AGENT',
        ),
      );
      await show(tester, screen, role: role);
      expect(
        find.descendant(
          of: badge,
          matching: find.text(role == DashboardUserRole.supervisor ? '1' : '2'),
        ),
        findsOneWidget,
        reason: name,
      );
      expect(find.byKey(const Key('unread-bell-dot')), findsNothing);
    }
  });

  testWidgets('nothing on the bell when all is read', (tester) async {
    await tester.runAsync(
      () => database.update(DatabaseTables.notifications, {
        'read_at': '2026-12-29T06:00:00.000Z',
      }, where: '1 = 1'),
    );
    await show(tester, const CollectionsTabScreen());
    expect(bell, findsOneWidget);
    expect(badge, findsNothing);
    expect(find.byKey(const Key('unread-bell-dot')), findsNothing);
  });

  testWidgets('a tap opens Notifications; reading one lowers the count', (
    tester,
  ) async {
    await show(tester, const CollectionsTabScreen());
    expect(counter.value, 2);
    await tester.tap(bell);
    await settle(tester);
    expect(find.byType(NotificationsScreen), findsOneWidget);
    await tester.tap(find.text('Title a-1'));
    await settle(tester);
    expect(counter.value, 1);
  });

  testWidgets('a large count reads 99+', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: AppUnreadBell(count: 120))),
    );
    expect(find.text('99+'), findsOneWidget);
    expect(tester.getSize(find.byType(AppUnreadBell)), const Size(45, 45));
  });
}
