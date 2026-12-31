import 'package:eerl_app/core/constants/shared_icons.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:pickup_supervisor/core/layout/driver_layout.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/widgets/module_status_accent.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/utils/contact_launcher.dart';
import 'package:pickup_supervisor/core/utils/driver_connectivity.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart';
import 'package:pickup_supervisor/features/driver/model/driver_bottom_nav_item.dart';
import 'package:pickup_supervisor/features/driver/model/driver_pickup_stop.dart';
import 'package:pickup_supervisor/features/driver/view/driver_dashboard_shell.dart';
import 'package:pickup_supervisor/features/profile/view/driver_profile_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_raise_issue_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_stop_detail_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_stops_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_trip_summary_screen.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_dashboard_widgets.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/role_switcher/widgets/active_role_switch_card.dart';
import 'package:eerl_app/shared/widgets/app_online_status_card.dart';

const _assetRoot = 'assets/icons/driver/home_v2';
const _assetPackage = 'pickup_supervisor';

/// Home states. [notStarted] is the app start, before Start trip; Start
/// trip moves it to [morning] (the trip shows On the way).
enum DriverHomeViewMode { notStarted, morning, laterInDay, noTrip }

/// First screen for users whose authenticated role is `DRIVER`.
class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({
    super.key,
    this.viewMode = DriverHomeViewMode.notStarted,
    this.onLogout,
  });

  final DriverHomeViewMode viewMode;

  /// Signs the user out and leaves the driver module (host-provided).
  final Future<void> Function(BuildContext context)? onLogout;

  @override
  Widget build(BuildContext context) {
    return DriverLocalizationScope(
      child: _LocalizedDriverHome(viewMode: viewMode, onLogout: onLogout),
    );
  }
}

class _LocalizedDriverHome extends StatelessWidget {
  const _LocalizedDriverHome({required this.viewMode, this.onLogout});

  final DriverHomeViewMode viewMode;
  final Future<void> Function(BuildContext context)? onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return DriverDashboardShell(
      items: [
        DriverBottomNavItem(
          title: l10n.homeTab,
          selectedIcon: Icons.home_rounded,
          unselectedIcon: Icons.home_outlined,
          page: _DriverHomePage(viewMode: viewMode, onLogout: onLogout),
          pageKey: 'driver-home',
          roles: const {DriverRole.driver},
          permission: 'driver.home.view',
        ),
      ],
    );
  }
}

class _DriverHomePage extends StatefulWidget {
  const _DriverHomePage({required this.viewMode, this.onLogout});

  final DriverHomeViewMode viewMode;
  final Future<void> Function(BuildContext context)? onLogout;

  @override
  State<_DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends State<_DriverHomePage> {
  late bool _showSummary;
  late DriverHomeViewMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = widget.viewMode;
    _showSummary = _mode != DriverHomeViewMode.laterInDay;
  }

