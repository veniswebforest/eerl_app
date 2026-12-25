import 'package:customer/features/dashboard/view/customer_dashboard_shell.dart';
import 'package:customer/features/home/data/customer_home_mock_data.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pull to refresh on the Customer's Home and lists, and lists that show
/// what a refresh brought.
final _working = CustomerHomeMockData.workingDay;

void main() {
  late int refreshed;
  late ValueNotifier<CustomerHomeData> data;

  Future<void> pump(WidgetTester tester, {bool canRefresh = true}) async {
    refreshed = 0;
    data = ValueNotifier(_working);
    addTearDown(data.dispose);
    tester.view.physicalSize = const Size(375, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ValueListenableBuilder<CustomerHomeData>(
          valueListenable: data,
          builder: (_, value, _) => CustomerDashboardShell(
            homeData: value,
            onRefresh: canRefresh ? () async => refreshed++ : null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pull(WidgetTester tester, Finder list) async {
    await tester.drag(list, const Offset(0, 400));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  testWidgets('pulling Home down refreshes', (tester) async {
    await pump(tester);
    await pull(tester, find.byType(SingleChildScrollView).first);
    expect(refreshed, 1);
  });

  testWidgets('pulling My pickups down refreshes, and the list shows what '
      'came', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('customer-all-pickups')));
    await tester.pumpAndSettle();
    expect(find.text('Wed 28 Oct'), findsOneWidget);

    await pull(tester, find.byType(Scrollable).last);
    expect(refreshed, 1);

    // The download brought fewer pickups: the open list shows them without
    // being closed and opened again.
    data.value = CustomerHomeData(
      today: _working.today,
      pickupPointName: _working.pickupPointName,
      pickups: [
        for (final pickup in _working.pickups)
          if (pickup.id != 'p-1028') pickup,
      ],
    );
    await tester.pumpAndSettle();
    expect(find.text('My pickups'), findsOneWidget);
    expect(find.text('Wed 28 Oct'), findsNothing);
    expect(find.text('Mon 26 Oct'), findsOneWidget);
  });

  testWidgets('My requests and Notifications can be pulled too', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('customer-tile-waiting')));
    await tester.pumpAndSettle();
    await pull(tester, find.byType(Scrollable).last);
    expect(refreshed, 1);
    await tester.tap(find.byType(AppSquareBackButton).last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('customer-home-bell')));
    await tester.pumpAndSettle();
    await pull(tester, find.byType(Scrollable).last);
    expect(refreshed, 2);
  });

  testWidgets('on sample data there is nothing to pull', (tester) async {
    await pump(tester, canRefresh: false);
    expect(find.byType(RefreshIndicator), findsNothing);
  });
}
