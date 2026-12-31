import 'package:pickup_supervisor/core/widgets/module_button.dart';
import 'package:pickup_supervisor/core/widgets/module_info_note.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/data/pickup_point_detail_live.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/data/supervisor_route_opener.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/widgets/pickup_point_detail_blocks.dart';
import 'package:pickup_supervisor/features/profile/widgets/supervisor_notification_bell.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/widgets/module_status_accent.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/widgets/module_detail_page.dart';
import 'package:pickup_supervisor/core/utils/map_launcher.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_add_route_flow.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/data/sources_live_data.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/model/pickup_supervisor_bottom_nav_item.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/widgets/pickup_supervisor_bottom_navigation.dart';
import 'package:pickup_supervisor/core/layout/driver_layout.dart';

const _iconRoot = 'assets/icons/supervisor/sources';
const _imageRoot = 'assets/images/supervisor/sources';
const _homeIconRoot = 'assets/icons/supervisor/home';
const _assetPackage = 'pickup_supervisor';
const _shadow = <BoxShadow>[
  BoxShadow(color: Color(0x1F000000), blurRadius: 8, offset: Offset(0, 2)),
];

class PickupSupervisorSourcesScreen extends StatefulWidget {
  const PickupSupervisorSourcesScreen({
    super.key,
    this.showEmpty = false,
    this.showBottomNavigation = true,
    this.onNavigationSelected,
    this.selectedTab,
  });

  /// The open tab (0 Sources, 1 Extra pickups), shared with the dashboard
  /// so its drawer can open either tab. Null: the screen keeps its own.
  final ValueNotifier<int>? selectedTab;

  final bool showEmpty;
  final bool showBottomNavigation;
  final ValueChanged<int>? onNavigationSelected;

  @override
  State<PickupSupervisorSourcesScreen> createState() =>
      _PickupSupervisorSourcesScreenState();
}