  @override
  void didUpdateWidget(covariant _DriverHomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewMode != widget.viewMode) {
      _mode = widget.viewMode;
      _showSummary = _mode != DriverHomeViewMode.laterInDay;
    }
  }

  /// Static: the real app sends the time and GPS (queued offline); here the
  /// trip just switches to On the way.
  void _startTrip() => setState(() => _mode = DriverHomeViewMode.morning);

  /// Start trip: today's Planned trip, queued (outbound doc, Driver writes).
  Future<void> _startLiveTrip(OutboundLiveSession session, String tripId) =>
      session.change(() => session.writes.startTrip(tripId: tripId));

  @override
  Widget build(BuildContext context) {
    return OutboundLiveBuilder<DriverHomeLive>(
      load: DriverHomeLive.load,
      fallback: _page(context, null, null),
      zero: (context) => _page(context, DriverHomeLive.empty, null),
      builder: (context, live, session) => _page(context, live, session),
    );
  }

  Widget _page(
    BuildContext context,
    DriverHomeLive? live,
    OutboundLiveSession? session,
  ) {
    final topInset = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: DriverColors.background,
        child: Stack(
          children: [
            const Positioned.fill(child: _PageBackground()),
            LayoutBuilder(
              builder: (context, constraints) {
                final pageWidth = DriverLayout.pageWidth(constraints.maxWidth);
                // The page scrolls at the screen's full width, so the header's
                // green reaches both edges on an iPad; the content sits in
                // the centred page width.
                final side = (constraints.maxWidth - pageWidth) / 2;
                return Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                    child: CustomScrollView(
                      key: const Key('driver-home-scroll'),
                      slivers: [
                        SliverToBoxAdapter(
                          child: _DashboardHeader(
                            topInset: topInset,
                            side: side,
                            viewMode: _mode,
                            live: live,
                            session: session,
                            onLogout: widget.onLogout,
                            showSummary: _showSummary,
                            onToggleSummary: () =>
                                setState(() => _showSummary = !_showSummary),
                          ),
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 16)),
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            20 + side,
                            0,
                            20 + side,
                            math.max(MediaQuery.paddingOf(context).bottom, 20),
                          ),
                          sliver: SliverList.list(
                            children: [
                              _TripsSection(
                                viewMode: _mode,
                                onStartTrip: _startTrip,
                                live: live,
                                onStartLiveTrip: session == null
                                    ? null
                                    : (id) => _startLiveTrip(session, id),
                              ),
                              const SizedBox(height: 20),
                              DriverSectionTitle(
                                title: DriverLocalizations.of(
                                  context,
                                ).quickAction,
                              ),
                              const SizedBox(height: 10),
                              _IssueCard(tripId: live?.current?.id),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            // The header scrolls away: the status bar keeps its green so the
            // cards do not run under the clock.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: topInset,
              child: const ColoredBox(color: Color(0xFFC8F2D0)),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageBackground extends StatelessWidget {
  const _PageBackground();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Spacer(),
        Container(
          height: 140,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00FAFAF8), Color(0xFFD2F1D8)],
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.topInset,
    this.side = 0,
    required this.viewMode,
    required this.showSummary,
    required this.onToggleSummary,
    this.onLogout,
    this.live,
    this.session,
  });

  final double topInset;

  /// Space left of and right of the page on a wide screen.
  final double side;
  final DriverHomeViewMode viewMode;
  final DriverHomeLive? live;
  final OutboundLiveSession? session;
  final Future<void> Function(BuildContext context)? onLogout;
  final bool showSummary;
  final VoidCallback onToggleSummary;

  /// Where the summary counts lead: the stops of the trip under way (or the
  /// next one not handed over yet). The design preview opens its sample
  /// trip; no trip today, nothing to open.
  VoidCallback? _summaryStops(BuildContext context) {
    final day = live;
    if (day == null) {
      return viewMode == DriverHomeViewMode.noTrip
          ? null
          : () => _openStops(context);
    }
    if (day.trips.isEmpty) return null;
    final trip =
        day.trips.where((t) => t.started && !t.handedOver).firstOrNull ??
        day.trips.where((t) => !t.handedOver).firstOrNull ??
        day.trips.first;
    return () => _openStops(context, tripId: trip.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(20 + side, topInset + 16, 20 + side, 16),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFC8F2D0), Color(0xFFE3F7E7), Color(0xFFFAFAF8)],
          stops: [0, 0.48, 1],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.welcomeBack,
                      key: const Key('driver-home-title'),
                      style: DriverTextStyles.semibold20.copyWith(
                        color: DriverColors.primary950,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      live != null
                          ? _liveDateLine(context, live!)
                          : viewMode == DriverHomeViewMode.notStarted
                          ? l10n.dhDateAdajan
                          : l10n.homeDateAndZone,
                      style: DriverTextStyles.medium12.copyWith(
                        color: DriverColors.neutral600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _ProfileButton(
                onLogout: onLogout,
                outline: viewMode == DriverHomeViewMode.notStarted,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // The role card sits right under the header on every role's home.
          const ActiveRoleSwitchCard(
            role: DashboardUserRole.driver,
            bottomSpacing: 10,
          ),
          _HomePair(
            gap: 10,
            first: _PickupSupervisorCard(
              name: live == null
                  ? null
                  : (live!.supervisorName ?? l10n.liveNoSupervisor),
              phone: live?.supervisorPhone,
            ),
            second: _OnlineCard(
              synced: live != null
                  ? live!.unsent == 0
                  : viewMode == DriverHomeViewMode.notStarted,
              pending: live?.unsent ?? 3,
              // The design preview has no session: its button does nothing,
              // but shows where Sync Now sits while changes wait.
              onSync: session == null
                  ? () async {}
                  : () => session!.syncNow(waitForRefresh: false),
              checkNetwork: live != null,
            ),
          ),
          const SizedBox(height: 20),
          _SummarySection(
            live: live,
            viewMode: viewMode,
            expanded: showSummary,
            onToggle: onToggleSummary,
            onOpenStops: _summaryStops(context),
          ),
        ],
      ),
    );
  }
}

/// Top-right profile avatar; opens the driver profile screen.
class _ProfileButton extends StatelessWidget {
  const _ProfileButton({this.onLogout, this.outline = false});

  final Future<void> Function(BuildContext context)? onLogout;

  /// Person icon on a light green circle instead of the photo.
  final bool outline;

  @override
  Widget build(BuildContext context) => InkWell(
    key: const Key('driver-home-profile-button'),
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DriverProfileScreen(onLogout: onLogout),
      ),
    ),
    customBorder: const CircleBorder(),
    child: outline
        ? Container(
            width: 45,
            height: 45,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: DriverColors.primary50,
              shape: BoxShape.circle,
            ),
            child: const _ExactSvg(
              asset: '$_assetRoot/profile_outline.svg',
              size: 24,
            ),
          )
        : Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: DriverColors.neutral50, width: 2),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/driver/profile/ramesh_kumar.png',
                package: _assetPackage,
                fit: BoxFit.cover,
              ),
            ),
          ),
  );
}

class _PickupSupervisorCard extends StatelessWidget {
  const _PickupSupervisorCard({this.name, this.phone});

  /// `me.supervisor.name`; null shows the design sample.
  final String? name;

