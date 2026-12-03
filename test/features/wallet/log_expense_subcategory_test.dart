import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/wallet/view/log_expense_screen.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Log expense: the optional second picker shows only when the chosen
/// category has subcategories, and clears when the category changes.
void main() {
  testWidgets('second picker follows the category', (tester) async {
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ExpenseCategoryModel category(String id, String name) =>
        ExpenseCategoryModel(
          id: id,
          centerId: 'center-1',
          name: name,
          isActive: true,
        );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LogExpenseScreen(
          initialCategories: [category('fuel', 'Fuel'), category('tea', 'Tea')],
          subcategoryLoader: (id) async => id == 'fuel'
              ? const [
                  ExpenseSubcategoryModel(
                    id: 'diesel',
                    categoryId: 'fuel',
                    name: 'Diesel',
                  ),
                ]
              : const [],
          walletBalanceLoader: () async => 100,
        ),
      ),
    );
    await tester.pumpAndSettle();
    const second = Key('expense-subcategory-field');
    expect(find.byKey(second), findsNothing);

    Future<void> tap(Key key) async {
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
    }

    await tap(const Key('expense-category-selector'));
    await tap(const ValueKey('expense-category-0'));
    expect(find.byKey(second), findsOneWidget);
    expect(find.text('Select subcategory'), findsOneWidget);

    await tap(const Key('expense-subcategory-selector'));
    // No "request new category" button under the subcategories.
    expect(find.byKey(const Key('request-new-expense-category')), findsNothing);
    await tap(const ValueKey('expense-subcategory-0'));
    expect(find.text('Diesel'), findsOneWidget);

    // Optional: an expense can be submitted either way.
    await tester.enterText(find.byType(TextField).first, '50');
    await tester.pump();
    expect(
      tester
          .widget<ElevatedButton>(
            find.byKey(const Key('submit-expense-button')),
          )
          .onPressed,
      isNotNull,
    );

    await tap(const Key('expense-category-selector'));
    await tap(const ValueKey('expense-category-1'));
    expect(find.byKey(second), findsNothing);
    await tap(const Key('expense-category-selector'));
    await tap(const ValueKey('expense-category-0'));
    expect(find.text('Select subcategory'), findsOneWidget);
    expect(find.text('Diesel'), findsNothing);
  });
}
