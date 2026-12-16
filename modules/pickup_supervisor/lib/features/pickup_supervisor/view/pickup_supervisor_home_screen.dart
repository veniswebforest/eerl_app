import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/widgets/module_sync_button.dart';
import 'package:pickup_supervisor/core/utils/contact_launcher.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/data/supervisor_live_data.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/utils/module_date_format.dart';
import 'package:pickup_supervisor/core/widgets/module_date_range_sheet.dart';
import 'package:pickup_supervisor/features/cash_payments/view/cash_payments_screen.dart';
import 'package:pickup_supervisor/features/collection_report/data/collection_report_live_data.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_mock_data.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_models.dart';
import 'package:pickup_supervisor/features/collection_report/view/collection_report_screen.dart';
import 'package:pickup_supervisor/features/collection_report/view/stops_to_look_at_screen.dart';
import 'package:pickup_supervisor/features/issues/view/issues_screen.dart';
import 'package:pickup_supervisor/features/route_detail/view/route_detail_screen.dart';
import 'package:pickup_supervisor/features/collection_report/widgets/collection_report_text.dart';
import 'package:pickup_supervisor/features/collection_report/widgets/collection_report_widgets.dart';
import 'package:pickup_supervisor/features/trips_plan/view/trips_plan_screen.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_attention_screens.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_flags_screens.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_pickup_points_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_sources_screens.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/model/pickup_supervisor_bottom_nav_item.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/model/pickup_supervisor_tab_request.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/widgets/pickup_supervisor_bottom_navigation.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/widgets/pickup_supervisor_home_drawer.dart';
import 'package:pickup_supervisor/features/route_actions/view/ask_collection_head_screen.dart';
import 'package:pickup_supervisor/features/driver_labour/view/driver_labour_directory_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_routes_screen.dart';
import 'package:pickup_supervisor/features/profile/view/pickup_supervisor_profile_screens.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/role_switcher/widgets/active_role_switch_card.dart';

const _assetRoot = 'assets/icons/supervisor/home';
const _assetPackage = 'pickup_supervisor';
const _cardShadow = <BoxShadow>[
  BoxShadow(color: Color(0x1F000000), blurRadius: 5, offset: Offset(0, 2)),
];

List<PickupSupervisorBottomNavItem> _standaloneNavigationItems(
  DriverLocalizations l10n,
) => [
  PickupSupervisorBottomNavItem(
    title: l10n.supervisorHome,
    selectedIcon: '$_assetRoot/nav_home.svg',
    unselectedIcon: '$_assetRoot/nav_home.svg',
    page: const SizedBox.shrink(),
    pageKey: 'home',
    roles: const {PickupSupervisorModuleRole.pickupSupervisor},
  ),
  PickupSupervisorBottomNavItem(
    title: l10n.sourcesNavLabel,
    selectedIcon: '$_assetRoot/nav_trips.svg',
    unselectedIcon: '$_assetRoot/nav_trips.svg',
    page: const SizedBox.shrink(),
    pageKey: 'sources',
    roles: const {PickupSupervisorModuleRole.pickupSupervisor},
  ),
  PickupSupervisorBottomNavItem(
    title: l10n.sourcesRoutesNavLabel,
    selectedIcon: '$_assetRoot/nav_sources.svg',
    unselectedIcon: '$_assetRoot/nav_sources.svg',
    page: const SizedBox.shrink(),
    pageKey: 'routes',
    roles: const {PickupSupervisorModuleRole.pickupSupervisor},
  ),
  PickupSupervisorBottomNavItem(
    title: l10n.sourcesProfileNavLabel,
    selectedIcon: '$_assetRoot/nav_profile.svg',
    unselectedIcon: '$_assetRoot/nav_profile.svg',
    page: const SizedBox.shrink(),
    pageKey: 'profile',
    roles: const {PickupSupervisorModuleRole.pickupSupervisor},
  ),
];

/// Static Pickup Supervisor dashboard represented by the two selected Figma
/// frames. [initialSummaryExpanded] exposes both design states while the eye
/// action lets the user switch between them.
class PickupSupervisorHomeScreen extends StatelessWidget {
  const PickupSupervisorHomeScreen({
    super.key,
    this.initialSummaryExpanded = true,
    this.onNavigationSelected,
    this.showBottomNavigation = true,
    this.selectedNavigationIndex = 0,
    this.onMenuPressed,
  });

  final bool initialSummaryExpanded;
  final ValueChanged<int>? onNavigationSelected;
  final bool showBottomNavigation;
  final int selectedNavigationIndex;
  final VoidCallback? onMenuPressed;

  @override
  Widget build(BuildContext context) {
    return DriverLocalizationScope(
      child: _PickupSupervisorHomePage(
        initialSummaryExpanded: initialSummaryExpanded,
        onNavigationSelected: onNavigationSelected,
        showBottomNavigation: showBottomNavigation,
        selectedNavigationIndex: selectedNavigationIndex,
        onMenuPressed: onMenuPressed,
      ),
    );
  }
}