class _PickupSupervisorSourcesScreenState
    extends State<PickupSupervisorSourcesScreen> {
  final _ownTab = ValueNotifier<int>(0);
  var _query = '';

  ValueNotifier<int> get _tab => widget.selectedTab ?? _ownTab;
  int get _selectedTab => _tab.value;

  @override
  void initState() {
    super.initState();
    _tab.addListener(_refresh);
  }

  @override
  void didUpdateWidget(covariant PickupSupervisorSourcesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedTab != widget.selectedTab) {
      (oldWidget.selectedTab ?? _ownTab).removeListener(_refresh);
      _tab.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    _tab.removeListener(_refresh);
    _ownTab.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return DriverLocalizationScope(
      child: Builder(
        builder: (context) => OutboundLiveBuilder<LiveUnassigned>(
          pullToRefresh: true,
          load: LiveUnassigned.load,
          fallback: _page(null),
          builder: (context, live, _) => _page(live),
        ),
      ),
    );
  }

  Widget _page(LiveUnassigned? live) {
    return Builder(
      builder: (context) {
        final l10n = DriverLocalizations.of(context);
        final items = live == null
            ? _sourceItems(l10n)
            : [
                for (final s in live.sources)
                  _SourceItem(
                    title:
                        '${s.name} · '
                        '${s.mixed ? l10n.sourcesMixed : l10n.sourcesSorted}',
                    address: s.address,
                    schedule: s.schedule,
                    detailName: s.name,
                    mixed: s.mixed,
                    liveId: s.id,
                  ),
                for (final p in live.pickups)
                  _SourceItem(
                    title: p.name,
                    address: p.address,
                    schedule: p.when,
                    detailName: p.name,
                    tab: 1,
                    // Opens its pickup point (Add to route puts it on a trip).
                    liveId: p.sourceId.isEmpty ? null : p.sourceId,
                    pickupId: p.id,
                    pickupDay: p.dueDate,
                  ),
              ];
        final visibleItems = items
            .where((item) {
              if (_selectedTab != item.tab) return false;
              return _query.isEmpty ||
                  item.title.toLowerCase().contains(_query.toLowerCase());
            })
            .toList(growable: false);
        return Scaffold(
          key: const Key('supervisor-sources-screen'),
          extendBody: true,
          backgroundColor: DriverColors.background,
          body: Stack(
            children: [
              const Positioned.fill(
                child: ColoredBox(color: DriverColors.background),
              ),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 150,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Color(0xFFB9F0C4), DriverColors.background],
                    ),
                  ),
                ),
              ),
              SafeArea(
                bottom: false,
                child: DriverLayout.page(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                        child: _SourcesHeader(l10n: l10n),
                      ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _SourceSearch(
                          hint: l10n.sourcesSearchHint,
                          onChanged: (value) => setState(() => _query = value),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _SourcesTabs(
                          l10n: l10n,
                          labels: live == null
                              ? null
                              : [
                                  l10n.liveSourcesTab(live.sources.length),
                                  l10n.livePickupsTab(live.pickups.length),
                                ],
                          selected: _selectedTab,
                          onSelected: (index) => _tab.value = index,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        // Nothing on this tab: the Figma empty state.
                        child: widget.showEmpty || visibleItems.isEmpty
                            ? _EmptySources(
                                l10n: l10n,
                                message: _selectedTab == 1
                                    ? l10n.liveNoExtraPickups
                                    : null,
                              )
                            : ListView.separated(
                                key: const Key('supervisor-sources-list'),
                                padding: EdgeInsets.fromLTRB(
                                  20,
                                  0,
                                  20,
                                  MediaQuery.paddingOf(context).bottom +
                                      (widget.showBottomNavigation ? 112 : 24),
                                ),
                                itemCount: visibleItems.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, index) => _SourceCard(
                                  item: visibleItems[index],
                                  highlighted: index == 0,
                                  onTap: () =>
                                      _openSource(context, visibleItems[index]),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: widget.showBottomNavigation
              ? PickupSupervisorBottomNavigation(
                  items: _standaloneNavigationItems(l10n),
                  selectedIndex: 1,
                  onItemSelected: (index) =>
                      widget.onNavigationSelected?.call(index),
                )
              : null,
        );
      },
    );
  }

  /// A pickup point opens its detail; an extra pickup opens its pickup
  /// point's detail with the pickup's day and time.
  void _openSource(BuildContext context, _SourceItem item) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PickupSupervisorSourceDetailScreen(
          mixed: item.mixed,
          sourceName: item.detailName,
          sourceId: item.liveId,
          extraPickupWhen: item.tab == 1 ? item.schedule : null,
          duePickupId: item.pickupId,
          duePickupDay: item.pickupDay,
        ),
      ),
    );
  }
}

class PickupSupervisorSourceDetailScreen extends StatelessWidget {
  const PickupSupervisorSourceDetailScreen({
    super.key,
    required this.mixed,
    required this.sourceName,
    this.sourceId,
    this.extraPickupWhen,
    this.duePickupId,
    this.duePickupDay,
  });

  /// An unassigned pickup and its day (`YYYY-MM-DD`): it can join a trip of
  /// that day (Add to today's trip).
  final String? duePickupId;
  final String? duePickupDay;

  final bool mixed;
  final String sourceName;

  /// Opened from Extra Pickups: the pickup's day and time ("Sat 28 Nov ·
  /// 8:00 am – 10:00 am"), shown above the pickup point's details.
  final String? extraPickupWhen;

  /// The live pickup point; null shows the design sample.
  final String? sourceId;

  @override
  Widget build(BuildContext context) {
    final id = sourceId;
    return DriverLocalizationScope(
      child: id == null
          ? _page(null)
          : Builder(
              builder: (context) => OutboundLiveBuilder<LivePointDetail?>(
                load: (session) => LivePointDetail.load(
                  session,
                  DriverLocalizations.of(context),
                  id,
                ),
                fallback: _page(null),
                builder: (context, live, _) => _page(live),
              ),
            ),
    );
  }

