import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_dashboard_shell.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_home_screen.dart';

void main() {
  testWidgets('renders expanded pickup supervisor dashboard', (tester) async {
    _setDesignSize(tester);
    await tester.pumpWidget(
      const MaterialApp(home: PickupSupervisorHomeScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Needs your attention'), findsOneWidget);
    expect(find.text('Collection summary'), findsOneWidget);
    expect(find.text('320 kg + 125 pcs'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Today’s trips'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Today’s trips'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('My pickup points'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('My pickup points'), findsOneWidget);
  });

  testWidgets('summary control switches between both Figma states', (
    tester,
  ) async {
    _setDesignSize(tester);
    await tester.pumpWidget(
      const MaterialApp(
        home: PickupSupervisorHomeScreen(initialSummaryExpanded: false),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('320 kg + 125 pcs'), findsNothing);
    await tester.tap(find.byKey(const Key('supervisor-summary-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('320 kg + 125 pcs'), findsOneWidget);

    await tester.tap(find.byKey(const Key('supervisor-summary-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('320 kg + 125 pcs'), findsNothing);
  });

  testWidgets('bottom navigation remains sticky while home content scrolls', (
    tester,
  ) async {
    _setDesignSize(tester);
    await tester.pumpWidget(
      const MaterialApp(home: PickupSupervisorHomeScreen()),
    );
    await tester.pumpAndSettle();

    final navigation = find.byKey(const Key('supervisor-bottom-navigation'));
    final initialTop = tester.getTopLeft(navigation).dy;

    await tester.drag(
      find.byKey(const Key('supervisor-home-scroll')),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(navigation).dy, initialTop);
    expect(tester.getSize(navigation), const Size(335, 70));
  });

  testWidgets('bottom navigation forwards item taps to the dashboard shell', (
    tester,
  ) async {
    _setDesignSize(tester);
    int? selectedIndex;
    await tester.pumpWidget(
      MaterialApp(
        home: PickupSupervisorHomeScreen(
          onNavigationSelected: (index) => selectedIndex = index,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('supervisor-nav-profile')));
    expect(selectedIndex, 3);
  });

  testWidgets('home shows the main modules, four to a row', (tester) async {
    _setDesignSize(tester, height: 812);
    await tester.pumpWidget(
      const MaterialApp(home: PickupSupervisorHomeScreen()),
    );
    await tester.pumpAndSettle();

    const modules = [
      'unassigned-sources',
      'extra-pickup',
      'routes',
      'trips-plan',
      'drivers-labour',
      'cash-payments',
      'pickup-points',
      'ask-head',
    ];
    for (final name in modules) {
      expect(find.byKey(Key('supervisor-module-$name')), findsOneWidget);
    }
    // First row of four share a line; the fifth starts the next row.
    final first = tester.getTopLeft(
      find.byKey(const Key('supervisor-module-unassigned-sources')),
    );
    final fourth = tester.getTopLeft(
      find.byKey(const Key('supervisor-module-trips-plan')),
    );
    final fifth = tester.getTopLeft(
      find.byKey(const Key('supervisor-module-drivers-labour')),
    );
    expect(fourth.dy, first.dy);
    expect(fifth.dy, greaterThan(first.dy));

    // The module grid is visible without scrolling on an 812 px phone.
    final grid = tester.getRect(
      find.byKey(const Key('supervisor-module-grid')),
    );
    expect(grid.bottom, lessThan(812));

    await tester.tap(find.byKey(const Key('supervisor-module-cash-payments')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('supervisor-home-screen')), findsNothing);
  });

  testWidgets('menu icon opens the pickup supervisor drawer', (tester) async {
    _setDesignSize(tester, height: 812);
    await tester.pumpWidget(
      const MaterialApp(home: PickupSupervisorHomeScreen()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('supervisor-menu-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('supervisor-home-drawer')), findsOneWidget);
    expect(inDrawer('Kiran Shah'), findsOneWidget);
    expect(inDrawer('Pickup Supervisor'), findsOneWidget);
    expect(inDrawer('Unassigned sources'), findsOneWidget);
    expect(inDrawer('Drivers and labour'), findsOneWidget);
    expect(inDrawer('Cash & payments'), findsOneWidget);
    expect(inDrawer('Logout'), findsOneWidget);
    expect(inDrawer('Powered by Eco Vision'), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('supervisor-drawer-unassigned-sources')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('supervisor-home-drawer')), findsNothing);
  });

  testWidgets('dashboard shell opens drawer above the sticky navigation', (
    tester,
  ) async {
    _setDesignSize(tester, height: 812);
    await tester.pumpWidget(
      const MaterialApp(home: PickupSupervisorDashboardShell()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('You’re Online'), findsOneWidget);
    expect(find.text('Needs your attention'), findsOneWidget);

    await tester.tap(find.byKey(const Key('supervisor-menu-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('supervisor-home-drawer')), findsOneWidget);
    expect(inDrawer('Extra pickup requests'), findsOneWidget);
    expect(inDrawer('Help & Support'), findsOneWidget);
    expect(inDrawer('Logout'), findsOneWidget);
  });
}

/// Drawer labels also appear on Home's module grid: look inside the drawer.
Finder inDrawer(String text) => find.descendant(
  of: find.byKey(const Key('supervisor-home-drawer')),
  matching: find.text(text),
);

void _setDesignSize(WidgetTester tester, {double height = 900}) {
  tester.view.physicalSize = Size(375, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
