import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_supervisor/features/driver/model/driver_pickup_stop.dart';
import 'package:pickup_supervisor/features/driver/view/driver_collected_stop_detail_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_collection_correction_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_correction_request_sent_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_gate_team_entry_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_home_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_location_flow_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_mixed_waste_form_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_nothing_to_collect_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_pickup_success_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_raise_issue_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_sorted_waste_form_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_stop_detail_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_stops_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_trip_summary_screen.dart';
import 'package:pickup_supervisor/features/profile/view/driver_profile_screen.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

final taps = <String, List<String>>{
  'dlg-sync': ['driver-profile-sync-data'],
  'dlg-synced': ['driver-profile-sync-data', 'driver-profile-sync-now'],
  'dlg-logout': ['driver-profile-logout'],
};

final screens = <String, Widget Function()>{
  for (final k in taps.keys) k: () => const DriverProfileScreen(),
  for (final m in DriverHomeViewMode.values)
    'home-${m.name}': () => DriverHomeScreen(viewMode: m),
  'stops': () => const DriverStopsScreen(),
  'stop-detail-sorted': () => const DriverStopDetailScreen(),
  'stop-detail-mixed': () =>
      const DriverStopDetailScreen(pickupType: DriverPickupType.mixed),
  'sorted-form': () => const DriverSortedWasteFormScreen(),
  'sorted-form-mismatch': () =>
      const DriverSortedWasteFormScreen(locationMatched: false),
  'mixed-form': () => const DriverMixedWasteFormScreen(),
  'nothing-to-collect': () => const DriverNothingToCollectScreen(),
  'gate-team': () => const DriverGateTeamEntryScreen(),
  'success': () => const DriverPickupSuccessScreen(),
  'success-last': () => const DriverPickupSuccessScreen(isLastStop: true),
  'collected-detail': () => const DriverCollectedStopDetailScreen(),
  'correction': () => const DriverCollectionCorrectionScreen(),
  'correction-sent': () => const DriverCorrectionRequestSentScreen(),
  'raise-issue': () => const DriverRaiseIssueScreen(),
  'trip-summary': () => const DriverTripSummaryScreen(),
  for (final s in DriverWarehouseHandoverStatus.values)
    'handover-${s.name}': () => DriverWarehouseHandoverScreen(initialStatus: s),
  for (final s in DriverLocationFlowState.values)
    'location-${s.name}': () => DriverLocationFlowScreen(
      initialState: s,
      autoDetectDuration: const Duration(days: 1),
    ),
  'profile': () => const DriverProfileScreen(),
};

/// Every driver screen, in each of its states and the profile dialogs,
/// lays out without overflowing in English, Gujarati and Hindi on small
/// (320 / 360 wide) phones, on a tall one that builds every list row, and
/// on an iPad standing (820 x 1180) and lying down (1180 x 820).
void main() {
  for (final locale in const ['en', 'gu', 'hi']) {
    for (final size in const [
      Size(320, 640),
      Size(360, 740),
      Size(320, 2400),
      Size(820, 1180),
      Size(1180, 820),
    ]) {
      for (final e in screens.entries) {
        final label =
            '${e.key} $locale ${size.width.toInt()}x${size.height.toInt()}';
        testWidgets(label, (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final errors = <String>[];
          final old = FlutterError.onError;
          FlutterError.onError = (d) {
            final s = d.toString();
            final m = RegExp(
              r'overflowed by [\d.]+ pixels on the \w+',
            ).firstMatch(s);
            final w = RegExp(r'file:///\S*?/lib/(\S+?):(\d+)').firstMatch(s);
            errors.add(
              '${m?.group(0) ?? d.exceptionAsString().split('\n').first} @ ${w?.group(1)}:${w?.group(2)}',
            );
          };
          try {
            await tester.pumpWidget(
              MaterialApp(
                locale: Locale(locale),
                localizationsDelegates:
                    DriverLocalizations.localizationsDelegates,
                supportedLocales: DriverLocalizations.supportedLocales,
                home: e.value(),
              ),
            );
            for (var i = 0; i < 10; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
            for (final k in taps[e.key] ?? const <String>[]) {
              final f = find.byKey(Key(k));
              if (f.evaluate().isEmpty) {
                errors.add('MISSING $k');
                break;
              }
              await tester.ensureVisible(f);
              await tester.pump();
              await tester.tap(f, warnIfMissed: false);
              for (var i = 0; i < 10; i++) {
                await tester.pump(const Duration(milliseconds: 100));
              }
            }
          } finally {
            FlutterError.onError = old;
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 10));
          expect(errors, isEmpty, reason: label);
        });
      }
    }
  }
}
