import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/utils/module_money.dart';
import 'package:pickup_supervisor/core/widgets/module_button.dart';
import 'package:pickup_supervisor/core/widgets/module_call_row.dart';
import 'package:pickup_supervisor/core/widgets/module_detail_page.dart';
import 'package:pickup_supervisor/core/widgets/module_info_note.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:pickup_supervisor/features/cash_payments/view/pay_point_screen.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/data/pickup_point_detail_live.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// The blocks under a pickup point's address: who to call, the payment, the
/// next pickups, the recent stops and the waiting requests. A block with
/// nothing to say is left out.
List<Widget> pointDetailBlocks(
  BuildContext context,
  DriverLocalizations l10n,
  LivePointDetail detail,
) {
  final source = detail.source;
  final toPay = detail.toPay;
  return [
    if (source.phone.trim().isNotEmpty || source.iecPhone.isNotEmpty)
      DetailCard(
        child: Column(
          children: [
            if (source.phone.trim().isNotEmpty)
              ModuleCallRow(
                key: const Key('source-call-person'),
                label: l10n.psCallPerson,
                value: [
                  source.contactName,
                  source.phone,
                ].where((s) => s.trim().isNotEmpty).join(' · '),
                phone: source.phone,
              ),
            if (source.phone.trim().isNotEmpty && source.iecPhone.isNotEmpty)
              const Divider(height: 20, color: DriverColors.cool300),
            if (source.iecPhone.isNotEmpty)
              ModuleCallRow(
                key: const Key('source-call-iec'),
                label: l10n.psCallIec,
                value: [
                  source.iecName,
                  source.iecPhone,
                ].where((s) => s.trim().isNotEmpty).join(' · '),
                phone: source.iecPhone,
              ),
          ],
        ),
      ),
    if (detail.hasPayment)
      DetailSection(
        key: const Key('source-payment'),
        title: l10n.psPayment,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (detail.terms.isNotEmpty) ...[
              ModuleDetailFact(label: l10n.psPaymentTerms, value: detail.terms),
              const SizedBox(height: 12),
            ],
            DetailInfoGrid(
              entries: moduleDetailFacts([
                (l10n.psOwedNow, moduleRupees(detail.owed.round())),
                (l10n.psNextPaymentDay, detail.nextDueOn),
                (l10n.psLastPaid, detail.lastPaidOn),
              ]),
            ),
            if (toPay != null) ...[
              const SizedBox(height: 12),
              ModuleButton(
                key: const Key('source-pay'),
                label: l10n.psPay,
                height: 44,
                variant: ModuleButtonVariant.outline,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PayPointScreen(
                      point: toPay,
                      cashInHand: detail.cashInHand,
                      today: detail.today,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    DetailSection(
      key: const Key('source-next-pickups'),
      title: l10n.psNextPickups,
      child: detail.upcoming.isEmpty
          ? Text(
              l10n.psNothingPlanned,
              style: DriverTextStyles.medium14.copyWith(
                color: DriverColors.neutral600,
              ),
            )
          : Column(
              children: [
                for (final (i, (day, time)) in detail.upcoming.indexed) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _LineRow(left: day, right: time),
                ],
              ],
            ),
    ),
    if (detail.recent.isNotEmpty)
      DetailSection(
        key: const Key('source-recent-stops'),
        title: l10n.psRecentStops,
        child: Column(
          children: [
            for (final (i, (day, outcome, kg)) in detail.recent.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              _LineRow(
                left: day,
                right: switch (outcome) {
                  PointStopOutcome.collected =>
                    kg == null || kg <= 0
                        ? l10n.rdLegendCollected
                        : l10n.psCollectedKg(formatKg(kg)),
                  PointStopOutcome.zeroKg => l10n.rdLegendZeroKg,
                  PointStopOutcome.missed => l10n.psStopMissed,
                  PointStopOutcome.cancelled => l10n.rdLegendCancelled,
                },
                rightColor: switch (outcome) {
                  PointStopOutcome.collected => DriverColors.primary600,
                  PointStopOutcome.missed => DriverColors.red600,
                  _ => DriverColors.neutral600,
                },
              ),
            ],
          ],
        ),
      ),
    if (detail.requests.isNotEmpty)
      DetailSection(
        key: const Key('source-waiting-requests'),
        title: l10n.psWaitingRequests,
        child: Column(
          children: [
            for (final (i, (kind, who)) in detail.requests.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              _LineRow(left: kind, right: who),
            ],
          ],
        ),
      ),
  ];
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.left, required this.right, this.rightColor});

  final String left;
  final String right;
  final Color? rightColor;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Text(
          left,
          style: DriverTextStyles.medium14.copyWith(
            color: DriverColors.neutral950,
          ),
        ),
      ),
      const SizedBox(width: 12),
      Flexible(
        child: Text(
          right,
          textAlign: TextAlign.end,
          style: DriverTextStyles.medium14.copyWith(
            color: rightColor ?? DriverColors.neutral600,
          ),
        ),
      ),
    ],
  );
}

