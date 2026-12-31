import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'dart:math' as math;

import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:pickup_supervisor/core/layout/driver_layout.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/widgets/module_status_accent.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/core/utils/ist_date_time.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/utils/map_launcher.dart';
import 'package:pickup_supervisor/core/utils/contact_launcher.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_dashboard_widgets.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_pickup_form_widgets.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_stops_widgets.dart';
import 'package:pickup_supervisor/features/route_detail/data/route_detail_live_data.dart'
    show reasonLabel;
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

const _package = 'pickup_supervisor';
const _assets = 'assets/icons/driver/trip_summary';

enum DriverWarehouseHandoverStatus { form, waiting, received }

class DriverTripSummaryScreen extends StatelessWidget {
  const DriverTripSummaryScreen({super.key, this.tripId});

  /// The live trip; null shows the design preview.
  final String? tripId;

  @override
  Widget build(BuildContext context) {
    final id = tripId;
    return DriverLocalizationScope(
      child: id == null
          ? const _TripSummaryView()
          : OutboundLiveBuilder<_LiveTripSummary?>(
              load: (session) => _LiveTripSummary.load(session, id),
              fallback: const _TripSummaryView(),
              builder: (context, data, _) => _TripSummaryView(live: data),
            ),
    );
  }
}

/// The trip's totals for Trip summary and Hand over (outbound doc, Driver
/// screens · Trip summary, Hand over, Waiting, Received).
class _LiveTripSummary {
  const _LiveTripSummary({
    required this.trip,
    required this.lines,
    required this.status,
    required this.mixedKg,
    this.warehousePhone,
    this.warehouseLat,
    this.warehouseLng,
    this.warehouseAddress,
    this.tripIndex = 1,
    this.notCollected = const [],
  });

  /// `warehouses.address`, under the name on the warehouse card.
  final String? warehouseAddress;

  /// The trip's place in the driver's day ("Trip 2 · at the warehouse").
  final int tripIndex;

  /// The 0 kg and Cancelled by source stops, for "Not collected (n)".
  final List<DriverStopLive> notCollected;

  /// The warehouse the load goes to: the hand-over row's, else the trip's.
  String get warehouseName {
    final name = status['warehouse_name'] as String?;
    return name != null && name.trim().isNotEmpty ? name : trip.warehouseName;
  }

  /// The warehouse in-charge's phone for Call warehouse; null hides it.
  final String? warehousePhone;

  /// The warehouse's map point (`warehouses.lat`, `lng`) for Open in Maps.
  final double? warehouseLat;
  final double? warehouseLng;

  final DriverTripLive trip;

  /// Mixed stops recorded on this phone: weight only, no line yet.
  final double mixedKg;

  /// "Your count (from the stops)": KG items first, then pieces; a Mixed
  /// stop counts by its weight until the server's line arrives.
  final List<(String, String)> lines;

  /// The hand-over row: status, weighbridge and the comparison.
  final Map<String, Object?> status;

  double get totalKg => trip.collectedKg + mixedKg;

  static Future<_LiveTripSummary?> load(
    OutboundLiveSession session,
    String tripId,
  ) async {
    final q = session.queries;
    final tripRow = await q.driverTrip(tripId);
    if (tripRow == null) return null;
    final counts = await q.handOverCount(tripId);
    final stops = await loadDriverTripStops(session, tripId);
    final mixed = stops
        .where((s) => s.status == 'COLLECTED' && s.entryLines.isEmpty)
        .fold<double>(0, (sum, s) => sum + (s.totalKg ?? 0));
    final location = await q.tripWarehouseLocation(tripId);
    final dayTrips = await q.driverHomeTrips();
    final position = dayTrips.indexWhere((row) => row['id'] == tripId);
    return _LiveTripSummary(
      tripIndex: position < 0 ? 1 : position + 1,
      notCollected: [
        for (final stop in stops)
          if (stop.status == 'NOT_COLLECTED' ||
              stop.status == 'SOURCE_CANCELLED')
            stop,
      ],
      warehouseAddress: location?['address'] as String?,
      mixedKg: mixed,
      trip: DriverTripLive.fromRow(tripRow),
      lines: [
        for (final row in counts)
          (
            row['item_name'] as String? ?? '',
            '${formatKg((row['quantity'] as num?)?.toDouble() ?? 0)} '
                '${row['unit'] == 'KG' ? 'kg' : 'pcs'}',
          ),
      ],
      status: await q.handOverStatus(tripId) ?? const {},
      warehousePhone:
          (await q.callWarehouse(tripId))?['in_charge_phone'] as String?,
      warehouseLat: (location?['lat'] as num?)?.toDouble(),
      warehouseLng: (location?['lng'] as num?)?.toDouble(),
    );
  }
}

