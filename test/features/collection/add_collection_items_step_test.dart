import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/collection/model/collection_entry_state.dart';
import 'package:eerl_app/features/collection/view/add_collection_screen.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:eerl_app/shared/widgets/app_photo_capture.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Add Collection has two steps: the details, then the items. Materials are
/// added on the items step from "Add collection item", and each card can be
/// taken off with its delete icon.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'add_collection_items_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
    // Location and Bluetooth plugins are not there in a test.
    for (final channel in const [
      'flutter.baseflow.com/geolocator',
      'flutter.baseflow.com/geolocator_android',
      'flutter.baseflow.com/permissions/methods',
    ]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(channel), (_) async => null);
    }
  });

  setUp(() async {
    await database.clearDatabaseOnLogout();
    await database.insert(DatabaseTables.centers, {
      'id': 'center-1',
      'name': 'Center One',
    });
    await database.insert(DatabaseTables.centerChannels, {
      'center_id': 'center-1',
      'channel': 'D2D',
      'show_price': 1,
      'takes_payment': 1,
    });
    // Glass is on the centre but not ticked in Configure Materials.
    for (final (index, id, name, type, ticked) in const [
      (0, 'pet', 'PET Bottles', 'PLASTIC', 1),
      (1, 'hdpe', 'HDPE Cans', 'PLASTIC', 1),
      (2, 'paper', 'Cardboard', 'NON_PLASTIC', 1),
      (3, 'glass', 'Glass Jars', 'NON_PLASTIC', 0),
    ]) {
      await database.insert(DatabaseTables.items, {
        'id': id,
        'name': name,
        'category_name': type,
        'material_type': type,
        'colour': '#39AE51',
        'unit_code': 'KG',
        'unit_name': 'Kilogram',
        'is_active': 1,
      });
      await database.insert(DatabaseTables.centerItems, {
        'center_id': 'center-1',
        'channel': 'D2D',
        'item_id': id,
        'is_selected': ticked,
        'sort_order': index,
        'rate': 10,
      });
    }
    await database.setSyncMeta('active_center_id', 'center-1');
    await database.setSyncMeta('user_id', 'agent-1');
  });

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  /// The screen reads SQLite (a real isolate) in several rounds.
  Future<void> rounds(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
  }

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    CollectionEntryStep step = CollectionEntryStep.photos,
    Locale locale = const Locale('en'),
    String? collectionId,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: AddCollectionScreen(
          initialType: CollectionType.d2d,
          initialStep: step,
          initialCollectionId: collectionId,
        ),
      ),
    );
    await rounds(tester);
    await tester.pumpAndSettle();
  }

  final addItem = find.byKey(const Key('collection-add-item'));

  final card0 = find.byKey(const Key('d2d-material-card-0'));
  final card1 = find.byKey(const Key('d2d-material-card-1'));
  final card2 = find.byKey(const Key('d2d-material-card-2'));

  Future<void> remove(WidgetTester tester, int index) async {
    final button = find.byKey(Key('collection-remove-item-$index'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('two steps; the ticked materials open, others can be added', (
    tester,
  ) async {
    await pump(tester);
    // The old material step is gone: 1 and 2 only.
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsNothing);
    expect(card0, findsOneWidget);
    expect(card1, findsOneWidget);
    expect(card2, findsOneWidget);
    // Not ticked in Configure Materials: no card, but it can be added.
    expect(find.byKey(const Key('d2d-material-card-3')), findsNothing);
    expect(find.textContaining('Add each material'), findsNothing);
    await tester.ensureVisible(addItem);
    await tester.tap(addItem);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('collection-material-tab-other')));
    await tester.pumpAndSettle();
    expect(find.text('Glass Jars'), findsOneWidget);
    await tester.tap(find.byKey(const Key('collection-material-3')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('d2d-material-card-3')), findsOneWidget);
    // Everything is on now: nothing left to add.
    expect(addItem, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a deleted material can be added back from the sheet', (
    tester,
  ) async {
    await pump(tester);
    await remove(tester, 1);
    expect(card1, findsNothing);
    expect(addItem, findsOneWidget);

    // The sheet: the two still on are ticked and cannot be picked again.
    await tester.ensureVisible(addItem);
    await tester.tap(addItem);
    await tester.pumpAndSettle();
    expect(find.text('Added'), findsOneWidget);
    await tester.tap(find.byKey(const Key('collection-material-0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('collection-material-sheet')), findsOneWidget);
    await tester.tap(find.byKey(const Key('collection-material-1')));
    await tester.pumpAndSettle();
    expect(card1, findsOneWidget);
    // Glass is still left to add.
    expect(addItem, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search matches a material name', (tester) async {
    await pump(tester);
    await remove(tester, 0);
    await tester.ensureVisible(addItem);
    await tester.tap(addItem);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('collection-material-0')), findsOneWidget);
    expect(find.byKey(const Key('collection-material-1')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('collection-material-search')),
      'hdpe',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('collection-material-0')), findsNothing);
    expect(find.byKey(const Key('collection-material-1')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('collection-material-search')),
      'zzz',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('No material matches'), findsOneWidget);
  });

  testWidgets('delete with data asks first; all gone shows the hint', (
    tester,
  ) async {
    await pump(tester);
    // Nothing typed: removed at once.
    await remove(tester, 1);
    await remove(tester, 2);
    expect(card1, findsNothing);
    expect(card2, findsNothing);

    // Typed weight: asks first; Cancel keeps it, Remove takes it off.
    await tester.enterText(
      find.byKey(const Key('d2d-collection-weight-0')),
      '12',
    );
    await tester.pumpAndSettle();
    await remove(tester, 0);
    expect(find.text('Remove this item?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(card0, findsOneWidget);

    await remove(tester, 0);
    await tester.tap(find.byKey(const Key('collection-remove-item-confirm')));
    await tester.pumpAndSettle();
    expect(card0, findsNothing);
    expect(find.textContaining('Add each material'), findsOneWidget);
    // Deleting everything does not bring the defaults back.
    await tester.pump();
    expect(card1, findsNothing);
  });

  testWidgets('back from the items goes to the details step', (tester) async {
    await pump(tester);
    expect(card0, findsOneWidget);
    await tester.tap(find.byKey(const Key('add-collection-back')));
    await tester.pumpAndSettle();
    expect(card0, findsNothing);
    expect(find.byKey(const Key('collection-continue')), findsOneWidget);
  });

  group('leaving the form (30 Dec)', () {
    // The form opened from another page, as in the app.
    Future<void> open(WidgetTester tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                key: const Key('open-form'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AddCollectionScreen(
                      initialType: CollectionType.d2d,
                      initialStep: CollectionEntryStep.photos,
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('open-form')));
      await rounds(tester);
      await tester.pumpAndSettle();
    }

    final back = find.byKey(const Key('add-collection-back'));

    Future<List<Map<String, Object?>>> drafts() =>
        database.query(DatabaseTables.collections, where: "status = 'DRAFT'");

    testWidgets('nothing typed: Back leaves at once and keeps no draft', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(back); // to step 1
      await tester.pumpAndSettle();
      await tester.tap(back);
      await rounds(tester);
      await tester.pumpAndSettle();
      expect(find.byType(AddCollectionScreen), findsNothing);
      expect(await tester.runAsync(drafts), isEmpty);
    });

    // QA report, App 4 (29 Dec 2026): weights filled in, Back, and nothing
    // was kept. The docs: a draft is saved on every change.
    testWidgets('a typed weight: Back keeps it as a draft and says so', (
      tester,
    ) async {
      await open(tester);
      final declared = find.byKey(const Key('d2d-collection-weight-0'));
      await tester.ensureVisible(declared);
      await tester.enterText(declared, '5');
      await tester.pumpAndSettle();
      await tester.tap(back); // to step 1
      await tester.pumpAndSettle();

      await tester.tap(back);
      await rounds(tester);
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(AddCollectionScreen), findsNothing);
      expect(
        find.byKey(const Key('collection-autosaved-banner')),
        findsOneWidget,
      );
      final saved = (await tester.runAsync(drafts))!;
      expect(saved, hasLength(1));
      final lines = (await tester.runAsync(
        () => database.query(
          DatabaseTables.collectionItems,
          where: 'collection_id = ?',
          whereArgs: [saved.single['id']],
        ),
      ))!;
      expect(lines.single['qty'], 5);
      // Let the banner leave before the test ends.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('the form keeps a draft by itself while it is open', (
      tester,
    ) async {
      await open(tester);
      final declared = find.byKey(const Key('d2d-collection-weight-0'));
      await tester.ensureVisible(declared);
      await tester.enterText(declared, '7');
      await tester.pumpAndSettle();
      expect(await tester.runAsync(drafts), isEmpty);

      // The next few seconds' check writes it; the form stays open.
      await tester.pump(const Duration(seconds: 4));
      await rounds(tester);

      expect(find.byType(AddCollectionScreen), findsOneWidget);
      expect(await tester.runAsync(drafts), hasLength(1));
      expect(tester.takeException(), isNull);
    });
  });

  for (final size in const [Size(320, 640), Size(390, 844), Size(1024, 768)]) {
    testWidgets('fits at ${size.width.toInt()} wide', (tester) async {
      await pump(tester, size: size);
      await remove(tester, 1);
      await tester.ensureVisible(addItem);
      await tester.tap(addItem);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  for (final code in const ['hi', 'gu']) {
    testWidgets('fits at 320 wide in $code', (tester) async {
      await pump(tester, size: const Size(320, 640), locale: Locale(code));
      await remove(tester, 2);
      await tester.ensureVisible(addItem);
      await tester.enterText(
        find.byKey(const Key('d2d-collection-weight-0')),
        '5',
      );
      await tester.pumpAndSettle();
      await remove(tester, 0);
      expect(
        find.byKey(const Key('collection-remove-item-confirm')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  // QA report, App 2 (29 Dec 2026): a rejected slip could not be corrected.
  // The docs: it is sent again under the same number, once something changed.
  group('a rejected collection', () {
    setUp(() async {
      await database.insert(DatabaseTables.collections, {
        'id': 'rejected-1',
        'center_id': 'center-1',
        'agent_id': 'agent-1',
        'agent_name': 'Amit Sharma',
        'channel': 'D2D',
        'status': 'REJECTED',
        'slip_number': 'CTR-261229-07-001',
        'collected_at': '2026-12-29T05:00:00.000Z',
        'given_by_name': 'Ramesh',
        'handover_photo_urls': '[]',
        'updated_at': '2026-12-29T06:00:00.000Z',
        'sync_state': 'synced',
      });
      await database.insert(DatabaseTables.collectionItems, {
        'id': 'line-r',
        'collection_id': 'rejected-1',
        'item_id': 'pet',
        'qty': 12,
        'verified_qty': 12,
        'photo_urls': '[]',
        'sort_order': 0,
      });
    });

    testWidgets('opens filled in, is not kept as a draft, and Save as Draft '
        'is off', (tester) async {
      await pump(tester, collectionId: 'rejected-1');
      // Its own line, with what was sent.
      expect(card0, findsOneWidget);
      expect(card1, findsNothing);
      final declared = find.byKey(const Key('d2d-collection-weight-0'));
      expect(tester.widget<TextFormField>(declared).controller?.text, '12');

      // A change is not written as a draft over the rejected slip.
      await tester.enterText(declared, '11');
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      await rounds(tester);
      final stored = (await tester.runAsync(
        () => database.query(
          DatabaseTables.collections,
          where: 'id = ?',
          whereArgs: ['rejected-1'],
        ),
      ))!;
      expect(stored.single['status'], 'REJECTED');
      expect(stored.single['slip_number'], 'CTR-261229-07-001');
      expect(tester.takeException(), isNull);
    });
  });

  group('a draft', () {
    late File photo;

    setUp(() async {
      photo = File(p.join(Directory.systemTemp.path, 'eerl_line.png'))
        ..writeAsBytesSync(_png);
      await database.insert(DatabaseTables.collections, {
        'id': 'draft-1',
        'center_id': 'center-1',
        'agent_id': 'agent-1',
        'agent_name': 'Amit Sharma',
        'channel': 'D2D',
        'status': 'DRAFT',
        'given_by_name': 'Ramesh',
        'handover_photo_urls': '[]',
        'updated_at': '2026-12-23T05:00:00.000Z',
        'sync_state': 'pending',
      });
      await database.insert(DatabaseTables.collectionItems, {
        'id': 'line-1',
        'collection_id': 'draft-1',
        'item_id': 'pet',
        'qty': 12,
        'verified_qty': 12,
        'photo_urls': '["${photo.path}"]',
        'sort_order': 0,
      });
    });

    tearDown(() {
      if (photo.existsSync()) photo.deleteSync();
    });

    testWidgets('an empty card is left out and does not block Continue', (
      tester,
    ) async {
      await pump(tester, collectionId: 'draft-1');
      // The draft shows its own line only.
      expect(card0, findsOneWidget);
      expect(card1, findsNothing);
      final next = find.byKey(const Key('d2d-step-three-continue'));
      bool enabled() => tester.widget<ElevatedButton>(next).onPressed != null;
      expect(enabled(), isTrue);

      // An added card with nothing typed is not part of the collection.
      await tester.ensureVisible(addItem);
      await tester.tap(addItem);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('collection-material-1')));
      await tester.pumpAndSettle();
      expect(card1, findsOneWidget);
      expect(enabled(), isTrue);

      // Once a weight is declared, it needs its weighed figure and photo.
      final declared = find.byKey(const Key('d2d-collection-weight-1'));
      await tester.ensureVisible(declared);
      await tester.enterText(declared, '5');
      await tester.pumpAndSettle();
      expect(enabled(), isFalse);
      await tester.enterText(declared, '');
      await tester.pumpAndSettle();
      expect(enabled(), isTrue);
    });

    /// The draft's form over a page, so it can close; the phone's location
    /// answers with [location].
    Future<void> openOver(
      WidgetTester tester,
      Future<Object?> Function() location,
    ) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const channel = MethodChannel('flutter.baseflow.com/geolocator');
      messenger.setMockMethodCallHandler(channel, (_) => location());
      addTearDown(
        () => messenger.setMockMethodCallHandler(channel, (_) async => null),
      );
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AddCollectionScreen(
                    initialType: CollectionType.d2d,
                    initialStep: CollectionEntryStep.photos,
                    initialCollectionId: 'draft-1',
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await rounds(tester);
      await tester.pumpAndSettle();
      final next = find.byKey(const Key('d2d-step-three-continue'));
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }

    Future<(Map<String, Object?>, List<Map<String, Object?>>)> stored(
      WidgetTester tester,
    ) async => (await tester.runAsync(
      () async => (
        (await database.query(DatabaseTables.collections)).single,
        await database.query(DatabaseTables.outbox),
      ),
    ))!;

    testWidgets('a draft is saved without a location, and without waiting', (
      tester,
    ) async {
      // The phone never answers where it is.
      await openOver(tester, () => Completer<Object?>().future);
      await tester.tap(find.byKey(const Key('d2d-review-save-draft')));
      await rounds(tester);
      await tester.pump(const Duration(seconds: 1));

      // The form closed, and the draft is on the phone with no location.
      expect(find.byType(AddCollectionScreen), findsNothing);
      final (row, outbox) = await stored(tester);
      expect(row['status'], 'DRAFT');
      expect(row['gps_lat'], isNull);
      expect(row['updated_at'], isNot('2026-12-23T05:00:00.000Z'));
      expect(outbox.single['kind'], 'draft_save');
      expect(
        jsonDecode(outbox.single['body']! as String) as Map,
        isNot(contains('gps')),
      );
    });

    testWidgets('Submit still needs a location', (tester) async {
      await openOver(tester, () async => null);
      await tester.tap(find.byKey(const Key('d2d-review-submit')));
      await rounds(tester);

      expect(
        find.textContaining('Location is required to submit'),
        findsOneWidget,
      );
      expect(find.byType(AddCollectionScreen), findsOneWidget);
      final (row, outbox) = await stored(tester);
      expect(row['status'], 'DRAFT');
      expect(row['slip_number'], isNull);
      expect(outbox, isEmpty);
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('step 1 shown on top; Pending reaches the review', (
      tester,
    ) async {
      await pump(tester, collectionId: 'draft-1');
      expect(
        find.byKey(const Key('collection-step-one-summary')),
        findsOneWidget,
      );
      // On a phone an icon names each detail; its word is the tooltip.
      expect(find.byTooltip('Vehicle Number'), findsOneWidget);
      // The scale sits in the header while weighing.
      expect(find.byKey(const Key('bluetooth-scale-connect')), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const Key('bluetooth-scale-connect'))).dy,
        lessThan(
          tester
              .getTopLeft(find.byKey(const Key('collection-step-one-summary')))
              .dy,
        ),
      );
      expect(
        tester
            .widget<Text>(find.byKey(const Key('collection-step-one-detail-1')))
            .data,
        'Ramesh',
      );

      // Three payment choices in one row, also on a phone.
      final cash = find.byKey(const Key('d2d-payment-cash'));
      final pending = find.byKey(const Key('d2d-payment-pending'));
      await tester.ensureVisible(pending);
      expect(tester.getTopLeft(pending).dy, tester.getTopLeft(cash).dy);
      // The finished card has its tick, and the line over Continue counts it.
      expect(find.byKey(const Key('collection-item-done-0')), findsOneWidget);
      expect(find.text('1 of 1 items filled'), findsOneWidget);
      expect(find.text('₹120.00'), findsNWidgets(2));
      await tester.tap(pending);
      await tester.pumpAndSettle();
      final next = find.byKey(const Key('d2d-step-three-continue'));
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Payment Type'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
    });

    for (final width in [320.0, 390.0, 1024.0]) {
      testWidgets('step 2 names the collection type at $width wide', (
        tester,
      ) async {
        await pump(tester, collectionId: 'draft-1', size: Size(width, 812));
        final type = find.byKey(const Key('collection-step-one-type'));
        expect(tester.widget<Text>(type).data, 'D2D');
        final vehicle = find.byKey(const Key('collection-step-one-detail-0'));
        // Its own line on a phone, one line with the rest on a tablet.
        expect(
          tester.getTopLeft(type).dy < tester.getTopLeft(vehicle).dy,
          width < 480,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('edit on the summary goes back to step 1', (tester) async {
      await pump(tester, collectionId: 'draft-1');
      await tester.tap(find.byKey(const Key('collection-step-one-edit')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('collection-step-one-summary')),
        findsNothing,
      );
      expect(find.byKey(const Key('collection-continue')), findsOneWidget);
    });

    testWidgets('payment choices in one row on a tablet', (tester) async {
      await pump(tester, collectionId: 'draft-1', size: const Size(1024, 768));
      final cash = find.byKey(const Key('d2d-payment-cash'));
      final pending = find.byKey(const Key('d2d-payment-pending'));
      await tester.ensureVisible(pending);
      expect(tester.getTopLeft(pending).dy, tester.getTopLeft(cash).dy);
      expect(tester.takeException(), isNull);
    });
  });

  String givenByLabel(WidgetTester tester) => tester
      .widget<Text>(
        find.descendant(
          of: find.byKey(const Key('d2d-given-by-label')),
          matching: find.byType(Text),
        ),
      )
      .textSpan!
      .toPlainText();

  testWidgets('both settings on: the name and the photos keep their star', (
    tester,
  ) async {
    await pump(tester, step: CollectionEntryStep.items);
    expect(givenByLabel(tester), 'Given By *');
  });

  testWidgets('both settings on: each card photo has its star', (tester) async {
    await pump(tester);
    final capture = find.ancestor(
      of: find.byKey(const Key('d2d-capture-photo-0')),
      matching: find.byType(AppPhotoCapture),
    );
    expect(tester.widget<AppPhotoCapture>(capture).isRequired, isTrue);
  });

  group('the agent\'s settings off (23 Dec)', () {
    setUp(() async {
      await database.update(DatabaseTables.centerChannels, {
        'giver_name_required': 0,
        'photos_required': 0,
      });
    });

    testWidgets('step 1: the name is optional, without a star', (tester) async {
      await pump(tester, step: CollectionEntryStep.items);
      expect(givenByLabel(tester), 'Given By (optional)');
    });

    // QA report, App 8 (29 Dec 2026): with a limit of 5 %, 10 / 9 kg went
    // straight through. The docs (23 Dec): the gap stops Next and Submit.
    testWidgets('a line over the weight gap says why and stops Next', (
      tester,
    ) async {
      // A real database call: outside the test's pretend clock, or it never
      // answers.
      await tester.runAsync(
        () => database.update(DatabaseTables.centerChannels, {
          'weight_gap_percent': 5,
        }),
      );
      await pump(tester);
      final next = find.byKey(const Key('d2d-step-three-continue'));
      bool enabled() => tester.widget<ElevatedButton>(next).onPressed != null;
      final declared = find.byKey(const Key('d2d-collection-weight-0'));
      final weighed = find.byKey(const Key('d2d-verified-weight-0'));
      final reason = find.byKey(const Key('d2d-weight-gap-error-0'));

      await tester.enterText(declared, '100');
      await tester.enterText(weighed, '92');
      await tester.pumpAndSettle();
      expect(reason, findsOneWidget);
      expect(
        tester.widget<Text>(reason).data,
        '100 kg declared, 92 kg weighed: 8 % apart. Up to 5 % is allowed '
        'here. Correct the declared or the weighed weight.',
      );
      expect(enabled(), isFalse);

      // Exactly at the limit passes.
      await tester.enterText(weighed, '95');
      await tester.pumpAndSettle();
      expect(reason, findsNothing);
      expect(enabled(), isTrue);
    });

    testWidgets('step 2: no photo star, weights alone finish a card', (
      tester,
    ) async {
      await pump(tester);
      final capture = find.ancestor(
        of: find.byKey(const Key('d2d-capture-photo-0')),
        matching: find.byType(AppPhotoCapture),
      );
      expect(tester.widget<AppPhotoCapture>(capture).isRequired, isFalse);
      final next = find.byKey(const Key('d2d-step-three-continue'));
      bool enabled() => tester.widget<ElevatedButton>(next).onPressed != null;
      expect(enabled(), isFalse);
      await tester.enterText(
        find.byKey(const Key('d2d-collection-weight-0')),
        '12',
      );
      await tester.enterText(
        find.byKey(const Key('d2d-verified-weight-0')),
        '12',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('collection-item-done-0')), findsOneWidget);
      expect(enabled(), isTrue);

      // The review shows no empty Given By or vehicle photo card (30 Dec).
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Payment Type'), findsOneWidget);
      expect(find.byKey(const Key('d2d-review-given-by')), findsNothing);
      expect(find.byKey(const Key('d2d-review-vehicle-photo')), findsNothing);
    });
  });
}

// A 1 × 1 transparent PNG.
final _png = Uint8List.fromList(const [
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);
