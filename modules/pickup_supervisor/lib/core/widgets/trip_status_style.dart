import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// How a supervisor's trip (or its route) stands, with the one set of
/// colours and words for it on Home, Trips plan, Routes and Trip details,
/// so the detail always has the colour of the card that opened it.
enum TripStatusTone {
  /// The server made it; not started. Purple.
  planned(
    strip: DriverColors.purple600,
    text: DriverColors.purple600,
    chip: DriverColors.purple50,
    surface: DriverColors.stopCancelledBackground,
    border: DriverColors.stopCancelledBorder,
  ),

  /// A coming day with no trip made yet. Purple, as planned.
  expected(
    strip: DriverColors.purple600,
    text: DriverColors.purple600,
    chip: DriverColors.purple50,
    surface: DriverColors.stopCancelledBackground,
    border: DriverColors.stopCancelledBorder,
  ),

  /// The driver is collecting. Blue.
  onRoute(
    strip: DriverColors.blue600,
    text: DriverColors.blue600,
    chip: DriverColors.secondary100,
    surface: DriverColors.secondary50,
    border: DriverColors.secondary200,
  ),

  /// Handed over; waits for the weights. Amber.
  atWarehouse(
    strip: AppStatusColors.pending,
    text: AppStatusColors.pendingText,
    chip: AppStatusColors.pendingSoft,
    surface: AppStatusColors.pendingSurface,
    border: AppStatusColors.pendingBorder,
  ),

  /// Waits for the incharge's approval. Amber.
  checking(
    strip: AppStatusColors.pending,
    text: AppStatusColors.pendingText,
    chip: AppStatusColors.pendingSoft,
    surface: AppStatusColors.pendingSurface,
    border: AppStatusColors.pendingBorder,
  ),

  /// Final. Green.
  approved(
    strip: DriverColors.primary500,
    text: DriverColors.primary600,
    chip: DriverColors.primary100,
    surface: DriverColors.primary50,
    border: DriverColors.primary200,
  ),

  /// Will not run. Red.
  cancelled(
    strip: DriverColors.red600,
    text: DriverColors.red600,
    chip: DriverColors.red100,
    surface: DriverColors.red50,
    border: DriverColors.red200,
  ),

  /// The route is off: no trips. Grey.
  switchedOff(
    strip: DriverColors.neutral400,
    text: DriverColors.neutral600,
    chip: DriverColors.cool200,
    surface: DriverColors.cool100,
    border: DriverColors.cool300,
  );

  const TripStatusTone({
    required this.strip,
    required this.text,
    required this.chip,
    required this.surface,
    required this.border,
  });

  /// The strip down the card's left edge.
  final Color strip;

  /// The status word.
  final Color text;

  /// Behind the status word.
  final Color chip;

  /// Behind the whole card (the detail's header).
  final Color surface;

  /// Around a card with [surface].
  final Color border;

  /// From `pickup_trips.status`; null: no trip made yet, so planned.
  static TripStatusTone of(String? status) => switch (status) {
    'ON_ROUTE' => onRoute,
    'AT_WAREHOUSE' => atWarehouse,
    'CHECKING' => checking,
    'APPROVED' => approved,
    'CANCELLED' => cancelled,
    _ => planned,
  };

  String label(DriverLocalizations l10n) => switch (this) {
    planned => l10n.tpStatusPlanned,
    expected => l10n.tpStatusExpected,
    onRoute => l10n.tpStatusOnRoute,
    atWarehouse => l10n.rdAtWarehouse,
    checking => l10n.rdStatusChecking,
    approved => l10n.rdStatusApprovedTrip,
    cancelled => l10n.rdStatusCancelled,
    switchedOff => l10n.rdStatusSwitchedOff,
  };
}

/// The status word in its colours. [large] on the detail's header.
class TripStatusChip extends StatelessWidget {
  const TripStatusChip({
    super.key,
    required this.tone,
    this.textKey,
    this.large = false,
  });

  final TripStatusTone tone;
  final Key? textKey;
  final bool large;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: large ? 12 : 9,
      vertical: large ? 6 : 5,
    ),
    decoration: BoxDecoration(
      color: tone.chip,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      tone.label(DriverLocalizations.of(context)),
      key: textKey,
      style: (large ? DriverTextStyles.semibold14 : DriverTextStyles.semibold12)
          .copyWith(color: tone.text),
    ),
  );
}
