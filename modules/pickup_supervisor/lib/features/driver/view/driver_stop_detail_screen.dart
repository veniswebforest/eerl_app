import 'dart:math' as math;

import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:pickup_supervisor/core/layout/driver_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pickup_supervisor/core/utils/contact_launcher.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/widgets/module_detail_page.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart';
import 'package:pickup_supervisor/features/driver/data/driver_stop_entry.dart';
import 'package:pickup_supervisor/features/driver/model/driver_pickup_stop.dart';
import 'package:pickup_supervisor/features/driver/view/driver_mixed_waste_form_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_gate_team_entry_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_nothing_to_collect_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_sorted_waste_form_screen.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_dashboard_widgets.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_stops_widgets.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

const _package = 'pickup_supervisor';
const _assets = 'assets/icons/driver/stop_detail_v2';

class DriverStopDetailScreen extends StatelessWidget {
  const DriverStopDetailScreen({
    super.key,
    this.pickupType = DriverPickupType.sorted,
    this.stopId,
    this.tripId,
  });

  final DriverPickupType pickupType;

  /// The live stop; null shows the design preview.
  final String? stopId;
  final String? tripId;

  @override
  Widget build(BuildContext context) {
    final id = stopId;
    final preview = _DriverStopDetailView(pickupType: pickupType);
    return DriverLocalizationScope(
      child: id == null
          ? preview
          : OutboundLiveBuilder<_LiveStop?>(
              load: (session) => _LiveStop.load(session, id),
              fallback: preview,
              builder: (context, data, _) => data == null
                  ? preview
                  : _DriverStopDetailView(
                      pickupType: data.stop.pickupType,
                      live: data,
                    ),
            ),
    );
  }
}

class _LiveStop {
  const _LiveStop(this.stop, this.target);

  final DriverStopLive stop;
  final DriverStopTarget target;

  static Future<_LiveStop?> load(OutboundLiveSession session, String id) async {
    final row = await session.queries.driverStop(id);
    final target = await DriverStopTarget.load(session, id);
    if (row == null || target == null) return null;
    return _LiveStop(
      DriverStopLive.fromRow(row, totalStops: target.totalStops),
      target,
    );
  }
}