/// The material rows, a Mixed row first (in the screen's language).
List<(String, String)> _lines(
  DriverLocalizations l10n,
  _LiveTripSummary live,
) => [
  if (live.mixedKg > 0)
    (l10n.mixedMaterial, l10n.liveKg(formatKg(live.mixedKg))),
  ...live.lines,
];

class _TripSummaryView extends StatelessWidget {
  const _TripSummaryView({this.live});

  final _LiveTripSummary? live;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return _DriverWarehousePage(
      scrollKey: const Key('driver-trip-summary'),
      title: live?.trip.routeName ?? l10n.tripOneSummary,
      onBack: () => Navigator.of(context).pop(),
      children: [
        _TripStatusCard(
          status: _TripVisualStatus.done,
          showCounts: true,
          trip: live?.trip,
        ),
        const SizedBox(height: 16),
        _MaterialTotalsCard(
          label: l10n.collectedOnTrip,
          total: live != null
              ? l10n.liveKg(formatKg(live!.totalKg))
              : l10n.tripCollectedTotal,
          rows: live != null ? _lines(l10n, live!) : _tripMaterialRows(l10n),
        ),
        const SizedBox(height: 16),
        _WarehouseCard(
          name: live?.warehouseName,
          address: live?.warehouseAddress,
          live: live != null,
          phone: live?.warehousePhone,
          lat: live?.warehouseLat,
          lng: live?.warehouseLng,
        ),
        const SizedBox(height: 16),
        if (live == null) ...[
          const _NotCollectedCard(),
          const SizedBox(height: 16),
        ] else if (live!.notCollected.isNotEmpty) ...[
          _NotCollectedCard(stops: live!.notCollected),
          const SizedBox(height: 16),
        ],
        DriverPrimaryButton(
          key: const Key('driver-handover-at-warehouse'),
          label: l10n.handOverAtWarehouse,
          icon: SvgPicture.asset('$_assets/check_white.svg', package: _package),
          radius: 12,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  DriverWarehouseHandoverScreen(tripId: live?.trip.id),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _FooterHint(text: l10n.warehouseGateInstruction),
      ],
    );
  }
}

class DriverWarehouseHandoverScreen extends StatelessWidget {
  const DriverWarehouseHandoverScreen({
    super.key,
    this.initialStatus = DriverWarehouseHandoverStatus.form,
    this.tripId,
    this.tripIndex,
  });

  final DriverWarehouseHandoverStatus initialStatus;

  /// The live trip; null shows the design preview.
  final String? tripId;

  /// The trip's place in the driver's day ("Trip 1 · received").
  final int? tripIndex;

  @override
  Widget build(BuildContext context) {
    final id = tripId;
    return DriverLocalizationScope(
      child: id == null
          ? _WarehouseHandoverView(initialStatus: initialStatus)
          : OutboundLiveBuilder<_LiveTripSummary?>(
              load: (session) => _LiveTripSummary.load(session, id),
              fallback: _WarehouseHandoverView(initialStatus: initialStatus),
              builder: (context, data, session) => _WarehouseHandoverView(
                initialStatus: initialStatus,
                live: data,
                session: session,
                tripIndex: tripIndex,
              ),
            ),
    );
  }
}

class _WarehouseHandoverView extends StatefulWidget {
  const _WarehouseHandoverView({
    required this.initialStatus,
    this.live,
    this.session,
    this.tripIndex,
  });

