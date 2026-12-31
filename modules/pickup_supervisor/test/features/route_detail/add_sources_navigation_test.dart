import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_dashboard_shell.dart';
import 'package:pickup_supervisor/features/route_detail/view/route_detail_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Trip details › Add sources goes back to the dashboard on its second
/// bottom-bar item, Sources.
void main() {
  testWidgets('Add sources opens the Sources tab', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(375, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: PickupSupervisorDashboardShell()),
    );
    await tester.pumpAndSettle();
    final shell = tester.element(find.byType(PickupSupervisorDashboardShell));
    Navigator.of(
      shell,
    ).push(MaterialPageRoute<void>(builder: (_) => const RouteDetailScreen()));
    await tester.pumpAndSettle();

    // Docs: Add sources only on Planned and Next 7 days, so not on the This
    // trip tab of a trip that is on its way.
    final add = find.byKey(const Key('route-detail-add-sources'));
    expect(add, findsNothing);
    await tester.tap(find.byKey(const Key('route-detail-period-1')));
    await tester.pumpAndSettle();
    expect(add, findsOneWidget);
    await tester.tap(add);
    await tester.pumpAndSettle();

    // Back on the dashboard (trip details closed), Sources selected.
    expect(find.byType(RouteDetailScreen), findsNothing);
    expect(find.byKey(const Key('supervisor-sources-screen')), findsOneWidget);
    final stack = tester.widget<IndexedStack>(find.byType(IndexedStack));
    expect(stack.index, 1);
  });
}
