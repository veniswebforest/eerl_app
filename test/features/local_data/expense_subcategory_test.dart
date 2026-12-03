import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/features/bootstrap/data/bootstrap_database_applier.dart';
import 'package:eerl_app/features/bootstrap/model/bootstrap_response.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// 1 Dec 2026, Expense subcategories: stored from Bootstrap, offered for the
/// chosen category, queued with the expense, shown as "Fuel › Diesel".
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.instance;
  final repository = EerlLocalRepository.instance;
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'expense_subcategory_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  setUp(() async {
    await database.clearDatabaseOnLogout();
    await database.insert(DatabaseTables.centers, {
      'id': 'center-1',
      'name': 'Center One',
    });
    for (final (id, name) in [('fuel', 'Fuel'), ('food', 'Food')]) {
      await database.insert(DatabaseTables.expenseCategories, {
        'id': id,
        'center_id': 'center-1',
        'name': name,
        'is_active': 1,
      });
    }
    await database.insert(DatabaseTables.centerBalances, {
      'center_id': 'center-1',
      'balance': 1000,
    });
    await database.setSyncMeta('active_center_id', 'center-1');
    await database.setSyncMeta('user_id', 'user-1');
    await database.setSyncMeta('user_name', 'Agent One');
  });

  tearDownAll(() async {
    await database.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  Future<void> bootstrap(Map<String, Object?> tables) =>
      BootstrapDatabaseApplier(
        database: database,
      ).apply(BootstrapData.fromJson({'cursor': 'c-1', 'tables': tables}));

  Map<String, Object?> subcategory(
    String id,
    String category,
    String name, {
    bool active = true,
  }) => {
    'id': id,
    'category_id': category,
    'name': name,
    'is_active': active ? 1 : 0,
  };

  test('bootstrap replaces the table; only active ones are offered', () async {
    await bootstrap({
      'expense_subcategories': {
        'replace': [subcategory('old', 'fuel', 'Old')],
      },
    });
    await bootstrap({
      'expense_subcategories': {
        'replace': [
          subcategory('petrol', 'fuel', 'Petrol'),
          subcategory('diesel', 'fuel', 'Diesel'),
          subcategory('cng', 'fuel', 'CNG', active: false),
        ],
      },
    });
    expect(
      (await repository.getExpenseSubcategories('fuel')).map((s) => s.name),
      ['Diesel', 'Petrol'],
    );
    expect(await repository.getExpenseSubcategories('food'), isEmpty);
  });

  test('queued with the expense and shown with its category', () async {
    await bootstrap({
      'expense_subcategories': {
        'replace': [subcategory('diesel', 'fuel', 'Diesel')],
      },
    });
    final withIt = await repository.saveExpense(
      categoryId: 'fuel',
      subcategoryId: 'diesel',
      amount: 100,
      receiptPaths: const [],
    );
    final without = await repository.saveExpense(
      categoryId: 'food',
      amount: 50,
      receiptPaths: const [],
    );
    final bodies = {
      for (final row in await database.query(DatabaseTables.outbox))
        row['entity_id']: jsonDecode(row['body']! as String) as Map,
    };
    expect(bodies[withIt]!['subcategoryId'], 'diesel');
    expect(bodies[without]!.containsKey('subcategoryId'), isFalse);
    expect(
      (await repository.getExpense(withIt))!.categoryLabel,
      'Fuel › Diesel',
    );
    expect((await repository.getExpense(without))!.categoryLabel, 'Food');
  });

  test('a subcategory of another category is refused', () async {
    await bootstrap({
      'expense_subcategories': {
        'replace': [subcategory('diesel', 'fuel', 'Diesel')],
      },
    });
    await expectLater(
      repository.saveExpense(
        categoryId: 'food',
        subcategoryId: 'diesel',
        amount: 10,
        receiptPaths: const [],
      ),
      throwsA(isA<LocalWriteValidationException>()),
    );
    expect(await database.query(DatabaseTables.outbox), isEmpty);
  });

  test("an expense takes the server's subcategory", () async {
    await bootstrap({
      'expenses': {
        'upserts': [
          {
            'id': 'e-1',
            'center_id': 'center-1',
            'user_id': 'user-1',
            'category_id': 'fuel',
            'subcategory_id': 'diesel',
            'amount': 20,
            'status': 'APPROVED',
            'receipt_photo_urls': '[]',
            'created_at': '2026-12-01T05:00:00Z',
          },
        ],
      },
      'expense_subcategories': {
        'replace': [subcategory('diesel', 'fuel', 'Diesel')],
      },
    });
    final expense = await repository.getExpense('e-1');
    expect(expense!.subcategoryId, 'diesel');
    expect(expense.categoryLabel, 'Fuel › Diesel');
  });

  test('a version 16 database gains the table, column and one reset', () async {
    await database.closeForTesting();
    await deleteDatabase(path);
    final old = await openDatabase(
      path,
      version: 16,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE sync_meta (key TEXT PRIMARY KEY, value TEXT)',
        );
        await db.execute(
          'CREATE TABLE expenses (id TEXT PRIMARY KEY, category_id TEXT)',
        );
        await db.insert('expenses', {'id': 'kept', 'category_id': 'fuel'});
      },
    );
    await old.close();
    await database.database;
    final columns = await database.rawQuery('PRAGMA table_info(expenses)');
    expect(columns.map((c) => c['name']), contains('subcategory_id'));
    expect(await database.query(DatabaseTables.expenseSubcategories), isEmpty);
    expect(
      await database.getSyncMeta('expense_subcategories_refetch_required'),
      '1',
    );
    expect(
      (await database.query(DatabaseTables.expenses)).single['id'],
      'kept',
    );
    await database.closeForTesting();
    await deleteDatabase(path);
  });
}
