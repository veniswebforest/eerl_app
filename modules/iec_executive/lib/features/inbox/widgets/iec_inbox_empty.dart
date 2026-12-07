import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:pickup_supervisor/core/widgets/module_empty_state.dart';

/// "Nothing to approve": the folder-and-plant illustration with its message.
class IecInboxEmpty extends StatelessWidget {
  const IecInboxEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    // Figma centres the block on the whole screen, a little below the middle.
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            key: const Key('iec-inbox-empty'),
            mainAxisSize: MainAxisSize.min,
            children: [
              // Same illustration as the supervisor's empty approvals.
              const ApprovalsEmptyIllustration(),
              const SizedBox(height: 32),
              Text(
                l10n.inboxEmptyTitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.boldH5_24.copyWith(
                  color: AppColors.neutral950,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.inboxEmptyMessage,
                textAlign: TextAlign.center,
                style: AppTextStyles.mediumSH8_14.copyWith(
                  color: AppColors.neutral700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
