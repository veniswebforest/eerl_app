import 'package:eerl_app/core/local_database/mobile_write_validator.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/widgets/module_status_accent.dart';
import 'package:pickup_supervisor/core/widgets/trip_status_style.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart'
    show formatKg;
import 'package:pickup_supervisor/features/driver/service/driver_stop_location.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/model/pickup_supervisor_tab_request.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/route_detail/data/route_detail_live_data.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/widgets/module_confirm_popup.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';
import 'package:pickup_supervisor/core/widgets/module_text_fields.dart';
import 'package:pickup_supervisor/core/widgets/module_page.dart';
import 'package:pickup_supervisor/core/widgets/module_segmented_switch.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_dashboard_widgets.dart';
import 'package:pickup_supervisor/features/route_actions/model/route_actions_mock_data.dart';
import 'package:pickup_supervisor/features/route_actions/model/route_actions_models.dart';
import 'package:pickup_supervisor/features/route_actions/view/ask_collection_head_screen.dart';
import 'package:pickup_supervisor/features/route_actions/view/change_team_screen.dart';
import 'package:pickup_supervisor/features/route_actions/view/complete_trip_screen.dart';
import 'package:pickup_supervisor/features/route_actions/view/move_stops_screen.dart';
import 'package:pickup_supervisor/features/route_actions/widgets/route_actions_widgets.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_mock_data.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_models.dart';
import 'package:pickup_supervisor/features/route_detail/widgets/route_detail_assets.dart';
import 'package:pickup_supervisor/features/route_detail/widgets/route_detail_header_widgets.dart';
import 'package:pickup_supervisor/features/route_detail/widgets/route_detail_map_widgets.dart';
import 'package:pickup_supervisor/features/route_detail/widgets/route_detail_stop_widgets.dart';
import 'package:pickup_supervisor/features/stop_detail/view/stop_detail_screen.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:pickup_supervisor/core/utils/contact_launcher.dart';

/// PS-M04 Trip details for an on-route, planned or approved trip.
///
/// * On route: This trip | Next 7 Days, List | Map, ⋮ on-route actions.
///   Stops open their detail without Skip (the trip has started).
/// * Planned: ⋮ today actions; a pending stop can be skipped, which removes
///   it from this trip and shows a toast. ⋮ changes the team, moves stops,
///   asks the Collection Head, cancels the trip or switches the route off.
/// * Approved: read only (no ⋮, no Add sources) with the warehouse result.
/// * Switched off ([switchedOff]): no trips, "Switch on this route".
class RouteDetailScreen extends StatelessWidget {
  const RouteDetailScreen({
    super.key,
    this.tripState = TripState.onRoute,
    this.initialPeriod = RouteDetailPeriod.today,
    this.initialView = RouteDetailView.list,
    this.summary,
    this.teamChange,
    this.switchedOff = false,
    this.routeKey = RouteSwitchStore.adajan,
    this.driverNotUsingApp = false,
    this.tripId,
    this.live,
    this.liveRouteId,
    this.routeWeek,
  });

  /// A live route opened without a trip (none made yet, or switched off): it
  /// shows its next 7 days, and switching it off or on is queued for it.
  final String? liveRouteId;

  /// [liveRouteId]'s loaded week (set by this screen itself).
  final LiveRouteWeek? routeWeek;

  /// The live trip; null shows the design preview.
  final String? tripId;

  /// The loaded live trip (set by this screen itself).
  final LiveTripDetail? live;

  /// Pal Gam Morning: the shift started 30+ min ago and the driver's app
  /// recorded no stop. Shows the red alert; the stops are all pending.
  final bool driverNotUsingApp;

  final TripState tripState;
  final RouteDetailPeriod initialPeriod;
  final RouteDetailView initialView;

  /// Overrides the trip state's mock summary (another route).
  final RouteSummary? summary;

  /// A driver swap saved before the trip started.
  final TripTeamChange? teamChange;
  final bool switchedOff;