  /// Its real state: paused, on a route (or on one that is switched off), or
  /// on none.
  Widget _status(DriverLocalizations l10n, LiveSource? live) {
    final when = extraPickupWhen?.trim();
    final (tone, icon, title, subtitle) = switch (live) {
      LiveSource(paused: true) => (
        AppDetailTone.inactive,
        Icons.pause_circle_outline_rounded,
        l10n.rdLegendPaused,
        live.routeName == null
            ? l10n.psNotOnRoute
            : l10n.psOnRouteName(live.routeName!),
      ),
      LiveSource(unassigned: false) => (
        AppDetailTone.done,
        Icons.alt_route_rounded,
        l10n.psOnARoute,
        live.routeName ?? '',
      ),
      LiveSource(:final String routeName) => (
        AppDetailTone.pending,
        Icons.pending_outlined,
        l10n.sourcesUnassignedStatus,
        l10n.psRouteSwitchedOff(routeName),
      ),
      _ => (
        AppDetailTone.pending,
        Icons.pending_outlined,
        l10n.sourcesUnassignedStatus,
        live == null ? l10n.sourcesPickupStatus : l10n.psNotOnRoute,
      ),
    };
    final banner = AppDetailStatusBanner(
      key: const Key('source-detail-status'),
      tone: tone,
      icon: icon,
      title: title,
      subtitle: subtitle,
      // Opened from Extra Pickups: the pickup's day and time.
      detailLabel: when == null ? null : l10n.liveExtraPickupDue,
      detail: when,
    );
    return when == null
        ? banner
        : KeyedSubtree(
            key: const Key('source-detail-extra-pickup'),
            child: banner,
          );
  }

  List<Widget> _actions(
    BuildContext context,
    DriverLocalizations l10n,
    LiveSource? live,
  ) {
    final pickupId = duePickupId;
    final day = duePickupDay;
    final onTrip = live != null && pickupId != null && day != null;
    final session = OutboundLiveSession.of(context);
    return [
      if (live == null || live.unassigned)
        ModuleButton(
          key: const Key('source-add-to-route'),
          label: l10n.sourcesAddToRoute,
          height: 52,
          variant: onTrip
              ? ModuleButtonVariant.outline
              : ModuleButtonVariant.primary,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) =>
                  PickupSupervisorAssignSourceRouteScreen(source: live),
            ),
          ),
        )
      else
        ModuleButton(
          key: const Key('source-open-route'),
          label: l10n.psOpenRoute,
          height: 52,
          variant: ModuleButtonVariant.outline,
          onPressed: session == null
              ? null
              : () => openSupervisorRoute(context, session, live.routeId!),
        ),
      if (onTrip)
        ModuleButton(
          key: const Key('source-add-to-trip'),
          label: day == session?.clock.today
              ? l10n.psAddTodayTrip
              : l10n.psAddTomorrowTrip,
          height: 52,
          onPressed: () => showAddToTripSheet(
            context,
            sourceName: live.name,
            duePickupId: pickupId,
            day: day,
          ),
        ),
    ];
  }

  Widget _page(LivePointDetail? detail) {
    return Builder(
      builder: (context) {
        final l10n = DriverLocalizations.of(context);
        final live = detail?.source;
        final isMixed = live?.mixed ?? mixed;
        return ModuleDetailPage(
          key: Key('supervisor-source-detail-${isMixed ? 'mixed' : 'sorted'}'),
          title: l10n.uxSourceDetailTitle,
          actions: _actions(context, l10n, live),
          children: [
            _status(l10n, live),
            _SourceIdentityCard(
              name: live?.name ?? sourceName,
              material: isMixed ? l10n.sourcesMixed : l10n.sourcesSorted,
              mixed: isMixed,
            ),
            _SourceFactsCard(l10n: l10n, mixed: isMixed, live: live),
            if (detail != null) ...pointDetailBlocks(context, l10n, detail),
          ],
        );
      },
    );
  }
}

class PickupSupervisorAssignSourceRouteScreen extends StatefulWidget {
  const PickupSupervisorAssignSourceRouteScreen({super.key, this.source});

  /// The live pickup point to add; null shows the design sample.
  final LiveSource? source;

