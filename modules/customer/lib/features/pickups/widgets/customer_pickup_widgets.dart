import 'package:customer/core/customer_assets.dart';
import 'package:customer/features/pickups/model/customer_pickup_record.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A 32 high pill: a 20 px icon and a word, both in one colour on a light
/// tint.
class CustomerPill extends StatelessWidget {
  const CustomerPill({
    super.key,
    required this.icon,
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String icon;
  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            icon,
            width: 20,
            height: 20,
            colorFilter: SharedIcons.tint(foreground),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.semiboldH10_12.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// A pickup's status: one meaning, one colour, in the list and the record.
class CustomerPickupStatusPill extends StatelessWidget {
  const CustomerPickupStatusPill({super.key, required this.state});

  final CustomerPickupState state;

  /// The strip down the left edge of a pickup's card, in the list and on
  /// its record: one meaning, one colour (the shared status colours).
  static Color accent(CustomerPickupState state) => switch (state) {
    CustomerPickupState.scheduled => AppColors.secondary500,
    CustomerPickupState.requested => AppStatusColors.pending,
    CustomerPickupState.confirmed ||
    CustomerPickupState.collected => AppColors.primary500,
    CustomerPickupState.declined ||
    CustomerPickupState.skipped ||
    CustomerPickupState.notCollected ||
    CustomerPickupState.notAnswered => AppColors.red600,
    CustomerPickupState.nothingCollected ||
    CustomerPickupState.cancelled => AppColors.neutral400,
  };

  static String label(CustomerLocalizations l10n, CustomerPickupState state) =>
      switch (state) {
        CustomerPickupState.scheduled => l10n.statusScheduled,
        CustomerPickupState.requested => l10n.statusWaiting,
        CustomerPickupState.confirmed => l10n.statusConfirmed,
        CustomerPickupState.declined => l10n.statusDeclined,
        CustomerPickupState.collected => l10n.statusCollected,
        CustomerPickupState.nothingCollected => l10n.statusNothingCollected,
        CustomerPickupState.skipped => l10n.statusSkipped,
        CustomerPickupState.cancelled => l10n.statusCancelled,
        CustomerPickupState.notCollected => l10n.statusNotCollected,
        CustomerPickupState.notAnswered => l10n.statusNotAnswered,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final (icon, foreground, background) = switch (state) {
      CustomerPickupState.confirmed || CustomerPickupState.collected => (
        CustomerAssets.checkCircle,
        AppColors.primary500,
        AppColors.primary100,
      ),
      CustomerPickupState.requested => (
        CustomerAssets.dashedCircle,
        AppStatusColors.pendingText,
        AppStatusColors.pendingSoft,
      ),
      CustomerPickupState.skipped ||
      CustomerPickupState.declined ||
      CustomerPickupState.notCollected ||
      CustomerPickupState.notAnswered => (
        CustomerAssets.dashedCircle,
        AppColors.red600,
        AppColors.red50,
      ),
      CustomerPickupState.scheduled ||
      CustomerPickupState.cancelled ||
      CustomerPickupState.nothingCollected => (
        CustomerAssets.dashedCircle,
        AppColors.neutral500,
        AppColors.cool100,
      ),
    };
    return CustomerPill(
      key: Key('customer-pickup-status-${state.name}'),
      icon: icon,
      label: label(l10n, state),
      foreground: foreground,
      background: background,
    );
  }
}

/// A correction or complaint on a pickup, as a blue pill.
class CustomerPickupAskPill extends StatelessWidget {
  const CustomerPickupAskPill({
    super.key,
    required this.ask,
    this.short = false,
  });

  final CustomerPickupAsk ask;

  /// On a list card an approved correction reads "Weight corrected".
  final bool short;

  /// The tag's light blue.
  static const _background = Color(0xFFE8F0FD);

  static String label(
    CustomerLocalizations l10n,
    CustomerPickupAsk ask, {
    bool short = false,
  }) {
    if (short && ask.weightCorrected) return l10n.tagWeightCorrected;
    final status = switch (ask.status) {
      CustomerPickupAskStatus.waiting => l10n.tagWaiting,
      CustomerPickupAskStatus.answered => l10n.tagAnswered,
      CustomerPickupAskStatus.approved => l10n.tagApproved,
      CustomerPickupAskStatus.declined => l10n.tagDeclined,
    };
    return ask.kind == CustomerPickupAskKind.complaint
        ? l10n.tagComplaint(status)
        : l10n.tagCorrection(status);
  }

  @override
  Widget build(BuildContext context) {
    return CustomerPill(
      icon: CustomerAssets.checkCircle,
      label: label(CustomerLocalizations.of(context), ask, short: short),
      foreground: AppColors.areaBlue,
      background: _background,
    );
  }
}

/// A line inside a grey box: a white round icon, the text, and a smaller
/// line under it when given.
class CustomerIconLine extends StatelessWidget {
  const CustomerIconLine({
    super.key,
    required this.icon,
    required this.text,
    this.sub,
  });

  final String icon;
  final String text;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          padding: const EdgeInsets.all(5),
          decoration: const BoxDecoration(
            color: AppColors.neutral50,
            shape: BoxShape.circle,
          ),
          child: SvgPicture.asset(
            icon,
            width: 20,
            height: 20,
            colorFilter: SharedIcons.tint(AppColors.primary800),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: AppTextStyles.mediumSH8_14.copyWith(
                  color: AppColors.neutral700,
                ),
              ),
              if (sub != null)
                Text(
                  sub!,
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    height: 18 / 12,
                    color: AppColors.neutral600,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
