import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:iec_executive/features/pickup_points/data/iec_pickup_points_mock_data.dart';
import 'package:iec_executive/features/pickup_points/view/iec_pickup_points_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Locale locale = const Locale('en'),
  Size size = const Size(375, 812),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

Widget _screen() => IecLocalizationScope(
  child: IecPickupPointsScreen(data: IecPickupPointsMockData.points),
);

void main() {
  testWidgets('lists the points registered by me', (tester) async {
    await _pump(tester, _screen(), size: const Size(375, 1200));

    for (final text in [
      'My pickup points',
      'Registered by you or assigned to you',
      'Registered by me · 18',
      'Assigned to me · 24',
      'Shree Sai Dairy',
      'Green Park Society',
      'Sunrise School',
      'Last pickup Wed 21 Oct · 18.5 kg',
      '2 requests waiting for you',
      '1 request waiting for you',
      '1 missed pickup this week',
      'On call',
      'Sorted',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Registered by Nisha Mehta'), findsNothing);
  });

  testWidgets('Assigned to me says who registered each', (tester) async {
    await _pump(tester, _screen(), size: const Size(375, 1200));
    // The test font is wide: scroll the chip row to the second chip.
    await tester.ensureVisible(find.text('Assigned to me · 24'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assigned to me · 24'));
    await tester.pumpAndSettle();
    expect(find.text('Registered by Nisha Mehta'), findsNWidgets(3));
  });

  testWidgets('search filters by name or area', (tester) async {
    await _pump(tester, _screen(), size: const Size(375, 1200));
    final search = find.byType(TextField);

    await tester.enterText(search, 'vesu');
    await tester.pumpAndSettle();
    expect(find.text('Sunrise School'), findsOneWidget);
    expect(find.text('Shree Sai Dairy'), findsNothing);

    await tester.enterText(search, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No pickup point matches your search.'), findsOneWidget);
  });

  testWidgets('first day shows the empty state', (tester) async {
    await _pump(
      tester,
      const IecLocalizationScope(
        child: IecPickupPointsScreen(data: IecPickupPointsMockData.empty),
      ),
    );
    expect(find.text('Registered by me · 0'), findsOneWidget);
    expect(find.text('No pickup points yet'), findsOneWidget);
    expect(find.byKey(const Key('iec-pickup-points-empty')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home and the drawer open it; back returns', (tester) async {
    await _pump(tester, const IecDashboardShell());

    await tester.ensureVisible(find.byKey(const Key('iec-pickup-points')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('iec-pickup-points')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('iec-pickup-points-screen')), findsOneWidget);

    await tester.tap(find.byType(AppSquareBackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('iec-pickup-points-screen')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('dashboard-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('dashboard-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('iec-drawer-my-pickup-points')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('iec-pickup-points-screen')), findsOneWidget);
  });

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('fits narrow and wide screens in $language', (tester) async {
      for (final size in const [Size(320, 640), Size(900, 700)]) {
        for (final data in [
          IecPickupPointsMockData.points,
          IecPickupPointsMockData.empty,
        ]) {
          await _pump(
            tester,
            IecLocalizationScope(child: IecPickupPointsScreen(data: data)),
            locale: Locale(language),
            size: size,
          );
          expect(tester.takeException(), isNull);
        }
      }
    });
  }
}
