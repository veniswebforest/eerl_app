import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/widgets/module_status_accent.dart';
import 'package:pickup_supervisor/core/widgets/module_empty_state.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/utils/module_date_format.dart';
import 'package:pickup_supervisor/core/widgets/module_count_chip.dart';
import 'package:pickup_supervisor/core/widgets/module_header.dart';
import 'package:pickup_supervisor/core/widgets/module_page.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_directory_widgets.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/data/requests_live_data.dart'
    show requestDay;
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_sources_screens.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// One of my pickup points (Active or Paused), as the list shows it.
class LivePickupPoint {
  const LivePickupPoint({
    required this.id,
    required this.name,
    required this.mixed,
    required this.area,
    required this.address,
    required this.schedule,
    required this.category,
    required this.paused,
    this.routeName,
    this.lastPickupOn,
    this.missed = 0,
  });

  /// The day of the last pickup (`YYYY-MM-DD`); null: none yet.
  final String? lastPickupOn;

  /// Due pickups whose day passed without one.
  final int missed;

  final String id;
  final String name;
  final bool mixed;
  final String area;
  final String address;
  final String schedule;

  /// DAILY | WEEKLY | BI_WEEKLY | MONTHLY | ON_CALL | ONE_TIME, or null.
  final String? category;
  final bool paused;

  /// The route it is on; null: unassigned.
  final String? routeName;

  static Future<List<LivePickupPoint>> load(
    OutboundLiveSession session,
  ) async => [
    for (final r in await session.queries.supervisorPickupPoints())
      LivePickupPoint(
        id: r['id']! as String,
        name: r['name'] as String? ?? '',
        mixed: r['material_mode'] != 'SORTED',
        area: r['area_name'] as String? ?? '',
        address: r['address'] as String? ?? '',
        schedule: r['schedule_summary'] as String? ?? '',
        category: r['pickup_category'] as String?,
        paused: r['status'] == 'PAUSED',
        routeName: r['route_name'] as String?,
        lastPickupOn: r['last_pickup_on'] as String?,
        missed: (r['missed'] as num?)?.toInt() ?? 0,
      ),
  ];
}

/// My pickup points (Home › My pickup points): every Active and Paused
/// pickup point of mine, by category, with search. Each opens its detail.
class PickupSupervisorPickupPointsScreen extends StatelessWidget {
  const PickupSupervisorPickupPointsScreen({super.key, this.initialCategory});

  /// Opens on this category (DAILY, WEEKLY …); null: all.
  final String? initialCategory;

  @override
  Widget build(BuildContext context) => DriverLocalizationScope(
    child: OutboundLiveBuilder<List<LivePickupPoint>>(
      pullToRefresh: true,
      load: LivePickupPoint.load,
      fallback: _PointsView(points: const [], initialCategory: initialCategory),
      builder: (context, points, _) =>
          _PointsView(points: points, initialCategory: initialCategory),
    ),
  );
}

class _PointsView extends StatefulWidget {
  const _PointsView({required this.points, this.initialCategory});

  final List<LivePickupPoint> points;
  final String? initialCategory;

  @override
  State<_PointsView> createState() => _PointsViewState();
}

class _PointsViewState extends State<_PointsView> {
  late String? _category = widget.initialCategory;
  final _search = TextEditingController();

  /// ON_CALL also holds one-time points (as the Home card counts them).
  static const _categories = [
    'DAILY',
    'WEEKLY',
    'BI_WEEKLY',
    'MONTHLY',
    'ON_CALL',
  ];