  /// The route on the Routes tab that switching off / on changes.
  final String routeKey;

  @override
  Widget build(BuildContext context) {
    final id = tripId;
    final routeId = liveRouteId;
    if (id == null && routeId != null && routeWeek == null) {
      return DriverLocalizationScope(
        child: OutboundLiveBuilder<LiveRouteWeek>(
          pullToRefresh: true,
          load: (session) => LiveRouteWeek.load(session, routeId),
          fallback: _RouteDetailView(screen: this),
          builder: (context, week, _) => _RouteDetailView(
            key: ValueKey(week),
            screen: RouteDetailScreen(
              tripState: TripState.planned,
              initialPeriod: RouteDetailPeriod.next7Days,
              summary: summary,
              switchedOff: !week.routeActive,
              routeKey: routeKey,
              liveRouteId: routeId,
              routeWeek: week,
            ),
          ),
        ),
      );
    }
    if (id == null || live != null) {
      return DriverLocalizationScope(child: _RouteDetailView(screen: this));
    }
    return DriverLocalizationScope(
      child: Builder(
        builder: (context) {
          final l10n = DriverLocalizations.of(context);
          return OutboundLiveBuilder<LiveTripDetail?>(
            pullToRefresh: true,
            load: (session) => LiveTripDetail.load(session, id, l10n),
            fallback: _RouteDetailView(screen: this),
            builder: (context, data, _) => data == null
                ? _RouteDetailView(screen: this)
                : _RouteDetailView(
                    key: ValueKey(data),
                    screen: RouteDetailScreen(
                      tripState: data.state,
                      summary: data.summary,
                      switchedOff: !data.routeActive,
                      routeKey: data.routeId,
                      driverNotUsingApp: data.driverNotUsingApp,
                      tripId: id,
                      live: data,
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _RouteDetailView extends StatefulWidget {
  const _RouteDetailView({super.key, required this.screen});

  final RouteDetailScreen screen;

  @override
  State<_RouteDetailView> createState() => _RouteDetailViewState();
}

class _RouteDetailViewState extends State<_RouteDetailView> {
  late RouteDetailPeriod _period = widget.screen.initialPeriod;
  late RouteDetailView _view = widget.screen.initialView;
  StopFilter _filter = StopFilter.all;
  late TripTeamChange? _change =
      widget.screen.teamChange ?? widget.screen.live?.teamChange;

  /// Set once the trip is cancelled (the reason typed in the popup).
  late String? _cancelReason = widget.screen.live?.cancelReason;

  LiveTripDetail? get _live => widget.screen.live;

  /// A live route with no trip: there is no team, stop or trip to change.
  bool get _routeOnly => _live == null && widget.screen.liveRouteId != null;
  OutboundLiveSession? get _session => OutboundLiveSession.of(context);

  /// Runs a queued trip write; false (message shown) when refused.
  Future<bool> _write(
    Future<void> Function(OutboundLiveSession s) write,
  ) async {
    final session = _session;
    if (session == null || _live == null) return true;
    try {
      await session.change(() => write(session));
      return true;
    } on LocalWriteValidationException catch (error) {
      if (mounted) {
        ModuleToast.show(
          context,
          kind: ModuleToastKind.error,
          title: DriverLocalizations.of(context).toastTripNotCancelled,
          message: error.message,
        );
      }
      return false;
    }
  }

  /// Planned stops can be skipped, so they live in state. A live route
  /// opened without a trip has none (never the design's samples).
  late final List<RouteStop> _stops = [
    ...?widget.screen.live?.stops,
    if (widget.screen.live == null && widget.screen.liveRouteId == null)
      ...widget.screen.driverNotUsingApp
          ? RouteDetailMockData.palGamStops
          : switch (widget.screen.tripState) {
              TripState.onRoute => RouteDetailMockData.todayStops,
              TripState.planned => RouteDetailMockData.plannedStops,
              TripState.approved => RouteDetailMockData.approvedStops,
            },
  ];

  TripState get _state => widget.screen.tripState;
  bool get _isThisTrip => _period == RouteDetailPeriod.today;
  bool get _cancelled => _cancelReason != null;
  bool get _switchedOff => widget.screen.switchedOff;
  bool get _notUsingApp => widget.screen.driverNotUsingApp;

  /// A not-started trip lists a few stops, then "and 4 more stops …".
  static const _notStartedShown = 4;
  String get _tripDate =>
      _live?.tripDateLabel ?? RouteDetailMockData.plannedTripDate;

  RouteSummary get _summary =>
      widget.screen.summary ??
      (_notUsingApp ? RouteDetailMockData.palGamSummary : null) ??
      switch (_state) {
        TripState.onRoute => RouteDetailMockData.todaySummary,
        TripState.planned => RouteDetailMockData.plannedSummary,
        TripState.approved => RouteDetailMockData.approvedSummary,
      };

  Future<void> _openStop(RouteStop stop) async {
    final l10n = DriverLocalizations.of(context);
    final summary = _summary;
    final skipped = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => StopDetailScreen(
          stop: stop,
          tripState: _state,
          summary: summary,
          stopNumber: _stops.indexOf(stop) + 1,
          totalStops: _stops.length,
          tripDate: _tripDate,
        ),
      ),
    );
    if (skipped != true || !mounted) return;
    setState(() => _stops.remove(stop));
    // Live: the pickup point's next visit after this trip's day.
    final session = _session;
    final next = _live == null
        ? RouteDetailMockData.nextVisitAfterSkip
        : session == null
        ? '—'
        : await nextVisitLabel(session, stop.sourceId, _live!.tripDate);
    if (!mounted) return;
    ModuleToast.show(
      context,
      kind: ModuleToastKind.success,
      title: l10n.skPickupSkippedTitle,
      message: l10n.skPickupSkippedBody(stop.name, _tripDate, next),
    );
  }

  Future<void> _changeTeam() async {
    final l10n = DriverLocalizations.of(context);
    final change = await Navigator.of(context).push<TripTeamChange>(
      MaterialPageRoute(
        builder: (_) => ChangeTeamScreen(
          routeName: _summary.name,
          tripDate: _live?.tripDateLabel ?? RouteActionsMockData.tripDate,
          tripId: _live?.tripId,
        ),
      ),
    );
    if (change == null || !mounted) return;
    // Live: the saved trip reloads from SQLite with its own status.
    if (_live == null) setState(() => _change = change);
    ModuleToast.show(
      context,
      kind: ModuleToastKind.success,
      title: l10n.ctSavedTitle,
      message: [
        change.driverChanged
            ? l10n.ctSavedBody(change.driver, _tripDate)
            : l10n.ctSavedTeamBody(_tripDate),
        ?change.clash,
      ].join(' '),
    );
  }

  Future<void> _moveStops() async {
    final moved = await Navigator.of(context).push<Set<String>>(
      MaterialPageRoute(
        builder: (_) => MoveStopsScreen(
          routeName: _summary.name,
          tripDate: _live?.tripDateLabel ?? RouteActionsMockData.tripDate,
          tripId: _live?.tripId,
          // Live: only the trip's own open stops can move.
          stops: _live == null
              ? List.of(_stops)
              : [
                  for (final s in _stops)
                    if (s.id != null &&
                        (s.status == StopStatus.pending ||
                            s.status == StopStatus.nextStop))
                      s,
                ],
        ),
      ),
    );
    if (moved == null || moved.isEmpty || !mounted) return;
    setState(() => _stops.removeWhere((s) => moved.contains(s.stopKey)));
  }

  void _completeTrip() => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => CompleteTripScreen(
        routeName: _summary.name,
        tripDate: _live?.tripDateLabel ?? RouteActionsMockData.todayDate,
        tripId: _live?.tripId,
        openStops: [
          for (final s in _stops)
            if (s.status == StopStatus.pending ||
                s.status == StopStatus.nextStop ||
                s.status == StopStatus.missed)
              s,
        ],
      ),
    ),
  );

  void _askHead() => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => AskCollectionHeadScreen(
        routeName: _summary.name,
        routeId: _live?.routeId ?? widget.screen.liveRouteId,
      ),
    ),
  );

  Future<void> _cancelTrip() async {
    final l10n = DriverLocalizations.of(context);
    final reason = await showModulePopup<String>(
      context,
      builder: (_) => DriverLocalizationScope(
        child: CancelTripPopup(
          route: _summary.name,
          date: _tripDate,
          stops: _stops.length,
        ),
      ),
    );
    if (reason == null || !mounted) return;
    final live = _live;
    if (live != null &&
        !await _write(
          (s) => s.writes.cancelTrip(tripId: live.tripId, reason: reason),
        )) {
      return;
    }
    if (!mounted) return;
    setState(() => _cancelReason = reason);
    ModuleToast.show(
      context,
      kind: ModuleToastKind.error,
      title: l10n.cxDoneTitle,
      message: l10n.cxDoneBody(
        _summary.name,
        _tripDate,
        _change?.driver ?? _summary.driverName,
      ),
    );
  }

  Future<void> _confirmSwitch({required bool on}) async {
    final l10n = DriverLocalizations.of(context);
    final name = _summary.name;
    final ok = await showModulePopup<bool>(
      context,
      builder: (popupContext) => DriverLocalizationScope(
        child: ModuleConfirmPopup(
          key: Key(on ? 'switch-on-popup' : 'switch-off-popup'),
          title: on ? l10n.onTitle : l10n.soTitle,
          message: on
              ? l10n.onBody(name)
              : l10n.soBody(name, _summary.assignedSources),
          cancelLabel: l10n.apCancel,
          confirmLabel: on ? l10n.onConfirm : l10n.soConfirm,
          danger: !on,
          onConfirm: () => Navigator.of(popupContext).pop(true),
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final routeId = _live?.routeId ?? widget.screen.liveRouteId;
    final session = _session;
    if (routeId != null && session != null) {
      try {
        await session.change(
          () => session.writes.setRouteActive(routeId: routeId, active: on),
        );
      } on LocalWriteValidationException catch (error) {
        if (mounted) {
          ModuleToast.show(
            context,
            kind: ModuleToastKind.error,
            title: DriverLocalizations.of(context).toastRouteNotChanged,
            message: error.message,
          );
        }
        return;
      }
    }
    if (!mounted) return;
    final key = widget.screen.routeKey;
    on ? RouteSwitchStore.switchOn(key) : RouteSwitchStore.switchOff(key);
    // Lands on Routes, which shows the toast once.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _showActions() {
    final l10n = DriverLocalizations.of(context);
    final name = _summary.name;
    final onRoute = _state == TripState.onRoute;
    showModuleSheet<void>(
      context,
      builder: (_) => DriverLocalizationScope(
        child: RouteActionsSheet(
          title: _routeOnly
              ? name
              : _live?.handedOver == true
              ? l10n.psAtWarehouseTitle(name)
              : onRoute
              ? l10n.raOnRouteTitle(name)
              : l10n.taSheetTitle(name, _tripDate),
          message: _routeOnly
              ? l10n.liveNoTripToday
              : _live?.handedOver == true
              ? l10n.psAtWarehouseBody
              : onRoute
              ? l10n.raOnRouteBody
              : l10n.taSheetBody,
          cancelLabel: l10n.apCancel,
          actions: _routeOnly
              ? [
                  RouteAction(
                    keyName: 'ask-head',
                    icon: RouteDetailAssets.actionMessage,
                    iconBackground: DriverColors.primary100,
                    title: l10n.supervisorAskCollectionHead,
                    subtitle: l10n.raAskHeadBody,
                    onTap: _askHead,
                  ),
                  RouteAction(
                    keyName: 'switch-off',
                    icon: RouteActionsAssets.power,
                    iconBackground: DriverColors.red100,
                    title: l10n.taSwitchOffRoute,
                    subtitle: l10n.taSwitchOffRouteBody,
                    danger: true,
                    onTap: () => _confirmSwitch(on: false),
                  ),
                ]
              : onRoute
              ? [
                  // Handed over: the trip has nothing left to complete.
                  if (_live?.handedOver != true)
                    RouteAction(
                      keyName: 'complete-trip',
                      icon: RouteDetailAssets.actionTeam,
                      iconBackground: DriverColors.secondary100,
                      title: l10n.raCompleteTrip,
                      subtitle: l10n.raCompleteTripBody,
                      onTap: _completeTrip,
                    ),
                  RouteAction(
                    keyName: 'ask-head',
                    icon: RouteDetailAssets.actionMessage,
                    iconBackground: DriverColors.primary100,
                    title: l10n.supervisorAskCollectionHead,
                    subtitle: l10n.raAskHeadBody,
                    onTap: _askHead,
                  ),
                ]
              : [
                  RouteAction(
                    keyName: 'change-team',
                    icon: RouteDetailAssets.actionTeam,
                    iconBackground: DriverColors.secondary100,
                    title: l10n.raChangeTeam,
                    subtitle: l10n.taChangeTeamBody,
                    onTap: _changeTeam,
                  ),
                  RouteAction(
                    keyName: 'move-stops',
                    icon: RouteActionsAssets.move,
                    iconBackground: DriverColors.escalatedBg,
                    title: l10n.taMoveStops,
                    subtitle: l10n.taMoveStopsBody,
                    onTap: _moveStops,
                  ),
                  RouteAction(
                    keyName: 'ask-head',
                    icon: RouteDetailAssets.actionMessage,
                    iconBackground: DriverColors.primary100,
                    title: l10n.supervisorAskCollectionHead,
                    subtitle: l10n.raAskHeadBody,
                    onTap: _askHead,
                  ),
                  RouteAction(
                    keyName: 'cancel-trip',
                    icon: RouteActionsAssets.cancelTrip,
                    iconBackground: DriverColors.red100,
                    title: l10n.taCancelTrip,
                    subtitle: l10n.taCancelTripBody(_tripDate),
                    danger: true,
                    onTap: _cancelTrip,
                  ),
                  RouteAction(
                    keyName: 'switch-off',
                    icon: RouteActionsAssets.power,
                    iconBackground: DriverColors.red100,
                    title: l10n.taSwitchOffRoute,
                    subtitle: l10n.taSwitchOffRouteBody,
                    danger: true,
                    onTap: () => _confirmSwitch(on: false),
                  ),
                ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final showAdd =
        // Docs: on a Planned trip and on Next 7 days, not on a trip that
        // has already started.
        (_state == TripState.planned ||
            (_state == TripState.onRoute && !_isThisTrip)) &&
        !_cancelled &&
        !_switchedOff &&
        !_notUsingApp;
    return ModulePage(
      bottom: _switchedOff
          ? DriverPrimaryButton(
              key: const Key('route-detail-switch-on'),
              radius: 12,
              label: l10n.soSwitchOn,
              onPressed: () => _confirmSwitch(on: true),
            )
          : showAdd
          ? DriverPrimaryButton(
              key: const Key('route-detail-add-sources'),
              radius: 12,
              label: l10n.rdAddSources,
              // Add sources: the Sources tab (bottom bar item 2), where a
              // pickup point is added to a route.
              onPressed: () =>
                  PickupSupervisorTabRequest.open(context, 'sources'),
            )
          : null,
      child: ListView(
        clipBehavior: Clip.none,
        key: const Key('route-detail-scroll'),
        padding: EdgeInsets.zero,
        children: [
          RouteDetailTopBar(
            title: _routeOnly ? l10n.psRouteDetails : l10n.rdTripDetails,
            onMore: _switchedOff
                ? null
                : _state == TripState.approved || _cancelled
                ? null
                : _showActions,
          ),
          const SizedBox(height: 16),
          RouteDetailHeaderCard(
            summary: _summary,
            state: _state,
            // A route with no trip yet has no trip status.
            showStatus: !_routeOnly || _switchedOff,
            showStarted:
                _state == TripState.onRoute && _isThisTrip && !_notUsingApp,
            change: _change,
            badge: _switchedOff
                ? TripBadge.switchedOff
                : _cancelled
                ? TripBadge.cancelled
                : _notUsingApp
                ? TripBadge.notStarted
                : switch (_live?.status) {
                    'AT_WAREHOUSE' => TripBadge.atWarehouse,
                    'CHECKING' => TripBadge.checking,
                    _ => null,
                  },
            alert: _notUsingApp
                ? DriverNotUsingAppAlert(
                    driver: _summary.driverName,
                    shiftStart: _live != null
                        ? _summary.shiftTime.split(' – ').first
                        : RouteDetailMockData.palGamShiftStart,
                    onCall: () =>
                        ContactLauncher.call(context, _summary.driverPhone),
                    onComplete: _completeTrip,
                  )
                : null,
          ),
          if (_switchedOff)
            ..._switchedOffContent(l10n)
          else ...[
            if (_state == TripState.approved) ...[
              const SizedBox(height: 12),
              RouteDetailWarehouseCard(
                result:
                    _live?.warehouseResult ??
                    RouteDetailMockData.warehouseResult,
              ),
            ],
            const SizedBox(height: 16),
            if (!_routeOnly) ...[
              ModuleSegmentedSwitch(
                keyPrefix: 'route-detail-period',
                labels: [l10n.rdThisTrip, l10n.rdNext7Days],
                selectedIndex: _isThisTrip ? 0 : 1,
                onChanged: (index) => setState(
                  () => _period = index == 0
                      ? RouteDetailPeriod.today
                      : RouteDetailPeriod.next7Days,
                ),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              _routeOnly
                  ? _weekLine(_session?.clock.today)
                  : _live != null
                  ? _liveDateLine()
                  : !_isThisTrip
                  ? l10n.rdDateRange
                  : _state == TripState.planned
                  ? l10n.rdDateTomorrow
                  : l10n.rdDateToday,
              key: const Key('route-detail-date-line'),
              style: DriverTextStyles.medium14.copyWith(
                color: DriverColors.neutral950,
              ),
            ),
            const SizedBox(height: 12),
            ..._isThisTrip
                ? _cancelled
                      ? [_cancelledNote(l10n)]
                      : _thisTripContent(l10n)
                : _upcomingContent(l10n),
          ],
        ],
      ),
    );
  }

  List<Widget> _thisTripContent(DriverLocalizations l10n) {
    final counts = {
      for (final filter in StopFilter.values)
        filter: _stops.where((s) => s.matches(filter)).length,
    };
    final matching = _stops.where((s) => s.matches(_filter)).toList();
    final visible = _notUsingApp
        ? matching.take(_notStartedShown).toList()
        : matching;
    final hidden = matching.length - visible.length;
    // Nothing recorded yet, so no live map for a trip that hasn't started.
    final onRoute = _state == TripState.onRoute && !_notUsingApp;
    return [
      if (onRoute) ...[
        ModuleSegmentedSwitch(
          keyPrefix: 'route-detail-view',
          labels: [l10n.rdList, l10n.rdMap],
          selectedIndex: _view == RouteDetailView.list ? 0 : 1,
          onChanged: (index) => setState(
            () =>
                _view = index == 0 ? RouteDetailView.list : RouteDetailView.map,
          ),
        ),
        const SizedBox(height: 12),
      ],
      if (onRoute && _view == RouteDetailView.map)
        _live != null
            ? _liveMap()
            : const RouteDetailMapCard(
                points: RouteDetailMockData.mapStops,
                warehouseName: 'Adajan Central Warehouse',
                nextNumber: 6,
                nextName: 'Om Sweets',
                nextTime: '10–12 am',
                nextDistance: '1.2 km',
              )
      else ...[
        RouteDetailFilterChips(
          selected: _filter,
          counts: counts,
          onChanged: (value) => setState(() => _filter = value),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < visible.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          RouteDetailStopCard(
            key: Key('route-detail-stop-${visible[i].name}-$i'),
            stop: visible[i],
            onTap: () => _openStop(visible[i]),
          ),
        ],
        if (_state == TripState.planned) ...[
          const SizedBox(height: 16),
          _hint(l10n),
        ],
        if (hidden > 0) ...[
          const SizedBox(height: 16),
          Text(
            l10n.rdMoreStopsPending(hidden),
            key: const Key('route-detail-more-stops'),
            textAlign: TextAlign.center,
            style: DriverTextStyles.medium12.copyWith(
              color: DriverColors.cool600,
            ),
          ),
        ],
      ],
    ];
  }

  /// "Thu, 27 Nov 2026", or the next 7 days' range after the trip's day.
  String _liveDateLine() {
    final day = DateTime.tryParse(_live!.tripDate) ?? DateTime.now();
    if (_isThisTrip) return DateFormat('EEE, d MMM yyyy').format(day);
    return _weekLine(_live!.tripDate);
  }

  /// "Fri 4 Dec – Thu 10 Dec": the 7 days after [from] (`YYYY-MM-DD`).
  String _weekLine(String? from) {
    final day = DateTime.tryParse(from ?? '') ?? DateTime.now();
    final format = DateFormat('EEE d MMM');
    return '${format.format(day.add(const Duration(days: 1)))} – '
        '${format.format(day.add(const Duration(days: 7)))}';
  }

  /// The trip on a real map (live): each stop at its pin, numbered in
  /// visiting order, lines back to the warehouse; tapping a pin opens the
  /// stop. The next stop and its distance from the last recorded one (or
  /// the warehouse), worked out on the phone.
  Widget _liveMap() {
    final l10n = DriverLocalizations.of(context);
    final live = _live!;
    final placed = [
      for (final (i, s) in _stops.indexed)
        if (s.lat != null && s.lng != null) (i + 1, s),
    ];
    if (placed.isEmpty) {
      return Padding(
        key: const Key('route-detail-map-empty'),
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          l10n.liveMapNoPoints,
          textAlign: TextAlign.center,
          style: DriverTextStyles.medium14.copyWith(
            color: DriverColors.neutral600,
          ),
        ),
      );
    }
    final nextIndex = _stops.indexWhere((s) => s.status == StopStatus.nextStop);
    final next = nextIndex < 0 ? null : _stops[nextIndex];
    double? fromLat = live.warehouseLat, fromLng = live.warehouseLng;
    for (final s in _stops.take(nextIndex < 0 ? 0 : nextIndex)) {
      final recorded =
          s.status == StopStatus.collected ||
          s.status == StopStatus.zeroKg ||
          s.status == StopStatus.cancelledBySource;
      if (recorded && s.lat != null && s.lng != null) {
        fromLat = s.lat;
        fromLng = s.lng;
      }
    }
    final distance = next?.lat == null || fromLat == null || fromLng == null
        ? '—'
        : '${formatKg(DriverStopLocation.metresBetween(fromLat, fromLng, next!.lat!, next.lng!) / 1000)} km';
    return RouteDetailMapCard(
      map: RouteDetailTripMap(
        pins: [
          for (final (number, s) in placed)
            TripMapPin(
              number: number,
              lat: s.lat!,
              lng: s.lng!,
              status: s.status,
              onTap: () => _openStop(s),
            ),
        ],
        warehouseName: _summary.warehouse,
        warehouseLat: live.warehouseLat,
        warehouseLng: live.warehouseLng,
      ),
      warehouseName: _summary.warehouse,
      nextNumber: next == null ? 0 : nextIndex + 1,
      nextName: next?.name ?? '—',
      nextTime: next?.schedule.time ?? '',
      nextDistance: distance,
    );
  }

  List<Widget> _upcomingContent(DriverLocalizations l10n) {
    // Live: the route's points with their visits in the next 7 days.
    final stops =
        _live?.upcoming ??
        (_routeOnly
            ? widget.screen.routeWeek?.upcoming ?? const <RouteStop>[]
            : RouteDetailMockData.nextSevenDaysStops);
    return [
      if ((_routeOnly || _live != null) && stops.isEmpty)
        Center(
          child: Text(
            l10n.psNoPickupsWeek,
            textAlign: TextAlign.center,
            key: const Key('route-detail-week-empty'),
            style: DriverTextStyles.medium14.copyWith(
              color: DriverColors.neutral600,
            ),
          ),
        ),
      for (var i = 0; i < stops.length; i++) ...[
        if (i > 0) const SizedBox(height: 12),
        RouteDetailStopCard(
          key: Key('route-detail-upcoming-$i'),
          stop: stops[i],
          upcoming: true,
          onTap: () {},
        ),
      ],
      if (_state != TripState.approved) ...[
        const SizedBox(height: 16),
        _hint(l10n),
      ],
    ];
  }

  List<Widget> _switchedOffContent(DriverLocalizations l10n) => [
    const SizedBox(height: 34),
    Center(child: NoTripsIllustration(label: l10n.soNoTrips)),
    const SizedBox(height: 24),
    Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 285),
        child: Text(
          l10n.soEmpty(_summary.assignedSources),
          key: const Key('route-detail-switched-off'),
          textAlign: TextAlign.center,
          style: DriverTextStyles.semibold16.copyWith(
            color: DriverColors.neutral400,
          ),
        ),
      ),
    ),
  ];

  Widget _cancelledNote(DriverLocalizations l10n) {
    var reason = _cancelReason!.trim();
    if (reason.endsWith('.')) reason = reason.substring(0, reason.length - 1);
    const tone = TripStatusTone.cancelled;
    return ModuleStatusStrip(
      color: tone.strip,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        decoration: BoxDecoration(
          color: tone.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tone.border),
        ),
        child: Text(
          l10n.cxNote(reason, _stops.length, _tripDate),
          key: const Key('route-detail-cancelled'),
          style: DriverTextStyles.medium14.copyWith(
            color: DriverColors.neutral950,
          ),
        ),
      ),
    );
  }

  Widget _hint(DriverLocalizations l10n) => Center(
    child: SizedBox(
      width: 296,
      child: Text(
        l10n.rdAddedLastHint,
        textAlign: TextAlign.center,
        style: DriverTextStyles.medium12.copyWith(color: DriverColors.cool600),
      ),
    ),
  );
}

/// "Cancel this trip?" with a required reason. Pops with the reason.
class CancelTripPopup extends StatefulWidget {
  const CancelTripPopup({
    super.key,
    required this.route,
    required this.date,
    required this.stops,
  });

  final String route;
  final String date;
  final int stops;

  @override
  State<CancelTripPopup> createState() => _CancelTripPopupState();
}

class _CancelTripPopupState extends State<CancelTripPopup> {
  final _reason = TextEditingController();

  @override
  void initState() {
    super.initState();
    _reason.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final text = _reason.text.trim();
    return ModuleConfirmPopup(
      key: const Key('cancel-trip-popup'),
      title: l10n.cxTitle,
      message: l10n.cxBody(widget.route, widget.date, widget.stops),
      cancelLabel: l10n.cxKeep,
      confirmLabel: l10n.cxConfirm,
      danger: true,
      onConfirm: text.isEmpty ? null : () => Navigator.of(context).pop(text),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleFieldLabel(l10n.ctReason, required: true),
          const SizedBox(height: 8),
          ModuleTextArea(
            controller: _reason,
            fieldKey: const Key('cancel-trip-reason'),
            minHeight: 88,
          ),
        ],
      ),
    );
  }
}
