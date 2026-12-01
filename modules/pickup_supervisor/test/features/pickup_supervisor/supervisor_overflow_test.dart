import 'package:pickup_supervisor/features/cash_payments/view/cash_payments_screen.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_models.dart';
import 'package:pickup_supervisor/features/driver_labour/model/driver_labour_person.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_models.dart';
import 'package:pickup_supervisor/features/trips_plan/model/trips_plan_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_supervisor/features/cash_payments/model/cash_payments_mock_data.dart';
import 'package:pickup_supervisor/features/cash_payments/view/pay_point_screen.dart';
import 'package:pickup_supervisor/features/cash_payments/view/points_to_pay_screen.dart';
import 'package:pickup_supervisor/features/cash_payments/view/request_cash_screen.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_mock_data.dart';
import 'package:pickup_supervisor/features/collection_report/view/collection_report_pdf_screen.dart';
import 'package:pickup_supervisor/features/collection_report/view/collection_report_screen.dart';
import 'package:pickup_supervisor/features/collection_report/view/stops_to_look_at_screen.dart';
import 'package:pickup_supervisor/features/driver_labour/model/driver_labour_mock_data.dart';
import 'package:pickup_supervisor/features/driver_labour/view/driver_labour_detail_screen.dart';
import 'package:pickup_supervisor/features/driver_labour/view/driver_labour_directory_screen.dart';
import 'package:pickup_supervisor/features/driver_labour/view/driver_labour_form_screen.dart';
import 'package:pickup_supervisor/features/issues/model/issue_mock_data.dart';
import 'package:pickup_supervisor/features/issues/view/issue_detail_screen.dart';
import 'package:pickup_supervisor/features/issues/view/issues_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_add_route_flow.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_attention_screens.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_dashboard_shell.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_flags_screens.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_pickup_points_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_routes_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_sources_screens.dart';
import 'package:pickup_supervisor/features/profile/view/pickup_supervisor_profile_screens.dart';
import 'package:pickup_supervisor/features/route_actions/view/ask_collection_head_screen.dart';
import 'package:pickup_supervisor/features/route_actions/view/change_team_screen.dart';
import 'package:pickup_supervisor/features/route_actions/view/complete_trip_screen.dart';
import 'package:pickup_supervisor/features/route_actions/view/move_stops_screen.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_mock_data.dart';
import 'package:pickup_supervisor/features/route_detail/view/route_detail_screen.dart';
import 'package:pickup_supervisor/features/stop_detail/view/extra_pickup_screen.dart';
import 'package:pickup_supervisor/features/stop_detail/view/skip_source_screen.dart';
import 'package:pickup_supervisor/features/stop_detail/view/stop_detail_screen.dart';
import 'package:pickup_supervisor/features/trips_plan/view/trips_plan_screen.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

final week = CollectionReportMockData.forPeriod(ReportPeriod.week);
final person = DriverLabourMockData.activeDrivers.first;