class _PickupSupervisorHomePage extends StatefulWidget {
  const _PickupSupervisorHomePage({
    required this.initialSummaryExpanded,
    required this.onNavigationSelected,
    required this.showBottomNavigation,
    required this.selectedNavigationIndex,
    required this.onMenuPressed,
  });

  final bool initialSummaryExpanded;
  final ValueChanged<int>? onNavigationSelected;
  final bool showBottomNavigation;
  final int selectedNavigationIndex;
  final VoidCallback? onMenuPressed;

  @override
  State<_PickupSupervisorHomePage> createState() =>
      _PickupSupervisorHomePageState();
}

class _PickupSupervisorHomePageState extends State<_PickupSupervisorHomePage> {
  late bool _summaryExpanded = widget.initialSummaryExpanded;

  /// Sources, Extra pickups and Routes are bottom-bar tabs inside the
  /// dashboard shell; on a standalone Home they open as their own screens.
  void _openTab(String pageKey, Widget standalone, {int sourcesTab = 0}) {
    if (widget.onNavigationSelected != null) {
      PickupSupervisorTabRequest.request.value = PickupSupervisorTabRequest(
        pageKey,
        sourcesTab: sourcesTab,
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => standalone),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OutboundLiveBuilder<SupervisorHomeLive>(
      load: SupervisorHomeLive.load,
      fallback: _page(context, null, null),
      zero: (context) => _page(context, SupervisorHomeLive.empty(), null),
      builder: (context, live, session) => _page(context, live, session),
    );
  }

  Widget _page(
    BuildContext context,
    SupervisorHomeLive? live,
    OutboundLiveSession? session,
  ) {
    final l10n = DriverLocalizations.of(context);

    return Scaffold(
      key: const Key('supervisor-home-screen'),
      extendBody: true,
      backgroundColor: DriverColors.background,
      drawer: widget.onMenuPressed == null
          ? PickupSupervisorHomeDrawer(
              // Standalone Home: every drawer item opens its screen.
              onItemSelected: (item) {
                void push(Widget screen) => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => screen));
                switch (item) {
                  case 'issues':
                    push(const PickupSupervisorIssuesScreen());
                  case 'cash-payments':
                    push(const CashPaymentsScreen());
                  case 'drivers-labour':
                    push(const DriverLabourDirectoryScreen());
                  case 'unassigned-sources':
                    push(
                      const PickupSupervisorSourcesScreen(
                        showBottomNavigation: false,
                      ),
                    );
                  case 'extra-pickup':
                    push(
                      PickupSupervisorSourcesScreen(
                        showBottomNavigation: false,
                        selectedTab: ValueNotifier<int>(1),
                      ),
                    );
                  case 'routes':
                    push(
                      const PickupSupervisorRoutesScreen(
                        showBottomNavigation: false,
                      ),
                    );
                  case 'sync-status':
                    showSupervisorSyncDialog(context);
                  case 'notifications':
                    push(
                      const DriverLocalizationScope(
                        child: PickupSupervisorNotificationsScreen(),
                      ),
                    );
                  case 'help-support':
                    push(
                      const DriverLocalizationScope(
                        child: PickupSupervisorHelpSupportScreen(),
                      ),
                    );
                  case 'logout':
                    showSupervisorLogoutDialog(context);
                }
              },
            )
          : null,
      drawerScrimColor: Colors.black.withValues(alpha: .6),
      // Same page background as the main app's home screen.
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              DriverColors.primary200,
              DriverColors.primary100,
              Colors.white,
              DriverColors.primary100,
              DriverColors.primary200,
            ],
            stops: [0, .16, .76, .92, 1],
          ),
        ),
        child: Stack(
          children: [
            CustomScrollView(
              key: const Key('supervisor-home-scroll'),
              slivers: [
                SliverToBoxAdapter(
                  child: _HeaderArea(
                    l10n: l10n,
                    live: live,
                    session: session,
                    summaryExpanded: _summaryExpanded,
                    onMenuPressed: widget.onMenuPressed,
                    onOpenTab: _openTab,
                    onToggleSummary: () =>
                        setState(() => _summaryExpanded = !_summaryExpanded),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    0,
                    20,
                    MediaQuery.paddingOf(context).bottom + 112,
                  ),
                  sliver: SliverList.list(
                    children: [
                      const SizedBox(height: 16),
                      _TripsCard(l10n: l10n, live: live),
                      const SizedBox(height: 16),
                      _PickupPointsCard(l10n: l10n, live: live),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.showBottomNavigation
          ? PickupSupervisorBottomNavigation(
              items: _standaloneNavigationItems(l10n),
              selectedIndex: widget.selectedNavigationIndex,
              onItemSelected: (index) =>
                  widget.onNavigationSelected?.call(index),
            )
          : null,
    );
  }
}

class _HeaderArea extends StatelessWidget {
  const _HeaderArea({
    required this.l10n,
    required this.summaryExpanded,
    required this.onToggleSummary,
    required this.onMenuPressed,
    required this.onOpenTab,
    this.live,
    this.session,
  });

  final SupervisorHomeLive? live;
  final OutboundLiveSession? session;
  final DriverLocalizations l10n;
  final bool summaryExpanded;
  final VoidCallback onToggleSummary;
  final VoidCallback? onMenuPressed;
  final _OpenTab onOpenTab;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 16,
        20,
        0,
      ),
      // decoration: const BoxDecoration(
      //   borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      //   gradient: LinearGradient(
      //     begin: Alignment.topCenter,
      //     end: Alignment.bottomCenter,
      //     stops: [0, .24, 1],
      //     colors: [
      //       DriverColors.primary400,
      //       Color(0xFFCDEED3),
      //       DriverColors.background,
      //     ],
      //   ),
      // ),
      child: Column(
        children: [
          _DashboardHeader(
            l10n: l10n,
            onMenuPressed: onMenuPressed,
            subtitle: live == null ? null : _liveSubtitle(context, live!),
          ),
          const SizedBox(height: 16),
          const ActiveRoleSwitchCard(role: DashboardUserRole.pickupSupervisor),
          _OnlineCard(
            l10n: l10n,
            unsent: live?.unsent,
            onSync: session == null
                ? null
                : () => session!.syncNow(waitForRefresh: false),
          ),
          const SizedBox(height: 12),
          _AttentionCard(l10n: l10n, live: live),
          const SizedBox(height: 12),
          _ModuleGrid(l10n: l10n, live: live, onOpenTab: onOpenTab),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.supervisorCollectionSummary,
                  style: DriverTextStyles.semibold18.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
              ),
              InkResponse(
                key: const Key('supervisor-summary-toggle'),
                onTap: onToggleSummary,
                radius: 24,
                child: _Svg(
                  summaryExpanded
                      ? '$_assetRoot/summary_expanded.svg'
                      : '$_assetRoot/summary_collapsed.svg',
                  size: 28,
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: summaryExpanded
                ? Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: _CollectionSummary(l10n: l10n, live: live),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// "Fri 27 Nov 2026 · Adajan, Vesu, Pal".
String _liveSubtitle(BuildContext context, SupervisorHomeLive live) {
  String date;
  try {
    date = DateFormat(
      'EEE d MMM y',
      Localizations.localeOf(context).toLanguageTag(),
    ).format(live.today);
  } on Object {
    date = DateFormat('EEE d MMM y').format(live.today);
  }
  return live.areas.isEmpty ? date : '$date · ${live.areas}';
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.l10n,
    required this.onMenuPressed,
    this.subtitle,
  });

  final DriverLocalizations l10n;
  final VoidCallback? onMenuPressed;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          button: true,
          child: InkResponse(
            key: const Key('supervisor-menu-button'),
            onTap: onMenuPressed ?? () => Scaffold.of(context).openDrawer(),
            radius: 24,
            child: const SizedBox(
              width: 32,
              height: 32,
              child: Center(child: _Svg('$_assetRoot/menu.svg', size: 28)),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.supervisorWelcomeBack,
                style: DriverTextStyles.semibold20.copyWith(
                  color: DriverColors.primary950,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle ?? l10n.supervisorHeaderSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DriverTextStyles.medium12.copyWith(
                  color: DriverColors.neutral600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          key: const Key('supervisor-home-bell'),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const DriverLocalizationScope(
                child: PickupSupervisorNotificationsScreen(),
              ),
            ),
          ),
          child: const _Svg('$_assetRoot/notification.svg', size: 45),
        ),
      ],
    );
  }
}

class _OnlineCard extends StatelessWidget {
  const _OnlineCard({required this.l10n, this.unsent, this.onSync});

  final DriverLocalizations l10n;

  /// Outbox items not sent yet; null shows the design sample.
  final int? unsent;
  final Future<void> Function()? onSync;

  @override
  Widget build(BuildContext context) {
    // One slim strip: status and what is waiting, with Sync now beside it.
    return _SurfaceCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      child: Row(
        children: [
          const _IconTile(
            asset: 'assets/icons/driver/home_v2/online.svg',
            background: DriverColors.primary50,
            size: 32,
            iconSize: 20,
            rounded: true,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.supervisorOnline,
                  style: DriverTextStyles.semibold14.copyWith(
                    color: DriverColors.primary500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  unsent == null
                      ? l10n.supervisorLastSynced
                      : unsent == 0
                      ? l10n.liveAllSent
                      : l10n.liveNotSent(unsent!),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DriverTextStyles.medium12.copyWith(
                    color: DriverColors.neutral600,
                  ),
                ),
              ],
            ),
          ),
          ModuleSyncButton(
            key: const Key('supervisor-sync-now'),
            label: l10n.supervisorSyncNow,
            onSync: onSync,
          ),
        ],
      ),
    );
  }
}

