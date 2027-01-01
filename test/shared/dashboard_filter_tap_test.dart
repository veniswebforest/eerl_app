import 'package:eerl_app/shared/widgets/dashboard/dashboard_filter_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_segment_chips.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The filter pills of a list look small but take a 44 px tap, once.
void main() {
  Future<void> pump(WidgetTester tester, Widget chips) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(alignment: Alignment.topLeft, child: chips),
      ),
    ),
  );

  Future<void> check(
    WidgetTester tester,
    Widget Function(ValueChanged<int>) build,
    Finder pill,
  ) async {
    final semantics = tester.ensureSemantics();
    final tapped = <int>[];
    await pump(tester, build(tapped.add));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    final drawn = tester.getRect(pill);
    expect(drawn.height, lessThan(40), reason: 'drawn as before');
    // On the pill, and 21 px above and below its middle.
    await tester.tapAt(drawn.center);
    await tester.tapAt(drawn.center - const Offset(0, 21));
    await tester.tapAt(drawn.center + const Offset(0, 21));
    expect(tapped, [1, 1, 1]);
    semantics.dispose();
  }

  testWidgets('DashboardSegmentChips', (tester) async {
    await check(
      tester,
      (onSelected) => DashboardSegmentChips(
        labels: const ['All', 'Due'],
        selectedIndex: 0,
        onSelected: onSelected,
      ),
      find.byKey(const Key('dashboard-segment-1')),
    );
  });

  testWidgets('DashboardFilterChips', (tester) async {
    await check(
      tester,
      (onSelected) => DashboardFilterChips(
        chips: const [
          DashboardFilterChip(key: Key('all'), label: 'All', count: 5),
          DashboardFilterChip(key: Key('due'), label: 'Due', count: 2),
        ],
        selectedIndex: 0,
        onSelected: onSelected,
      ),
      find.byKey(const Key('due')),
    );
  });
}
