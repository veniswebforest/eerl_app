import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/home/widgets/supervisor_todays_summary.dart';
import 'package:eerl_app/features/home/widgets/todays_summary.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Every Today's summary figure on the Collection Agent and Supervisor
/// homes opens the list behind it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  late String databasePath;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    databasePath = p.join(await getDatabasesPath(), 'summary_tiles_tap.db');
    AppDatabase.setDatabasePathForTesting(databasePath);
    await deleteDatabase(databasePath);
  });

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(databasePath);
  });

  Future<void> pump(WidgetTester tester, Widget summary) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: summary),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
  }

  testWidgets('Collection Agent: each figure opens its list', (tester) async {
    final opened = <String>[];
    await pump(
      tester,
      TodaysSummary(
        onCollectedTap: () => opened.add('collected'),
        onVerifiedTap: () => opened.add('verified'),
        onTransfersTap: () => opened.add('transfers'),
        onWalletTap: () => opened.add('wallet'),
      ),
    );

    for (final key in [
      'home-collected-summary-card',
      'home-verified-summary-card',
      'home-transfers-summary-card',
      'home-wallet-summary-card',
    ]) {
      await tester.tap(find.byKey(Key(key)));
      await tester.pump();
    }
    expect(opened, ['collected', 'verified', 'transfers', 'wallet']);
  });

  testWidgets('Supervisor: each figure opens its list', (tester) async {
    final opened = <String>[];
    await pump(
      tester,
      SupervisorTodaysSummary(
        onAgentsTap: () => opened.add('agents'),
        onTransfersTap: () => opened.add('transfers'),
        onStockTap: () => opened.add('stock'),
        onPendingExpensesTap: () => opened.add('expenses'),
      ),
    );

    for (final key in [
      'supervisor-summary-agents',
      'supervisor-summary-transfers',
      'supervisor-summary-stock',
      'supervisor-summary-pending-expenses',
    ]) {
      await tester.tap(find.byKey(Key(key)));
      await tester.pump();
    }
    expect(opened, ['agents', 'transfers', 'stock', 'expenses']);
  });

  /// Everything written in [tile] stands in the middle of it.
  void expectCentred(WidgetTester tester, Finder tile) {
    final texts = find.descendant(of: tile, matching: find.byType(Text));
    expect(texts, findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      expect(
        tester.getCenter(texts.at(i)).dx,
        closeTo(tester.getCenter(tile).dx, 0.5),
      );
    }
  }

  testWidgets('each figure stands in the middle of its tile', (tester) async {
    await pump(
      tester,
      const Column(children: [TodaysSummary(), SupervisorTodaysSummary()]),
    );
    for (final key in [
      'home-collected-summary-card',
      'home-wallet-summary-card',
      'supervisor-summary-agents',
      'supervisor-summary-pending-expenses',
    ]) {
      expectCentred(tester, find.byKey(Key(key)));
    }
  });
}
