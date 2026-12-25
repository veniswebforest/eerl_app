import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/features/dashboard/view/customer_dashboard_shell.dart';
import 'package:customer/features/extra_pickup/model/customer_extra_pickup.dart';
import 'package:customer/features/home/data/customer_home_mock_data.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/core/router/role_home_navigation.dart';
import 'package:eerl_app/core/utils/file_sharer.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';

Future<void> _pump(
  WidgetTester tester, {
  CustomerHomeData? data,
  bool live = false,
  Locale locale = const Locale('en'),
  Size size = const Size(375, 812),
  Future<void> Function(BuildContext context)? onLogout,
  Future<void> Function(CustomerExtraPickup request)? onAskExtraPickup,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CustomerDashboardShell(
        homeData: data,
        live: live,
        onLogout: onLogout,
        onAskExtraPickup: onAskExtraPickup,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

final _working = CustomerHomeMockData.workingDay;

void main() {
  test('sign-in as SOURCE opens the Customer home', () {
    final role = DashboardUserRoleX.fromKey('SOURCE');
    expect(role, DashboardUserRole.source);
    expect(role.syncMetaKey, 'SOURCE');
    expect(homeLocationForRole(role), AppRoutes.customerHome);
  });

  group('Home', () {
    testWidgets('shows the working day', (tester) async {
      await _pump(tester, data: _working, size: const Size(375, 1500));

      expect(find.text('Shree Sai Dairy'), findsOneWidget);
      expect(find.text('Thu 22 Oct · Mon, Wed, Fri · Adajan'), findsOneWidget);
      expect(find.byKey(const Key('unread-bell-dot')), findsOneWidget);

      // The month is picked when Home opens.
      expect(find.text('This month'), findsOneWidget);
      expect(find.text('133.0 kg'), findsOneWidget);
      expect(find.text('9 pickups · +12% on September'), findsOneWidget);

      expect(find.text('Milestone reached'), findsOneWidget);
      expect(find.text('You’ve recycled 1 tonne. Thank you!'), findsOneWidget);

      expect(find.text('Tomorrow · Fri 23 Oct'), findsOneWidget);
      expect(find.text('8–10 am'), findsOneWidget);
      expect(find.text('Usual vehicle · GJ-05-AB-1234'), findsOneWidget);
      expect(find.text('Last pickup · Wed 21 Oct · 18.5 kg'), findsOneWidget);

      // The online card, then the counts in one row.
      expect(find.text('You’re Online'), findsOneWidget);
      expect(find.text('Upcoming pickups'), findsOneWidget);
      expect(find.text('Past pickups'), findsOneWidget);
      expect(find.text('Requests waiting'), findsOneWidget);
      // 3 waiting: the count tile, and the badge on My requests.
      expect(
        find.descendant(
          of: find.byKey(const Key('customer-tile-waiting')),
          matching: find.text('3'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('customer-action-requests')),
          matching: find.text('3'),
        ),
        findsOneWidget,
      );
      for (final key in [
        'extra-pickup',
        'schedule',
        'pause',
        'requests',
        'recommend',
        'complaint',
      ]) {
        expect(find.byKey(Key('customer-action-$key')), findsOneWidget);
      }
    });

    testWidgets('each count is what its list holds, and opens that list', (
      tester,
    ) async {
      await _pump(tester, data: _working, size: const Size(375, 812));

      final today = DateUtils.dateOnly(_working.today);
      final upcoming = _working.pickups
          .where((p) => p.state.isUpcoming && !p.date.isBefore(today))
          .length;
      expect(
        find.descendant(
          of: find.byKey(const Key('customer-tile-upcoming')),
          matching: find.text('$upcoming'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('customer-tile-past')),
          matching: find.text('${_working.pickups.length - upcoming}'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('customer-tile-past')));
      await tester.pumpAndSettle();
      // My pickups, already on Past.
      expect(find.text('My pickups'), findsOneWidget);
      expect(find.text('Wed 21 Oct'), findsOneWidget);
    });

    testWidgets('shows the new user', (tester) async {
      await _pump(
        tester,
        data: CustomerHomeMockData.firstDay,
        size: const Size(375, 1200),
      );

      expect(find.byKey(const Key('unread-bell-dot')), findsNothing);
      expect(find.text('0 kg'), findsOneWidget);
      expect(find.text('No pickups yet'), findsOneWidget);
      expect(find.byKey(const Key('customer-milestone-card')), findsNothing);
      expect(find.text('Planning your first pickup'), findsOneWidget);
      expect(
        find.text('Our team will tell you the day and time.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('customer-requests-badge')), findsNothing);
    });

    testWidgets('a period pill changes the collection card', (tester) async {
      await _pump(tester, data: _working);

      await _tap(tester, 'customer-period-week');
      expect(find.text('This week'), findsOneWidget);
      expect(find.text('34.5 kg'), findsOneWidget);
      expect(find.text('2 pickups · −8% on last week'), findsOneWidget);

      await _tap(tester, 'customer-period-today');
      expect(find.text('0 kg'), findsOneWidget);
      expect(find.text('No pickups yet'), findsOneWidget);
    });

    testWidgets('inside the app Home never shows the sample data', (
      tester,
    ) async {
      await _pump(tester, live: true, size: const Size(375, 1200));

      expect(find.textContaining('Shree Sai Dairy'), findsNothing);
      expect(find.text('Planning your first pickup'), findsOneWidget);
      expect(find.text('No pickups yet'), findsOneWidget);
    });

    testWidgets('All pickups and My requests open their page', (tester) async {
      await _pump(tester, data: _working, size: const Size(375, 1500));

      await _tap(tester, 'customer-all-pickups');
      expect(find.text('My pickups'), findsOneWidget);
      await _tap(tester, 'customer-pickups-back');

      await _tap(tester, 'customer-action-requests');
      expect(
        find.byKey(const Key('customer-requests-filter-all')),
        findsOneWidget,
      );
    });
  });

  group('My collection', () {
    testWidgets('opens on the period picked on Home', (tester) async {
      await _pump(tester, data: _working);

      await _tap(tester, 'customer-see-details');
      expect(find.text('October 2026'), findsOneWidget);
      expect(
        find.byKey(const Key('customer-collection-total')),
        findsOneWidget,
      );
      expect(
        find.text('9 pickups · +12% compared with September'),
        findsOneWidget,
      );
      expect(find.text('By week'), findsOneWidget);
      expect(find.text('66.0'), findsOneWidget);
      expect(
        find.text('kg collected each week · 22–28 Oct has no pickup yet'),
        findsOneWidget,
      );
      expect(find.text('Milk pouch'), findsOneWidget);
      expect(find.text('71.0 kg'), findsOneWidget);
      expect(find.text('1 tonne recycled'), findsOneWidget);
      expect(find.text('Since March 2026\nNext: 2 tonnes'), findsOneWidget);
    });

    testWidgets('a period with nothing shows the empty state, without Share', (
      tester,
    ) async {
      await _pump(tester, data: _working);
      await _tap(tester, 'customer-see-details');
      expect(
        find.byKey(const Key('customer-collection-share')),
        findsOneWidget,
      );

      await _tap(tester, 'customer-period-today');
      expect(find.text('Nothing collected yet'), findsOneWidget);
      expect(find.byKey(const Key('customer-collection-share')), findsNothing);

      await _tap(tester, 'customer-period-year');
      expect(find.text('By month'), findsOneWidget);
      expect(find.text('1012.0 kg'), findsOneWidget);
    });

    testWidgets('Share sends the card as a picture with the message', (
      tester,
    ) async {
      ShareParams? shared;
      final launcher = FileSharer.launcher;
      FileSharer.launcher = (params) async => shared = params;
      addTearDown(() => FileSharer.launcher = launcher);

      await _pump(tester, data: _working);
      await tester.tap(find.byKey(const Key('customer-home-share-milestone')));
      // The page slides in, then the card is turned into a picture (real
      // async work) and handed to the share sheet.
      for (var i = 0; i < 8 && shared == null; i++) {
        await tester.pump(const Duration(milliseconds: 200));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
      }
      await tester.pumpAndSettle();

      expect(shared, isNotNull);
      expect(shared!.files!.single.mimeType, 'image/png');
      expect(
        shared!.text,
        'We’ve recycled 1 tonne of waste with Ecovision! ♻️ #RecycleSurat',
      );
      // The page closes with the share sheet.
      expect(find.byKey(const Key('customer-share-card')), findsNothing);
    });
  });

  for (final locale in ['en', 'hi', 'gu']) {
    for (final width in [320.0, 390.0, 1024.0]) {
      testWidgets('no overflow in $locale at ${width.toInt()}', (tester) async {
        await _pump(
          tester,
          data: _working,
          locale: Locale(locale),
          size: Size(width, 900),
        );
        expect(tester.takeException(), isNull);

        await _tap(tester, 'customer-see-details');
        expect(tester.takeException(), isNull);
        await _tap(tester, 'customer-period-${CustomerPeriod.year.name}');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
