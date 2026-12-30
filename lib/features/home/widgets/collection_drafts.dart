import 'package:flutter/material.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/features/records/widgets/collection_draft_card.dart';
import 'home_styles.dart';

/// The agent's newest collection draft on Home, how many there are, and a
/// "View All" link to the rest. Hidden when there is none.
class CollectionDrafts extends StatefulWidget {
  const CollectionDrafts({
    super.key,
    this.onViewAllTap,
    this.onContinueCollectionTap,
  });

  final VoidCallback? onViewAllTap;

  /// Opens the draft on the card.
  final ValueChanged<CollectionModel>? onContinueCollectionTap;

  @override
  State<CollectionDrafts> createState() => _CollectionDraftsState();
}

class _CollectionDraftsState extends State<CollectionDrafts> {
  late final LocalQueryController<List<CollectionModel>> _controller;

  @override
  void initState() {
    super.initState();
    final repository = EerlLocalRepository.instance;
    _controller = LocalQueryController(
      () => repository.getAgentCollections(drafts: true),
      // Saved, discarded or submitted on this phone, or another centre:
      // without waiting for a sync.
      reloadOn: Listenable.merge([
        repository.collectionChanges,
        repository.activeCenterNotifier,
      ]),
    )..load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final drafts = _controller.data ?? const <CollectionModel>[];
        if (drafts.isEmpty) return const SizedBox.shrink();
        final draft = drafts.first;
        final onContinue = widget.onContinueCollectionTap;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          context.l10n.collectionDrafts,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HomeStyles.sectionTitle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        key: const Key('collection-drafts-count'),
                        constraints: const BoxConstraints(minWidth: 24),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppStatusColors.pendingSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${drafts.length}',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.semiboldH9_14.copyWith(
                            color: AppStatusColors.pendingText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  key: const Key('collection-drafts-view-all'),
                  onPressed: widget.onViewAllTap,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary500,
                    padding: const EdgeInsets.only(left: 12),
                    minimumSize: const Size(44, 44),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    context.l10n.viewAll,
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: AppColors.primary600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            CollectionDraftCard(
              item: draft,
              pendingLabel: context.l10n.pendingSubmission,
              continueLabel: context.l10n.continueCollection,
              continueKey: const Key('continue-draft-collection'),
              onContinue: onContinue == null ? null : () => onContinue(draft),
            ),
          ],
        );
      },
    );
  }
}
