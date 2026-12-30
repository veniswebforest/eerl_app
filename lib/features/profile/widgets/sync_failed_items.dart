import 'package:flutter/material.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';

/// The changes the server refused, each with the server's reason and two
/// ways on: retry, or discard my change (the docs' Sync Status rule).
///
/// Before this list a refused record told nobody, and the phone stopped
/// downloading for good.
class SyncFailedItems extends StatelessWidget {
  const SyncFailedItems({
    super.key,
    required this.items,
    required this.onRetry,
    required this.onDiscard,
    this.busy = false,
  });

  final List<FailedOutboxItemModel> items;
  final ValueChanged<FailedOutboxItemModel> onRetry;
  final ValueChanged<FailedOutboxItemModel> onDiscard;

  /// A sync is running: the buttons wait.
  final bool busy;

  /// What the refused change was about, in the person's words.
  static String nameOf(AppLocalizations l10n, FailedOutboxItemModel item) =>
      switch (item.entity) {
        DatabaseTables.collections => l10n.syncEntityCollection,
        DatabaseTables.expenses => l10n.syncEntityExpense,
        DatabaseTables.cashRequests => l10n.syncEntityCashRequest,
        DatabaseTables.transfers => l10n.syncEntityTransfer,
        DatabaseTables.tasks => l10n.syncEntityTask,
        DatabaseTables.requests => l10n.syncEntityRequest,
        DatabaseTables.vehicles => l10n.syncEntityVehicle,
        DatabaseTables.ragpickers => l10n.syncEntityRagpicker,
        DatabaseTables.mrfPeople => l10n.syncEntityMrfPerson,
        DatabaseTables.categoryRequests => l10n.syncEntityCategoryRequest,
        DatabaseTables.priceRequests => l10n.syncEntityPriceRequest,
        DatabaseTables.centerItems => l10n.syncEntityMaterialList,
        _ => l10n.syncEntityOther,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      key: const Key('sync-failed-items'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.syncFailedTitle(items.length),
          style: AppTextStyles.semiboldH9_14.copyWith(color: AppColors.red600),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.syncFailedHint,
          style: AppTextStyles.mediumSH9_12.copyWith(
            color: AppColors.neutral600,
          ),
        ),
        const SizedBox(height: 8),
        for (final item in items) ...[
          Container(
            key: ValueKey('sync-failed-item-${item.seq}'),
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.red50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.red600.withValues(alpha: .3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nameOf(l10n, item),
                  style: AppTextStyles.semiboldH9_14.copyWith(
                    color: AppColors.neutral950,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.serverMessage ?? l10n.syncFailedNoReason(item.errorCode),
                  key: ValueKey('sync-failed-reason-${item.seq}'),
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: AppColors.red600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: ValueKey('sync-failed-discard-${item.seq}'),
                        onPressed: busy ? null : () => onDiscard(item),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.red600,
                          side: const BorderSide(color: AppColors.red600),
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(l10n.syncFailedDiscard),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        key: ValueKey('sync-failed-retry-${item.seq}'),
                        onPressed: busy ? null : () => onRetry(item),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary600,
                          side: const BorderSide(color: AppColors.primary500),
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(l10n.syncFailedRetry),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