  /// `me.supervisor.phone`: Call opens the dialer, Message the SMS app.
  final String? phone;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    // One row: who the supervisor is, with Call and Message beside them.
    return DriverSurfaceCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      child: Row(
        children: [
          const _IconTile(
            asset: '$_assetRoot/supervisor_user.svg',
            background: DriverColors.primary50,
            size: 36,
            iconSize: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name ?? l10n.supervisorName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DriverTextStyles.semibold16.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.yourPickupSupervisor,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DriverTextStyles.medium12.copyWith(
                    color: DriverColors.neutral700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _ContactButton(
            key: const Key('driver-supervisor-call'),
            label: l10n.call,
            icon: '$_assetRoot/phone_white.svg',
            filled: true,
            onPressed: () => ContactLauncher.call(context, phone),
          ),
          const SizedBox(width: 8),
          _ContactButton(
            key: const Key('driver-supervisor-message'),
            label: l10n.message,
            icon: '$_assetRoot/message_green.svg',
            onPressed: () => ContactLauncher.message(context, phone),
          ),
        ],
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  const _ContactButton({
    super.key,
    required this.label,
    required this.icon,
    this.filled = false,
    this.onPressed,
  });

  final String label;
  final String icon;
  final bool filled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    // A round 44 px button; the name is read out and shown on long press.
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: filled ? DriverColors.primary500 : DriverColors.surface,
          shape: const CircleBorder(
            side: BorderSide(color: DriverColors.primary500),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed ?? () {},
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(child: _ExactSvg(asset: icon, size: 20)),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnlineCard extends StatefulWidget {
  const _OnlineCard({
    this.synced = false,
    this.pending = 3,
    this.onSync,
    this.checkNetwork = false,
  });

  /// "Everything is synced" instead of the pending count.
  final bool synced;

  /// Changes not sent yet (the outbox).
  final int pending;
  final Future<void> Function()? onSync;

  /// Live: follow the phone's network; the design always shows online.
  final bool checkNetwork;

  @override
  State<_OnlineCard> createState() => _OnlineCardState();
}

class _OnlineCardState extends State<_OnlineCard> {
  bool _online = true;
  StreamSubscription<void>? _changes;

  @override
  void initState() {
    super.initState();
    if (widget.checkNetwork) {
      _check();
      _changes = DriverConnectivity.listen(_check);
    }
  }

  @override
  void dispose() {
    _changes?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    final online = await DriverConnectivity.check();
    if (mounted && online != _online) setState(() => _online = online);
  }

  @override
  Widget build(BuildContext context) {
    // The online card every role shares: the same words, and Sync Now only
    // while the outbox has entries.
    return AppOnlineStatusCard(
      key: Key(_online ? 'driver-online-card' : 'driver-offline-card'),
      isOffline: widget.checkNetwork ? !_online : null,
      pendingCount: widget.synced ? 0 : widget.pending,
      onSyncNow: widget.onSync,
      syncKey: const Key('driver-sync-now'),
    );
  }
}

class _SummarySection extends StatelessWidget {
  const _SummarySection({
    this.live,
    required this.viewMode,
    required this.expanded,
    required this.onToggle,
    this.onOpenStops,
  });

  final DriverHomeLive? live;
  final DriverHomeViewMode viewMode;
  final bool expanded;
  final VoidCallback onToggle;

  /// Every count opens today's trip stops, where each stop shows as
  /// collected, still to collect, 0 kg or cancelled. Null: no trip today.
  final VoidCallback? onOpenStops;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final noTrip = viewMode == DriverHomeViewMode.noTrip;
    final notStarted = viewMode == DriverHomeViewMode.notStarted;
    final day = live;
    String two(int n) => n.toString().padLeft(2, '0');
    // Same order everywhere, as on the trip cards: Collected, Pending,
    // 0 kg, Cancelled.
    final metrics = day != null
        ? [
            _SummaryMetricData(
              '$_assetRoot/check.svg',
              l10n.collected,
              two(day.collected),
              DriverColors.primary50,
              DriverColors.primary500,
            ),
            _SummaryMetricData(
              '$_assetRoot/pending_clock.svg',
              l10n.pendingStatus,
              two(day.pending),
              AppStatusColors.pendingSoft,
              AppStatusColors.pendingText,
            ),
            _SummaryMetricData(
              '$_assetRoot/scale.svg',
              l10n.zeroKg,
              two(day.zeroKg),
              DriverColors.cool300,
              DriverColors.neutral800,
            ),
            _SummaryMetricData(
              '$_assetRoot/cancelled.svg',
              l10n.cancelled,
              two(day.cancelled),
              DriverColors.purple50,
              DriverColors.purple600,
            ),
          ]
        : noTrip
        ? [
            _SummaryMetricData(
              '$_assetRoot/check.svg',
              l10n.collected,
              '00',
              DriverColors.primary50,
              DriverColors.primary500,
            ),
            _SummaryMetricData(
              '$_assetRoot/pending_clock.svg',
              l10n.pendingStatus,
              '00',
              AppStatusColors.pendingSoft,
              AppStatusColors.pendingText,
            ),
            _SummaryMetricData(
              '$_assetRoot/scale.svg',
              l10n.zeroKg,
              '00',
              DriverColors.cool300,
              DriverColors.neutral800,
            ),
            _SummaryMetricData(
              '$_assetRoot/cancelled.svg',
              l10n.cancelled,
              '00',
              DriverColors.purple50,
              DriverColors.purple600,
            ),
          ]
        : [
            _SummaryMetricData(
              '$_assetRoot/check.svg',
              l10n.collected,
              notStarted ? '00' : '03',
              DriverColors.primary50,
              DriverColors.primary500,
            ),
            _SummaryMetricData(
              '$_assetRoot/pending_clock.svg',
              l10n.pendingStatus,
              notStarted ? '13' : '08',
              AppStatusColors.pendingSoft,
              AppStatusColors.pendingText,
            ),
            _SummaryMetricData(
              '$_assetRoot/scale.svg',
              l10n.zeroKg,
              notStarted ? '00' : '01',
              DriverColors.cool300,
              DriverColors.neutral800,
            ),
            _SummaryMetricData(
              '$_assetRoot/cancelled.svg',
              l10n.cancelled,
              notStarted ? '00' : '01',
              DriverColors.purple50,
              DriverColors.purple600,
            ),
          ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DriverSectionTitle(
          title: l10n.todaysSummary,
          trailing: IconButton(
            key: const Key('driver-summary-toggle'),
            onPressed: onToggle,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 28, height: 28),
            tooltip: expanded ? l10n.liveHideSummary : l10n.liveShowSummary,
            // Open eye while the summary shows; closed eye once hidden.
            icon: _ExactSvg(
              key: Key(
                expanded
                    ? 'driver-summary-eye-open'
                    : 'driver-summary-eye-closed',
              ),
              asset: expanded
                  ? SharedIcons.summaryEye
                  : 'assets/icons/supervisor/home/summary_collapsed.svg',
              size: 28,
            ),
          ),
        ),
        if (expanded) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: DriverColors.primary50,
              border: Border.all(color: DriverColors.summaryBorder),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const _IconTile(
                  asset: '$_assetRoot/package.svg',
                  background: DriverColors.surface,
                  size: 36,
                  iconSize: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.collectedToday,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DriverTextStyles.medium14.copyWith(
                          color: DriverColors.neutral900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        day != null
                            ? l10n.liveKgSoFar(formatKg(day.collectedKg))
                            : noTrip
                            ? l10n.collectedWeightZero
                            : notStarted
                            ? l10n.dhZeroSoFar
                            : l10n.collectedWeight420,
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
          // The four counts in one row, so the day is seen at a glance.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, metric) in metrics.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _SummaryMetric(
                    key: Key('driver-summary-${metric.asset.split('/').last}'),
                    data: metric,
                    onTap: onOpenStops,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _SummaryMetricData {
  const _SummaryMetricData(
    this.asset,
    this.label,
    this.value,
    this.iconBackground,
    this.valueColor,
  );
  final String asset;
  final String label;
  final String value;
  final Color iconBackground;
  final Color valueColor;
}

/// One count of the day: icon, number and a one-line label, four to a row.
class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({super.key, required this.data, this.onTap});
  final _SummaryMetricData data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = DriverSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      child: Column(
        children: [
          _IconTile(
            asset: data.asset,
            background: data.iconBackground,
            size: 32,
            iconSize: 18,
          ),
          const SizedBox(height: 4),
          Text(
            data.value,
            style: DriverTextStyles.bold20.copyWith(color: data.valueColor),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              data.label,
              maxLines: 1,
              style: DriverTextStyles.medium12.copyWith(
                color: DriverColors.neutral900,
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: card,
      ),
    );
  }
}

class _TripsSection extends StatelessWidget {
  const _TripsSection({
    required this.viewMode,
    this.onStartTrip,
    this.live,
    this.onStartLiveTrip,
  });
  final DriverHomeViewMode viewMode;
  final VoidCallback? onStartTrip;
  final DriverHomeLive? live;
  final Future<void> Function(String tripId)? onStartLiveTrip;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final day = live;
    if (day != null) return _buildLive(context, day);
    if (viewMode == DriverHomeViewMode.noTrip) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DriverSectionTitle(title: l10n.todaysTrips),
          const SizedBox(height: 16),
          const _NoTripCard(),
        ],
      );
    }
    if (viewMode == DriverHomeViewMode.notStarted) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DriverSectionTitle(title: l10n.todaysTripsCount(2)),
          const SizedBox(height: 16),
          _ExpandedTripCard(
            data: _TripData(
              title: l10n.tripMorning,
              time: l10n.dhMorningTripTime(7),
              crew: l10n.dhVehicleCrew,
              drop: l10n.dhDropAdajan,
              collected: 0,
              pending: 7,
              zeroKg: 0,
              cancelled: 0,
              collectedWeight: l10n.collectedWeightZero,
              completedStops: 0,
              totalStops: 7,
              started: false,
            ),
            onStartTrip: onStartTrip,
          ),
          const SizedBox(height: 16),
          _SubsectionTitle(l10n.laterToday),
          const SizedBox(height: 12),
          const _CollapsedTripCard(later: false),
        ],
      );
    }
    final later = viewMode == DriverHomeViewMode.laterInDay;
    final trip = _TripData(
      title: later ? l10n.tripAfternoon : l10n.tripMorning,
      time: later ? l10n.afternoonTripTime : l10n.morningTripTime,
      crew: l10n.vehicleCrew,
      drop: later ? l10n.dropSachin : l10n.dropMagdalla,
      collected: later ? 2 : 3,
      pending: later ? 4 : 2,
      zeroKg: later ? 0 : 1,
      cancelled: later ? 0 : 1,
      collectedWeight: later ? l10n.weight180Kg : l10n.weight420Kg,
      completedStops: later ? 2 : 5,
      totalStops: later ? 6 : 7,
    );
    final nextStop = later
        ? _StopData(
            l10n.royalResidency,
            l10n.mixedMaterial,
            3,
            6,
            l10n.ghodDodRoadSurat,
            l10n.pickupSchedule3to330,
            l10n.priyaSecretary,
            DriverPickupType.mixed,
          )
        : _StopData(
            l10n.abcTextileMills,
            l10n.sortedMaterial,
            6,
            7,
            l10n.industrialAreaSurat,
            l10n.pickupSchedule,
            l10n.rakeshStoreManager,
            DriverPickupType.sorted,
          );
    final afterStop = later
        ? _StopData(
            l10n.shantiNagar,
            l10n.mixedMaterial,
            4,
            6,
            l10n.citylightRoadSurat,
            l10n.pickupSchedule330to4,
            l10n.meenaSecretary,
            DriverPickupType.mixed,
            lockedAfterStop: 3,
          )
        : _StopData(
            l10n.shreeSaiDairy,
            l10n.mixedMaterial,
            7,
            7,
            l10n.lpSavaniRoadSurat,
            l10n.pickupSchedule9to11,
            l10n.maheshOwner,
            DriverPickupType.mixed,
            lockedAfterStop: 6,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DriverSectionTitle(title: l10n.todaysTripsCount(2)),
        const SizedBox(height: 16),
        _HomePair(
          gap: 16,
          first: _ExpandedTripCard(data: trip),
          second: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SubsectionTitle(l10n.nextStopOnTrip(later ? 2 : 1)),
              const SizedBox(height: 12),
              _StopCard(data: nextStop, isNext: true),
              const SizedBox(height: 16),
              _SubsectionTitle(l10n.afterThat(later ? 3 : 1)),
              const SizedBox(height: 12),
              _StopCard(data: afterStop),
            ],
          ),
          wideTopAligned: true,
        ),
        const SizedBox(height: 16),
        _SubsectionTitle(later ? l10n.earlierToday : l10n.laterToday),
        const SizedBox(height: 12),
        _CollapsedTripCard(later: later),
      ],
    );
  }
}