/// Add to today's (or tomorrow's) trip: the day's trips that have not
/// started; the pickup becomes the last stop of the one chosen.
Future<void> showAddToTripSheet(
  BuildContext context, {
  required String sourceName,
  required String duePickupId,
  required String day,
}) => showModuleSheet<void>(
  context,
  builder: (_) => DriverLocalizationScope(
    child: _AddToTripSheet(
      page: context,
      sourceName: sourceName,
      duePickupId: duePickupId,
      day: day,
    ),
  ),
);

class _AddToTripSheet extends StatefulWidget {
  const _AddToTripSheet({
    required this.page,
    required this.sourceName,
    required this.duePickupId,
    required this.day,
  });

  /// The screen behind the sheet: it shows the toast and closes after.
  final BuildContext page;
  final String sourceName;
  final String duePickupId;
  final String day;

  @override
  State<_AddToTripSheet> createState() => _AddToTripSheetState();
}

class _AddToTripSheetState extends State<_AddToTripSheet> {
  String? _tripId;
  bool _saving = false;

  Future<void> _add(OutboundLiveSession session, AddableTrip trip) async {
    final l10n = DriverLocalizations.of(context);
    setState(() => _saving = true);
    try {
      await addPickupToTrip(
        session,
        tripId: trip.id,
        duePickupId: widget.duePickupId,
      );
    } on LocalWriteValidationException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ModuleToast.show(
        context,
        kind: ModuleToastKind.error,
        title: l10n.toastSourceNotAdded,
        message: error.message,
      );
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    if (!widget.page.mounted) return;
    ModuleToast.show(
      widget.page,
      kind: ModuleToastKind.success,
      title: l10n.toastPickupAddedTrip,
      message: l10n.psPickupAddedBody(widget.sourceName, trip.route),
    );
    Navigator.of(widget.page).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return OutboundLiveBuilder<List<AddableTrip>>(
      load: (session) => AddableTrip.load(session, l10n, widget.day),
      fallback: const SizedBox.shrink(),
      builder: (context, trips, session) {
        final chosen = trips.where((t) => t.id == _tripId).firstOrNull;
        return Column(
          key: const Key('add-to-trip-sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              trips.isEmpty ? l10n.psNoPlannedTrip : l10n.psChooseTrip,
              style: DriverTextStyles.semibold18.copyWith(
                color: DriverColors.neutral950,
              ),
            ),
            const SizedBox(height: 12),
            ModuleInfoNote(
              message: trips.isEmpty
                  ? l10n.psNoPlannedTripBody
                  : l10n.psAddTripNote,
            ),
            for (final trip in trips) ...[
              const SizedBox(height: 10),
              _TripChoice(
                trip: trip,
                selected: trip.id == _tripId,
                onTap: () => setState(() => _tripId = trip.id),
              ),
            ],
            if (trips.isNotEmpty) ...[
              const SizedBox(height: 16),
              ModuleButton(
                key: const Key('add-to-trip-save'),
                label: widget.day == session.clock.today
                    ? l10n.psAddTodayTrip
                    : l10n.psAddTomorrowTrip,
                height: 52,
                loading: _saving,
                onPressed: chosen == null || _saving
                    ? null
                    : () => _add(session, chosen),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _TripChoice extends StatelessWidget {
  const _TripChoice({
    required this.trip,
    required this.selected,
    required this.onTap,
  });

  final AddableTrip trip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    key: Key('add-to-trip-${trip.id}'),
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: selected ? DriverColors.primary50 : DriverColors.neutral50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? DriverColors.primary500 : DriverColors.cool300,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip.route,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DriverTextStyles.semibold14.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  trip.facts,
                  style: DriverTextStyles.medium12.copyWith(
                    color: DriverColors.neutral600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            size: 22,
            color: selected ? DriverColors.primary500 : DriverColors.neutral500,
          ),
        ],
      ),
    ),
  );
}
