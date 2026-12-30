import 'package:flutter/material.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/router/app_route_data.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/features/collection/model/collection_entry_state.dart';
import 'package:eerl_app/features/collection/widgets/collection_draft_saved_notification.dart';
import 'package:eerl_app/features/home/widgets/collection_types.dart';
import 'package:eerl_app/features/notifications/widgets/app_notification_bell.dart';
import 'package:eerl_app/shared/widgets/app_screen_header.dart';
import '../widgets/start_collection_card.dart';
import 'package:go_router/go_router.dart';
import 'package:eerl_app/core/theme/app_layout.dart';

class CollectionsTabScreen extends StatelessWidget {
  const CollectionsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            20,
            AppScreenHeaderMetrics.tabTopInset,
            20,
            120,
          ),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.pageMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppScreenHeader(
                      title: l10n.collections,
                      subtitle: l10n.startYourCollections,
                      actions: [
                        const AppNotificationBell(
                          key: Key('collections-notification-button'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    StartCollectionCard(
                      title: l10n.startCollection,
                      description: l10n.recordWeightProof,
                    ),
                    const SizedBox(height: 24),
                    CollectionTypes(
                      onTypeTap: (type) async {
                        final result = await context
                            .push<CollectionRouteResult>(
                              AppRoutes.addCollection,
                              extra: AddCollectionRouteData(initialType: type),
                            );
                        if (!context.mounted) return;
                        if (result == CollectionRouteResult.draftSaved) {
                          showCollectionDraftSavedNotification(context);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