  final DriverWarehouseHandoverStatus initialStatus;
  final int? tripIndex;
  final _LiveTripSummary? live;
  final OutboundLiveSession? session;

  @override
  State<_WarehouseHandoverView> createState() => _WarehouseHandoverViewState();
}

class _WarehouseHandoverViewState extends State<_WarehouseHandoverView> {
  late DriverWarehouseHandoverStatus _status = widget.initialStatus;
  late final TextEditingController _bagsController = TextEditingController(
    text: widget.live == null ? DriverLocalizations.of(context).bagsCount : '',
  );
  bool _saving = false;

  /// The live screen follows the trip: handed over → Waiting until the
  /// warehouse weighs it (`weighed_at`), then Received.
  DriverWarehouseHandoverStatus get _shown {
    final live = widget.live;
    if (live == null) return _status;
    if (live.status['weighed_at'] != null) {
      return DriverWarehouseHandoverStatus.received;
    }
    if (live.trip.handedOver) return DriverWarehouseHandoverStatus.waiting;
    return _status;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.live == null && _bagsController.text.isEmpty) {
      _bagsController.text = DriverLocalizations.of(context).bagsCount;
    }
  }

  /// Hand over at the warehouse: Number of bags (0–10,000) is required.
  Future<void> _handOver() async {
    final live = widget.live;
    final session = widget.session;
    if (live == null || session == null) {
      setState(() => _status = DriverWarehouseHandoverStatus.waiting);
      return;
    }
    final bags = int.tryParse(_bagsController.text.trim());
    final overlay = AppTopNotification.overlayOf(context);
    final l10n = DriverLocalizations.of(context);
    if (bags == null || bags < 0 || bags > 10000) {
      ModuleToast.showOn(
        overlay,
        kind: ModuleToastKind.error,
        title: l10n.toastCheckDetails,
        message: l10n.toastBagsNeeded,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await session.change(
        () => session.writes.handOver(tripId: live.trip.id, bags: bags),
      );
      if (mounted) {
        setState(() => _status = DriverWarehouseHandoverStatus.waiting);
      }
    } on LocalWriteValidationException catch (error) {
      ModuleToast.showOn(
        overlay,
        kind: ModuleToastKind.error,
        title: l10n.toastHandoverNotSaved,
        message: error.message,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _bagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return switch (_shown) {
      DriverWarehouseHandoverStatus.form => _buildForm(l10n),
      DriverWarehouseHandoverStatus.waiting => _buildWaiting(l10n),
      DriverWarehouseHandoverStatus.received => _buildReceived(l10n),
    };
  }

  Widget _buildForm(DriverLocalizations l10n) {
    return _DriverWarehousePage(
      scrollKey: const Key('driver-warehouse-handover-form'),
      title: widget.live?.trip.routeName ?? l10n.handOverTripOne,
      onBack: () => Navigator.of(context).pop(),
      children: [
        _TripStatusCard(
          status: _TripVisualStatus.done,
          trip: widget.live?.trip,
        ),
        const SizedBox(height: 16),
        _MaterialTotalsCard(
          label: l10n.yourCountFromStops,
          total: widget.live != null
              ? l10n.liveKg(formatKg(widget.live!.totalKg))
              : l10n.tripCollectedTotal,
          rows: widget.live != null
              ? _lines(l10n, widget.live!)
              : _tripMaterialRows(l10n),
        ),
        const SizedBox(height: 16),
        _WarehouseCard(
          name: widget.live?.warehouseName,
          address: widget.live?.warehouseAddress,
          live: widget.live != null,
          phone: widget.live?.warehousePhone,
          lat: widget.live?.warehouseLat,
          lng: widget.live?.warehouseLng,
        ),
        const SizedBox(height: 16),
        _SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DriverRequiredLabel(label: l10n.numberOfBags),
              const SizedBox(height: 10),
              DriverEditableValueField(
                key: const Key('driver-bags-field'),
                controller: _bagsController,
                prefix: l10n.bagsUnit,
                placeholder: l10n.bagsCount,
                allowDecimal: false,
                height: 48,
              ),
              const SizedBox(height: 10),
              Text(
                l10n.bagsHelp,
                style: DriverTextStyles.medium12.copyWith(
                  color: DriverColors.neutral500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        DriverPrimaryButton(
          key: const Key('driver-confirm-handover'),
          label: l10n.handOver,
          icon: SvgPicture.asset('$_assets/check_white.svg', package: _package),
          radius: 12,
          onPressed: _saving ? null : _handOver,
        ),
        const SizedBox(height: 12),
        _FooterHint(text: l10n.warehouseWeighInstruction),
      ],
    );
  }

  Widget _buildWaiting(DriverLocalizations l10n) {
    return _DriverWarehousePage(
      scrollKey: const Key('driver-warehouse-waiting'),
      title: widget.live != null
          ? l10n.liveTripAtWarehouse(widget.tripIndex ?? widget.live!.tripIndex)
          : l10n.tripAtWarehouse,
      onBack: () => Navigator.of(context).pop(),
      children: [
        _TripStatusCard(
          status: _TripVisualStatus.waiting,
          trip: widget.live?.trip,
        ),
        const SizedBox(height: 16),
        _MaterialTotalsCard(
          label: l10n.youHandedOver,
          total: widget.live != null
              ? l10n.liveKg(formatKg(widget.live!.totalKg))
              : l10n.handedOverTotal,
          rows: widget.live != null
              ? _lines(l10n, widget.live!)
              : _tripMaterialRows(l10n),
        ),
        const SizedBox(height: 16),
        _WarehouseCard(
          name: widget.live?.warehouseName,
          address: widget.live?.warehouseAddress,
          live: widget.live != null,
          phone: widget.live?.warehousePhone,
          lat: widget.live?.warehouseLat,
          lng: widget.live?.warehouseLng,
        ),
        const SizedBox(height: 16),
        DriverPrimaryButton(
          key: const Key('driver-waiting-back-home'),
          label: l10n.backToHome,
          radius: 12,
          onPressed: () => _backHome(context),
        ),
        const SizedBox(height: 16),
        _FooterHint(text: _handedOverHint(l10n)),
      ],
    );
  }

  Widget _buildReceived(DriverLocalizations l10n) {
    return _DriverWarehousePage(
      scrollKey: const Key('driver-warehouse-received'),
      title: widget.live != null
          ? l10n.liveTripReceivedTitle(
              widget.tripIndex ?? widget.live!.tripIndex,
            )
          : l10n.tripReceived,
      onBack: () => Navigator.of(context).pop(),
      children: [
        _TripStatusCard(
          status: _TripVisualStatus.received,
          trip: widget.live?.trip,
        ),
        const SizedBox(height: 16),
        _MaterialTotalsCard(
          label: l10n.weighbridgeEnteredByWarehouse,
          total: widget.live != null
              ? l10n.liveKg(_kg(widget.live!.status['net_kg']))
              : l10n.warehouseReceivedTotal,
          rows: widget.live != null
              ? [
                  (
                    l10n.withLoadGross,
                    l10n.liveKg(_kg(widget.live!.status['gross_kg'])),
                  ),
                  (
                    l10n.emptyVehicle,
                    l10n.liveKg(_kg(widget.live!.status['empty_kg'])),
                  ),
                  (
                    l10n.netWeight,
                    l10n.liveKg(_kg(widget.live!.status['net_kg'])),
                  ),
                  (
                    l10n.bagsReceived,
                    '${widget.live!.status['bags_received'] ?? '—'}',
                  ),
                ]
              : [
                  (l10n.withLoadGross, l10n.weight8940Kg),
                  (l10n.emptyVehicle, l10n.weight7700Kg),
                  (l10n.netWeight, l10n.weight1240Kg),
                  (l10n.bagsReceived, l10n.bagsCount),
                  (l10n.eWasteCounted, l10n.count25Pcs),
                ],
        ),
        const SizedBox(height: 16),
        _ComparisonCard(l10n: l10n, status: widget.live?.status),
        const SizedBox(height: 16),
        DriverPrimaryButton(
          key: const Key('driver-received-back-home'),
          label: l10n.backToHome,
          radius: 12,
          onPressed: () => _backHome(context),
        ),
        const SizedBox(height: 16),
        _FooterHint(text: _receivedBy(l10n)),
      ],
    );
  }

  /// "Handed over at 11:20 am. The Warehouse Incharge is weighing …" (IST).
  String _handedOverHint(DriverLocalizations l10n) {
    final status = widget.live?.status;
    if (status == null) return l10n.waitingWarehouseInstruction;
    final at = DateTime.tryParse('${status['handed_over_at'] ?? ''}');
    final ist = at == null ? null : (at.isUtc ? IstDateTime.fromUtc(at) : at);
    if (ist == null) return l10n.liveWeighingNoTime;
    return l10n.liveHandedOverAt(
      formatClock(
        '${ist.hour.toString().padLeft(2, '0')}:'
        '${ist.minute.toString().padLeft(2, '0')}',
      ),
    );
  }

  /// "Received at 11:42 am by Mehul Shah, Warehouse Incharge. …" (IST).
  String _receivedBy(DriverLocalizations l10n) {
    final status = widget.live?.status;
    if (status == null) return l10n.receivedWarehouseInstruction;
    final at = DateTime.tryParse('${status['weighed_at'] ?? ''}');
    final ist = at == null ? null : (at.isUtc ? IstDateTime.fromUtc(at) : at);
    final time = ist == null
        ? '—'
        : formatClock(
            '${ist.hour.toString().padLeft(2, '0')}:'
            '${ist.minute.toString().padLeft(2, '0')}',
          );
    final name = status['weighed_by_name'] as String?;
    return l10n.liveReceivedBy(time, name ?? '—');
  }

  static String _kg(Object? value) =>
      value is num ? formatKg(value.toDouble()) : '—';

  void _backHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

enum _TripVisualStatus { done, waiting, received }

class _DriverWarehousePage extends StatelessWidget {
  const _DriverWarehousePage({
    required this.scrollKey,
    required this.title,
    required this.onBack,
    required this.children,
  });

  final Key scrollKey;
  final String title;
  final VoidCallback onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: DriverColors.background,
        body: Padding(
          // Scrolled content stays below the status bar.
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = DriverLayout.pageWidth(constraints.maxWidth);
              return Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: width,
                  height: constraints.maxHeight,
                  child: CustomScrollView(
                    key: scrollKey,
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          18,
                          20,
                          math.max(padding.bottom, 20),
                        ),
                        sliver: SliverList.list(
                          children: [
                            DriverStopsPageHeader(
                              title: title,
                              onBack: onBack,
                              backAsset:
                                  'assets/icons/driver/stops_v2/back.svg',
                            ),
                            const SizedBox(height: 24),
                            ...children,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TripStatusCard extends StatelessWidget {
  const _TripStatusCard({
    required this.status,
    this.showCounts = false,
    this.trip,
  });

  final _TripVisualStatus status;
  final bool showCounts;

  /// The live trip; null shows the design sample.
  final DriverTripLive? trip;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final isWaiting = status == _TripVisualStatus.waiting;
    final isReceived = status == _TripVisualStatus.received;
    final chipLabel = isWaiting
        ? l10n.waitingStatus
        : isReceived
        ? l10n.receivedStatus
        : l10n.allStopsDone;
    final chipColor = isWaiting
        ? AppStatusColors.pendingText
        : DriverColors.primary500;
    final chipIcon = isWaiting
        ? '$_assets/check_waiting.svg'
        : isReceived
        ? '$_assets/check_received.svg'
        : '$_assets/check_green.svg';
    final live = trip;
    final vehicle = live != null
        ? [
            if (live.vehicle.isNotEmpty) live.vehicle,
            if (isWaiting || isReceived)
              live.warehouseName
            else if (live.labourName != null)
              live.labourName!,
          ].join(' · ')
        : isWaiting
        ? l10n.vehicleAtWarehouseSince
        : isReceived
        ? l10n.vehicleAtWarehouse
        : l10n.vehicleCrew;
    final window = live != null
        ? '${live.shiftName} · ${formatClock(live.shiftStart)} – '
              '${formatClock(live.shiftEnd)}'
        : l10n.morningTripWindow;

    return _SurfaceCard(
      // Waiting amber, all done / received green: as its chip.
      accent: isWaiting ? AppStatusColors.pending : chipColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  window,
                  // Two lines, so the trip's end time is never cut off.
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DriverTextStyles.semibold16.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: isWaiting
                      ? AppStatusColors.pendingSoft
                      : DriverColors.primary50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(chipIcon, package: _package),
                    const SizedBox(width: 6),
                    Text(
                      chipLabel,
                      style: DriverTextStyles.semibold12.copyWith(
                        color: chipColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SvgPicture.asset('$_assets/truck.svg', package: _package),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  vehicle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DriverTextStyles.medium14.copyWith(
                    color: DriverColors.neutral900,
                  ),
                ),
              ),
            ],
          ),
          if (showCounts) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                _CountTile(
                  value: '${trip?.collected ?? 5}',
                  label: l10n.collected,
                  background: DriverColors.primary50,
                  valueColor: DriverColors.primary500,
                ),
                const SizedBox(width: 6),
                _CountTile(
                  value: '${trip?.pending ?? 0}',
                  label: l10n.pendingStatus,
                  background: AppStatusColors.pendingSoft,
                  valueColor: AppStatusColors.pendingText,
                ),
                const SizedBox(width: 6),
                _CountTile(
                  value: '${trip?.zeroKg ?? 1}',
                  label: l10n.zeroKg,
                  background: DriverColors.cool300,
                  valueColor: DriverColors.neutral800,
                ),
                const SizedBox(width: 6),
                _CountTile(
                  value: '${trip?.cancelled ?? 1}',
                  label: l10n.cancelled,
                  background: DriverColors.purple50,
                  valueColor: DriverColors.purple600,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({
    required this.value,
    required this.label,
    required this.background,
    required this.valueColor,
  });

  final String value;
  final String label;
  final Color background;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: DriverTextStyles.bold16.copyWith(color: valueColor),
            ),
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
      ),
    );
  }
}

class _MaterialTotalsCard extends StatelessWidget {
  const _MaterialTotalsCard({
    required this.label,
    required this.total,
    required this.rows,
  });

  final String label;
  final String total;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: DriverTextStyles.medium14.copyWith(
              color: DriverColors.neutral700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            total,
            style: DriverTextStyles.bold24.copyWith(
              color: DriverColors.neutral950,
            ),
          ),
          const SizedBox(height: 8),
          for (final row in rows) _ValueRow(label: row.$1, value: row.$2),
        ],
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = DriverColors.neutral950,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: DriverColors.cool300)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: DriverTextStyles.medium14.copyWith(
                color: DriverColors.neutral900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // A long value (Gujarati / Hindi status) wraps instead of pushing
          // the row past the card.
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: DriverTextStyles.semibold14.copyWith(color: valueColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _WarehouseCard extends StatelessWidget {
  const _WarehouseCard({
    this.name,
    this.address,
    this.phone,
    this.live = false,
    this.lat,
    this.lng,
  });

  /// `warehouses.address`; hidden when empty.
  final String? address;

  /// The warehouse's map point; Open in Maps opens it in Google Maps.
  final double? lat;
  final double? lng;

  /// The trip's warehouse; null shows the design preview.
  final String? name;

  /// `warehouses.in_charge_phone`: Call warehouse opens the dialer with it.
  final String? phone;

  /// Live screens hide Call warehouse when the in-charge has no phone.
  final bool live;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    // Live: Open in Maps needs the warehouse's map point, Call warehouse the
    // in-charge's phone (outbound doc: "NULL: hide the button").
    final showMaps = !live || (lat != null && lng != null);
    final showCall = !live || (phone ?? '').trim().isNotEmpty;
    return _SurfaceCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: DriverColors.primary50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SvgPicture.asset(
                  '$_assets/warehouse.svg',
                  package: _package,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dropAt,
                      style: DriverTextStyles.semibold12.copyWith(
                        color: DriverColors.primary500,
                      ),
                    ),
                    Text(
                      name ?? l10n.warehouseName,
                      style: DriverTextStyles.semibold18.copyWith(
                        color: DriverColors.neutral950,
                      ),
                    ),
                    if (name == null ||
                        (live && (address ?? '').trim().isNotEmpty))
                      Text(
                        name == null
                            ? l10n.warehouseAddressDistance
                            : address!.trim(),
                        key: name == null
                            ? null
                            : const Key('driver-warehouse-address'),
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
          if (showMaps || showCall) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (showMaps)
                  Expanded(
                    child: _WarehouseAction(
                      key: const Key('driver-open-warehouse-map'),
                      label: l10n.openInMaps,
                      asset: '$_assets/navigation.svg',
                      onPressed: live
                          ? () => MapLauncher.open(
                              context,
                              lat: lat,
                              lng: lng,
                              label: name,
                            )
                          : null,
                    ),
                  ),
                if (showMaps && showCall) const SizedBox(width: 12),
                if (showCall)
                  Expanded(
                    child: _WarehouseAction(
                      key: const Key('driver-call-warehouse'),
                      label: l10n.callWarehouse,
                      asset: '$_assets/phone.svg',
                      onPressed: () => ContactLauncher.call(context, phone),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _WarehouseAction extends StatelessWidget {
  const _WarehouseAction({
    super.key,
    required this.label,
    required this.asset,
    this.onPressed,
  });

  final String label;
  final String asset;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: OutlinedButton.icon(
        onPressed: onPressed ?? () {},
        icon: SvgPicture.asset(asset, package: _package),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          foregroundColor: DriverColors.primary500,
          side: const BorderSide(color: DriverColors.primary500),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: DriverTextStyles.bold14,
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
      ),
    );
  }
}

class _NotCollectedCard extends StatelessWidget {
  const _NotCollectedCard({this.stops});

  /// Live 0 kg and Cancelled by source stops; null shows the design sample.
  final List<DriverStopLive>? stops;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final stops = this.stops;
    if (stops != null) {
      return _SurfaceCard(
        key: const Key('driver-not-collected-card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.liveNotCollectedCount(stops.length),
              style: DriverTextStyles.semibold16.copyWith(
                color: DriverColors.neutral950,
              ),
            ),
            for (final stop in stops) ...[
              const SizedBox(height: 10),
              stop.status == 'NOT_COLLECTED'
                  ? _NotCollectedStop(
                      title: stop.sourceName,
                      chip: l10n.zeroKg,
                      reason:
                          reasonLabel(l10n, stop.zeroKgReason) ??
                          l10n.nothingToCollect,
                      asset: '$_assets/scale.svg',
                      background: DriverColors.cool300,
                      foreground: DriverColors.neutral800,
                    )
                  : _NotCollectedStop(
                      title: stop.sourceName,
                      chip: l10n.cancelledBySource,
                      reason: reasonLabel(l10n, stop.sourceCancelReason) ?? '',
                      asset: '$_assets/cancelled.svg',
                      background: DriverColors.purple50,
                      foreground: DriverColors.purple600,
                    ),
            ],
          ],
        ),
      );
    }
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.notCollectedTwo,
            style: DriverTextStyles.semibold16.copyWith(
              color: DriverColors.neutral950,
            ),
          ),
          const SizedBox(height: 10),
          _NotCollectedStop(
            title: l10n.cityBakery,
            chip: l10n.zeroKg,
            reason: l10n.noMaterialToday,
            asset: '$_assets/scale.svg',
            background: DriverColors.cool300,
            foreground: DriverColors.neutral800,
          ),
          const SizedBox(height: 10),
          _NotCollectedStop(
            title: l10n.xyzTextileMills,
            chip: l10n.cancelledBySource,
            reason: l10n.closedForStockTaking,
            asset: '$_assets/cancelled.svg',
            background: DriverColors.purple50,
            foreground: DriverColors.purple600,
          ),
        ],
      ),
    );
  }
}

class _NotCollectedStop extends StatelessWidget {
  const _NotCollectedStop({
    required this.title,
    required this.chip,
    required this.reason,
    required this.asset,
    required this.background,
    required this.foreground,
  });

  final String title;
  final String chip;
  final String reason;
  final String asset;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    // A slim bar in the status colour (0 kg slate, cancelled purple).
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 3,
            decoration: BoxDecoration(
              color: foreground,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: DriverTextStyles.semibold14.copyWith(
            color: DriverColors.neutral900,
          ),
        ),
        const SizedBox(height: 6),
        // The chip shows its whole label; the reason follows it and goes
        // to the next line when there is no room beside it.
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(asset, package: _package),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      chip,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: DriverTextStyles.semibold12.copyWith(
                        color: foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              reason,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: DriverTextStyles.medium12.copyWith(
                color: DriverColors.neutral700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({required this.l10n, this.status});

  final DriverLocalizations l10n;

  /// The trip's hand-over row; null shows the design preview.
  final Map<String, Object?>? status;

  static double? _num(Object? value) => value is num ? value.toDouble() : null;

  @override
  Widget build(BuildContext context) {
    final live = status;
    var yourCount = l10n.weight1260Kg;
    var net = l10n.weight1240Kg;
    var difference = l10n.weightDifference;
    var differenceColor = DriverColors.yellow700;
    if (live != null) {
      final driverKg = _num(live['driver_kg']);
      final netKg = _num(live['net_kg']);
      // The server's difference once it has both weights; until then the
      // same sum on the phone (net less your count).
      final varianceKg =
          _num(live['variance_kg']) ??
          (netKg != null && driverKg != null ? netKg - driverKg : null);
      final variancePct =
          _num(live['variance_pct']) ??
          (varianceKg != null && driverKg != null && driverKg > 0
              ? varianceKg / driverKg * 100
              : null);
      yourCount = driverKg == null ? '—' : l10n.liveKg(formatKg(driverKg));
      net = netKg == null ? '—' : l10n.liveKg(formatKg(netKg));
      if (varianceKg == null) {
        difference = '—';
      } else if (varianceKg.abs() < 0.005) {
        difference = l10n.liveNoDifference;
      } else {
        final kg = formatKg(varianceKg.abs());
        final pct = variancePct == null
            ? '—'
            : variancePct.abs().toStringAsFixed(1);
        difference = varianceKg < 0
            ? l10n.liveDifferenceLess(kg, pct)
            : l10n.liveDifferenceMore(kg, pct);
      }
      final flagged =
          live['variance_flagged'] == 1 || live['variance_flagged'] == true;
      differenceColor = flagged
          ? DriverColors.yellow700
          : DriverColors.neutral950;
    }
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.yourCountVsWeighbridge,
            style: DriverTextStyles.semibold16.copyWith(
              color: DriverColors.neutral950,
            ),
          ),
          const SizedBox(height: 10),
          _ValueRow(
            key: const Key('driver-compare-your-count'),
            label: l10n.yourCount,
            value: yourCount,
          ),
          _ValueRow(
            key: const Key('driver-compare-net'),
            label: l10n.weighbridgeNet,
            value: net,
          ),
          _ValueRow(
            key: const Key('driver-compare-difference'),
            label: l10n.difference,
            value: difference,
            valueColor: differenceColor,
          ),
        ],
      ),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({super.key, required this.child, this.accent});

  final Widget child;

  /// The status colour, as a strip down the left edge.
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: const EdgeInsets.all(12), child: child);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: DriverColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: DriverColors.shadow,
            offset: Offset(0, 2),
            blurRadius: 5,
          ),
        ],
      ),
      child: accent == null
          ? content
          : ModuleStatusAccent(color: accent!, child: content),
    );
  }
}

class _FooterHint extends StatelessWidget {
  const _FooterHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: DriverTextStyles.medium12.copyWith(color: DriverColors.neutral500),
    );
  }
}

List<(String, String)> _tripMaterialRows(DriverLocalizations l10n) => [
  (l10n.mixedWaste, l10n.weight635Kg),
  (l10n.petBottles, l10n.weight270Kg),
  (l10n.hdpeRigid, l10n.weight270Kg),
  (l10n.cardboard, l10n.weight85Kg),
  (l10n.eWaste, l10n.count25Pcs),
];
