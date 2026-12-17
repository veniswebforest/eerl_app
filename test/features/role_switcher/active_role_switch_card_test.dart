import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/role_switcher/widgets/active_role_switch_card.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  late String databasePath;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    databasePath = p.join(
      await getDatabasesPath(),
      'active_role_switch_card_test.db',
    );
    AppDatabase.setDatabasePathForTesting(databasePath);
    await deleteDatabase(databasePath);
  });

  setUp(() => database.clearDatabaseOnLogout());

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(databasePath);
  });

  Future<void> addRole(String key, String name) => database.insert(
    DatabaseTables.myRoles,
    {'role_key': key, 'role_name': name, 'modules': '[]'},
  );

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ActiveRoleSwitchCard(role: DashboardUserRole.driver),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  testWidgets('a driver with another role sees the role and Switch Role', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addRole('DRIVER', 'Driver');
      await addRole('AGENT', 'Collection Agent');
    });
    await pump(tester);

    expect(find.byKey(const Key('active-role-switch-card')), findsOneWidget);
    expect(find.text('Driver'), findsOneWidget);
    expect(find.byKey(const Key('home-switch-role-button')), findsOneWidget);
    // No centre row for an outbound role.
    expect(find.byType(Divider), findsNothing);
  });

  testWidgets('a driver with one role sees no role card', (tester) async {
    await tester.runAsync(() => addRole('DRIVER', 'Driver'));
    await pump(tester);

    // One role: nothing to switch to, so the home leaves the card out.
    expect(find.byKey(const Key('active-role-switch-card')), findsNothing);
    expect(find.text('Driver'), findsNothing);
    expect(find.byKey(const Key('home-switch-role-button')), findsNothing);
  });
}