class _AttentionCard extends StatelessWidget {
  const _AttentionCard({required this.l10n, this.live});

  final DriverLocalizations l10n;
  final SupervisorHomeLive? live;

  @override
  Widget build(BuildContext context) {
    String two(int? v, String sample) =>
        v == null ? sample : v.toString().padLeft(2, '0');
    final items = [
      _AttentionData(
        l10n.supervisorApprovals,
        two(live?.approvals, '03'),
        '$_assetRoot/check.svg',
        DriverColors.primary50,
        DriverColors.primary500,
        () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const PickupSupervisorApprovalRequestsScreen(),
          ),
        ),
      ),
      _AttentionData(
        l10n.supervisorIssues,
        two(live?.openIssues, '02'),
        '$_assetRoot/alert.svg',
        DriverColors.red100,
        DriverColors.red600,
        () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const PickupSupervisorIssuesScreen(),
          ),
        ),
      ),
      _AttentionData(
        l10n.supervisorMyRequests,
        two(live?.myRequests, '01'),
        '$_assetRoot/request.svg',
        DriverColors.pink100,
        DriverColors.pink600,
        () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const PickupSupervisorMyRequestsScreen(),
          ),
        ),
      ),
      _AttentionData(
        l10n.supervisorFlags,
        two(live?.openFlags, '03'),
        '$_assetRoot/flag_attention.svg',
        DriverColors.yellow50,
        DriverColors.amber800,
        () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const PickupSupervisorFlagsScreen(),
          ),
        ),
      ),
    ];

    // The four counts sit in one row so the whole picture is seen at once.
    return _SurfaceCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardHeading(
            icon: '$_assetRoot/attention.svg',
            title: l10n.supervisorNeedsAttention,
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, item) in items.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _CountTile(
                    key: Key('supervisor-attention-${item.label}'),
                    label: item.label,
                    value: item.value,
                    asset: item.asset,
                    background: item.background,
                    valueColor: item.valueColor,
                    onTap: item.onTap,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _AttentionData {
  const _AttentionData(
    this.label,
    this.value,
    this.asset,
    this.background,
    this.valueColor,
    this.onTap,
  );

  final String label;
  final String value;
  final String asset;
  final Color background;
  final Color valueColor;
  final VoidCallback? onTap;
}

/// Collection summary on the home screen. The period pills switch the mock
/// figures; View full report and the Collected tile open the report for the
/// chosen period, and the calendar pill opens Pick dates.
class _CollectionSummary extends StatefulWidget {
  const _CollectionSummary({required this.l10n, this.live});

  final DriverLocalizations l10n;
  final SupervisorHomeLive? live;

  @override
  State<_CollectionSummary> createState() => _CollectionSummaryState();
}

class _CollectionSummaryState extends State<_CollectionSummary> {
  var _period = ReportPeriod.today;
  DateTimeRange? _range;

  /// Live: the summary of the picked dates (the chips' come with Home).
  SupervisorSummaryLive? _customLive;

  CollectionReportData get _data =>
      CollectionReportMockData.forPeriod(_period, customRange: _range);

  void _openReport() => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) =>
          CollectionReportScreen(initialPeriod: _period, initialRange: _range),
    ),
  );

  Future<void> _openLookAt(LookAtOutcome outcome) async {
    // Live: the stops behind the tile, from SQLite for the chip's days.
    final session = OutboundLiveSession.of(context);
    final data = session == null
        ? _data
        : await CollectionReportLive.load(
            session,
            reportRange(_period, reportToday(session), custom: _range),
          );
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            StopsToLookAtScreen(data: data, initialOutcome: outcome),
      ),
    );
  }

  Future<void> _pickDates() async {
    final session = OutboundLiveSession.of(context);
    final range = await showModuleDateRangeSheet(
      context,
      initialRange: _range,
      lastDate: session == null
          ? CollectionReportMockData.today
          : reportToday(session),
    );
    if (range == null || !mounted) return;
    setState(() {
      _period = ReportPeriod.custom;
      _range = range;
      _customLive = null;
    });
    // Live: the picked days' summary, worked out on the phone.
    if (session != null) {
      String day(DateTime d) =>
          '${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
      SupervisorSummaryLive.load(
        session,
        from: day(range.start),
        to: day(range.end),
      ).then((summary) {
        if (mounted && _range == range) {
          setState(() => _customLive = summary);
        }
      });
    }
    _openReport();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final data = _data;
    // Live: the chip's figures from this phone's 30 days; a custom range
    // is the online report.
    // Live: zeros while the picked dates are worked out, never samples.
    final live = widget.live == null
        ? null
        : (_period == ReportPeriod.custom
                  ? _customLive
                  : widget.live!.summaries[_period]) ??
              const SupervisorSummaryLive(
                trips: 0,
                stops: 0,
                collected: 0,
                zeroKg: 0,
                atGate: 0,
                cancelled: 0,
                missed: 0,
                kg: 0,
                pieces: 0,
              );
    String two(int v) => v.toString().padLeft(2, '0');
    final outcomes = [
      _OutcomeData(
        l10n.supervisorCollected,
        two(live?.collected ?? data.collected),
        DriverColors.primary500,
        '$_assetRoot/check.svg',
        DriverColors.primary50,
        _openReport,
      ),
      _OutcomeData(
        l10n.supervisorKg,
        two(live?.zeroKg ?? data.zeroKg),
        DriverColors.slate600,
        '$_assetRoot/scale.svg',
        DriverColors.slate50,
        () => _openLookAt(LookAtOutcome.zeroKg),
      ),
      _OutcomeData(
        l10n.supervisorMissed,
        two(live?.missed ?? data.missed),
        DriverColors.red600,
        '$_assetRoot/alert.svg',
        DriverColors.red100,
        () => _openLookAt(LookAtOutcome.missed),
      ),
      _OutcomeData(
        l10n.supervisorCancelled,
        two(live?.cancelled ?? data.cancelled),
        DriverColors.purple600,
        '$_assetRoot/ban.svg',
        DriverColors.purple50,
        () => _openLookAt(LookAtOutcome.cancelledBySource),
      ),
      _OutcomeData(
        l10n.supervisorTripsToday,
        live != null
            ? two(live.trips)
            : widget.live != null
            ? '—'
            : '05',
        DriverColors.blue600,
        '$_assetRoot/trips_today.svg',
        DriverColors.secondary100,
      ),
    ];

    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: ReportPeriodChips(
            keyPrefix: 'supervisor-period',
            selected: _period,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            calendarPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 5,
            ),
            calendarAsset: '$_assetRoot/calendar.svg',
            onSelected: (p) => setState(() => _period = p),
            onPickDates: _pickDates,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: DriverColors.primary50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DriverColors.summaryBorder),
          ),
          child: Row(
            children: [
              const _IconTile(
                asset: '$_assetRoot/package.svg',
                background: DriverColors.primary50,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      key: const Key('supervisor-summary-label'),
                      l10n.rpCollectedStops(
                        l10n.collectedPeriodLabel(_period),
                        l10n.number(live?.collected ?? data.collected),
                        l10n.number(live?.stops ?? data.due),
                      ),
                      style: DriverTextStyles.medium12.copyWith(
                        color: DriverColors.neutral900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      live != null
                          ? l10n.rpTotal(
                              l10n.number(live.kg.round()),
                              l10n.number(live.pieces.round()),
                            )
                          : l10n.totalText(data),
                      style: DriverTextStyles.bold20.copyWith(
                        color: DriverColors.neutral950,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // The five outcomes in one row, like "Needs your attention".
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, item) in outcomes.indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: _CountTile(
                  key: Key('supervisor-outcome-${item.asset.split('/').last}'),
                  label: item.label,
                  value: item.value,
                  asset: item.asset,
                  background: item.background,
                  valueColor: item.color,
                  onTap: item.onTap,
                  oneLineLabel: true,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            key: const Key('supervisor-view-full-report'),
            onPressed: _openReport,
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: DriverColors.primary500,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              side: const BorderSide(color: DriverColors.primary500),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const _Svg('$_assetRoot/chart.svg', size: 20),
            label: Text(
              l10n.supervisorViewFullReport,
              style: DriverTextStyles.bold14,
            ),
          ),
        ),
      ],
    );
  }
}

