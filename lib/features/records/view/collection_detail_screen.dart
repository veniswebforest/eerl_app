import 'dart:io';

import 'package:flutter/material.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/router/app_route_data.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/features/collection/model/collection_channel.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/features/bootstrap/service/item_image_cache_service.dart';
import 'package:eerl_app/shared/widgets/app_screen_header.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import '../widgets/collection_detail_assets.dart';
import '../widgets/collection_detail_sections.dart';
import '../model/collection_detail_status.dart';
import 'package:eerl_app/core/theme/app_layout.dart';
import 'package:eerl_app/shared/widgets/app_load_error_view.dart';

class CollectionDetailScreen extends StatefulWidget {
  const CollectionDetailScreen({super.key, this.collectionId, this.status});
  final String? collectionId;
  final CollectionDetailStatus? status;

  @override
  State<CollectionDetailScreen> createState() => _CollectionDetailScreenState();
}

class _CollectionDetailScreenState extends State<CollectionDetailScreen> {
  late final LocalQueryController<
    ({CollectionModel? collection, List<CollectionItemModel> items})
  >
  _controller;

  @override
  void initState() {
    super.initState();
    _controller = LocalQueryController(() async {
      final collectionId = widget.collectionId;
      if (collectionId == null || widget.status != null) {
        return (collection: null, items: const <CollectionItemModel>[]);
      }
      final collection = await EerlLocalRepository.instance.getCollection(
        collectionId,
      );
      final items = await EerlLocalRepository.instance.getCollectionItems(
        collectionId,
      );
      return (collection: collection, items: items);
    })..load();
  }