extension on _TripsSection {
  /// Home from SQLite: today's trips, the current one in full with its next
  /// stop and the one after; the others as one line (outbound doc, Driver
  /// screens · Home).
  Widget _buildLive(BuildContext context, DriverHomeLive day) {
    final l10n = DriverLocalizations.of(context);
    if (day.trips.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DriverSectionTitle(title: l10n.todaysTrips),
          const SizedBox(height: 16),
          // Live: the supervisor's own name, never the design's.
          _NoTripCard(
            message: day.supervisorName == null || day.supervisorName == '—'
                ? l10n.liveNoTripMessage
                : l10n.liveNoTripMessageFrom(day.supervisorName!),
          ),
        ],
      );
    }
    final current = day.current;
    final index = current == null ? -1 : day.trips.indexOf(current);
    final earlier = index < 0 ? day.trips : day.trips.sublist(0, index);
    final later = index < 0
        ? const <DriverTripLive>[]
        : day.trips.sublist(index + 1);
    final next = day.nextStop;
    final after = day.afterStop;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DriverSectionTitle(title: l10n.todaysTripsCount(day.trips.length)),
        const SizedBox(height: 16),
        if (current != null)
          _HomePair(
            gap: 16,
            wideTopAligned: true,
            first: _ExpandedTripCard(
              data: _liveTripData(l10n, current, index + 1),
              tripId: current.id,
              onStartTrip: current.started || onStartLiveTrip == null
                  ? null
                  : () => onStartLiveTrip!(current.id),
            ),
            second: next == null && after == null
                ? null
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (next != null) ...[
                        _SubsectionTitle(l10n.nextStopOnTrip(index + 1)),
                        const SizedBox(height: 12),
                        _StopCard(
                          data: _liveStopData(l10n, next),
                          isNext: true,
                        ),
                      ],
                      if (next != null && after != null)
                        const SizedBox(height: 16),
                      if (after != null) ...[
                        _SubsectionTitle(l10n.afterThat(day.afterCount)),
                        const SizedBox(height: 12),
                        _StopCard(
                          data: _liveStopData(
                            l10n,
                            after,
                            lockedAfter: next?.stopOrder,
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        if (later.isNotEmpty) ...[
          const SizedBox(height: 16),
          _SubsectionTitle(l10n.laterToday),
          for (final trip in later) ...[
            const SizedBox(height: 12),
            _CollapsedTripCard(
              later: false,
              live: trip,
              index: day.trips.indexOf(trip) + 1,
            ),
          ],
        ],
        if (earlier.isNotEmpty) ...[
          const SizedBox(height: 16),
          _SubsectionTitle(l10n.earlierToday),
          for (final trip in earlier) ...[
            const SizedBox(height: 12),
            _CollapsedTripCard(
              later: true,
              live: trip,
              index: day.trips.indexOf(trip) + 1,
            ),
          ],
        ],
      ],
    );
  }
}

