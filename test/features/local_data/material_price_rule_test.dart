import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/configure_material/view/configure_material_screen.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The user's rule (30 Dec 2026): a material without a price (no rate, or a
/// rate of 0) is not offered on New collection and not listed in Configure
/// Materials, whether the centre shows prices for the type or not.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  final repository = EerlLocalRepository.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'material_price_rule_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  /// D2D shows prices, MRF does not. On each: PET ₹45, HDPE ₹0, Glass with
  /// no rate, Paper ₹12 (not ticked), Cans ₹0 (ticked, non-plastic).
  setUp(() async {
    await database.clearDatabaseOnLogout();
    await database.insert(DatabaseTables.centers, {
      'id': 'center-1',
      'name': 'Center One',
    });
    await database.setSyncMeta('active_center_id', 'center-1');
    await database.setSyncMeta('user_id', 'agent-1');
    for (final (channel, show) in const [('D2D', 1), ('MRF', 0)]) {
      await database.insert(DatabaseTables.centerChannels, {
        'center_id': 'center-1',
        'channel': channel,
        'show_price': show,
        'takes_payment': show,
      });
    }
    for (final (index, id, name, type, rate, ticked)
        in const <(int, String, String, String, double?, int)>[
          (0, 'pet', 'PET Bottles', 'PLASTIC', 45, 1),
          (1, 'hdpe', 'HDPE Cans', 'PLASTIC', 0, 1),
          (2, 'glass', 'Glass Jars', 'NON_PLASTIC', null, 1),
          (3, 'paper', 'Cardboard', 'NON_PLASTIC', 12, 0),
          (4, 'cans', 'Metal Cans', 'NON_PLASTIC', 0, 1),
        ]) {
      await database.insert(DatabaseTables.items, {
        'id': id,
        'name': name,
        'category_name': type,
        'material_type': type,
        'unit_code': 'KG',
        'unit_name': 'Kilogram',
        'is_active': 1,
      });
      for (final channel in const ['D2D', 'MRF']) {
        await database.insert(DatabaseTables.centerItems, {
          'center_id': 'center-1',
          'channel': channel,
          'item_id': id,
          'is_selected': ticked,
          'sort_order': index,
          'rate': rate,
        });
      }
    }
  });

  Future<List<String>> offered(
    String channel, {
    bool all = true,
    String? draft,
  }) async => [
    for (final item in await repository.getCollectionMaterials(
      channel: channel,
      allActive: all,
      keepCollectionId: draft,
    ))
      item.id,
  ];

  group('New collection', () {
    test('prices shown: only the materials with a price', () async {
      // Every active one (the picker), then the ticked ones (step 2 opens).
      expect(await offered('D2D'), ['pet', 'paper']);
      expect(await offered('D2D', all: false), ['pet']);
    });

    test('prices hidden: the same rule', () async {
      expect(await offered('MRF'), ['pet', 'paper']);
      expect(await offered('MRF', all: false), ['pet']);
    });

    test('a type whose materials have no price lists nothing', () async {
      await database.update(DatabaseTables.centerItems, {
        'rate': null,
      }, where: "channel = 'MRF'");
      expect(await offered('MRF'), isEmpty);
    });

    test('a price given later brings the material back', () async {
      await database.update(DatabaseTables.centerItems, {
        'rate': 30,
      }, where: "item_id = 'hdpe' AND channel = 'D2D'");
      expect(await offered('D2D'), ['pet', 'hdpe', 'paper']);
    });

    test('a draft keeps the line it has, also without a price now', () async {
      await database.insert(DatabaseTables.collections, {
        'id': 'draft-1',
        'center_id': 'center-1',
        'agent_id': 'agent-1',
        'agent_name': 'Agent One',
        'channel': 'D2D',
        'status': 'DRAFT',
        'updated_at': '2026-12-30T05:00:00.000Z',
        'sync_state': 'pending',
      });
      await database.insert(DatabaseTables.collectionItems, {
        'id': 'line-1',
        'collection_id': 'draft-1',
        'item_id': 'hdpe',
        'qty': 4,
        'sort_order': 0,
      });
      expect(await offered('D2D', draft: 'draft-1'), ['pet', 'hdpe', 'paper']);
      // Another collection does not get it.
      expect(await offered('D2D', draft: 'other'), ['pet', 'paper']);
    });
  });

  group('Configure Materials', () {
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 12; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 40));
      }
    }

    Future<void> open(WidgetTester tester, {double width = 390}) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ConfigureMaterialScreen(),
        ),
      );
      await settle(tester);
    }

    /// The screen opens on D2D; this opens the type list and picks [name].
    Future<void> pickType(WidgetTester tester, String name) async {
      await tester.tap(find.text('D2D').first);
      await settle(tester);
      await tester.tap(find.text(name).last);
      await settle(tester);
    }

    for (final width in [320.0, 390.0, 1024.0]) {
      testWidgets('prices shown: only priced materials at $width', (
        tester,
      ) async {
        await open(tester, width: width);
        expect(find.text('PET Bottles'), findsOneWidget);
        expect(find.text('HDPE Cans'), findsNothing);
        expect(find.text('Plastic (1)'), findsOneWidget);
        expect(find.text('Non-Plastic (1)'), findsOneWidget);

        await tester.tap(find.text('Non-Plastic (1)'));
        await settle(tester);
        expect(find.text('Cardboard'), findsOneWidget);
        expect(find.text('Glass Jars'), findsNothing);
        expect(find.text('Metal Cans'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('prices hidden: the same rule', (tester) async {
      await open(tester);
      await pickType(tester, 'MRF Station');
      expect(find.text('PET Bottles'), findsOneWidget);
      expect(find.text('HDPE Cans'), findsNothing);
      expect(find.text('Plastic (1)'), findsOneWidget);
      await tester.tap(find.text('Non-Plastic (1)'));
      await settle(tester);
      expect(find.text('Cardboard'), findsOneWidget);
      expect(find.text('Glass Jars'), findsNothing);
      expect(find.text('Metal Cans'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    for (final width in [320.0, 1024.0]) {
      testWidgets('an empty tab says so at $width', (tester) async {
        await tester.runAsync(
          () => database.update(DatabaseTables.centerItems, {
            'rate': null,
          }, where: "channel = 'D2D'"),
        );
        await open(tester, width: width);
        expect(
          find.byKey(const Key('configure-material-empty')),
          findsOneWidget,
        );
        expect(find.text('No materials found'), findsOneWidget);
        expect(tester.takeException(), isNull);
        // A type that has materials shows them, not the message.
        await pickType(tester, 'MRF Station');
        expect(find.text('No materials found'), findsNothing);
        expect(find.text('PET Bottles'), findsOneWidget);
      });
    }

    testWidgets('Save sends the whole tab, the unlisted ones as they were', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text('Non-Plastic (1)'));
      await settle(tester);
      // Tick Cardboard, the only one listed.
      await tester.tap(find.byType(Checkbox));
      await settle(tester);
      await tester.tap(find.byKey(const Key('configure-material-save')));
      await settle(tester);

      late List<Map<String, Object?>> outbox;
      late List<Map<String, Object?>> rows;
      await tester.runAsync(() async {
        outbox = await database.query(DatabaseTables.outbox);
        rows = await database.query(
          DatabaseTables.centerItems,
          where: "channel = 'D2D'",
        );
      });
      final body = jsonDecode(outbox.single['body']! as String) as Map;
      expect(body['tab'], 'NON_PLASTIC');
      expect(body['items'], [
        {'itemId': 'paper', 'isSelected': true, 'sortOrder': 0},
        {'itemId': 'glass', 'isSelected': true, 'sortOrder': 1},
        {'itemId': 'cans', 'isSelected': true, 'sortOrder': 2},
      ]);
      // On the phone they keep their tick and their (missing) price.
      Map<String, Object?> row(String id) =>
          rows.singleWhere((row) => row['item_id'] == id);
      expect(row('paper')['is_selected'], 1);
      expect(row('glass')['is_selected'], 1);
      expect(row('glass')['rate'], isNull);
      expect(row('cans')['rate'], 0);
      // The other tab was not touched.
      expect(row('hdpe')['sort_order'], 1);
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
    });
  });
}