/// (screen, taps after it opens)
final screens = <String, (Widget Function(), List<String>)>{
  // An approved trip has no ⋮ menu.
  for (final st in [TripState.onRoute, TripState.planned])
    'pop-route-actions-${st.name}': (
      () => RouteDetailScreen(tripState: st),
      const ['route-detail-more'],
    ),
  'pop-cancel-trip': (
    () => const RouteDetailScreen(tripState: TripState.planned),
    const ['route-detail-more', 'route-action-cancel-trip'],
  ),
  'pop-switch-off': (
    () => const RouteDetailScreen(tripState: TripState.planned),
    const ['route-detail-more', 'route-action-switch-off'],
  ),
  'pop-team-driver': (
    () => const ChangeTeamScreen(routeName: 'Adajan Morning Collection'),
    const ['change-team-driver'],
  ),
  'pop-team-labour': (
    () => const ChangeTeamScreen(routeName: 'Adajan Morning Collection'),
    const ['change-team-labour'],
  ),
  'pop-ask-target': (
    () => const AskCollectionHeadScreen(),
    const ['ask-head-for'],
  ),
  'pop-issue-escalate': (
    () => PickupSupervisorIssueDetailScreen(issue: IssueMockData.issues.first),
    const ['issue-escalate'],
  ),
  'pop-issue-resolve': (
    () => PickupSupervisorIssueDetailScreen(issue: IssueMockData.issues.first),
    const ['issue-mark-resolved'],
  ),
  'dash-home': (() => const PickupSupervisorDashboardShell(), const []),
  'dash-drawer': (
    () => const PickupSupervisorDashboardShell(),
    const ['supervisor-menu-button'],
  ),
  'dash-sources': (
    () => const PickupSupervisorDashboardShell(),
    const ['supervisor-nav-sources'],
  ),
  for (final i in [1])
    'dash-sources-tab$i': (
      () => const PickupSupervisorDashboardShell(),
      ['supervisor-nav-sources', 'sources-tab-$i'],
    ),
  'dash-routes': (
    () => const PickupSupervisorDashboardShell(),
    const ['supervisor-nav-routes'],
  ),
  'dash-profile': (
    () => const PickupSupervisorDashboardShell(),
    const ['supervisor-nav-profile'],
  ),
  'profile-sync': (
    () => const PickupSupervisorDashboardShell(),
    const ['supervisor-nav-profile', 'profile-sync-data'],
  ),
  'profile-synced': (
    () => const PickupSupervisorDashboardShell(),
    const ['supervisor-nav-profile', 'profile-sync-data', 'profile-sync-now'],
  ),
  'profile-logout': (
    () => const PickupSupervisorDashboardShell(),
    const ['supervisor-nav-profile', 'profile-logout'],
  ),
  'sources-empty': (
    () => const PickupSupervisorSourcesScreen(showEmpty: true),
    const [],
  ),
  'routes-empty': (
    () => const PickupSupervisorRoutesScreen(showEmpty: true),
    const [],
  ),
  'source-detail-mixed': (
    () => const PickupSupervisorSourceDetailScreen(
      mixed: true,
      sourceName: 'Shree Sai Dairy',
    ),
    const [],
  ),
  'source-detail-sorted': (
    () => const PickupSupervisorSourceDetailScreen(
      mixed: false,
      sourceName: 'Shree Sai Dairy',
    ),
    const [],
  ),
  'assign-route': (
    () => const PickupSupervisorAssignSourceRouteScreen(),
    const [],
  ),
  'pickup-points': (() => const PickupSupervisorPickupPointsScreen(), const []),
  'add-route': (() => const PickupSupervisorAddRouteScreen(), const []),
  'add-route-assign': (
    () => const PickupSupervisorAddRouteAssignmentScreen(
      routeName: 'Adajan Morning Collection Route',
      warehouse: 'Adajan Central Warehouse',
      shift: 'Morning',
    ),
    const [],
  ),
  'approvals': (() => const PickupSupervisorApprovalRequestsScreen(), const []),
  'approvals-done': (
    () => const PickupSupervisorApprovalRequestsScreen(initialShowDone: true),
    const [],
  ),
  'my-requests': (() => const PickupSupervisorMyRequestsScreen(), const []),
  'suggestions': (() => const PickupSupervisorSuggestionsScreen(), const []),
  'flags': (() => const PickupSupervisorFlagsScreen(), const []),
  'flags-empty': (
    () => const PickupSupervisorFlagsScreen(showEmpty: true),
    const [],
  ),
  for (final t in PickupSupervisorFlagDetailType.values)
    'flag-${t.name}': (
      () => PickupSupervisorFlagDetailScreen(type: t),
      const [],
    ),
  for (final t in CashActivityTab.values)
    'cash-${t.name}': (() => CashPaymentsScreen(initialTab: t), const []),
  'points-to-pay': (() => const PointsToPayScreen(), const []),
  'pay-point': (
    () => PayPointScreen(point: CashPaymentsMockData.pointsToPay.first),
    const [],
  ),
  'request-cash': (() => const RequestCashScreen(), const []),
  for (final p in [ReportPeriod.today, ReportPeriod.week, ReportPeriod.month])
    'report-${p.name}': (
      () => CollectionReportScreen(initialPeriod: p),
      const [],
    ),
  'report-pdf': (
    () => CollectionReportPdfScreen(period: ReportPeriod.week, data: week),
    const [],
  ),
  for (final o in LookAtOutcome.values)
    'look-at-${o.name}': (
      () => StopsToLookAtScreen(data: week, initialOutcome: o),
      const [],
    ),
  'labour-dir-drivers': (() => const DriverLabourDirectoryScreen(), const []),
  'labour-dir-labour': (
    () =>
        const DriverLabourDirectoryScreen(initialKind: DriverLabourKind.labour),
    const [],
  ),
  'labour-dir-inactive': (
    () => const DriverLabourDirectoryScreen(initialShowActive: false),
    const [],
  ),
  'labour-detail': (() => DriverLabourDetailScreen(person: person), const []),
  'labour-form-edit': (
    () => DriverLabourFormScreen(kind: DriverLabourKind.driver, person: person),
    const [],
  ),
  'labour-form-new': (
    () => const DriverLabourFormScreen(kind: DriverLabourKind.labour),
    const [],
  ),
  'issues': (() => const PickupSupervisorIssuesScreen(), const []),
  for (var i = 0; i < IssueMockData.issues.length; i++)
    'issue-$i': (
      () => PickupSupervisorIssueDetailScreen(issue: IssueMockData.issues[i]),
      const [],
    ),
  'notifications': (
    () => const PickupSupervisorNotificationsScreen(),
    const [],
  ),
  'notifications-empty': (
    () => const PickupSupervisorNotificationsScreen(showEmpty: true),
    const [],
  ),
  'help': (() => const PickupSupervisorHelpSupportScreen(), const []),
  for (final s in TripState.values)
    for (final v in RouteDetailView.values)
      'route-${s.name}-${v.name}': (
        () => RouteDetailScreen(tripState: s, initialView: v),
        const [],
      ),
  'route-7days': (
    () => const RouteDetailScreen(initialPeriod: RouteDetailPeriod.next7Days),
    const [],
  ),
  'route-off': (() => const RouteDetailScreen(switchedOff: true), const []),
  for (final c in TripsPlanChoice.values)
    'trips-${c.name}': (() => TripsPlanScreen(initialChoice: c), const []),
  'change-team': (
    () => const ChangeTeamScreen(routeName: 'Adajan Morning Collection'),
    const [],
  ),
  'complete-trip': (
    () => const CompleteTripScreen(routeName: 'Adajan Morning Collection'),
    const [],
  ),
  'move-stops': (
    () => MoveStopsScreen(
      routeName: 'Adajan Morning Collection',
      stops: RouteDetailMockData.plannedStops,
    ),
    const [],
  ),
  'ask-head': (() => const AskCollectionHeadScreen(), const []),
  'extra-pickup': (
    () => ExtraPickupScreen(
      stopName: 'Shree Ganesh Society Main Gate',
      address: 'Adajan Patiya, Surat',
      time: '10 am – 12 pm',
      routeName: 'Adajan Morning Collection',
      initialDate: DateTime(2026, 10, 23),
    ),
    const [],
  ),
  'skip-source': (
    () => const SkipSourceScreen(sourceName: 'Shree Sai Dairy'),
    const [],
  ),
  for (final s in RouteDetailMockData.todayStops)
    'stop-${s.name}': (() => StopDetailScreen(stop: s), const []),
  for (final s in RouteDetailMockData.plannedStops)
    'stop-planned-${s.name}': (
      () => StopDetailScreen(stop: s, tripState: TripState.planned),
      const [],
    ),
};

/// Every Pickup Supervisor screen, in each of its states, with its tabs,
/// drawer, profile dialogs and popups, lays out without overflowing in
/// English, Gujarati and Hindi on small (320 / 360 wide) phones, and on a
/// tall one that builds every list row.
void main() {
  for (final locale in const ['en', 'gu', 'hi']) {
    for (final size in const [
      Size(320, 640),
      Size(360, 740),
      Size(320, 2400),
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
                home: DriverLocalizationScope(child: e.value.$1()),
              ),
            );
            for (var i = 0; i < 10; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
            for (final k in e.value.$2) {
              final f = find.byKey(Key(k));
              if (f.evaluate().isEmpty &&
                  find.byType(Scrollable).evaluate().isNotEmpty) {
                // Below the fold of a lazy list: scroll to it first.
                try {
                  await tester.scrollUntilVisible(
                    f,
                    200,
                    scrollable: find.byType(Scrollable).first,
                  );
                } catch (_) {}
              }
              if (f.evaluate().isEmpty) {
                errors.add('MISSING $k');
                break;
              }
              await tester.ensureVisible(f.first);
              await tester.pump();
              await tester.tap(f.first, warnIfMissed: false);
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