  /// Opens the rejected collection in the form, filled in as it was sent;
  /// Submit there sends it again under the same slip number.
  Future<void> _correct(CollectionModel collection) async {
    await context.push<Object?>(
      AppRoutes.addCollection,
      extra: AddCollectionRouteData(
        initialType: CollectionChannel.of(collection.channel),
        collectionId: collection.id,
      ),
    );
    if (mounted) await _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.backgroundColor,
    body: SafeArea(
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (_controller.isLoading && !_controller.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final collection = _controller.data?.collection;
          if (collection == null && widget.status != null) {
            final mock = _mockData(context, widget.status!);
            return _content(context, mock.$1, mock.$2);
          }
          if (_controller.error != null || collection == null) {
            return AppLoadErrorView(onRetry: _controller.load);
          }
          return _content(context, collection, _controller.data!.items);
        },
      ),
    ),
  );

  Widget _content(
    BuildContext context,
    CollectionModel collection,
    List<CollectionItemModel> items,
  ) {
    final l10n = context.l10n;
    final isDraft = collection.status.toUpperCase() == 'DRAFT';
    final rejected = collection.status.toUpperCase() == 'REJECTED';
    final totalPrice = collection.showPrice
        ? collection.totalAmount ??
              items.fold<double>(0, (sum, item) => sum + (item.amount ?? 0))
        : null;
    final quantities = <String, double>{};
    for (final item in items) {
      final unit = detailUnit(item.unitCode);
      quantities[unit] = (quantities[unit] ?? 0) + item.qty;
    }
    String? text(String? value) =>
        value?.trim().isNotEmpty == true ? value!.trim() : null;
    final documentNumber = collection.documentNumber(
      l10n.collectionDetailDocumentPending,
    );
    final info = <(String, String)>[
      (l10n.collectionDetailSlipNumber, collection.slipNumber ?? collection.id),
      if (documentNumber != null)
        (l10n.collectionDetailDocumentNumber, documentNumber),
      // The real person, under the name of their part; a sample name stood
      // here when none was typed.
      if (collection.personName case final person?)
        (
          switch (collection.channel.trim().toUpperCase()) {
            'RAMP' => l10n.collectionDetailRagpicker,
            'MRF' => l10n.collectionDetailMrfLabour,
            _ => l10n.collectionGivenBy,
          },
          person,
        ),
      if (text(collection.vehiclePlateNumber) case final plate?)
        (l10n.verificationDetailVehicleNumber, plate),
      (l10n.collectionDetailAgent, collection.agentName),
      if (text(collection.paidBy) case final paidBy?)
        (l10n.verificationDetailPaymentType, paidBy),
      if (text(collection.handedOverBy) case final labour?
          when labour != text(collection.givenByName) &&
              labour != collection.personName)
        (l10n.collectionReceiptLabor.replaceAll(':', '').trim(), labour),
    ];

    final scroll = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        20,
        AppScreenHeaderMetrics.topInset,
        20,
        20,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppLayout.pageMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppScreenHeader(
                title: l10n.collectionDetailTitle,
                subtitle: collection.slipNumber ?? collection.id,
                leading: InkWell(
                  key: const Key('collection-detail-back'),
                  onTap: () => Navigator.of(context).maybePop(),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary500,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SvgPicture.asset(CollectionDetailAssets.back),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (!isDraft) ...[
                DetailStatusCard(
                  status: collection.status,
                  reason: rejected ? collection.rejectionReason : null,
                  remarks: rejected ? collection.rejectionRemarks : null,
                ),
                const SizedBox(height: 12),
              ],
              DetailSummaryCard(
                channel: collection.channel,
                dateTime: _date(collection.collectedAt ?? collection.updatedAt),
                itemCount: items.length,
                quantities: quantities,
                totalPrice: totalPrice,
              ),
              const SizedBox(height: 12),
              DetailSection(
                title: l10n.collectionDetailInfo,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DetailInfoGrid(entries: info),
                    if (collection.handoverPhotoUrls.isNotEmpty) ...[
                      const Divider(height: 24, color: AppColors.cool200),
                      Text(
                        switch (collection.channel.trim().toUpperCase()) {
                          'RAMP' => l10n.collectionDetailRampPersonPhoto,
                          'MRF' => l10n.collectionRampHandoverPhoto,
                          _ => l10n.uiVehiclePhoto,
                        },
                        style: AppTextStyles.mediumSH9_12.copyWith(
                          color: AppColors.neutral500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DetailPhotoStrip(
                        key: const Key('collection-vehicle-photo'),
                        paths: collection.handoverPhotoUrls,
                        onPhotoTap: _openImagePreview,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              DetailSection(
                title: l10n.collectionDetailReceivedItems,
                trailing: Text(
                  l10n.collectionDetailItemCount(items.length),
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: AppColors.neutral500,
                  ),
                ),
                child: items.isEmpty
                    ? Text(l10n.dashboardEmptyMessage)
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          // Two items side by side on a wide tablet.
                          final twoUp = constraints.maxWidth >= 720;
                          final width = twoUp
                              ? (constraints.maxWidth - 12) / 2
                              : constraints.maxWidth;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              for (var i = 0; i < items.length; i++)
                                SizedBox(
                                  width: width,
                                  child: DetailItemTile(
                                    item: items[i],
                                    thumbnail:
                                        text(items[i].itemImageUrl) ??
                                        _fallbackThumbnail(i),
                                    showPrice: collection.showPrice,
                                    onPhotoTap: _openImagePreview,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),
              DetailSection(
                title: l10n.collectionDetailWeightSummary,
                child: DetailWeightTable(items: items, totalPrice: totalPrice),
              ),
            ],
          ),
        ),
      ),
    );

    // The action stays at the bottom, always within reach.
    return Column(
      children: [
        Expanded(child: scroll),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: const BoxDecoration(
            color: AppColors.neutral50,
            boxShadow: [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 12,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: isDraft
              ? _DraftActions(
                  onSave: () => _save(collection, items, submit: false),
                  onSubmit: () => _save(collection, items, submit: true),
                )
              : rejected
              // A rejected slip is corrected and sent again under its own
              // number (the docs); it had nothing but Preview Slip.
              ? Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: OutlinedButton(
                          key: const Key('collection-detail-preview-slip'),
                          onPressed: () => context.push<void>(
                            AppRoutes.collectionReceipt,
                            extra: collection.id,
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary600,
                            side: const BorderSide(color: AppColors.primary500),
                            textStyle: AppTextStyles.semiboldH9_14,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(l10n.collectionDetailPreviewSlip),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          key: const Key('collection-detail-correct'),
                          onPressed: () => _correct(collection),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: AppColors.primary500,
                            foregroundColor: AppColors.neutral50,
                            textStyle: AppTextStyles.semiboldH9_14,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(l10n.collectionDetailCorrectResend),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    key: const Key('collection-detail-preview-slip'),
                    onPressed: () => context.push<void>(
                      AppRoutes.collectionReceipt,
                      extra: collection.id,
                    ),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: AppColors.primary500,
                      foregroundColor: AppColors.neutral50,
                      textStyle: AppTextStyles.boldH7_16,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: SvgPicture.asset(
                      CollectionDetailAssets.preview,
                      width: 22,
                      height: 22,
                    ),
                    label: Text(l10n.collectionDetailPreviewSlip),
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _save(
    CollectionModel collection,
    List<CollectionItemModel> items, {
    required bool submit,
  }) async {
    try {
      await EerlLocalRepository.instance.saveCollection(
        collection: collection,
        items: items,
        submit: submit,
      );
      if (!mounted) return;
      if (submit) {
        context.pushReplacement(
          AppRoutes.collectionReceipt,
          extra: collection.id,
        );
      } else {
        Navigator.of(context).maybePop();
      }
    } catch (error) {
      if (!mounted) return;
      AppSnackbar.error(
        context,
        title: context.l10n.toastCollectionNotSaved,
        message: error.toString(),
      );
    }
  }

  String _date(String value) {
    final parsed = DateTime.tryParse(value)?.toLocal();
    return parsed == null
        ? value
        : DateFormat('dd MMM yyyy, hh:mm a').format(parsed);
  }

  String _fallbackThumbnail(int index) => const [
    'packages/pickup_supervisor/assets/images/driver/pickup/pet_empty.png',
    'assets/images/collection_detail/figma/raw_08.png',
    'assets/images/collection_detail/figma/raw_14.png',
  ][index % 3];

  Future<void> _openImagePreview(String source) async {
    final path = source.trim();
    if (path.isEmpty) return;

    ImageProvider imageProvider;
    if (path.startsWith('assets/') || path.startsWith('packages/')) {
      imageProvider = AssetImage(path);
    } else {
      final uri = Uri.tryParse(path);
      final isRemote =
          uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
      if (isRemote) {
        final cachedFile = await ItemImageCacheService.instance.localFileForUrl(
          path,
        );
        imageProvider = cachedFile == null
            ? NetworkImage(path)
            : FileImage(cachedFile);
      } else {
        imageProvider = FileImage(File(path));
      }
    }
    if (!mounted) return;
    await AppImagePreviewDialog.show(context, imageProvider: imageProvider);
  }

  (CollectionModel, List<CollectionItemModel>) _mockData(
    BuildContext context,
    CollectionDetailStatus status,
  ) {
    final statusValue = switch (status) {
      CollectionDetailStatus.draft => 'DRAFT',
      CollectionDetailStatus.pending => 'SUBMITTED',
      CollectionDetailStatus.approved => 'APPROVED',
      CollectionDetailStatus.rejected => 'REJECTED',
    };
    final collection = CollectionModel(
      id: '#REC-2026-002',
      centerId: 'preview-center',
      agentId: 'preview-agent',
      agentName: context.l10n.verificationRahulPatel,
      channel: context.l10n.verificationFilterD2d,
      status: statusValue,
      slipNumber: 'AAN-261119-07-012',
      referenceNumber: 'SUR-AAN-2627-COL-0042',
      collectedAt: '2026-10-24T15:45:00',
      vehiclePlateNumber: context.l10n.verificationDetailVehicleValue,
      givenByName: context.l10n.verificationDetailGivenByValue,
      paidBy: context.l10n.verificationDetailCash,
      totalAmount: 35550,
      totalQty: 890,
      handoverPhotoUrls: const [
        'assets/images/collection_detail/figma/raw_01.png',
      ],
      rejectionReason: status == CollectionDetailStatus.rejected
          ? context.l10n.collectionDetailRemarksValue
          : null,
      updatedAt: '2026-10-24T15:45:00',
      syncState: 'synced',
    );
    final names = [
      context.l10n.collectionDetailPetBottles,
      context.l10n.collectionDetailHdpeRigid,
      context.l10n.collectionDetailPpHardPlastics,
    ];
    final units = ['KG', 'PCS', 'KG'];
    final quantities = [270.0, 80.0, 270.0];
    final items = List.generate(
      3,
      (index) => CollectionItemModel(
        id: 'preview-$index',
        collectionId: collection.id,
        itemId: 'preview-$index',
        name: names[index],
        qty: quantities[index],
        verifiedQty: quantities[index],
        rate: 45,
        amount: 12150,
        photoUrls: [
          [
            'packages/pickup_supervisor/assets/images/driver/pickup/pet_photo.png',
            'packages/pickup_supervisor/assets/images/driver/pickup/hdpe_photo.png',
            'assets/images/collection_detail/pp_collection.png',
          ][index],
          [
            'packages/pickup_supervisor/assets/images/driver/pickup/pet_photo.png',
            'packages/pickup_supervisor/assets/images/driver/pickup/hdpe_photo.png',
            'assets/images/collection_detail/pp_collection.png',
          ][index],
        ],
        sortOrder: index,
        unitCode: units[index],
        itemImageUrl: [
          'packages/pickup_supervisor/assets/images/driver/pickup/pet_empty.png',
          'assets/images/collection_detail/figma/raw_08.png',
          'assets/images/collection_detail/figma/raw_14.png',
        ][index],
      ),
    );
    return (collection, items);
  }
}

class _DraftActions extends StatelessWidget {
  const _DraftActions({required this.onSave, required this.onSubmit});
  final VoidCallback onSave;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: SizedBox(
          height: 52,
          child: OutlinedButton(
            key: const Key('collection-detail-save-draft'),
            onPressed: onSave,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary500,
              side: const BorderSide(color: AppColors.primary500),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(context.l10n.collectionSaveDraft),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: SizedBox(
          height: 52,
          child: ElevatedButton(
            key: const Key('collection-detail-submit'),
            onPressed: onSubmit,
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: AppColors.primary500,
              foregroundColor: AppColors.neutral50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(context.l10n.collectionSubmit),
          ),
        ),
      ),
    ],
  );
}
