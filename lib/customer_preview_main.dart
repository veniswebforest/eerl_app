// A preview of the Customer module on its sample data, with no login, to look
// at its screens on a phone or a simulator before the Source login and data
// exist. Not part of the app:
//
//   flutter run -t lib/customer_preview_main.dart
import 'package:customer/features/dashboard/view/customer_dashboard_shell.dart';
import 'package:customer/features/home/data/customer_home_mock_data.dart';
import 'package:eerl_app/core/theme/app_theme.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CustomerDashboardShell(
        homeData: CustomerHomeMockData.workingDay,
        onChangeAddress: (change) async => debugPrint(
          'ADDRESS CHANGE ${change.lat}, ${change.lng} · '
          '${change.address(city: 'Surat')}',
        ),
      ),
    ),
  );
}
