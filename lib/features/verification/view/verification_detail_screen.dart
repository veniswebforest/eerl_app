import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/features/records/widgets/collection_material_card.dart';
import 'package:eerl_app/features/verification/model/verification_entry.dart';
import 'package:eerl_app/features/verification/view/reject_collection_screen.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:eerl_app/shared/widgets/status_accent.dart';

class VerificationDetailScreen extends StatefulWidget {
  const VerificationDetailScreen({
    super.key,
    required this.collectionId,
    this.initialStatus,
  });

  final String collectionId;
  final VerificationDetailStatus? initialStatus;

  @override
  State<VerificationDetailScreen> createState() => _State();
}

class _State extends State<VerificationDetailScreen> {
  late final LocalQueryController<
    ({CollectionModel? collection, List<CollectionItemModel> items})
  >
  controller;
  VerificationDetailStatus? statusOverride;
  bool reviewing = false;

  @override
  void initState() {
    super.initState();
    statusOverride = widget.initialStatus;
    controller = LocalQueryController(() async {
      final repository = EerlLocalRepository.instance;
      return (
        collection: await repository.getCollection(widget.collectionId),
        items: await repository.getCollectionItems(widget.collectionId),
      );
    })..load();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.backgroundColor,
    body: SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (controller.isLoading && !controller.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = _Data.fromLocal(
            context,
            controller.data?.collection,
            controller.data?.items ?? const [],
          );
          final status = statusOverride ?? data.status;
          return _Content(
            data: data,
            status: status,
            actions: status == VerificationDetailStatus.pending
                ? _Actions(
                    saving: reviewing,
                    onReject: reviewing
                        ? null
                        : () => _reject(data.collectionNumber),
                    onApprove: reviewing ? null : _approve,
                  )
                : null,
          );
        },
      ),
    ),
  );

  Future<void> _approve() => _saveReview(approved: true);

  Future<void> _reject(String collectionNumber) async {
    final decision = await context.push<CollectionRejectionDecision>(
      AppRoutes.rejectCollection,
      extra: collectionNumber,
    );
    if (decision == null || !mounted) return;
    await _saveReview(
      approved: false,
      reason: decision.reason,
      remarks: decision.remarks,
    );
  }

  Future<void> _saveReview({
    required bool approved,
    String? reason,
    String? remarks,
  }) async {
    if (reviewing) return;
    setState(() => reviewing = true);
    try {
      final repository = EerlLocalRepository.instance;
      if (approved) {
        await repository.approveCollection(widget.collectionId);
      } else {
        await repository.rejectCollection(
          widget.collectionId,
          reason!,
          remarks: remarks,
        );
      }
      if (!mounted) return;
      setState(() {
        statusOverride = approved
            ? VerificationDetailStatus.approved
            : VerificationDetailStatus.rejected;
      });
      AppTopNotification.show(
        context,
        key: Key(
          approved
              ? 'collection-approved-notification'
              : 'collection-rejected-notification',
        ),
        title: approved
            ? context.l10n.toastCollectionApproved
            : context.l10n.toastCollectionRejected,
        subtitle: approved
            ? context.l10n.collectionApprovalSuccess
            : context.l10n.toastCollectionRejectedMessage,
        tone: approved
            ? AppTopNotificationTone.success
            : AppTopNotificationTone.error,
      );
      unawaited(BootstrapSyncService.instance.triggerAfterLocalMutation());
    } on Object catch (error) {
      if (!mounted) return;
      AppSnackbar.error(
        context,
        title: context.l10n.toastReviewNotSaved,
        message: AppTopNotification.readableError('$error'),
      );
    } finally {
      if (mounted) setState(() => reviewing = false);
    }
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.data,
    required this.status,
    required this.actions,
  });
  final _Data data;
  final VerificationDetailStatus status;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rejected = status == VerificationDetailStatus.rejected;
    final approved = status == VerificationDetailStatus.approved;
    final price = data.price;
    String kg(double value) => '${value.toStringAsFixed(2)} KG';
    return AppDetailBody(
      header: AppDetailHeader(
        title: l.collectionDetailTitle,
        subtitle: data.collectionNumber,
        backKey: const Key('verification-detail-back'),
      ),
      actions: actions,
      children: [
        if (rejected)
          VerificationRejectReasonCard(
            reason: data.rejectionReason,
            remarks: data.rejectionRemarks,
          )
        else
          AppDetailStatusBanner(
            tone: approved ? AppDetailTone.done : AppDetailTone.pending,
            icon: approved ? Icons.verified_outlined : null,
            title: approved
                ? l.collectionDetailApproved
                : l.collectionDetailPending,
          ),
        AppDetailHero(
          icon: price == null
              ? Icons.scale_outlined
              : Icons.currency_rupee_rounded,
          label: price == null
              ? l.verificationDetailTotalCollected
              : l.collectionDetailTotalPrice,
          value: price == null
              ? kg(data.collected)
              : '₹${NumberFormat('#,##0.00').format(price)}',
          valueColor: price == null ? null : AppColors.primary600,
          chips: [
            AppDetailChip(
              icon: Icons.local_shipping_outlined,
              label: data.channel,
            ),
            AppDetailChip(icon: Icons.event_outlined, label: data.date),
            if (data.weightGap)
              AppDetailChip(
                key: const Key('verification-detail-weight-gap'),
                icon: Icons.warning_amber_rounded,
                label: l.verificationWeightGap,
              ),
            AppDetailChip(
              icon: Icons.inventory_2_outlined,
              label: l.collectionDetailItemCount(data.items.length),
            ),
          ],
        ),
        DetailSection(
          title: l.collectionDetailInfo,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DetailInfoGrid(
                entries: [
                  (l.collectionDetailSlipNumber, data.collectionNumber),
                  if (data.documentNumber case final documentNumber?)
                    (l.collectionDetailDocumentNumber, documentNumber),
                  (
                    l.verificationDetailCollectionCenter.replaceAll(
                      RegExp(r"\s*[:：]\s*$"),
                      "",
                    ),
                    data.center,
                  ),
                  (l.collectionDetailAgent, data.agent),
                  if (data.givenBy case final givenBy?)
                    (
                      switch (data.channel.trim().toUpperCase()) {
                        'RAMP' => l.collectionDetailRagpicker,
                        'MRF' => l.collectionDetailMrfLabour,
                        _ => l.verificationDetailGivenBy,
                      },
                      givenBy,
                    ),
                  if (data.vehicle case final vehicle?)
                    (l.verificationDetailVehicleNumber, vehicle),
                  if (data.payment case final payment?)
                    (l.verificationDetailPaymentType, payment),
                ],
              ),
              if (data.vehiclePhoto case final photo?) ...[
                const Divider(height: 24, color: AppColors.cool200),
                Text(
                  switch (data.channel.trim().toUpperCase()) {
                    'RAMP' => l.collectionDetailRampPersonPhoto,
                    'MRF' => l.collectionRampHandoverPhoto,
                    _ => l.uiVehiclePhoto,
                  },
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: AppColors.neutral500,
                  ),
                ),
                const SizedBox(height: 6),
                DetailPhotoStrip(
                  key: const Key('preview-verification-vehicle-photo'),
                  paths: [photo],
                  size: 88,
                  onPhotoTap: (path) =>
                      AppImagePreviewDialog.showSource(context, path),
                ),
              ],
            ],
          ),
        ),
        DetailSection(
          title: l.collectionDetailReceivedItems,
          trailing: Text(
            l.collectionDetailItemCount(data.items.length),
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.neutral500,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < data.items.length; index++) ...[
                CollectionMaterialCard(
                  item: data.items[index],
                  thumbnailPath:
                      data.items[index].itemImageUrl?.trim().isNotEmpty == true
                      ? data.items[index].itemImageUrl
                      : _fallbackItemThumbnail(index),
                  collectionWeightLabel: approved || rejected
                      ? l.verificationDetailCollectedWeight
                      : l.verificationDetailCollected,
                  verifiedWeightLabel: approved || rejected
                      ? l.verificationDetailVerifiedWeight
                      : l.verificationDetailVerified,
                  rateLabel: l.collectionDetailRate,
                  totalLabel: l.collectionDetailMaterialTotal,
                  matchSummaryDesign: true,
                  onPhotoTap: (path) =>
                      AppImagePreviewDialog.showSource(context, path),
                ),
                if (index != data.items.length - 1)
                  const Divider(height: 28, color: AppColors.cool200),
              ],
            ],
          ),
        ),
        DetailSection(
          title: l.collectionDetailWeightSummary,
          child: DetailInfoGrid(
            entries: [
              (l.verificationDetailTotalCollected, kg(data.collected)),
              (l.verificationDetailTotalVerified, kg(data.verified)),
              (
                l.verificationDetailDifference,
                kg(data.verified - data.collected),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The red status banner of a rejected collection: the reason, and the
/// remarks under it when there are any. It is the kit's status banner with
/// room for a second labelled line.
@visibleForTesting
class VerificationRejectReasonCard extends StatelessWidget {
  const VerificationRejectReasonCard({
    super.key,
    required this.reason,
    this.remarks,
  });
  final String reason;
  final String? remarks;
  @override
  Widget build(BuildContext context) {
    const tone = AppDetailTone.rejected;
    final label = AppTextStyles.mediumSH9_12.copyWith(
      color: AppColors.neutral600,
    );
    final value = AppTextStyles.semiboldH9_14.copyWith(
      color: AppColors.neutral950,
    );
    final note = remarks?.trim();
    return StatusAccent(
      color: tone.accent,
      radius: 14,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
        decoration: BoxDecoration(
          color: tone.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: tone.accent.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(tone.icon, size: 22, color: tone.color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.verificationRejected,
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: tone.color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(context.l10n.collectionDetailReasonLabel, style: label),
            const SizedBox(height: 2),
            Text(
              reason.trim().isEmpty ? '—' : reason.trim(),
              key: const Key('verification-rejection-reason-value'),
              style: value,
            ),
            if (note != null && note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(context.l10n.uiRemarks, style: label),
              const SizedBox(height: 2),
              Text(
                note,
                style: AppTextStyles.regularB7_14.copyWith(
                  color: AppColors.neutral900,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.onReject,
    required this.onApprove,
    required this.saving,
  });
  final VoidCallback? onReject;
  final VoidCallback? onApprove;
  final bool saving;
  @override
  Widget build(BuildContext context) => AppDetailActionBar(
    children: [
      OutlinedButton(
        key: const Key('verification-reject-button'),
        onPressed: onReject,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.red600,
          side: const BorderSide(color: AppColors.red600),
        ),
        child: Text(context.l10n.verificationDetailReject),
      ),
      ElevatedButton(
        key: const Key('verification-approve-button'),
        onPressed: onApprove,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.primary500,
          foregroundColor: AppColors.neutral50,
        ),
        child: saving
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.neutral50,
                ),
              )
            : Text(context.l10n.verificationDetailApprove),
      ),
    ],
  );
}

class _Data {
  const _Data({
    required this.collectionNumber,
    required this.documentNumber,
    required this.center,
    required this.date,
    required this.channel,
    required this.givenBy,
    required this.vehicle,
    required this.agent,
    required this.payment,
    required this.vehiclePhoto,
    required this.items,
    required this.collected,
    required this.verified,
    required this.price,
    required this.status,
    this.weightGap = false,
    required this.rejectionReason,
    required this.rejectionRemarks,
  });
  final String collectionNumber;
  final String? documentNumber;
  final String center;
  final String date;
  final String channel;
  final String? givenBy;
  final String? vehicle;
  final String agent;
  final String? payment;
  final String? vehiclePhoto;
  final List<CollectionItemModel> items;
  final double collected;
  final double verified;
  final double? price;
  final VerificationDetailStatus status;
  final bool weightGap;
  final String rejectionReason;
  final String rejectionRemarks;

  factory _Data.fromLocal(
    BuildContext context,
    CollectionModel? collection,
    List<CollectionItemModel> localItems,
  ) {
    final items = localItems;
    final collected = items.fold<double>(0, (sum, item) => sum + item.qty);
    final verified = items.fold<double>(
      0,
      (sum, item) => sum + (item.verifiedQty ?? item.qty),
    );
    final normalized = collection?.status.toUpperCase();
    final status = normalized == 'REJECTED'
        ? VerificationDetailStatus.rejected
        : const {'APPROVED', 'VERIFIED'}.contains(normalized)
        ? VerificationDetailStatus.approved
        : VerificationDetailStatus.pending;
    final parsed = DateTime.tryParse(
      collection?.collectedAt ?? collection?.updatedAt ?? '',
    )?.toLocal();
    return _Data(
      collectionNumber:
          collection?.slipNumber ??
          context.l10n.verificationDetailCollectionIdValue,
      documentNumber: collection == null
          ? context.l10n.collectionDetailDocumentPending
          : collection.documentNumber(
              context.l10n.collectionDetailDocumentPending,
            ),
      center: collection?.centerName ?? context.l10n.verificationSuratSouth,
      date: parsed == null
          ? context.l10n.collectionDetailDateValue
          : DateFormat('dd MMM yyyy, hh:mm a').format(parsed),
      channel: collection?.channel ?? context.l10n.verificationFilterD2d,
      // The sample values only fill the design preview; a real collection
      // shows what it has and hides an empty row.
      givenBy: collection == null
          ? context.l10n.verificationDetailGivenByValue
          : collection.personName,
      vehicle: collection == null
          ? context.l10n.verificationDetailVehicleValue
          : _text(collection.vehiclePlateNumber),
      agent: collection?.agentName ?? context.l10n.verificationRahulPatel,
      payment: collection == null
          ? context.l10n.verificationDetailCash
          : _text(collection.paidBy),
      vehiclePhoto: collection?.handoverPhotoUrls.firstOrNull,
      items: items,
      // What the agent declared, line by line. The collection's own total
      // is the verified one, so the summary always showed no difference.
      collected: collected,
      verified: verified,
      price: collection?.showPrice == true
          ? collection?.totalAmount ??
                items.fold<double>(0, (sum, item) => sum + (item.amount ?? 0))
          : null,
      status: status,
      weightGap: collection?.weightGap ?? false,
      rejectionReason: collection?.rejectionReason ?? '',
      rejectionRemarks: collection?.rejectionRemarks ?? '',
    );
  }
}

String? _text(String? value) =>
    value?.trim().isNotEmpty == true ? value!.trim() : null;

String _fallbackItemThumbnail(int index) => const [
  'packages/pickup_supervisor/assets/images/driver/pickup/pet_empty.png',
  'assets/images/collection_detail/figma/raw_08.png',
  'assets/images/collection_detail/figma/raw_14.png',
][index % 3];
