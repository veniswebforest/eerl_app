import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/registrations/model/iec_registration.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// A registration's status colour, shared by its chip and its card's strip.
Color iecRegistrationStatusColor(IecRegistrationStatus status) =>
    switch (status) {
      IecRegistrationStatus.waiting => AppStatusColors.pending,
      IecRegistrationStatus.approved => AppColors.primary500,
      IecRegistrationStatus.rejected => AppColors.rejectedDeep,
      IecRegistrationStatus.draft => AppColors.tagGreyDeep,
    };

/// "Waiting for approval", "Approved", "Rejected" or "Draft" with its icon.
class IecRegistrationStatusChip extends StatelessWidget {
  const IecRegistrationStatusChip({
    super.key,
    required this.status,
    this.suffix,
  });

  final IecRegistrationStatus status;

  /// A date after the name, on the registration's own screen.
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final (label, icon, background, color) = switch (status) {
      IecRegistrationStatus.waiting => (
        l10n.waitingForApproval,
        IecAssets.statusWaitingChip,
        AppStatusColors.pendingSoft,
        AppStatusColors.pendingText,
      ),
      IecRegistrationStatus.approved => (
        l10n.statusApproved,
        IecAssets.activeStatus,
        AppColors.primary50,
        AppColors.primary500,
      ),
      IecRegistrationStatus.rejected => (
        l10n.rejected,
        IecAssets.statusRejectedChip,
        AppColors.rejectedLight,
        AppColors.rejectedDeep,
      ),
      IecRegistrationStatus.draft => (
        l10n.statusDraft,
        IecAssets.waitingTag,
        AppColors.mutedFill,
        AppColors.tagGreyDeep,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            icon,
            width: 18,
            height: 18,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              suffix == null ? label : '$label · $suffix',
              style: AppTextStyles.semiboldH10_12.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