class _OutcomeData {
  const _OutcomeData(
    this.label,
    this.value,
    this.color,
    this.asset,
    this.background, [
    this.onTap,
  ]);

  final String label;
  final String value;
  final Color color;
  final String asset;
  final Color background;
  final VoidCallback? onTap;
}

class _TripsCard extends StatelessWidget {
  const _TripsCard({required this.l10n, this.live});

  final DriverLocalizations l10n;
  final SupervisorHomeLive? live;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardHeading(
            icon: '$_assetRoot/attention.svg',
            title: l10n.supervisorTodaysTrips,
          ),
          const SizedBox(height: 8),
          Text(
            live != null
                ? l10n.liveTripsTodayCount(live!.tripsToday)
                : l10n.supervisorTripsSubtitle,
            style: DriverTextStyles.medium14.copyWith(
              color: DriverColors.neutral700,
            ),
          ),
          const SizedBox(height: 16),
          if (live != null) ...[
            if (live!.trips.isEmpty)
              Text(
                l10n.liveNoTripsToday,
                style: DriverTextStyles.medium14.copyWith(
                  color: DriverColors.neutral700,
                ),
              ),
            for (final trip in live!.trips) ...[
              _TripTile(
                title: '${trip.routeName} · ${trip.shiftName}',
                progress: l10n.liveCollectedOf(
                  trip.driverName ?? '—',
                  trip.collected,
                  trip.stops,
                ),
                firstTag: trip.vehicleKind == 'CONTRACT'
                    ? l10n.liveRentedTruck
                    : l10n.supervisorOwnVehicle,
                secondTag: trip.driverNotUsingApp
                    ? l10n.supervisorDriverNotSetUp
                    : switch (trip.status) {
                        'PLANNED' => l10n.routesPlanned,
                        'ON_ROUTE' => l10n.routesOnRoute,
                        'AT_WAREHOUSE' || 'CHECKING' => l10n.rdAtWarehouse,
                        'APPROVED' => l10n.routesApproved,
                        'CANCELLED' => l10n.cancelled,
                        _ => trip.status,
                      },
                secondTagWarning: trip.driverNotUsingApp,
                button: l10n.supervisorCallDriver,
                tripId: trip.id,
                phone: trip.driverPhone,
              ),
              if (trip != live!.trips.last) const SizedBox(height: 8),
            ],
          ] else ...[
            _TripTile(
              title: l10n.supervisorAdajanMorning,
              progress: l10n.supervisorVikramProgress,
              firstTag: l10n.supervisorOwnVehicle,
              secondTag: l10n.supervisorDailyWeekly,
              secondTagWarning: false,
              button: l10n.supervisorCallDriver,
            ),
            const SizedBox(height: 8),
            _TripTile(
              title: l10n.supervisorPalGamMorning,
              progress: l10n.supervisorAmitProgress,
              firstTag: l10n.supervisorOwnVehicle,
              secondTag: l10n.supervisorDriverNotSetUp,
              secondTagWarning: true,
              button: l10n.supervisorCallDriver,
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('supervisor-see-trips-plan'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const TripsPlanScreen()),
            ),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              backgroundColor: DriverColors.primary500,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              l10n.supervisorSeeTripsPlan,
              style: DriverTextStyles.bold16.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _TripTile extends StatelessWidget {
  const _TripTile({
    required this.title,
    required this.progress,
    required this.firstTag,
    required this.secondTag,
    required this.secondTagWarning,
    required this.button,
    this.tripId,
    this.phone,
  });

  /// The live trip; null opens the design sample.
  final String? tripId;

  /// The driver's phone: Call driver opens the dialer with it.
  final String? phone;
  final String title;
  final String progress;
  final String firstTag;
  final String secondTag;
  final bool secondTagWarning;
  final String button;

  @override
  Widget build(BuildContext context) {
    // An on-route trip opens its Trip details.
    return Material(
      color: DriverColors.cool100,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: Key('supervisor-trip-$title'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => RouteDetailScreen(tripId: tripId),
          ),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const _IconTile(
                    asset: '$_assetRoot/trip.svg',
                    background: Colors.white,
                    size: 30,
                    iconSize: 20,
                    rounded: true,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      style: DriverTextStyles.semibold14.copyWith(
                        color: DriverColors.primary800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Call driver sits beside the name to keep the tile short.
                  Tooltip(
                    message: button,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(
                        side: BorderSide(color: DriverColors.primary500),
                      ),
                      child: InkWell(
                        key: Key('supervisor-call-driver-$title'),
                        customBorder: const CircleBorder(),
                        onTap: tripId == null
                            ? () {}
                            : () => ContactLauncher.call(context, phone),
                        child: Semantics(
                          button: true,
                          label: button,
                          child: const SizedBox(
                            width: 44,
                            height: 44,
                            child: Center(
                              child: _Svg(
                                '$_assetRoot/phone_green.svg',
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                progress,
                style: DriverTextStyles.regular12.copyWith(
                  color: DriverColors.neutral700,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _Tag(
                    label: firstTag,
                    icon: '$_assetRoot/own_vehicle.svg',
                    background: DriverColors.secondary100,
                    foreground: DriverColors.blue600,
                  ),
                  _Tag(
                    label: secondTag,
                    icon: secondTagWarning ? '$_assetRoot/phone_red.svg' : null,
                    background: secondTagWarning
                        ? DriverColors.red100
                        : DriverColors.slate50,
                    foreground: secondTagWarning
                        ? DriverColors.red600
                        : DriverColors.slate600,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(48),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            _Svg(icon!, size: 14),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DriverTextStyles.semibold12.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _PickupPointsCard extends StatelessWidget {
  const _PickupPointsCard({required this.l10n, this.live});

  final DriverLocalizations l10n;
  final SupervisorHomeLive? live;

  @override
  Widget build(BuildContext context) {
    final counts = live?.categories;
    if (counts != null) {
      final values = [
        (l10n.supervisorDaily, counts['DAILY'] ?? 0),
        (l10n.supervisorWeekly, counts['WEEKLY'] ?? 0),
        (l10n.supervisorBiWeekly, counts['BI_WEEKLY'] ?? 0),
        (l10n.supervisorMonthly, counts['MONTHLY'] ?? 0),
        (l10n.supervisorOnCall, counts['ON_CALL'] ?? 0),
      ];
      final top = values.fold<int>(0, (m, v) => v.$2 > m ? v.$2 : m);
      return _pickupCard(context, [
        for (final v in values) (v.$1, v.$2, top == 0 ? 0.0 : v.$2 / top),
      ]);
    }
    final rows = [
      (l10n.supervisorDaily, 42, 1.0),
      (l10n.supervisorWeekly, 18, 18 / 42),
      (l10n.supervisorBiWeekly, 6, 6 / 42),
      (l10n.supervisorMonthly, 4, 4 / 42),
      (l10n.supervisorOnCall, 9, 9 / 42),
    ];

    return _pickupCard(context, rows);
  }

  static const _categoryKeys = [
    'DAILY',
    'WEEKLY',
    'BI_WEEKLY',
    'MONTHLY',
    'ON_CALL',
  ];

  /// My pickup points: the whole list, or one category's.
  void _openPoints(BuildContext context, [String? category]) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              PickupSupervisorPickupPointsScreen(initialCategory: category),
        ),
      );

  Widget _pickupCard(BuildContext context, List<(String, int, double)> rows) {
    return GestureDetector(
      key: const Key('supervisor-pickup-points-card'),
      behavior: HitTestBehavior.opaque,
      onTap: () => _openPoints(context),
      child: _SurfaceCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const _IconTile(
                  asset: '$_assetRoot/pin.svg',
                  background: DriverColors.primary100,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.supervisorPickupPoints,
                        style: DriverTextStyles.semibold18.copyWith(
                          color: DriverColors.neutral950,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        live != null && live!.areas.isEmpty
                            ? l10n.livePickupPointsNoArea(
                                live!.categories.values.fold(
                                  0,
                                  (a, b) => a + b,
                                ),
                              )
                            : live != null
                            ? l10n.livePickupPointsByCategory(
                                live!.categories.values.fold(
                                  0,
                                  (a, b) => a + b,
                                ),
                                live!.areas,
                              )
                            : l10n.supervisorPickupPointsSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DriverTextStyles.medium12.copyWith(
                          color: DriverColors.neutral700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final (i, row) in rows.indexed) ...[
              GestureDetector(
                key: Key('supervisor-pickup-points-${_categoryKeys[i]}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _openPoints(context, _categoryKeys[i]),
                child: _ProgressRow(
                  label: row.$1,
                  value: row.$2,
                  fraction: row.$3,
                ),
              ),
              if (row != rows.last) const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.label,
    required this.value,
    required this.fraction,
  });

  final String label;
  final int value;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 76,
          child: Text(
            label,
            style: DriverTextStyles.medium14.copyWith(
              color: DriverColors.neutral900,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(48),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              color: DriverColors.primary500,
              backgroundColor: DriverColors.slate50,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 24,
          child: Text(
            '$value',
            textAlign: TextAlign.right,
            style: DriverTextStyles.semibold14.copyWith(
              color: DriverColors.neutral950,
            ),
          ),
        ),
      ],
    );
  }
}

typedef _OpenTab =
    void Function(String pageKey, Widget standalone, {int sourcesTab});

/// One count in "Needs your attention": icon, number and a short label,
/// stacked so four fit side by side.
class _CountTile extends StatelessWidget {
  const _CountTile({
    super.key,
    required this.label,
    required this.value,
    required this.asset,
    required this.background,
    required this.valueColor,
    this.onTap,
    this.oneLineLabel = false,
  });

  final String label;
  final String value;
  final String asset;
  final Color background;
  final Color valueColor;
  final VoidCallback? onTap;

  /// Five to a row: the label shrinks to one line instead of breaking a word.
  final bool oneLineLabel;

  @override
  Widget build(BuildContext context) {
    final labelStyle = DriverTextStyles.medium12.copyWith(
      color: DriverColors.neutral900,
      height: 1.2,
    );
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 88),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Svg(asset, size: 20),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: DriverTextStyles.bold20.copyWith(color: valueColor),
                ),
                if (oneLineLabel)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(label, maxLines: 1, style: labelStyle),
                  )
                else
                  Text(
                    label,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: labelStyle,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModuleData {
  const _ModuleData(
    this.keyName,
    this.label,
    this.icon,
    this.color,
    this.onTap, {
    this.badge,
  });

  final String keyName;
  final String label;
  final String icon;

  /// The module's colour: the icon is drawn in it, on a light tint of it.
  final Color color;
  final VoidCallback onTap;
  final int? badge;
}

/// The supervisor's main modules on Home, so the daily work is one tap
/// away instead of inside the drawer: four to a row, icon above the name.
class _ModuleGrid extends StatelessWidget {
  const _ModuleGrid({required this.l10n, required this.onOpenTab, this.live});

  final DriverLocalizations l10n;
  final SupervisorHomeLive? live;
  final _OpenTab onOpenTab;

  static const _drawerIcons = 'assets/icons/supervisor/drawer';

  @override
  Widget build(BuildContext context) {
    void push(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    final modules = [
      _ModuleData(
        'unassigned-sources',
        l10n.supervisorDrawerUnassignedSources,
        '$_drawerIcons/unassigned_sources.svg',
        DriverColors.secondary500,
        () => onOpenTab(
          'sources',
          const PickupSupervisorSourcesScreen(showBottomNavigation: false),
        ),
        badge: live?.unassignedSources ?? 5,
      ),
      _ModuleData(
        'extra-pickup',
        l10n.supervisorDrawerExtraPickupRequests,
        '$_drawerIcons/extra_pickup.svg',
        DriverColors.yellow700,
        () => onOpenTab(
          'sources',
          PickupSupervisorSourcesScreen(
            showBottomNavigation: false,
            selectedTab: ValueNotifier<int>(1),
          ),
          sourcesTab: 1,
        ),
      ),
      _ModuleData(
        'routes',
        l10n.supervisorDrawerRoutes,
        '$_drawerIcons/routes.svg',
        DriverColors.primary500,
        () => onOpenTab(
          'routes',
          const PickupSupervisorRoutesScreen(showBottomNavigation: false),
        ),
      ),
      _ModuleData(
        'trips-plan',
        l10n.tpTitle,
        '$_assetRoot/trip.svg',
        DriverColors.slate600,
        () => push(const TripsPlanScreen()),
      ),
      _ModuleData(
        'drivers-labour',
        l10n.supervisorDrawerDriversLabour,
        '$_drawerIcons/drivers_labour.svg',
        DriverColors.purple600,
        () => push(const DriverLabourDirectoryScreen()),
      ),
      _ModuleData(
        'cash-payments',
        l10n.supervisorDrawerCashPayments,
        '$_drawerIcons/cash_payments.svg',
        DriverColors.orange,
        () => push(const CashPaymentsScreen()),
      ),
      _ModuleData(
        'pickup-points',
        l10n.supervisorPickupPoints,
        '$_assetRoot/pin.svg',
        DriverColors.pink600,
        () => push(const PickupSupervisorPickupPointsScreen()),
      ),
      _ModuleData(
        'ask-head',
        l10n.supervisorAskCollectionHead,
        '$_assetRoot/ask_head.svg',
        DriverColors.red600,
        () => push(const AskCollectionHeadScreen()),
      ),
    ];

    return _SurfaceCard(
      key: const Key('supervisor-module-grid'),
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.supervisorQuickActions,
              style: DriverTextStyles.semibold16.copyWith(
                color: DriverColors.neutral950,
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Four to a row on a phone; on a tablet's full width, eight.
          LayoutBuilder(
            builder: (context, constraints) {
              final perRow = constraints.maxWidth >= 700 ? 8 : 4;
              return Column(
                children: [
                  for (var i = 0; i < modules.length; i += perRow)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var j = i; j < i + perRow; j++)
                          Expanded(
                            child: j < modules.length
                                ? _ModuleTile(data: modules[j])
                                : const SizedBox.shrink(),
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({required this.data});

  final _ModuleData data;

  @override
  Widget build(BuildContext context) {
    final badge = data.badge;
    return Semantics(
      button: true,
      label: data.label,
      excludeSemantics: true,
      child: InkWell(
        key: Key('supervisor-module-${data.keyName}'),
        borderRadius: BorderRadius.circular(12),
        onTap: data.onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 6, 2, 8),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: data.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: _Svg(data.icon, size: 24, color: data.color),
                  ),
                  if (badge != null && badge > 0)
                    Positioned(
                      right: -6,
                      top: -6,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 20),
                        height: 20,
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: DriverColors.yellow600,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(
                          badge > 99 ? '99+' : '$badge',
                          style: DriverTextStyles.semibold12.copyWith(
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                data.label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: DriverTextStyles.medium12.copyWith(
                  color: DriverColors.neutral900,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardHeading extends StatelessWidget {
  const _CardHeading({required this.icon, required this.title});

  final String icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _IconTile(
          asset: icon,
          background: DriverColors.primary100,
          size: 32,
          iconSize: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: DriverTextStyles.semibold16.copyWith(
              color: DriverColors.neutral950,
            ),
          ),
        ),
      ],
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    required this.asset,
    required this.background,
    this.size = 40,
    this.iconSize = 24,
    this.rounded = false,
  });

  final String asset;
  final Color background;
  final double size;
  final double iconSize;
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(rounded ? size / 2 : 8),
      ),
      child: _Svg(asset, size: iconSize),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({super.key, required this.child, required this.padding});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _cardShadow,
      ),
      child: child,
    );
  }
}

class _Svg extends StatelessWidget {
  const _Svg(this.asset, {required this.size, this.color});

  final String asset;
  final double size;

  /// Draws the whole icon in this colour when given.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.asset(
        asset,
        package: _assetPackage,
        colorFilter: color == null
            ? null
            : ColorFilter.mode(color!, BlendMode.srcIn),
      ),
    );
  }
}