_TripData _liveTripData(
  DriverLocalizations l10n,
  DriverTripLive trip,
  int index,
) => _TripData(
  title: l10n.liveTripTitle(index, trip.shiftName),
  time: l10n.liveTripTime(
    formatClock(trip.shiftStart),
    formatClock(trip.shiftEnd),
    trip.stops,
  ),
  crew: trip.crew,
  drop: l10n.liveDropAt(trip.warehouseName),
  collected: trip.collected,
  pending: trip.pending,
  zeroKg: trip.zeroKg,
  cancelled: trip.cancelled,
  collectedWeight: l10n.liveKg(formatKg(trip.collectedKg)),
  completedStops: trip.done,
  totalStops: trip.stops,
  started: trip.started,
);

_StopData _liveStopData(
  DriverLocalizations l10n,
  DriverStopLive stop, {
  int? lockedAfter,
}) => _StopData(
  stop.sourceName,
  stop.pickupType == DriverPickupType.sorted
      ? l10n.sortedMaterial
      : l10n.mixedMaterial,
  stop.stopOrder,
  stop.totalStops,
  stop.address,
  stop.window ?? l10n.liveAnyTime,
  stop.contact,
  stop.pickupType,
  lockedAfterStop: lockedAfter,
  stopId: stop.id,
  tripId: stop.tripId,
  phone: stop.contactPhone,
);

String _liveDateLine(BuildContext context, DriverHomeLive live) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final day = DateTime.tryParse(live.today) ?? DateTime.now();
  String date;
  try {
    date = DateFormat('EEE, d MMM', locale).format(day);
  } on Object {
    date = DateFormat('EEE, d MMM').format(day);
  }
  final place = live.warehouseName;
  return place == null || place.isEmpty
      ? date
      : DriverLocalizations.of(context).liveDateAndPlace(date, place);
}

