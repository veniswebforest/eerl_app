import 'package:eerl_app/core/utils/phone_dialer.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/dashboard/view/iec_dashboard_shell.dart';
import 'package:iec_executive/features/profile/view/iec_help_screen.dart';
import 'package:iec_executive/features/source/data/iec_source_mock_data.dart';
import 'package:iec_executive/features/source/view/iec_source_detail_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';
import 'package:pickup_supervisor/core/utils/contact_launcher.dart';

final _opened = <String>[];

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(375, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    _opened.clear();
    Future<bool> record(Uri uri) async {
      _opened.add('$uri');
      return true;
    }

    PhoneDialer.launcher = record;
    ContactLauncher.launcher = record;
  });

  testWidgets('source detail calls the person and the supervisor', (
    tester,
  ) async {
    await _pump(
      tester,
      IecLocalizationScope(
        child: IecSourceDetailScreen(
          source: IecSourceMockData.active('Shree Sai Dairy'),
        ),
      ),
    );
    await _tap(tester, find.text('Call').first);
    await _tap(tester, find.text('Call').last);
    expect(_opened, ['tel:9876543214', 'tel:9876543210']);
  });

  testWidgets('Home and a lead call their number', (tester) async {
    await _pump(tester, const IecDashboardShell());
    await _tap(tester, find.text('Call').first);
    expect(_opened.single, startsWith('tel:'));

    await _tap(tester, find.byKey(const Key('bottom-nav-my-visits')));
    await _tap(tester, find.text('Hotel Rajdhani'));
    await _tap(tester, find.byKey(const Key('iec-lead-call')));
    expect(_opened.last, 'tel:9825077881');
  });

  testWidgets('help calls and chats with the office numbers', (tester) async {
    await _pump(
      tester,
      const IecLocalizationScope(
        child: IecHelpScreen(
          supportPhone: '1800 123 456',
          supportWhatsapp: '+91 98250 00000',
        ),
      ),
    );
    await _tap(tester, find.text('Call Support'));
    await _tap(tester, find.text('Instant Help'));
    expect(_opened, ['tel:1800123456', 'https://wa.me/919825000000']);
  });
}
