import 'dart:math';

import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/utils/module_date_format.dart';
import 'package:pickup_supervisor/core/widgets/module_count_chip.dart';
import 'package:pickup_supervisor/core/widgets/module_empty_state.dart';
import 'package:pickup_supervisor/core/widgets/module_header.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_mock_data.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_models.dart';
import 'package:pickup_supervisor/features/collection_report/widgets/collection_report_text.dart';
import 'package:pickup_supervisor/features/collection_report/widgets/look_at_widgets.dart';
import 'package:pickup_supervisor/features/route_detail/data/route_detail_live_data.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_mock_data.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_models.dart';
import 'package:pickup_supervisor/features/stop_detail/view/stop_detail_screen.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:pickup_supervisor/core/layout/driver_layout.dart';

/// PS-M01 Stops to look at: Missed, Cancelled and 0 kg pickup points for a
/// period. Opens from the home tiles and from the report's last section; the
/// pills switch between the three outcomes.
class StopsToLookAtScreen extends StatelessWidget {
  const StopsToLookAtScreen({
    super.key,
    required this.data,
    this.initialOutcome = LookAtOutcome.missed,
  });

  final CollectionReportData data;
  final LookAtOutcome initialOutcome;

  @override
  Widget build(BuildContext context) => DriverLocalizationScope(
    child: _StopsToLookAtView(data: data, initialOutcome: initialOutcome),
  );
}

class _StopsToLookAtView extends StatefulWidget {
  const _StopsToLookAtView({required this.data, required this.initialOutcome});

  final CollectionReportData data;
  final LookAtOutcome initialOutcome;

  @override
  State<_StopsToLookAtView> createState() => _StopsToLookAtViewState();
}

class _StopsToLookAtViewState extends State<_StopsToLookAtView> {
  late LookAtOutcome _outcome = widget.initialOutcome;

  int _count(LookAtOutcome o) =>
      widget.data.lookAt.firstWhere((r) => r.outcome == o).count;

  Future<void> _openStop(LookAtStop s) async {
    final session = OutboundLiveSession.of(context);
    if (widget.data.lookAtStops != null) {
      // Live: the stop as its trip shows it (no trip: nothing to open).
      final tripId = s.tripId;
      if (session == null || tripId == null) return;
      final l10n = DriverLocalizations.of(context);
      final trip = await LiveTripDetail.load(session, tripId, l10n);
      final stops = trip?.stops ?? const <RouteStop>[];
      final index = stops.indexWhere((stop) => stop.id == s.stopId);
      if (trip == null || index < 0 || !mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => StopDetailScreen(
            stop: stops[index],
            tripState: trip.state,
            summary: trip.summary,
            stopNumber: index + 1,
            totalStops: stops.length,
            tripDate: trip.tripDateLabel,
          ),
        ),
      );
      return;
    }
    final found = RouteDetailMockData.lookAtStop(s.name, switch (_outcome) {
      LookAtOutcome.missed => StopStatus.missed,
      LookAtOutcome.cancelledBySource => StopStatus.cancelledBySource,
      LookAtOutcome.zeroKg => StopStatus.zeroKg,
    });
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => StopDetailScreen(
          stop: found.stop,
          tripState: found.state,
          summary: found.summary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    // Live: every stop behind the count; the design: its samples.
    final liveStops = widget.data.lookAtStops?[_outcome];
    final all = liveStops ?? CollectionReportMockData.lookAtStops[_outcome]!;
    final stops =
        liveStops ?? all.take(min(_count(_outcome), all.length)).toList();
    return Scaffold(
      key: const Key('stops-to-look-at-screen'),
      backgroundColor: DriverColors.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: DriverLayout.pageMaxWidth,
            ),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                18,
                20,
                MediaQuery.paddingOf(context).bottom + 24,
              ),
              children: [
                ModuleHeader(
                  title: l10n.rpStopsToLook,
                  subtitle: l10n.rangeLabel(widget.data.range),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final o in LookAtOutcome.values)
                      ModuleCountChip(
                        key: Key('look-at-tab-${o.name}'),
                        horizontalPadding: 10,
                        label: l10n.outcomeTabLabel(o),
                        count: l10n.number(_count(o)),
                        selected: o == _outcome,
                        onTap: () => setState(() => _outcome = o),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (stops.isEmpty)
                  // Figma PS-M01 Stops to Look At · Empty.
                  ModuleEmptyState(
                    key: Key('look-at-empty-${_outcome.name}'),
                    illustration: const TruckEmptyIllustration(),
                    title: switch (_outcome) {
                      LookAtOutcome.missed => l10n.liveLookAtEmptyMissed,
                      LookAtOutcome.cancelledBySource =>
                        l10n.liveLookAtEmptyCancelled,
                      LookAtOutcome.zeroKg => l10n.liveLookAtEmptyZeroKg,
                    },
                    message: switch (_outcome) {
                      LookAtOutcome.missed => l10n.liveLookAtEmptyMissedBody,
                      LookAtOutcome.cancelledBySource =>
                        l10n.liveLookAtEmptyCancelledBody,
                      LookAtOutcome.zeroKg => l10n.liveLookAtEmptyZeroKgBody,
                    },
                  ),
                for (final (i, s) in stops.indexed) ...[
                  if (i > 0) const SizedBox(height: 16),
                  LookAtStopCard(
                    key: Key('look-at-stop-$i'),
                    stop: s,
                    outcome: _outcome,
                    onTap: () => _openStop(s),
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