class _SubsectionTitle extends StatelessWidget {
  const _SubsectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: DriverTextStyles.semibold16.copyWith(color: DriverColors.neutral950),
  );
}

class _TripData {
  const _TripData({
    required this.title,
    required this.time,
    required this.drop,
    required this.collected,
    required this.pending,
    required this.zeroKg,
    required this.cancelled,
    required this.collectedWeight,
    required this.completedStops,
    required this.totalStops,
    required this.crew,
    this.started = true,
  });
  final String title;
  final String time;
  final String crew;

  /// False before Start trip: "Not started" and the Start trip button.
  final bool started;
  final String drop;
  final int collected;
  final int pending;
  final int zeroKg;
  final int cancelled;
  final String collectedWeight;
  final int completedStops;
  final int totalStops;
}

class _ExpandedTripCard extends StatelessWidget {
  const _ExpandedTripCard({required this.data, this.onStartTrip, this.tripId});
  final _TripData data;
  final VoidCallback? onStartTrip;

  /// The live trip; null in the design preview.
  final String? tripId;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return DriverSurfaceCard(
      // On the way blue, not started grey: as its badge.
      accent: data.started ? DriverColors.blue600 : DriverColors.slate600,
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _IconTile(
                asset: '$_assetRoot/trip.svg',
                background: DriverColors.secondary100,
                iconSize: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title,
                      style: DriverTextStyles.semibold16.copyWith(
                        color: DriverColors.neutral950,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.time,
                      style: DriverTextStyles.medium12.copyWith(
                        color: DriverColors.neutral700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              data.started
                  ? _TripBadge(label: l10n.onTheWay, active: true)
                  : _TripBadge(label: l10n.dhNotStarted, idle: true),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: DriverColors.tripDetails,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                _TripInfoRow(
                  asset: '$_assetRoot/vehicle.svg',
                  value: data.crew,
                ),
                const SizedBox(height: 8),
                _TripInfoRow(
                  asset: '$_assetRoot/warehouse.svg',
                  value: data.drop,
                  semibold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _TripCount(
                  data.collected,
                  l10n.collected,
                  DriverColors.primary50,
                  DriverColors.primary500,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _TripCount(
                  data.pending,
                  l10n.pendingStatus,
                  AppStatusColors.pendingSoft,
                  AppStatusColors.pendingText,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _TripCount(
                  data.zeroKg,
                  l10n.zeroKg,
                  DriverColors.cool300,
                  DriverColors.neutral800,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _TripCount(
                  data.cancelled,
                  l10n.cancelled,
                  DriverColors.purple50,
                  DriverColors.purple600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ValueRow(
            l10n.collectedOnTrip,
            data.collectedWeight,
            boldValue: true,
          ),
          const SizedBox(height: 12),
          if (!data.started) ...[
            SizedBox(
              width: double.infinity,
              height: 44,
              child: FilledButton.icon(
                key: const Key('driver-start-trip'),
                onPressed: onStartTrip ?? () {},
                icon: const _ExactSvg(
                  asset: '$_assetRoot/play_white.svg',
                  size: 20,
                ),
                label: Text(l10n.dhStartTrip),
                style: FilledButton.styleFrom(
                  backgroundColor: DriverColors.primary500,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: DriverTextStyles.bold16,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.dhStartTripHint,
              style: DriverTextStyles.medium12.copyWith(
                color: DriverColors.slate600,
              ),
            ),
            const SizedBox(height: 12),
          ],
          // Every stop recorded: the way to the warehouse hand-over (the
          // success popup is not the only one).
          if (tripId != null &&
              data.started &&
              data.completedStops == data.totalStops) ...[
            SizedBox(
              width: double.infinity,
              height: 44,
              child: FilledButton(
                key: const Key('driver-home-trip-summary'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DriverTripSummaryScreen(tripId: tripId),
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: DriverColors.primary500,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: DriverTextStyles.bold16,
                ),
                child: Text(l10n.viewTripSummary),
              ),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: () => _openStops(context, tripId: tripId),
              style: OutlinedButton.styleFrom(
                foregroundColor: DriverColors.primary500,
                side: const BorderSide(color: DriverColors.primary500),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: DriverTextStyles.bold16,
              ),
              child: Text(l10n.seeAllStops(data.totalStops)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow(this.label, this.value, {this.boldValue = false});
  final String label;
  final String value;
  final bool boldValue;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: DriverTextStyles.medium14.copyWith(
            color: DriverColors.neutral700,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Text(
        value,
        style:
            (boldValue ? DriverTextStyles.bold16 : DriverTextStyles.semibold14)
                .copyWith(color: DriverColors.neutral950),
      ),
    ],
  );
}

class _TripCount extends StatelessWidget {
  const _TripCount(this.value, this.label, this.background, this.color);
  final int value;
  final String label;
  final Color background;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      children: [
        Text('$value', style: DriverTextStyles.bold16.copyWith(color: color)),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: DriverTextStyles.medium12.copyWith(
            color: DriverColors.neutral700,
          ),
        ),
      ],
    ),
  );
}

class _TripInfoRow extends StatelessWidget {
  const _TripInfoRow({
    required this.asset,
    required this.value,
    this.semibold = false,
  });
  final String asset;
  final String value;
  final bool semibold;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      _ExactSvg(asset: asset, size: 18),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style:
              (semibold
                      ? DriverTextStyles.semibold14
                      : DriverTextStyles.medium14)
                  .copyWith(color: DriverColors.neutral900),
        ),
      ),
    ],
  );
}

class _StopData {
  const _StopData(
    this.name,
    this.material,
    this.current,
    this.total,
    this.location,
    this.schedule,
    this.contact,
    this.pickupType, {
    this.lockedAfterStop,
    this.stopId,
    this.tripId,
    this.phone,
  });
  final String? stopId;
  final String? tripId;

  /// The person at the pickup point; Call opens the dialer with it.
  final String? phone;
  final String name;
  final String material;
  final int current;
  final int total;
  final String location;
  final String schedule;
  final String contact;
  final DriverPickupType pickupType;
  final int? lockedAfterStop;
}

class _StopCard extends StatelessWidget {
  const _StopCard({required this.data, this.isNext = false});
  final _StopData data;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final locked = data.lockedAfterStop != null;
    // A stop still to collect: amber strip (Pending); the next stop keeps
    // its green outline, the later ones a light amber fill.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isNext ? DriverColors.surface : AppStatusColors.pendingSurface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: DriverColors.shadow,
            offset: Offset(0, 2),
            blurRadius: 5,
          ),
        ],
      ),
      child: ModuleStatusAccent(
        color: AppStatusColors.pending,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.stopCardTitle(data.name, data.material),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: DriverTextStyles.semibold16.copyWith(
                        color: DriverColors.neutral900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.stopPosition(data.current, data.total),
                    style: DriverTextStyles.medium12.copyWith(
                      color: DriverColors.neutral500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: DriverColors.cool100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _StopInfoLine('$_assetRoot/pin.svg', data.location),
                    const SizedBox(height: 8),
                    _StopInfoLine(
                      '$_assetRoot/schedule.svg',
                      data.schedule,
                      regular: true,
                    ),
                    const SizedBox(height: 8),
                    _StopInfoLine(
                      '$_assetRoot/contact.svg',
                      data.contact,
                      semibold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (isNext)
                    _StatusChip(
                      l10n.nextStop,
                      DriverColors.primary500,
                      DriverColors.surface,
                    ),
                  _StatusChip(
                    l10n.pendingStatus,
                    AppStatusColors.pendingSoft,
                    AppStatusColors.pendingText,
                    asset: '$_assetRoot/chip_clock.svg',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  SizedBox(
                    width: 100,
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          ContactLauncher.call(context, data.phone),
                      icon: const _ExactSvg(
                        asset: '$_assetRoot/phone_green.svg',
                        size: 20,
                      ),
                      label: Text(l10n.call),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        foregroundColor: DriverColors.primary500,
                        side: const BorderSide(color: DriverColors.primary500),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textStyle: DriverTextStyles.bold16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: locked
                          ? FilledButton(
                              onPressed: null,
                              style: FilledButton.styleFrom(
                                padding: EdgeInsetsGeometry.symmetric(
                                  horizontal: 4,
                                ),
                                disabledBackgroundColor: DriverColors.cool300,
                                disabledForegroundColor:
                                    DriverColors.neutral800,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                textStyle: DriverTextStyles.bold16,
                              ),
                              child: Text(
                                l10n.opensAfterStop(data.lockedAfterStop!),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            )
                          : FilledButton.icon(
                              onPressed: () => _openStop(
                                context,
                                data.pickupType,
                                stopId: data.stopId,
                                tripId: data.tripId,
                              ),
                              icon: const _ExactSvg(
                                asset: '$_assetRoot/pencil.svg',
                                size: 20,
                              ),
                              label: Text(l10n.enterCollection),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                backgroundColor: DriverColors.primary500,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                textStyle: DriverTextStyles.bold16,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
              if (locked) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.unlockAfterStop(data.lockedAfterStop!),
                  style: DriverTextStyles.medium12.copyWith(
                    color: DriverColors.neutral800,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StopInfoLine extends StatelessWidget {
  const _StopInfoLine(
    this.asset,
    this.value, {
    this.regular = false,
    this.semibold = false,
  });
  final String asset;
  final String value;
  final bool regular;
  final bool semibold;
  @override
  Widget build(BuildContext context) {
    final style = semibold
        ? DriverTextStyles.semibold14
        : (regular ? DriverTextStyles.regular14 : DriverTextStyles.medium14);
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: DriverColors.surface,
            shape: BoxShape.circle,
          ),
          child: _ExactSvg(asset: asset, size: 18),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(
              color: regular || semibold
                  ? DriverColors.neutral950
                  : DriverColors.neutral700,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.label, this.background, this.foreground, {this.asset});
  final String label;
  final Color background;
  final Color foreground;
  final String? asset;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (asset != null) ...[
          _ExactSvg(asset: asset!, size: 16),
          const SizedBox(width: 6),
        ],
        Text(
          label,
          style: DriverTextStyles.semibold12.copyWith(color: foreground),
        ),
      ],
    ),
  );
}

class _CollapsedTripCard extends StatelessWidget {
  const _CollapsedTripCard({required this.later, this.live, this.index = 1});
  final bool later;

  /// A live trip; null shows the design sample.
  final DriverTripLive? live;
  final int index;
  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final card = DriverSurfaceCard(
      // Delivered green, starts later grey: as its badge.
      accent: later ? DriverColors.primary500 : DriverColors.neutral400,
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
      child: Row(
        children: [
          const _IconTile(
            asset: '$_assetRoot/trip.svg',
            background: DriverColors.secondary100,
            iconSize: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  live != null
                      ? l10n.liveTripTitle(index, live!.shiftName)
                      : later
                      ? l10n.tripMorning
                      : l10n.tripAfternoon,
                  style: DriverTextStyles.semibold16.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  live != null
                      ? (later
                            ? (live!.netKg == null
                                  ? l10n.liveHandedOver
                                  : l10n.liveHandedOverNet(
                                      formatKg(live!.netKg!),
                                    ))
                            : l10n.liveTripTime(
                                formatClock(live!.shiftStart),
                                formatClock(live!.shiftEnd),
                                live!.stops,
                              ))
                      : later
                      ? l10n.handedOverWeight
                      : l10n.afternoonTripTime,
                  style: DriverTextStyles.medium12.copyWith(
                    color: DriverColors.neutral700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          // Capped so a long translation can't push the title out.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 130),
            child: _TripBadge(
              label: later
                  ? l10n.delivered
                  : l10n.startsAt(
                      live != null
                          ? formatClock(live!.shiftStart)
                          : l10n.afternoonStartTime,
                    ),
              delivered: later,
            ),
          ),
        ],
      ),
    );
    if (!later) return card;
    // A delivered trip opens At the warehouse: Waiting, then Received.
    return GestureDetector(
      key: Key('driver-delivered-trip-$index'),
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DriverWarehouseHandoverScreen(
            initialStatus: DriverWarehouseHandoverStatus.received,
            tripId: live?.id,
            tripIndex: index,
          ),
        ),
      ),
      child: card,
    );
  }
}

class _TripBadge extends StatelessWidget {
  const _TripBadge({
    required this.label,
    this.active = false,
    this.delivered = false,
    this.idle = false,
  });
  final String label;
  final bool active;
  final bool delivered;

  /// Grey "Not started".
  final bool idle;
  @override
  Widget build(BuildContext context) {
    final background = idle
        ? DriverColors.tagGrey
        : delivered
        ? DriverColors.primary50
        : (active ? DriverColors.secondary100 : DriverColors.cool300);
    final foreground = idle
        ? DriverColors.slate600
        : delivered
        ? DriverColors.primary500
        : (active ? DriverColors.blue600 : DriverColors.neutral800);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(48),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: DriverTextStyles.semibold12.copyWith(color: foreground),
      ),
    );
  }
}

class _NoTripCard extends StatelessWidget {
  const _NoTripCard({this.message});

  /// Live: why there is no trip; null shows the design's sentence.
  final String? message;
  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return DriverSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        // The card spans the page on every screen, not just its text.
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: _ExactSvg(asset: '$_assetRoot/no_trip.svg', size: 72),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.noTripToday,
            textAlign: TextAlign.center,
            style: DriverTextStyles.semibold18.copyWith(
              color: DriverColors.neutral950,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message ?? l10n.noTripMessage,
            textAlign: TextAlign.center,
            style: DriverTextStyles.medium14.copyWith(
              color: DriverColors.neutral600,
            ),
          ),
        ],
      ),
    );
  }
}

class _IssueCard extends StatelessWidget {
  const _IssueCard({this.tripId});

  /// The trip the issue is about (the current one), if any.
  final String? tripId;
  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    void open() => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DriverRaiseIssueScreen(tripId: tripId),
      ),
    );
    // One row: what it is for, and a small Report Issue button.
    return DriverSurfaceCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      child: Row(
        children: [
          const _IconTile(
            asset: '$_assetRoot/issue.svg',
            background: DriverColors.red100,
            size: 36,
            iconSize: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.raiseAnIssue,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DriverTextStyles.semibold14.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.issueDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DriverTextStyles.medium12.copyWith(
                    color: DriverColors.neutral700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: FilledButton(
              key: const Key('driver-report-issue'),
              onPressed: open,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                backgroundColor: DriverColors.primary500,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                l10n.reportIssue,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: DriverTextStyles.bold14.copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    required this.asset,
    required this.background,
    required this.iconSize,
    this.size = 40,
  });
  final String asset;
  final Color background;
  final double iconSize;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(8),
    ),
    child: _ExactSvg(asset: asset, size: iconSize),
  );
}

class _ExactSvg extends StatelessWidget {
  const _ExactSvg({super.key, required this.asset, required this.size});
  final String asset;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: SvgPicture.asset(
      asset,
      package: SharedIcons.packageOf(asset, _assetPackage),
    ),
  );
}

