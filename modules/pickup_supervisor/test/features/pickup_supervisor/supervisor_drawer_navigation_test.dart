import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_dashboard_shell.dart';

/// The Pickup Supervisor drawer: Unassigned sources and Routes switch the
/// bottom tab, Extra pickup requests opens its form, Sync status opens the
/// profile's sync dialog.
void main() {
  Future<void> openDrawerItem(WidgetTester tester, String item) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: PickupSupervisorDashboardShell()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('supervisor-menu-button')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(Key('supervisor-drawer-$item')));
    await tester.tap(find.byKey(Key('supervisor-drawer-$item')));
    await tester.pumpAndSettle();
  }

  bool onstage(WidgetTester tester, String key) =>
      find.byKey(Key(key)).hitTestable().evaluate().isNotEmpty;

  testWidgets('Unassigned sources opens the Sources tab', (tester) async {
    await openDrawerItem(tester, 'unassigned-sources');
    expect(find.byKey(const Key('supervisor-home-drawer')), findsNothing);
    expect(onstage(tester, 'supervisor-sources-screen'), isTrue);
  });

  testWidgets('Routes opens the Routes tab', (tester) async {
    await openDrawerItem(tester, 'routes');
    expect(onstage(tester, 'supervisor-routes-screen'), isTrue);
  });

  testWidgets('Extra pickup requests opens Approval requests on To approve', (
    tester,
  ) async {
    await openDrawerItem(tester, 'extra-pickup');
    // Docs, 25 Dec 2026: not Sources › Extra pickups, which holds only
    // pickups already accepted.
    expect(
      find.byKey(const Key('supervisor-approval-requests-screen')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('approval-request-extra')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // Unassigned sources goes back to the first tab.
    await tester.tap(find.byKey(const Key('supervisor-nav-home')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('supervisor-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('supervisor-drawer-unassigned-sources')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Adajan Textile Mill · Sorted'), findsOneWidget);
  });

  testWidgets('Sync status opens the profile sync dialogs', (tester) async {
    await openDrawerItem(tester, 'sync-status');
    expect(find.text('Sync Offline Data'), findsOneWidget);
    await tester.tap(find.byKey(const Key('profile-sync-now')));
    await tester.pumpAndSettle();
    // The dialog's line, on top (the home card behind it reads the same).
    expect(find.text('Data Already Synced').hitTestable(), findsOneWidget);
  });
}