class _DriverStopDetailView extends StatelessWidget {
  const _DriverStopDetailView({required this.pickupType, this.live});
  final DriverPickupType pickupType;
  final _LiveStop? live;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final isMixed = pickupType == DriverPickupType.mixed;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: DriverColors.background,
        body: Padding(
          // Scrolled content stays below the status bar.
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final pageWidth = DriverLayout.pageWidth(constraints.maxWidth);
              return Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: pageWidth,
                  height: constraints.maxHeight,
                  child: Column(
                    children: [
                      Expanded(
                        child: CustomScrollView(
                          key: const Key('driver-stop-detail'),
                          slivers: [
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(20, 18, 20, 16),
                              sliver: SliverList.list(
                                children: [
                                  DriverStopsPageHeader(
                                    title: l10n.stopDetail,
                                    gap: 16,
                                    backAsset:
                                        'assets/icons/driver/stops_v2/back.svg',
                                    onBack: () => Navigator.of(context).pop(),
                                  ),
                                  const SizedBox(height: 24),
                                  _SourceCard(
                                    isMixed: isMixed,
                                    live: live?.stop,
                                  ),
                                  const SizedBox(height: 16),
                                  _PickupPersonCard(
                                    isMixed: isMixed,
                                    live: live?.stop,
                                  ),
                                  const SizedBox(height: 16),
                                  _RequestInformationCard(
                                    isMixed: isMixed,
                                    live: live?.stop,
                                  ),
                                  const SizedBox(height: 16),
                                  _DescriptionCard(live: live?.stop),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // The stop's actions stay in sight, pinned at the bottom.
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          8,
                          20,
                          math.max(MediaQuery.paddingOf(context).bottom, 12),
                        ),
                        child: Column(
                          children: [
                            DriverPrimaryButton(
                              key: const Key('driver-start-pickup'),
                              label: l10n.startPickup,
                              radius: 12,
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => isMixed
                                      ? DriverMixedWasteFormScreen(
                                          target: live?.target,
                                        )
                                      : DriverSortedWasteFormScreen(
                                          target: live?.target,
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: OutlinedButton.icon(
                                key: const Key('driver-nothing-to-collect'),
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        DriverNothingToCollectScreen(
                                          target: live?.target,
                                        ),
                                  ),
                                ),
                                icon: SvgPicture.asset(
                                  '$_assets/scale_button.svg',
                                  package: _package,
                                  width: 20,
                                  height: 20,
                                ),
                                label: Text(l10n.nothingToCollectWeight),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: DriverColors.neutral900,
                                  side: const BorderSide(
                                    color: Color(0xFF9AA3AD),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  textStyle: DriverTextStyles.bold16,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            // The stop is left for the gate team to enter.
                            TextButton(
                              key: const Key('driver-gate-team-will-enter'),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => DriverGateTeamEntryScreen(
                                    target: live?.target,
                                  ),
                                ),
                              ),
                              style: TextButton.styleFrom(
                                minimumSize: const Size.fromHeight(44),
                                foregroundColor: DriverColors.primary500,
                                textStyle: DriverTextStyles.bold16,
                              ),
                              child: Text(l10n.gateTeamWillEnter),
                            ),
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

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.isMixed, this.live});
  final bool isMixed;
  final DriverStopLive? live;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return DriverSurfaceCard(
      padding: const EdgeInsets.all(8),
      radius: 12,
      shadowBlurRadius: 4,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: DriverColors.primary100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: SvgPicture.asset('$_assets/source.svg', package: _package),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  live?.sourceName ??
                      (isMixed ? l10n.shreeSaiDairy : l10n.abcTextileMills),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DriverTextStyles.semibold16.copyWith(
                    color: DriverColors.neutral900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  live != null
                      ? l10n.stopPosition(live!.stopOrder, live!.totalStops)
                      : l10n.stopTripPosition,
                  style: DriverTextStyles.medium12.copyWith(
                    color: DriverColors.neutral500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickupPersonCard extends StatelessWidget {
  const _PickupPersonCard({required this.isMixed, this.live});
  final bool isMixed;
  final DriverStopLive? live;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: DriverColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.personAtPickupPoint,
            style: DriverTextStyles.medium12.copyWith(
              color: DriverColors.neutral500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F6EB),
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset('$_assets/user.svg', package: _package),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      live != null
                          ? (live!.contactName ?? '')
                          : isMixed
                          ? l10n.maheshOwner.split(' · ').first
                          : l10n.rakeshShah,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DriverTextStyles.semibold16.copyWith(
                        color: DriverColors.neutral950,
                      ),
                    ),
                    Text(
                      live != null
                          ? (live!.contactRole ?? '')
                          : isMixed
                          ? l10n.maheshOwner.split(' · ').last
                          : l10n.storeManager,
                      style: DriverTextStyles.medium12.copyWith(
                        color: DriverColors.neutral700,
                      ),
                    ),
                    Text(
                      live != null
                          ? (live!.contactPhone ?? '')
                          : isMixed
                          ? l10n.mixedDriverPhoneNumber
                          : l10n.pickupContactPhone,
                      style: DriverTextStyles.medium12.copyWith(
                        color: DriverColors.neutral700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 38,
                child: FilledButton.icon(
                  onPressed: () => ContactLauncher.call(
                    context,
                    live != null
                        ? live!.contactPhone
                        : isMixed
                        ? l10n.mixedDriverPhoneNumber
                        : l10n.pickupContactPhone,
                  ),
                  icon: SvgPicture.asset(
                    '$_assets/phone.svg',
                    package: _package,
                    width: 18,
                    height: 18,
                  ),
                  label: Text(l10n.call),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    backgroundColor: DriverColors.primary500,
                    foregroundColor: DriverColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: DriverTextStyles.bold14,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RequestInformationCard extends StatelessWidget {
  const _RequestInformationCard({required this.isMixed, this.live});
  final bool isMixed;
  final DriverStopLive? live;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return DriverSurfaceCard(
      radius: 12,
      shadowBlurRadius: 4,
      // The stop's status colour, as its chip: pending amber, collected
      // green, 0 kg or at the gate slate, cancelled purple.
      accent: switch (live?.status) {
        'COLLECTED' => DriverColors.primary500,
        'NOT_COLLECTED' || 'AT_GATE' => DriverColors.neutral800,
        'SOURCE_CANCELLED' => DriverColors.purple600,
        _ => AppStatusColors.pending,
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.requestInformation,
            style: DriverTextStyles.semibold16.copyWith(
              color: DriverColors.neutral950,
            ),
          ),
          const SizedBox(height: 12),
          ModuleDetailFact(
            label: l10n.address,
            value: live != null
                ? (live!.address.trim().isEmpty ? '—' : live!.address)
                : l10n.pickupAddress,
          ),
          const _Divider(),
          DetailInfoGrid(
            entries: [
              (
                l10n.schedule,
                live != null
                    ? (live!.window ?? l10n.liveAnyTime)
                    : l10n.pickupSchedule,
              ),
              if (live == null || live!.expectedQtyKg != null)
                (
                  l10n.expectedWeight,
                  live != null
                      ? l10n.liveKg(formatKg(live!.expectedQtyKg!))
                      : isMixed
                      ? l10n.mixedExpectedWeightValue
                      : l10n.expectedWeightValue,
                ),
            ],
          ),
          const _Divider(),
          _FactLabel(l10n.material),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isMixed
                      ? DriverColors.orangeLight
                      : DriverColors.purpleLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isMixed ? l10n.mixedMaterial : l10n.sortedMaterial,
                  style: DriverTextStyles.semibold14.copyWith(
                    color: isMixed ? DriverColors.orange : DriverColors.purple,
                  ),
                ),
              ),
              if (!isMixed && live == null)
                Text(
                  l10n.materialItems,
                  style: DriverTextStyles.semibold14.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
            ],
          ),
          const _Divider(),
          _FactLabel(l10n.requestStatus),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Builder(
              builder: (context) {
                // Live: the stop's own state; the design shows Pending.
                final (label, background, foreground) = switch (live?.status) {
                  'COLLECTED' => (
                    l10n.collectedLabel,
                    DriverColors.primary50,
                    DriverColors.primary500,
                  ),
                  'NOT_COLLECTED' => (
                    l10n.zeroKg,
                    DriverColors.cool300,
                    DriverColors.neutral800,
                  ),
                  'AT_GATE' => (
                    l10n.gateTeamWillEnter,
                    DriverColors.cool300,
                    DriverColors.neutral800,
                  ),
                  'SOURCE_CANCELLED' => (
                    l10n.cancelledBySource,
                    DriverColors.purple50,
                    DriverColors.purple600,
                  ),
                  _ => (
                    l10n.pendingStatus,
                    AppStatusColors.pendingSoft,
                    AppStatusColors.pendingText,
                  ),
                };
                final pending = label == l10n.pendingStatus;
                return Container(
                  key: const Key('driver-stop-status-chip'),
                  height: 32,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (pending) ...[
                        SvgPicture.asset(
                          '$_assets/pending.svg',
                          package: _package,
                          width: 20,
                          height: 20,
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        label,
                        style: DriverTextStyles.semibold12.copyWith(
                          color: foreground,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: SizedBox(
      width: double.infinity,
      height: 1,
      child: SvgPicture.asset(
        '$_assets/divider.svg',
        package: _package,
        fit: BoxFit.fill,
      ),
    ),
  );
}

/// A small grey label, as over a detail grid's value.
class _FactLabel extends StatelessWidget {
  const _FactLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: DriverTextStyles.medium12.copyWith(color: DriverColors.neutral500),
  );
}

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({this.live});
  final DriverStopLive? live;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final note = live != null ? live!.note : l10n.pickupDescription;
    // Live: no note from the pickup point, no card.
    if (note == null || note.trim().isEmpty) return const SizedBox.shrink();
    return DriverSurfaceCard(
      radius: 12,
      shadowBlurRadius: 4,
      child: AppDetailNote(label: l10n.description, text: note),
    );
  }
}
