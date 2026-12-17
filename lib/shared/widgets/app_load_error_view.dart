import 'package:flutter/material.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

/// Shown when a screen's data could not be loaded: an icon, a short
/// explanation and a clear Retry button, instead of a bare "Retry" link.
class AppLoadErrorView extends StatelessWidget {
  const AppLoadErrorView({super.key, required this.onRetry, this.message});

  final VoidCallback onRetry;

  /// Optional detail under the title; a generic hint is used when null.
  final String? message;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.red50,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 30,
                color: AppColors.red500,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.uiLoadErrorTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.semiboldH8_16.copyWith(
                color: AppColors.neutral950,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message ?? context.l10n.uiLoadErrorMessage,
              textAlign: TextAlign.center,
              style: AppTextStyles.regularB7_14.copyWith(
                color: AppColors.neutral600,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary500,
                  foregroundColor: AppColors.neutral50,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: Text(context.l10n.uiRetry),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