  @override
  State<PickupSupervisorAssignSourceRouteScreen> createState() =>
      _PickupSupervisorAssignSourceRouteScreenState();
}

class _PickupSupervisorAssignSourceRouteScreenState
    extends State<PickupSupervisorAssignSourceRouteScreen> {
  var _selectedRoute = 0;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return DriverLocalizationScope(
      child: Builder(
        builder: (context) => widget.source == null
            ? _page(null)
            : OutboundLiveBuilder<List<LiveRouteChoice>>(
                load: (session) => LiveRouteChoice.loadFor(
                  session,
                  DriverLocalizations.of(context),
                  widget.source!,
                ),
                fallback: _page(null),
                builder: (context, live, _) => _page(live),
              ),
      ),
    );
  }

  /// Live: re-save the chosen route with this pickup point added last.
  Future<void> _assign(
    BuildContext context,
    DriverLocalizations l10n,
    LiveRouteChoice route,
  ) async {
    final session = OutboundLiveSession.of(context);
    final source = widget.source;
    if (session == null || source == null) return;
    setState(() => _saving = true);
    try {
      await addSourceToRoute(session, routeId: route.id, sourceId: source.id);
    } on LocalWriteValidationException catch (error) {
      if (!context.mounted) return;
      setState(() => _saving = false);
      ModuleToast.show(
        context,
        kind: ModuleToastKind.error,
        title: DriverLocalizations.of(context).toastSourceNotAdded,
        message: error.message,
      );
      return;
    }
    if (!context.mounted) return;
    setState(() => _saving = false);
    await _showSuccess(
      context,
      l10n,
      message: l10n.liveSourceAdded(source.name, route.name),
    );
  }

  Widget _page(List<LiveRouteChoice>? live) {
    return Builder(
      builder: (context) {
        final l10n = DriverLocalizations.of(context);
        final routes = live != null
            ? [
                for (final r in live)
                  _RouteData(
                    r.name,
                    r.vehicle,
                    r.time,
                    l10n.liveAssignedCount(r.sources),
                  ),
              ]
            : [
                _RouteData(
                  l10n.sourcesAdajanMorning,
                  l10n.sourcesVehicleGj051824,
                  l10n.sourcesMorningTime,
                  l10n.sourcesAssignedCount,
                ),
                _RouteData(
                  l10n.sourcesPalGamMorning,
                  l10n.sourcesVehicleGj052564,
                  l10n.sourcesPalGamTime,
                  l10n.sourcesAssignedCount,
                ),
                _RouteData(
                  l10n.sourcesVesuEvening,
                  l10n.sourcesVehicleGj051824,
                  l10n.sourcesMorningTime,
                  l10n.sourcesAssignedCount,
                ),
              ];
        return Scaffold(
          key: const Key('supervisor-assign-source-route-screen'),
          backgroundColor: DriverColors.background,
          body: SafeArea(
            bottom: false,
            child: DriverLayout.page(
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SourcesBackButton(title: l10n.fgAddToRoute),
                    const SizedBox(height: 24),
                    // No active route to choose: say so, with the add-new
                    // button below still there.
                    if (live != null && live.isEmpty)
                      _NoRoutes(l10n: l10n)
                    else
                      ...List.generate(routes.length, (index) {
                        final selected = index == _selectedRoute;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            children: [
                              _RouteChoiceCard(
                                data: routes[index],
                                selected: selected,
                                onTap: routes[index].disabled
                                    ? null
                                    : () => setState(
                                        () => _selectedRoute = index,
                                      ),
                              ),
                              if (live == null && index == 0 && selected) ...[
                                const SizedBox(height: 8),
                                ModuleInfoNote(
                                  message: l10n.sourcesTimeClashWarning,
                                ),
                              ],
                              if (live != null)
                                for (final warning in live[index].warnings) ...[
                                  const SizedBox(height: 8),
                                  ModuleInfoNote(message: warning),
                                ],
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: DriverLayout.centered(
            SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.push<bool>(
                        context,
                        MaterialPageRoute<bool>(
                          builder: (_) =>
                              const PickupSupervisorAddRouteScreen(),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: DriverColors.primary500,
                        side: const BorderSide(color: DriverColors.primary500),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        l10n.sourcesAddNew,
                        style: DriverTextStyles.bold16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      key: const Key('source-assign-anyway'),
                      onPressed: live == null
                          ? () => _showSuccess(context, l10n)
                          : (_saving || live.isEmpty)
                          ? null
                          : () => _assign(context, l10n, live[_selectedRoute]),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: DriverColors.primary500,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsetsGeometry.symmetric(horizontal: 2),
                      ),
                      child: Text(
                        live == null ||
                                (live.isNotEmpty &&
                                    live[_selectedRoute].warnings.isNotEmpty)
                            ? l10n.sourcesAssignAnyway
                            : l10n.sourcesAddToRoute,
                        style: DriverTextStyles.bold16.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showSuccess(
    BuildContext context,
    DriverLocalizations l10n, {
    String? message,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: const Color(0x99000000),
      builder: (dialogContext) => Dialog(
        key: const Key('source-added-dialog'),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: SizedBox(
          height: 329,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  l10n.sourcesAddedToRoute,
                  textAlign: TextAlign.center,
                  style: DriverTextStyles.bold24.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  message ?? l10n.sourcesAddedMessage,
                  textAlign: TextAlign.center,
                  style: DriverTextStyles.regular14.copyWith(
                    color: DriverColors.neutral600,
                    height: 19 / 14,
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: () => Navigator.of(
                    dialogContext,
                  ).popUntil((route) => route.isFirst),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: DriverColors.cool200,
                    foregroundColor: DriverColors.neutral950,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n.sourcesBackToRequests,
                    style: DriverTextStyles.semibold16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SourcesHeader extends StatelessWidget {
  const _SourcesHeader({required this.l10n});

  final DriverLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 45),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sourcesUnassignedTitle,
                  style: DriverTextStyles.semibold20.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.sourcesManageSubtitle,
                  style: DriverTextStyles.medium14.copyWith(
                    color: DriverColors.neutral600,
                  ),
                ),
              ],
            ),
          ),
          const SupervisorNotificationBell(key: Key('supervisor-sources-bell')),
        ],
      ),
    );
  }
}

class _SourceSearch extends StatelessWidget {
  const _SourceSearch({required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 55,
      child: TextField(
        key: const Key('supervisor-source-search'),
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: DriverTextStyles.regular14,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: DriverTextStyles.regular14.copyWith(
            color: DriverColors.neutral500,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.all(15),
            child: SvgPicture.asset(
              'assets/icons/driver_labour/search.svg',
              package: _assetPackage,
            ),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: DriverColors.cool400),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: DriverColors.primary500),
          ),
        ),
      ),
    );
  }
}

class _SourcesTabs extends StatelessWidget {
  const _SourcesTabs({
    required this.l10n,
    required this.selected,
    required this.onSelected,
    this.labels,
  });

  /// Live tab labels with their counts; null shows the design's.
  final List<String>? labels;
  final DriverLocalizations l10n;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final labels =
        this.labels ?? [l10n.sourcesTabCount, l10n.sourcesExtraTabCount];
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: _shadow,
      ),
      child: Row(
        children: List.generate(labels.length, (index) {
          final active = index == selected;
          return Expanded(
            child: Material(
              color: active ? DriverColors.primary500 : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                key: Key('sources-tab-$index'),
                onTap: () => onSelected(index),
                borderRadius: BorderRadius.circular(12),
                child: Center(
                  child: Text(
                    labels[index],
                    style:
                        (active
                                ? DriverTextStyles.bold14
                                : DriverTextStyles.regular14)
                            .copyWith(
                              color: active
                                  ? Colors.white
                                  : DriverColors.neutral900,
                            ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _SourceItem {
  const _SourceItem({
    required this.title,
    required this.address,
    required this.schedule,
    required this.detailName,
    this.tab = 0,
    this.mixed = false,
    this.liveId,
    this.pickupId,
    this.pickupDay,
  });

  /// An unassigned pickup and its day, on the pickups' tab.
  final String? pickupId;
  final String? pickupDay;

  /// The live pickup point id; null in the design samples.
  final String? liveId;
  final String title;
  final String address;
  final String schedule;
  final String detailName;
  final int tab;
  final bool mixed;
}

List<_SourceItem> _sourceItems(DriverLocalizations l10n) => [
  _SourceItem(
    title: l10n.sourcesAdajanTextileSorted,
    address: l10n.sourcesAddressShort,
    schedule: l10n.sourcesMonThuSchedule,
    detailName: l10n.sourcesAbcTextileMills,
  ),
  _SourceItem(
    title: l10n.sourcesShreeSaiMixed,
    address: l10n.sourcesEmbraneAddress,
    schedule: l10n.sourcesExceptSunSchedule,
    detailName: l10n.sourcesShreeSaiDairy,
    mixed: true,
  ),
  _SourceItem(
    title: l10n.sourcesShreeSaiSorted,
    address: l10n.sourcesAddressShort,
    schedule: l10n.sourcesSecondWedSchedule,
    detailName: l10n.sourcesShreeSaiDairy,
  ),
  _SourceItem(
    title: l10n.sourcesMahavirSorted,
    address: l10n.sourcesAddressShort,
    schedule: l10n.sourcesExtraPickupSchedule,
    detailName: l10n.sourcesMahavirPaperMill,
    tab: 1,
  ),
];

class _SourceCard extends StatelessWidget {
  const _SourceCard({
    required this.item,
    required this.highlighted,
    required this.onTap,
  });

  final _SourceItem item;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,

            borderRadius: BorderRadius.circular(12),
            boxShadow: _shadow,
          ),
          // Amber strip: the source waits for a route (Unassigned).
          child: ModuleStatusAccent(
            color: AppStatusColors.pending,
            radius: 11,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: DriverTextStyles.semibold18.copyWith(
                            color: DriverColors.neutral900,
                          ),
                        ),
                      ),
                      SvgPicture.asset(
                        'assets/icons/supervisor/flags/arrow_muted.svg',
                        package: _assetPackage,
                        width: 13,
                        height: 13,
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
                        _SourceInfoRow(
                          asset: 'assets/icons/supervisor/home/trip.svg',
                          value: item.address,
                        ),
                        const SizedBox(height: 4),
                        _SourceInfoRow(
                          asset: '$_iconRoot/clock.svg',
                          value: item.schedule,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppStatusColors.pendingSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          '$_iconRoot/unassigned.svg',
                          package: _assetPackage,
                          width: 20,
                          height: 20,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.sourcesUnassignedStatus,
                          style: DriverTextStyles.semibold12.copyWith(
                            color: AppStatusColors.pendingText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SourceInfoRow extends StatelessWidget {
  const _SourceInfoRow({required this.asset, required this.value});

  final String asset;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: SvgPicture.asset(asset, package: _assetPackage),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DriverTextStyles.medium13.copyWith(
              color: DriverColors.neutral700,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptySources extends StatelessWidget {
  const _EmptySources({required this.l10n, this.message});

  final DriverLocalizations l10n;

  /// Replaces the Sources tab's message (the Extra pickups tab's own).
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Transform.translate(
        offset: const Offset(0, -36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Opacity(
              opacity: .4,
              child: Image.asset(
                '$_imageRoot/empty_truck.png',
                package: _assetPackage,
                width: 285,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              message ?? l10n.sourcesEmptyMessage,
              key: const Key('supervisor-sources-empty'),
              textAlign: TextAlign.center,
              style: DriverTextStyles.semibold16.copyWith(
                color: DriverColors.neutral400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Add to route with no active route: a vector icon and "No data found".
class _NoRoutes extends StatelessWidget {
  const _NoRoutes({required this.l10n});

  final DriverLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    // Centred in the room below the back button and above the buttons.
    final room = MediaQuery.sizeOf(context).height - 280;
    return SizedBox(
      key: const Key('supervisor-assign-no-routes'),
      width: double.infinity,
      height: room < 320 ? 320 : room,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              '$_iconRoot/no_routes.svg',
              package: _assetPackage,
              width: 120,
              height: 120,
            ),
            const SizedBox(height: 24),
            Text(
              l10n.sourcesNoRoutesTitle,
              textAlign: TextAlign.center,
              style: DriverTextStyles.bold24.copyWith(
                color: DriverColors.neutral950,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.sourcesNoRoutesMessage,
              textAlign: TextAlign.center,
              style: DriverTextStyles.medium14.copyWith(
                color: DriverColors.neutral700,
                height: 18 / 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourcesBackButton extends StatelessWidget {
  const _SourcesBackButton({this.title});

  /// Shown beside the button, as on the module's other screens.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    if (title == null) return _button(context);
    return Row(
      children: [
        _button(context),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DriverTextStyles.semibold20.copyWith(
              color: DriverColors.neutral950,
            ),
          ),
        ),
      ],
    );
  }

  Widget _button(BuildContext context) {
    return Material(
      color: DriverColors.primary500,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => Navigator.maybePop(context),
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: SvgPicture.asset(
              '$_iconRoot/back.svg',
              package: _assetPackage,
            ),
          ),
        ),
      ),
    );
  }
}

/// The pickup point's name and its material (Mixed or Sorted).
class _SourceIdentityCard extends StatelessWidget {
  const _SourceIdentityCard({
    required this.name,
    required this.material,
    required this.mixed,
  });

  final String name;
  final String material;
  final bool mixed;

  @override
  Widget build(BuildContext context) => DetailCard(
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: DriverColors.primary100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.storefront_outlined,
            color: DriverColors.primary500,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: DriverTextStyles.semibold18.copyWith(
                  color: DriverColors.neutral950,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: mixed
                      ? DriverColors.orangeLight
                      : DriverColors.purpleLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  material,
                  style: DriverTextStyles.bold12.copyWith(
                    color: mixed ? DriverColors.orange : DriverColors.purple,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Address (with Open in Google Maps), schedule, phone and, for sorted
/// material, its items. Live: a fact the server sent empty is left out;
/// the design shows its samples.
class _SourceFactsCard extends StatelessWidget {
  const _SourceFactsCard({required this.l10n, required this.mixed, this.live});

  final DriverLocalizations l10n;
  final bool mixed;
  final LiveSource? live;

  @override
  Widget build(BuildContext context) {
    final live = this.live;
    final address = live == null ? l10n.sourcesFullAddress : live.address;
    final facts = moduleDetailFacts([
      (
        l10n.sourcesSchedule,
        live == null ? l10n.sourcesMonThuSchedule : live.schedule,
      ),
      // Live: the person is in Call the person below.
      if (live == null) (l10n.sourcesContactNumber, l10n.sourcesPhone),
      if (!mixed)
        (
          l10n.sourcesMaterial,
          live == null ? l10n.sourcesMaterialsList : live.items.join(', '),
        ),
    ]);
    final maps = GestureDetector(
      key: const Key('source-open-maps'),
      onTap: live == null
          ? null
          : () => MapLauncher.open(
              context,
              lat: live.lat,
              lng: live.lng,
              label: live.name,
            ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            SharedIcons.location,
            width: 20,
            height: 20,
            colorFilter: SharedIcons.tint(DriverColors.primary500),
          ),
          const SizedBox(width: 6),
          // A long translation wraps instead of running off the card.
          Flexible(
            child: Text(
              l10n.sourcesOpenMaps,
              style: DriverTextStyles.bold14.copyWith(
                color: DriverColors.primary500,
                decoration: TextDecoration.underline,
                decorationColor: DriverColors.primary500,
              ),
            ),
          ),
        ],
      ),
    );
    return DetailSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (address.trim().isNotEmpty)
            ModuleDetailFact(
              label: l10n.sourcesAddress,
              value: address.trim(),
              action: maps,
            )
          else
            Align(alignment: Alignment.centerLeft, child: maps),
          if (facts.isNotEmpty) ...[
            const Divider(height: 24, color: DriverColors.cool300),
            for (final (i, fact) in facts.indexed) ...[
              if (i > 0) const SizedBox(height: 12),
              ModuleDetailFact(label: fact.$1, value: fact.$2),
            ],
          ],
        ],
      ),
    );
  }
}

class _RouteData {
  const _RouteData(this.name, this.vehicle, this.time, this.assigned);

  final String name;
  final String vehicle;
  final String time;
  final String assigned;
  final bool disabled = false;
}

class _RouteChoiceCard extends StatelessWidget {
  const _RouteChoiceCard({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _RouteData data;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: data.disabled ? .5 : 1,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,

              border: Border.all(
                color: selected ? DriverColors.primary500 : Colors.transparent,
              ),
              borderRadius: BorderRadius.circular(10),
              boxShadow: _shadow,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(
                        'assets/images/driver/pickup/pet_empty.png',
                        package: _assetPackage,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        data.name,
                        style: DriverTextStyles.semibold16.copyWith(
                          color: DriverColors.neutral950,
                        ),
                      ),
                    ),
                    Container(
                      width: 20,
                      height: 20,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: DriverColors.neutral400),
                      ),
                      child: selected
                          ? const DecoratedBox(
                              decoration: BoxDecoration(
                                color: DriverColors.primary500,
                                shape: BoxShape.circle,
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
                if (selected) ...[
                  const SizedBox(height: 16),
                  _RouteInfoRow(
                    icon: '$_iconRoot/truck.svg',
                    text: data.vehicle,
                  ),
                  const SizedBox(height: 12),
                  _RouteInfoRow(
                    icon: 'assets/icons/route_detail/clock.svg',
                    text: data.time,
                  ),
                  const SizedBox(height: 12),
                  _RouteInfoRow(
                    icon: '$_iconRoot/store.svg',
                    text: data.assigned,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteInfoRow extends StatelessWidget {
  const _RouteInfoRow({required this.icon, required this.text});

  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: DriverColors.cool100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            padding: const EdgeInsets.all(5),
            decoration: const BoxDecoration(
              color: DriverColors.primary100,
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(icon, package: _assetPackage),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: DriverTextStyles.medium14.copyWith(
                color: DriverColors.neutral950,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

List<PickupSupervisorBottomNavItem> _standaloneNavigationItems(
  DriverLocalizations l10n,
) => [
  PickupSupervisorBottomNavItem(
    title: l10n.supervisorHome,
    selectedIcon: '$_homeIconRoot/nav_home.svg',
    unselectedIcon: '$_homeIconRoot/nav_home.svg',
    page: const SizedBox.shrink(),
    pageKey: 'home',
    roles: const {PickupSupervisorModuleRole.pickupSupervisor},
  ),
  PickupSupervisorBottomNavItem(
    title: l10n.sourcesNavLabel,
    selectedIcon: '$_homeIconRoot/nav_trips.svg',
    unselectedIcon: '$_homeIconRoot/nav_trips.svg',
    page: const SizedBox.shrink(),
    pageKey: 'sources',
    roles: const {PickupSupervisorModuleRole.pickupSupervisor},
  ),
  PickupSupervisorBottomNavItem(
    title: l10n.sourcesRoutesNavLabel,
    selectedIcon: '$_homeIconRoot/nav_sources.svg',
    unselectedIcon: '$_homeIconRoot/nav_sources.svg',
    page: const SizedBox.shrink(),
    pageKey: 'routes',
    roles: const {PickupSupervisorModuleRole.pickupSupervisor},
  ),
  PickupSupervisorBottomNavItem(
    title: l10n.sourcesProfileNavLabel,
    selectedIcon: '$_homeIconRoot/nav_profile.svg',
    unselectedIcon: '$_homeIconRoot/nav_profile.svg',
    page: const SizedBox.shrink(),
    pageKey: 'profile',
    roles: const {PickupSupervisorModuleRole.pickupSupervisor},
  ),
];
