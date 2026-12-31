import 'package:customer/core/customer_format.dart';
import 'package:customer/features/account/view/customer_edit_address_screen.dart';
import 'package:customer/features/dashboard/view/customer_dashboard_shell.dart';
import 'package:customer/features/home/data/customer_home_mock_data.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Points found on a phone on 31 Dec 2026 with a Customer login.
void main() {
  final l10n = lookupCustomerLocalizations(const Locale('en'));

  test('a schedule\'s times read as everywhere else in the app', () {
    expect(
      CustomerFormat.scheduleIn(l10n, 'Every day except Sun, 12:00–16:00'),
      'Every day except Sun, 12–4 pm',
    );
    expect(
      CustomerFormat.scheduleIn(l10n, 'Mon, Wed, 08:00-10:00, from 5 Jan'),
      'Mon, Wed, 8–10 am, from 5 Jan',
    );
    expect(
      CustomerFormat.scheduleIn(l10n, 'Every Mon, 10:30–12:00'),
      'Every Mon, 10:30 am–12 pm',
    );
    // Nothing to change, and nothing given.
    expect(CustomerFormat.scheduleIn(l10n, 'On call'), 'On call');
    expect(CustomerFormat.scheduleIn(l10n, null), isNull);
  });

  test('one address line fills Building and Street', () {
    expect(
      customerAddressParts(
        'Webforest Test · Lotus Stores, test address, Surat',
      ),
      ('Webforest Test · Lotus Stores', 'test address, Surat'),
    );
    expect(customerAddressParts('Only one part'), ('Only one part', ''));
    expect(customerAddressParts(null), ('', ''));
  });

  testWidgets('Home: a long name takes two lines, and the status bar keeps '
      'its strip', (tester) async {
    final base = CustomerHomeMockData.workingDay;
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 40);
    addTearDown(tester.view.reset);
    const name = 'Webforest Test · Lotus Stores and Supermarket';
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CustomerDashboardShell(
          homeData: CustomerHomeData(today: base.today, pickupPointName: name),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text(name)).maxLines, 2);
    expect(
      tester
          .getSize(find.byKey(const Key('customer-home-status-strip')))
          .height,
      40,
    );
    expect(tester.takeException(), isNull);
  });
}
