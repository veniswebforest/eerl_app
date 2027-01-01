import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/shared/widgets/app_labeled_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The open list of [AppLabeledDropdown] marks what is chosen, and nothing
/// before a choice is made.
void main() {
  Future<void> pump(WidgetTester tester, int selectedIndex) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppLabeledDropdown(
              label: 'Role',
              hint: 'Choose',
              options: const ['Owner', 'Manager', 'Staff'],
              selectedIndex: selectedIndex,
              expanded: true,
              onToggle: () {},
              onSelected: (_) {},
            ),
          ),
        ),
      );

  /// Which options show the filled dot.
  List<int> marked(WidgetTester tester) => [
    for (var i = 0; i < 3; i++)
      if (find
          .descendant(
            of: find.byKey(ValueKey('dropdown-option-$i')),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.decoration is BoxDecoration &&
                  (w.decoration as BoxDecoration).color == AppColors.primary500,
            ),
          )
          .evaluate()
          .isNotEmpty)
        i,
  ];

  testWidgets('nothing chosen: no option is marked', (tester) async {
    await pump(tester, -1);
    expect(marked(tester), isEmpty);
  });

  testWidgets('the chosen option alone is marked, the first one too', (
    tester,
  ) async {
    await pump(tester, 0);
    expect(marked(tester), [0]);
    await pump(tester, 2);
    expect(marked(tester), [2]);
  });
}