void _openStops(BuildContext context, {String? tripId}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: DriverStopsScreen.routeName),
      builder: (_) => DriverStopsScreen(tripId: tripId),
    ),
  );
}

void _openStop(
  BuildContext context,
  DriverPickupType pickupType, {
  String? stopId,
  String? tripId,
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DriverStopDetailScreen(
        pickupType: pickupType,
        stopId: stopId,
        tripId: tripId,
      ),
    ),
  );
}

/// Two blocks of the home: one under the other on a phone, side by side on a
/// tablet (from [wideFrom] of page width), so an iPad uses its width instead
/// of a long phone column. With no [second], [first] takes the whole width.
class _HomePair extends StatelessWidget {
  const _HomePair({
    required this.first,
    required this.second,
    required this.gap,
    this.wideTopAligned = false,
  });

  final Widget first;
  final Widget? second;
  final double gap;

  /// Side by side, the blocks keep their own heights from the top (for a
  /// trip beside its stops); otherwise both stretch to the taller one.
  final bool wideTopAligned;

  static const wideFrom = 640.0;

  @override
  Widget build(BuildContext context) {
    final other = second;
    if (other == null) return first;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < wideFrom) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              SizedBox(height: gap),
              other,
            ],
          );
        }
        final row = Row(
          crossAxisAlignment: wideTopAligned
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.stretch,
          children: [
            Expanded(child: first),
            SizedBox(width: gap),
            Expanded(child: other),
          ],
        );
        return wideTopAligned ? row : IntrinsicHeight(child: row);
      },
    );
  }
}
