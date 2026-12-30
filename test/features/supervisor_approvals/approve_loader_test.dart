import 'dart:async';
import 'dart:io';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_theme.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/supervisor_category_request/view/supervisor_category_request_screen.dart';
import 'package:eerl_app/features/transfer_requests/view/supervisor_transfer_approval_screen.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Approve on a category request and on a transfer: saved on the phone first,
/// with the loader and no second tap; the API call never holds the screen.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'approve_loader_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  setUp(() async {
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
    await database.setSyncMeta('user_id', 'supervisor-1');
    await database.setSyncMeta('user_name', 'Supervisor One');
    await database.insert(DatabaseTables.destinations, {
      'id': 'destination-1',
      'name': 'Recycler One',
    });
    await database.insert(DatabaseTables.transferVehicles, {
      'id': 'truck-1',
      'number': 'GJ-05-EE-1001',
      'ownership': 'COMPANY',
    });
    await database.insert(DatabaseTables.transfers, {
      'id': 'transfer-1',
      'center_id': 'center-1',
      'type': 'STOCK_TRANSFER',
      'status': 'REQUESTED',
      'requested_by': 'agent-1',
      'requested_by_name': 'Agent One',
      'requested_at': '2026-10-09T05:00:00.000Z',
      'sync_state': 'synced',
    });
    await database.insert(DatabaseTables.categoryRequests, {
      'id': 'category-1',
      'center_id': 'center-1',
      'name': 'Parking',
      'status': 'PENDING',
      'requested_by': 'agent-1',
      'created_at': '2026-10-30T05:00:00.000Z',
      'sync_state': 'synced',
    });
  });

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  /// Lets the real database answer: each of its steps needs real time, then a
  /// frame before the next one starts.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 40));
    }
  }

  Future<void> show(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    );
    await settle(tester);
  }

  final categoryApprove = find.byKey(const Key('category-request-approve'));
  final confirm = find.byKey(const Key('supervisor-transfer-confirm'));
  Finder loader(Finder button) => find.descendant(
    of: button,
    matching: find.byType(CircularProgressIndicator),
  );
  bool enabled(WidgetTester tester, Finder button) =>
      tester.widget<ButtonStyleButton>(button).onPressed != null;

  Future<void> openCategory(
    WidgetTester tester,
    Future<void> Function() sync,
  ) async {
    await show(
      tester,
      SupervisorCategoryRequestScreen(onBack: () {}, syncAfterDecision: sync),
    );
    await tester.tap(find.byKey(const ValueKey('category-request-pending-0')));
    await settle(tester);
  }

  Future<void> openTransfer(
    WidgetTester tester,
    Future<void> Function() sync,
  ) async {
    await show(
      tester,
      SupervisorTransferApprovalScreen(
        transfer: const TransferModel(
          id: 'transfer-1',
          centerId: 'center-1',
          type: 'STOCK_TRANSFER',
          status: 'REQUESTED',
          requestedBy: 'agent-1',
          requestedByName: 'Agent One',
          requestedAt: '2026-10-09T05:00:00.000Z',
          syncState: 'synced',
        ),
        items: const [],
        vehicles: const [
          TransferVehicleModel(
            id: 'truck-1',
            number: 'GJ-05-EE-1001',
            ownership: 'COMPANY',
          ),
        ],
        destinations: const [
          DestinationModel(id: 'destination-1', name: 'Recycler One'),
        ],
        onBack: () {},
        onApproved: () {},
        syncAfterDecision: sync,
      ),
    );
    for (final key in const [
      Key('supervisor-transfer-vehicle-dropdown'),
      ValueKey('transfer-vehicle-truck-1'),
      Key('supervisor-transfer-continue'),
      Key('supervisor-transfer-destination-dropdown'),
      ValueKey('supervisor-transfer-destination-destination-1'),
    ]) {
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
    }
  }

  /// The decision is on the phone and waits in the outbox.
  Future<void> expectSaved(
    WidgetTester tester,
    String table,
    String status,
  ) async {
    late List<Map<String, Object?>> rows;
    late List<Map<String, Object?>> outbox;
    await tester.runAsync(() async {
      rows = await database.query(table);
      outbox = await database.query(DatabaseTables.outbox);
    });
    expect(rows.single['status'], status);
    expect(outbox, hasLength(1));
  }

  /// Somebody else decided it meanwhile: the save on the phone refuses.
  Future<void> decideElsewhere(WidgetTester tester, String table) =>
      tester.runAsync(
        () => database.update(table, {'status': 'REJECTED'}, where: '1 = 1'),
      );

  testWidgets('category request: does not wait for the API', (tester) async {
    var syncs = 0;
    await openCategory(tester, () {
      syncs++;
      return Completer<void>().future; // never answers
    });
    final reject = find.byKey(const Key('category-request-reject'));
    expect(loader(categoryApprove), findsNothing);

    // While it is being saved: the loader on green, no second tap.
    await tester.tap(categoryApprove);
    await tester.pump();
    expect(loader(categoryApprove), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(categoryApprove)
          .style
          ?.backgroundColor
          ?.resolve({WidgetState.disabled}),
      AppColors.primary500,
    );
    expect(enabled(tester, categoryApprove), isFalse);
    expect(enabled(tester, reject), isFalse);

    await settle(tester);
    expect(syncs, 1);
    expect(loader(categoryApprove), findsNothing);
    expect(
      find.byKey(const Key('category-request-back-to-list')),
      findsOneWidget,
    );
    await expectSaved(tester, DatabaseTables.categoryRequests, 'APPROVED');

    // Closing the success dialog by a tap outside does not allow a second one.
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
    expect(
      find.byKey(const Key('category-request-back-to-list')),
      findsNothing,
    );
    expect(enabled(tester, categoryApprove), isFalse);
    expect(enabled(tester, reject), isFalse);
  });

  testWidgets('category request: not saved gives the buttons back', (
    tester,
  ) async {
    var syncs = 0;
    await openCategory(tester, () async => syncs++);
    await decideElsewhere(tester, DatabaseTables.categoryRequests);
    await tester.tap(categoryApprove);
    await settle(tester);

    expect(find.textContaining('Only a pending'), findsOneWidget);
    expect(syncs, 0);
    expect(loader(categoryApprove), findsNothing);
    expect(enabled(tester, categoryApprove), isTrue);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('transfer: does not wait for the API', (tester) async {
    var syncs = 0;
    await openTransfer(tester, () {
      syncs++;
      return Completer<void>().future; // never answers
    });
    expect(loader(confirm), findsNothing);

    await tester.tap(confirm);
    await tester.pump();
    expect(loader(confirm), findsOneWidget);
    expect(enabled(tester, confirm), isFalse);

    // Back on the vehicle step while it is saved: Continue waits too.
    await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
    await tester.pump();
    final next = find.byKey(const Key('supervisor-transfer-continue'));
    expect(enabled(tester, next), isFalse);

    await settle(tester);
    expect(syncs, 1);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.byKey(const Key('supervisor-transfer-approval-dialog')),
      findsOneWidget,
    );
    await expectSaved(tester, DatabaseTables.transfers, 'APPROVED');
  });

  testWidgets('transfer: not saved gives the button back', (tester) async {
    var syncs = 0;
    await openTransfer(tester, () async => syncs++);
    await decideElsewhere(tester, DatabaseTables.transfers);
    await tester.tap(confirm);
    await settle(tester);

    expect(syncs, 0);
    expect(
      find.byKey(const Key('supervisor-transfer-approval-dialog')),
      findsNothing,
    );
    expect(loader(confirm), findsNothing);
    expect(enabled(tester, confirm), isTrue);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
  });

  test('no supervisor screen waits for the API', () {
    final waiting = [
      for (final file
          in Directory('lib/features')
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart')))
        if (!file.path.contains('/bootstrap/') &&
            RegExp(
              r'await\s+\(?(OutgoingSyncService\.instance\s*\.drain|'
              r'widget\.syncAfterDecision|'
              r'BootstrapSyncService\.instance\s*\.triggerAfterLocalMutation)',
            ).hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(waiting, isEmpty);
  });
}
