import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/core/theme/app_theme.dart';
import 'package:eerl_app/features/transfer_requests/model/transfer_request_item.dart';
import 'package:eerl_app/features/transfer_requests/view/transfer_request_detail_screen.dart';
import 'package:eerl_app/features/transfer_requests/view/transfer_requests_screen.dart';
import 'package:eerl_app/features/transfer_requests/widgets/transfer_request_card.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The list and the detail of a transfer, on the phone's own data: every
/// quantity in the materials' own unit, kilograms and pieces never added.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'transfer_quantity_units.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
    await database.insert(DatabaseTables.centers, {
      'id': 'center-1',
      'name': 'Center One',
    });
    await database.insert(DatabaseTables.myCenters, {
      'center_id': 'center-1',
      'is_primary': 1,
    });
    await database.setSyncMeta('active_center_id', 'center-1');
    await database.setSyncMeta('user_id', 'agent-1');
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
    // fixed_qty is one number without a unit; the app writes the total there.
    for (final (id, status, fixed, lines)
        in const <(String, String, double?, List<(String, double, double?)>)>[
          ('kg', 'REQUESTED', 930.6, [('pet', 930.6, null)]),
          ('pcs', 'REQUESTED', 25, [('can', 25, null)]),
          (
            'both',
            'REQUESTED',
            955.6,
            [('pet', 930.6, null), ('can', 25, null)],
          ),
          ('sent', 'DISPATCHED', null, [('can', 25, 24)]),
        ]) {
      await database.insert(DatabaseTables.transfers, {
        'id': id,
        'number': 'TRF-$id',
        'center_id': 'center-1',
        'type': 'STOCK_TRANSFER',
        'status': status,
        'fixed_qty': fixed,
        'requested_by': 'agent-1',
        'requested_by_name': 'Agent One',
        'requested_at': '2026-12-30T05:00:00.000Z',
        'sync_state': 'synced',
      });
      for (final (index, line) in lines.indexed) {
        await database.insert(DatabaseTables.transferItems, {
          'id': '$id-$index',
          'transfer_id': id,
          'item_id': line.$1,
          'qty': line.$2,
          'dispatched_qty': line.$3,
        });
      }
    }
  });

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    double width = 390,
  }) async {
    tester.view.physicalSize = Size(width, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 40));
    }
  }

  for (final role in ['AGENT', 'SUPERVISOR']) {
    testWidgets('$role list: each request in its own unit', (tester) async {
      await show(
        tester,
        TransferRequestsScreen(roleLoader: () async => role),
        width: 1024,
      );
      expect(find.text('Total : 930.60 KG'), findsOneWidget);
      expect(find.text('Total : 25.00 PCS'), findsOneWidget);
      expect(find.text('Total : 930.60 KG · 25.00 PCS'), findsOneWidget);
      // What was sent, once it was sent.
      expect(find.text('Total : 24.00 PCS'), findsOneWidget);
      expect(find.textContaining('955.60'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$role detail: the same units', (tester) async {
      Future<void> open(String id) => show(
        tester,
        TransferRequestDetailScreen(
          transferId: id,
          roleLoader: () async => role,
        ),
      );
      // The requested quantity and the material's line. The supervisor's
      // Stock in Hand and Free to Send are the centre's stock (30 Dec 2026),
      // in the same unit.
      const own = 2;

      await open('pcs');
      expect(find.text('25.00 PCS'), findsNWidgets(own));
      expect(find.textContaining('KG'), findsNothing);

      await open('kg');
      expect(find.text('930.60 KG'), findsNWidgets(own));
      expect(find.textContaining('PCS'), findsNothing);

      await open('both');
      expect(find.text('930.60 KG · 25.00 PCS'), findsNWidgets(own - 1));
      expect(find.text('930.60 KG'), findsOneWidget);
      expect(find.text('25.00 PCS'), findsOneWidget);
      expect(find.textContaining('955.60'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a long total in two units is seen whole at 320 px', (
    tester,
  ) async {
    const total = '129304.60 KG · 12500.00 PCS';
    await show(
      tester,
      Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: TransferRequestCard(
            item: const TransferRequestItem(
              transferId: 't',
              id: 'TRF-1',
              destination: 'Bhatar',
              totalWeight: total,
              date: '30 Dec 2026',
              time: '10:30 AM',
              status: TransferRequestStatus.pending,
            ),
            onTap: () {},
          ),
        ),
      ),
      width: 320,
    );
    final text = find.text('Total : $total');
    final card = tester.getRect(find.byType(TransferRequestCard));
    // As drawn (after shrinking) it ends inside the card, and is not cut.
    expect(tester.getRect(text).right, lessThanOrEqualTo(card.right - 14));
    expect(tester.widget<Text>(text).overflow, isNull);
    expect(tester.takeException(), isNull);
  });
}
