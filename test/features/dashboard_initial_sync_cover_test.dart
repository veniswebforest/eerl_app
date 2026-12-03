import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/providers/app_lock_provider.dart';
import 'package:eerl_app/core/providers/bluetooth_weight_provider.dart';
import 'package:eerl_app/core/providers/locale_provider.dart';
import 'package:eerl_app/core/providers/network_provider.dart';
import 'package:eerl_app/core/providers/theme_provider.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/dashboard/view/main_dashboard_screen.dart';
import 'package:eerl_app/features/dashboard/widgets/dynamic_bottom_nav_bar.dart';
import 'package:eerl_app/features/home/view/home_screen.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The first-login "Syncing data..." cover lies over the bottom bar too, as
/// on the Driver and Pickup Supervisor homes.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late String path;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'dashboard_sync_cover.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await AppDatabase.instance.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  testWidgets('covers the dashboard and its bottom bar', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) =>
                NetworkProvider(internetAccessChecker: () async => true),
          ),
          ChangeNotifierProvider.value(value: BootstrapSyncService.instance),
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => AppLockProvider()),
          ChangeNotifierProvider.value(value: BluetoothWeightProvider.instance),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MainDashboardScreen(showInitialLoginLoader: true),
        ),
      ),
    );
    final cover = tester.getRect(find.byType(HomeInitialSyncCover));
    final bar = tester.getRect(find.byType(DynamicBottomNavBar));
    expect(find.byType(HomeInitialSyncCover), findsOneWidget);
    expect(cover.bottom, greaterThanOrEqualTo(bar.bottom));
    // Taps on the bar land on the cover.
    final hit = tester.hitTestOnBinding(bar.center);
    final box = tester.renderObject(
      find.byKey(const Key('home-initial-login-loader-overlay')),
    );
    expect(hit.path.any((e) => e.target == box), isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 20));
  });
}
