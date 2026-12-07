import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:pickup_supervisor/core/widgets/module_empty_state.dart';

/// "No pickup points yet": the map illustration with its message.
class IecPickupPointsEmpty extends StatelessWidget {
  const IecPickupPointsEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          key: const Key('iec-pickup-points-empty'),
          mainAxisSize: MainAxisSize.min,
          children: [
            // Same illustration as the supervisor's empty pickup points.
            const MapEmptyIllustration(),
            const SizedBox(height: 32),
            Text(
              l10n.noPickupPointsTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.boldH5_24.copyWith(
                color: AppColors.neutral950,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.noPickupPointsMessage,
              textAlign: TextAlign.center,
              style: AppTextStyles.mediumSH8_14.copyWith(
                color: AppColors.neutral700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