  static bool _inCategory(LivePickupPoint p, String? category) =>
      category == null ||
      p.category == category ||
      (category == 'ON_CALL' && p.category == 'ONE_TIME');

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _label(DriverLocalizations l10n, String? category) =>
      switch (category) {
        null => l10n.cpFilterAll,
        'DAILY' => l10n.supervisorDaily,
        'WEEKLY' => l10n.supervisorWeekly,
        'BI_WEEKLY' => l10n.supervisorBiWeekly,
        'MONTHLY' => l10n.supervisorMonthly,
        'ONE_TIME' => l10n.psOneTime,
        _ => l10n.supervisorOnCall,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final query = _search.text.trim().toLowerCase();
    final points = widget.points;
    final shown = points
        .where((p) => _inCategory(p, _category))
        .where(
          (p) =>
              query.isEmpty ||
              p.name.toLowerCase().contains(query) ||
              p.area.toLowerCase().contains(query),
        )
        .toList(growable: false);
    return ModulePage(
      key: const Key('supervisor-pickup-points-screen'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ModuleHeader(
            title: l10n.supervisorPickupPoints,
            subtitle: points.isEmpty
                ? l10n.liveNoneInAreaYet
                : l10n.livePickupPointsCount(points.length),
          ),
          const SizedBox(height: 16),
          DriverLabourSearchField(
            hint: l10n.sourcesSearchHint,
            controller: _search,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final category in <String?>[null, ..._categories])
                ModuleCountChip(
                  key: Key('pickup-points-filter-${category ?? 'ALL'}'),
                  horizontalPadding: 10,
                  label: _label(l10n, category),
                  count: l10n.number(
                    points.where((p) => _inCategory(p, category)).length,
                  ),
                  selected: _category == category,
                  onTap: () => setState(() => _category = category),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: points.isEmpty
                // Figma PS-M01 My Pickup Points · Empty.
                ? ModuleEmptyState(
                    key: const Key('pickup-points-none'),
                    expand: true,
                    illustration: const MapEmptyIllustration(),
                    title: l10n.liveNoPickupPointsYet,
                    message: l10n.liveNoPickupPointsYetBody,
                  )
                : shown.isEmpty
                ? ModuleEmptyState(
                    key: const Key('pickup-points-empty'),
                    expand: true,
                    illustration: const MapEmptyIllustration(),
                    title: l10n.psNoMatch,
                    message: l10n.psNoMatchBody,
                  )
                : ModuleSideBleed(
                    child: ListView.separated(
                      key: const Key('pickup-points-list'),
                      clipBehavior: Clip.none,
                      padding: const EdgeInsets.only(top: 4, bottom: 8),
                      itemCount: shown.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _AreaGroup(
                        // Docs: grouped by area (the list comes in that
                        // order); the first point of an area carries its name.
                        area: i == 0 || shown[i].area != shown[i - 1].area
                            ? (shown[i].area.isEmpty
                                  ? l10n.psNoArea
                                  : shown[i].area)
                            : null,
                        first: i == 0,
                        child: _PointCard(
                          key: Key('pickup-point-${shown[i].id}'),
                          point: shown[i],
                          category: shown[i].category == null
                              ? null
                              : _label(l10n, shown[i].category),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  PickupSupervisorSourceDetailScreen(
                                    mixed: shown[i].mixed,
                                    sourceName: shown[i].name,
                                    sourceId: shown[i].id,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AreaGroup extends StatelessWidget {
  const _AreaGroup({
    required this.area,
    required this.first,
    required this.child,
  });

  /// The area's name above its first point; null for the others.
  final String? area;
  final bool first;
  final Widget child;

  @override
  Widget build(BuildContext context) => area == null
      ? child
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.only(top: first ? 0 : 4, bottom: 8),
              child: Text(
                area!,
                style: DriverTextStyles.semibold14.copyWith(
                  color: DriverColors.neutral700,
                ),
              ),
            ),
            child,
          ],
        );
}

class _PointCard extends StatelessWidget {
  const _PointCard({
    super.key,
    required this.point,
    required this.category,
    required this.onTap,
  });

  final LivePickupPoint point;
  final String? category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    Widget tag(String text, Color background, Color foreground) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(48),
      ),
      child: Text(
        text,
        style: DriverTextStyles.semibold12.copyWith(color: foreground),
      ),
    );
    Widget line(String text) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: DriverTextStyles.medium14.copyWith(
          color: DriverColors.neutral700,
        ),
      ),
    );
    return ModuleStatusStrip(
      // Paused purple, unassigned amber, on a route green: as its tags.
      color: point.paused
          ? DriverColors.purple600
          : point.routeName == null
          ? AppStatusColors.pending
          : DriverColors.primary500,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F000000),
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${point.name} · '
                  '${point.mixed ? l10n.sourcesMixed : l10n.sourcesSorted}',
                  style: DriverTextStyles.semibold16.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
                // The area is the heading above.
                if (point.address.isNotEmpty) line(point.address),
                if (point.schedule.isNotEmpty) line(point.schedule),
                if (requestDay(point.lastPickupOn).isNotEmpty)
                  line(l10n.psLastPickup(requestDay(point.lastPickupOn))),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ?category == null
                        ? null
                        : tag(
                            category!,
                            DriverColors.cool100,
                            DriverColors.neutral700,
                          ),
                    point.routeName == null
                        ? tag(
                            l10n.sourcesUnassignedStatus,
                            AppStatusColors.pendingSoft,
                            AppStatusColors.pendingText,
                          )
                        : tag(
                            point.routeName!,
                            DriverColors.primary50,
                            DriverColors.primary500,
                          ),
                    if (point.missed > 0)
                      tag(
                        l10n.psMissedCount(point.missed),
                        DriverColors.red50,
                        DriverColors.red600,
                      ),
                    if (point.paused)
                      tag(
                        l10n.rdLegendPaused,
                        DriverColors.purple50,
                        DriverColors.purple600,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
