import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:eerl_app/shared/widgets/custom_app_bar.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import '../model/transfer_request_detail_state.dart';
import '../model/transfer_quantity.dart';
import 'supervisor_transfer_approval_screen.dart';
import 'supervisor_transfer_reject_screen.dart';
import 'transfer_dispatch_flow_screen.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:eerl_app/shared/widgets/app_load_error_view.dart';

typedef TransferRequestDetailData = ({
  TransferModel? transfer,
  List<TransferItemModel> items,
});
typedef TransferRequestDetailLoader =
    Future<TransferRequestDetailData> Function(String transferId);
typedef TransferRequestRejectHandler =
    Future<void> Function(String transferId, String reason, String? remarks);

class TransferRequestDetailScreen extends StatefulWidget {
  const TransferRequestDetailScreen({
    super.key,
    required this.transferId,
    this.detailLoader,
    this.roleLoader,
    this.rejectHandler,
    this.lineStockLoader,
  });

  /// Stock in hand and free to send per item of the transfer; the phone's
  /// own figures when not given.
  final Future<Map<String, ({double inHand, double free})>> Function(
    String transferId,
  )?
  lineStockLoader;

  final String transferId;
  final TransferRequestDetailLoader? detailLoader;
  final Future<String?> Function()? roleLoader;
  final TransferRequestRejectHandler? rejectHandler;

  @override
  State<TransferRequestDetailScreen> createState() =>
      _TransferRequestDetailScreenState();
}

class _TransferRequestDetailScreenState
    extends State<TransferRequestDetailScreen> {
  bool _dispatchFlowOpen = false;
  bool _approvalFlowOpen = false;
  bool _rejectionFlowOpen = false;
  String? _rejectionReasonOverride;
  String? _rejectionRemarksOverride;
  bool _isSupervisor = false;
  bool _roleLoaded = false;
  late final LocalQueryController<TransferRequestDetailData> _controller;

  /// Stock in hand and free to send for each line; null until read.
  Map<String, ({double inHand, double free})>? _lineStock;

  @override
  void initState() {
    super.initState();
    _controller = LocalQueryController(() {
      final loader = widget.detailLoader;
      if (loader != null) return loader(widget.transferId);
      return _loadLocalDetail(widget.transferId);
    })..load();
    _controller.addListener(_loadLineStock);
    _loadRole();
  }

  /// Read again with the transfer, so the figures follow a sync.
  Future<void> _loadLineStock() async {
    final loader = widget.lineStockLoader;
    if (loader == null && widget.detailLoader != null) return;
    try {
      final stock =
          await (loader?.call(widget.transferId) ??
              EerlLocalRepository.instance.getTransferLineStock(
                widget.transferId,
              ));
      if (mounted) setState(() => _lineStock = stock);
    } catch (_) {
      // The rows are left out while the stock cannot be read.
    }
  }

  Future<void> _loadRole() async {
    final role =
        await (widget.roleLoader?.call() ??
            EerlLocalRepository.instance.activeRole);
    if (!mounted) return;
    setState(() {
      _isSupervisor = role?.toUpperCase().contains('SUPERVISOR') == true;
      _roleLoaded = true;
    });
  }

  Future<TransferRequestDetailData> _loadLocalDetail(String transferId) async {
    final values = await Future.wait<Object?>([
      EerlLocalRepository.instance.getTransfer(transferId),
      EerlLocalRepository.instance.getTransferItems(transferId),
    ]);
    return (
      transfer: values[0] as TransferModel?,
      items: values[1]! as List<TransferItemModel>,
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_loadLineStock);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_dispatchFlowOpen && !_approvalFlowOpen && !_rejectionFlowOpen,
    child: _rejectionFlowOpen
        ? SupervisorTransferRejectScreen(
            onBack: () => setState(() => _rejectionFlowOpen = false),
            onConfirm: (rejection) =>
                _rejectTransfer(_controller.data!.transfer!, rejection),
          )
        : _approvalFlowOpen
        ? SupervisorTransferApprovalScreen(
            transfer: _controller.data!.transfer!,
            items: _controller.data!.items,
            onBack: () => setState(() => _approvalFlowOpen = false),
            onApproved: () {
              setState(() => _approvalFlowOpen = false);
              _controller.load();
            },
          )
        : _dispatchFlowOpen
        ? TransferDispatchFlowScreen(
            onBack: () => setState(() => _dispatchFlowOpen = false),
            onComplete: () {
              setState(() => _dispatchFlowOpen = false);
              _controller.load();
            },
            transfer: _controller.data!.transfer!,
            items: _controller.data!.items,
          )
        : ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              if (_controller.isLoading && !_controller.hasData) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (_controller.error != null ||
                  _controller.data?.transfer == null) {
                return Scaffold(
                  appBar: CustomAppBar(
                    title: context.l10n.transferDetailTitle,
                    backIconAsset: 'assets/icons/records/back.svg',
                    titleStyle: AppTextStyles.semiboldH6_20,
                    backButtonRadius: 12,
                  ),
                  body: AppLoadErrorView(onRetry: _controller.load),
                );
              }
              final transfer = _controller.data?.transfer;
              return _TransferRequestDetailContent(
                state: _rejectionReasonOverride != null
                    ? TransferRequestDetailState.rejected
                    : _detailState(transfer!.status),
                transfer: transfer,
                items: _controller.data?.items ?? const <TransferItemModel>[],
                isSupervisor: _isSupervisor,
                roleLoaded: _roleLoaded,
                onApprove: () => setState(() => _approvalFlowOpen = true),
                onReject: () => setState(() => _rejectionFlowOpen = true),
                onVehicleArrived: () =>
                    setState(() => _dispatchFlowOpen = true),
                lineStock: _lineStock,
                rejectionReasonOverride: _rejectionReasonOverride,
                rejectionRemarksOverride: _rejectionRemarksOverride,
              );
            },
          ),
  );

  Future<void> _rejectTransfer(
    TransferModel transfer,
    TransferRejection rejection,
  ) async {
    final reason = rejection.reasons.join(', ');
    if (reason.isEmpty) return;
    try {
      final handler = widget.rejectHandler;
      if (handler != null) {
        await handler(transfer.id, reason, rejection.remarks);
      } else {
        await EerlLocalRepository.instance.rejectTransfer(
          transferId: transfer.id,
          reason: reason,
          remarks: rejection.remarks,
        );
        unawaited(BootstrapSyncService.instance.triggerAfterLocalMutation());
      }
      if (!mounted) return;
      setState(() {
        _rejectionFlowOpen = false;
        _rejectionReasonOverride = reason;
        _rejectionRemarksOverride = rejection.remarks;
      });
      AppTopNotification.show(
        context,
        key: const Key('supervisor-transfer-rejected-banner'),
        closeButtonKey: const Key('supervisor-transfer-rejected-banner-close'),
        title: context.l10n.uiRequestRejected,
        subtitle: context.l10n.uiNumberRejected(transfer.number ?? transfer.id),
        tone: AppTopNotificationTone.error,
      );
      await _controller.load();
    } on Object catch (error) {
      if (!mounted) return;
      AppSnackbar.error(
        context,
        title: context.l10n.toastDecisionNotSaved,
        message: error.toString(),
      );
    }
  }

  TransferRequestDetailState _detailState(String value) {
    final status = value.toUpperCase();
    if (status.contains('REJECT')) {
      return TransferRequestDetailState.rejected;
    }
    if (status.contains('UNAVAILABLE') || status.contains('CANCEL')) {
      return TransferRequestDetailState.vehicleUnavailable;
    }
    if (status.contains('COMPLET') ||
        status.contains('CLOSED') ||
        status.contains('HAND') ||
        status.contains('RECEIV')) {
      return TransferRequestDetailState.completed;
    }
    if (status.contains('DISPATCH') ||
        status.contains('LOADING') ||
        status.contains('APPROV')) {
      return TransferRequestDetailState.waitingForLoading;
    }
    return TransferRequestDetailState.pendingVerification;
  }
}

class _TransferRequestDetailContent extends StatelessWidget {
  const _TransferRequestDetailContent({
    required this.state,
    required this.transfer,
    required this.items,
    required this.isSupervisor,
    required this.roleLoaded,
    required this.onApprove,
    required this.onReject,
    required this.onVehicleArrived,
    this.rejectionReasonOverride,
    this.rejectionRemarksOverride,
    this.lineStock,
  });

  /// Stock in hand and free to send per item; null while not read.
  final Map<String, ({double inHand, double free})>? lineStock;

  final TransferRequestDetailState state;
  final TransferModel? transfer;
  final List<TransferItemModel> items;
  final bool isSupervisor;
  final bool roleLoaded;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onVehicleArrived;
  final String? rejectionReasonOverride;
  final String? rejectionRemarksOverride;

  bool get _isRejected => state == TransferRequestDetailState.rejected;

  bool get _isCompleted => state == TransferRequestDetailState.completed;

  bool get _isLoading => state == TransferRequestDetailState.waitingForLoading;

  bool get _isVehicleUnavailable =>
      state == TransferRequestDetailState.vehicleUnavailable;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final transfer = this.transfer;
    final supervisorCompleted = isSupervisor && _isCompleted;
    final status = transfer?.status.toUpperCase() ?? '';
    final hasVehicle =
        transfer?.plannedVehicleNumber != null ||
        transfer?.vehiclePlate != null;
    final showSupervisorActions =
        roleLoaded &&
        isSupervisor &&
        (status == 'REQUESTED' || status == 'PENDING');
    final showVehicleArrived =
        roleLoaded && !isSupervisor && status == 'APPROVED';

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: AppDetailBody(
          scrollKey: const Key('transfer-request-detail-scroll'),
          header: AppDetailHeader(
            title: l10n.transferDetailTitle,
            subtitle:
                transfer?.number ??
                transfer?.id ??
                l10n.transferDetailRequestId,
          ),
          actions: showSupervisorActions
              ? AppDetailActionBar(
                  children: [
                    OutlinedButton(
                      key: const Key('supervisor-transfer-reject'),
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.red600,
                        side: const BorderSide(color: AppColors.red600),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(l10n.supervisorTransferReject),
                    ),
                    ElevatedButton(
                      key: const Key('supervisor-transfer-approve'),
                      onPressed: onApprove,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: AppColors.primary500,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(l10n.supervisorTransferApprove),
                    ),
                  ],
                )
              : showVehicleArrived
              ? AppDetailActionBar(
                  children: [
                    ElevatedButton(
                      key: const Key('transfer-vehicle-arrived'),
                      onPressed: onVehicleArrived,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: AppColors.primary500,
                        foregroundColor: AppColors.neutral50,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        l10n.transferVehicleArrived,
                        style: AppTextStyles.semiboldH8_16,
                      ),
                    ),
                  ],
                )
              : null,
          children: [
            _statusBanner(context),
            _stockHero(context),
            _RouteCard(
              from:
                  transfer?.centerName ??
                  (transfer == null
                      ? l10n.transferDetailFromLocationValue
                      : '—'),
              // The supervisor's rejected view leaves the destination out.
              to: isSupervisor && _isRejected
                  ? null
                  : transfer?.destinationName ??
                        transfer?.destinationId ??
                        (transfer == null
                            ? l10n.transferDetailToLocationValue
                            : '—'),
            ),
            _informationSection(context),
            if (_overFree)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  context.l10n.supervisorTransferOverFree,
                  key: const Key('transfer-over-free-warning'),
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: AppColors.red600,
                  ),
                ),
              ),
            if (supervisorCompleted) ...[
              _ItemsSection(items: items, title: l10n.uiStockInHand),
              if (transfer != null && hasVehicle)
                _SupervisorVehicleInformationCard(transfer: transfer),
              if (transfer != null)
                _DispatchSection(
                  key: const Key('supervisor-transfer-dispatch-evidence'),
                  transfer: transfer,
                  supervisor: true,
                ),
            ] else ...[
              if (isSupervisor && hasVehicle)
                _SupervisorVehicleInformationCard(transfer: transfer!)
              else if (transfer?.truckExpectedAt != null ||
                  transfer?.plannedVehicleNumber != null ||
                  transfer?.dispatchNote?.trim().isNotEmpty == true)
                _CollectionManagerCard(transfer: transfer),
              if (!isSupervisor && status == 'DISPATCHED')
                _DispatchSection(transfer: transfer!, supervisor: false),
              _ItemsSection(items: items),
            ],
            if (!isSupervisor)
              _TimelineSection(state: state, transfer: transfer),
          ],
        ),
      ),
    );
  }

  /// Where the request stands, in its colour, with the reason when it was
  /// rejected.
  Widget _statusBanner(BuildContext context) {
    final l10n = context.l10n;
    final rawStatus = transfer?.status.toUpperCase() ?? '';
    if (_isRejected) {
      return AppDetailStatusBanner(
        tone: AppDetailTone.rejected,
        title: isSupervisor
            ? l10n.transferStatusRejected
            : l10n.transferDetailRejected,
        detailLabel: l10n.transferRejectReasonTitle,
        detail: rejectionReasonOverride ?? transfer?.rejectionReason,
        extraLabel: l10n.expenseRejectRemarksLabel,
        extra: _text(rejectionRemarksOverride ?? transfer?.rejectionRemarks),
      );
    }
    if (_isVehicleUnavailable) {
      return AppDetailStatusBanner(
        tone: AppDetailTone.rejected,
        icon: Icons.no_crash_outlined,
        title: l10n.transferDetailVehicleUnavailable,
      );
    }
    if (_isCompleted) {
      return AppDetailStatusBanner(
        tone: AppDetailTone.done,
        title: l10n.transferDetailCompleted,
      );
    }
    if (_isLoading) {
      return AppDetailStatusBanner(
        tone: AppDetailTone.moving,
        title: rawStatus.contains('DISPATCH') && isSupervisor
            ? l10n.supervisorTransferDispatchStatus
            : rawStatus.contains('DISPATCH')
            ? l10n.transferDetailVehicleDispatched
            : l10n.transferDetailWaitingLoading,
      );
    }
    return AppDetailStatusBanner(
      tone: AppDetailTone.pending,
      title: isSupervisor
          ? l10n.transferStatusPending
          : l10n.transferDetailWaitingManager,
    );
  }

  /// The stock the request moves, large, with the number of items.
  Widget _stockHero(BuildContext context) {
    final transfer = this.transfer;
    final freeToSend = _freeToSend;
    final availableStock =
        transfer?.fixedQty ??
        ((transfer?.totalQty ?? 0) > 0 ? transfer!.totalQty : freeToSend);
    return AppDetailHero(
      icon: Icons.scale_outlined,
      label: context.l10n.transferDetailAvailableStock,
      value: transfer == null
          ? context.l10n.transferDetailAvailableStockValue
          : TransferQuantity.ofItems(items, single: availableStock),
      chips: [
        if (items.isNotEmpty)
          AppDetailChip(
            icon: Icons.category_outlined,
            label: context.l10n.collectionDetailItemCount(items.length),
          ),
      ],
    );
  }

  /// A waiting request asks for more than other open transfers leave: the
  /// server would refuse the approval, so the supervisor is told before.
  bool get _overFree =>
      isSupervisor &&
      state == TransferRequestDetailState.pendingVerification &&
      lineStock != null &&
      items.any((item) => item.qty > (lineStock![item.itemId]?.free ?? 0));

  double get _freeToSend => items.fold<double>(
    0,
    (total, item) => total + (item.dispatchedQty ?? item.qty),
  );

  Widget _informationSection(BuildContext context) {
    final l10n = context.l10n;
    final transfer = this.transfer;
    final showEstimatedExpense =
        !isSupervisor || transfer?.estimatedExpense != null;
    final expense = transfer?.estimatedExpense;
    final requestedBy = transfer == null
        ? l10n.transferDetailRequestedByValue
        : _text(transfer.requestedByName);
    return DetailSection(
      title: l10n.transferRequestInformation,
      child: DetailInfoGrid(
        entries: [
          (
            l10n.transferDetailDateTime,
            transfer == null
                ? l10n.transferDetailDateTimeValue
                : _formatRequestDate(transfer.requestedAt),
          ),
          if (requestedBy != null)
            (l10n.transferDetailRequestedBy, requestedBy),
          // The centre's stock, and what other open transfers leave of it
          // (the docs). Both repeated the quantity asked for, so a request
          // larger than the stock could not be seen.
          if (isSupervisor && !_isCompleted && lineStock != null) ...[
            (
              l10n.uiStockInHand,
              TransferQuantity.ofLines(
                items,
                (item) => lineStock![item.itemId]?.inHand ?? 0,
              ),
            ),
            (
              l10n.supervisorTransferFreeToSend,
              TransferQuantity.ofLines(
                items,
                (item) => lineStock![item.itemId]?.free ?? 0,
              ),
            ),
          ],
          if (showEstimatedExpense && (transfer == null || expense != null))
            (
              isSupervisor
                  ? 'Estimated trip cost'
                  : l10n.transferDetailEstimatedExpense,
              expense == null
                  ? l10n.transferDetailEstimatedExpenseValue
                  : '₹ ${expense % 1 == 0 ? expense.toStringAsFixed(0) : expense.toStringAsFixed(2)}',
            ),
        ],
      ),
    );
  }
}

/// From where to where, with the route icon.
class _RouteCard extends StatelessWidget {
  const _RouteCard({required this.from, this.to});

  final String from;
  final String? to;

  @override
  Widget build(BuildContext context) => DetailCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: SvgPicture.asset(
            'assets/icons/transfer_requests/request_route.svg',
            key: const Key('transfer-request-route-icon'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _place(context.l10n.transferDetailFromLocation, from),
              if (to case final to?) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Icon(
                    Icons.arrow_downward_rounded,
                    size: 16,
                    color: AppColors.neutral400,
                  ),
                ),
                _place(context.l10n.transferDetailToLocation, to),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  Widget _place(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppTextStyles.mediumSH9_12.copyWith(color: AppColors.neutral500),
      ),
      const SizedBox(height: 2),
      Text(
        value,
        style: AppTextStyles.semiboldH9_14.copyWith(
          color: AppColors.neutral950,
        ),
      ),
    ],
  );
}

class _SupervisorVehicleInformationCard extends StatelessWidget {
  const _SupervisorVehicleInformationCard({required this.transfer});

  final TransferModel transfer;

  @override
  Widget build(BuildContext context) => DetailSection(
    key: const Key('supervisor-transfer-vehicle-information'),
    title: context.l10n.transferVehicleInformation,
    child: DetailInfoGrid(
      entries: [
        (
          context.l10n.transferDetailVehicle,
          transfer.plannedVehicleNumber ?? transfer.vehiclePlate ?? '—',
        ),
        // Only when the office gave the truck's time: "4 Hours" stood here
        // on every approved transfer.
        if (_estimateTimeToReach(context, transfer) case final reach?)
          (context.l10n.transferEstimateTimeToReach, reach),
      ],
    ),
  );
}

String? _estimateTimeToReach(BuildContext context, TransferModel transfer) {
  final requested = DateTime.tryParse(transfer.requestedAt);
  final expected = DateTime.tryParse(transfer.truckExpectedAt ?? '');
  if (requested == null || expected == null || !expected.isAfter(requested)) {
    return null;
  }
  final minutes = expected.difference(requested).inMinutes;
  final hours = (minutes / 60).ceil();
  return context.l10n.transferEstimateHours(hours);
}

class _CollectionManagerCard extends StatelessWidget {
  const _CollectionManagerCard({required this.transfer});

  final TransferModel? transfer;

  @override
  Widget build(BuildContext context) {
    final status = transfer?.status.toUpperCase() ?? '';
    final dispatchNote = transfer?.dispatchNote?.trim();
    final showDispatchNote =
        dispatchNote?.isNotEmpty == true &&
        (status.contains('APPROV') ||
            status.contains('DISPATCH') ||
            status.contains('LOAD') ||
            status.contains('HAND') ||
            status.contains('RECEIV') ||
            status.contains('COMPLET') ||
            status.contains('CLOSED'));

    return FutureBuilder<String?>(
      future: EerlLocalRepository.instance.activeRole,
      builder: (context, snapshot) {
        final isSupervisor =
            snapshot.data?.toUpperCase().contains('SUPERVISOR') == true;
        final isSale = transfer?.type.toUpperCase().contains('SALE') == true;
        final showApprovedBy =
            showDispatchNote &&
            isSupervisor &&
            transfer?.decidedByName?.trim().isNotEmpty == true;
        final entries = <(String, String)>[
          if (transfer?.plannedVehicleNumber case final vehicle?)
            (
              context.l10n.uiArrangedTruck,
              '$vehicle · '
                  '${transfer!.plannedVehicleOwnership == 'COMPANY' ? 'Company truck' : 'Hired'}',
            ),
          if (transfer == null)
            (
              context.l10n.uiTruckArrives,
              context.l10n.transferEstimateTimeValue,
            )
          else if (transfer!.truckExpectedAt case final expected?)
            (context.l10n.uiTruckArrives, _formatTransferDateTime(expected)),
          if (showApprovedBy)
            (context.l10n.uiApprovedBy, transfer!.decidedByName!.trim()),
        ];
        if (entries.isEmpty && !showDispatchNote) {
          return const SizedBox.shrink();
        }
        return DetailSection(
          title: context.l10n.transferFromCollectionManager,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (entries.isNotEmpty) DetailInfoGrid(entries: entries),
              if (entries.isNotEmpty && showDispatchNote)
                const Divider(height: 28, color: AppColors.cool200),
              if (showDispatchNote)
                AppDetailNote(
                  key: const Key('transfer-dispatch-note'),
                  label: isSupervisor
                      ? 'Note for the agent'
                      : isSale
                      ? 'Note'
                      : 'Note from supervisor',
                  text: dispatchNote!,
                ),
            ],
          ),
        );
      },
    );
  }
}

/// How the material left: vehicle, driver, weight, bales, time and the
/// photos. The agent sees it once dispatched, the supervisor once completed.
class _DispatchSection extends StatelessWidget {
  const _DispatchSection({
    super.key,
    required this.transfer,
    required this.supervisor,
  });

  final TransferModel transfer;
  final bool supervisor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final weight = transfer.dispatchedWeight;
    final handedOverAt = transfer.handedOverAt;
    final entries = <(String, String)>[
      if (_text(transfer.vehiclePlate) case final plate?)
        (supervisor ? l10n.uiVehicleNumber : l10n.transferDetailVehicle, plate),
      if (_text(transfer.driverName) case final driver?)
        (supervisor ? l10n.uiDriverDetail : l10n.uiDriver, driver),
      if (weight != null)
        (l10n.uiLoadedWeight, '${weight.toStringAsFixed(2)} KG'),
      if (transfer.baleCount != null) (l10n.uiBales, '${transfer.baleCount}'),
      if (handedOverAt != null)
        (
          supervisor ? l10n.uiLoadedAt : l10n.uiDispatchedAt,
          _formatTransferDateTime(handedOverAt),
        ),
    ];
    final groups = <(String, List<String>)>[
      if (transfer.vehiclePhotoUrls.isNotEmpty)
        (l10n.uiVehiclePhoto, transfer.vehiclePhotoUrls),
      if (!supervisor && transfer.weighbridgePhotoUrls.isNotEmpty)
        ('Weighbridge photos', transfer.weighbridgePhotoUrls),
    ];
    return DetailSection(
      title: l10n.uiAgentDispatch,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (entries.isNotEmpty) DetailInfoGrid(entries: entries),
          if (groups.isNotEmpty) ...[
            if (entries.isNotEmpty)
              const Divider(height: 28, color: AppColors.cool200),
            _DispatchPhotos(transferId: transfer.id, groups: groups),
          ],
        ],
      ),
    );
  }
}

/// The dispatch photos, from the phone when they were taken here and are
/// not uploaded yet, else from the server.
class _DispatchPhotos extends StatelessWidget {
  const _DispatchPhotos({required this.transferId, required this.groups});

  final String transferId;
  final List<(String, List<String>)> groups;

  @override
  Widget build(
    BuildContext context,
  ) => FutureBuilder<TransferDispatchDraftModel>(
    future: EerlLocalRepository.instance.getTransferDispatchDraft(transferId),
    builder: (context, snapshot) {
      final localById = {
        for (final photo
            in snapshot.data?.photos ?? const <TransferDispatchPhotoModel>[])
          photo.id: photo.localPath,
      };
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < groups.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Text(
              groups[i].$1,
              style: AppTextStyles.mediumSH9_12.copyWith(
                color: AppColors.neutral500,
              ),
            ),
            const SizedBox(height: 6),
            DetailPhotoStrip(
              size: 88,
              paths: [
                for (final value in groups[i].$2) localById[value] ?? value,
              ],
              onPhotoTap: (source) =>
                  AppImagePreviewDialog.showSource(context, source),
            ),
          ],
        ],
      );
    },
  );
}

class _ItemsSection extends StatelessWidget {
  const _ItemsSection({required this.items, this.title});

  final List<TransferItemModel> items;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final head = AppTextStyles.mediumSH9_12.copyWith(
      color: AppColors.neutral500,
    );
    return DetailSection(
      title: title ?? context.l10n.transferItemsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(context.l10n.transferItemName, style: head)),
              Text(context.l10n.transferItemQuantity, style: head),
            ],
          ),
          const Divider(height: 16, color: AppColors.cool200),
          if (items.isEmpty)
            Text(
              '—',
              style: AppTextStyles.regularB7_14.copyWith(
                color: AppColors.neutral600,
              ),
            )
          else
            for (var index = 0; index < items.length; index++) ...[
              if (index > 0)
                const Divider(height: 20, color: AppColors.cool200),
              Row(
                key: ValueKey(items[index].id),
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[index].displayName ?? items[index].itemId,
                          style: AppTextStyles.semiboldH9_14.copyWith(
                            color: AppColors.neutral950,
                          ),
                        ),
                        if (items[index].standardNameBeneathAlias != null)
                          Text(
                            items[index].standardNameBeneathAlias!,
                            style: AppTextStyles.mediumSH9_12.copyWith(
                              color: AppColors.neutral600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${(items[index].dispatchedQty ?? items[index].qty).toStringAsFixed(2)} '
                            '${items[index].unitCode ?? ''}'
                        .trim(),
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: AppColors.primary600,
                    ),
                  ),
                ],
              ),
            ],
        ],
      ),
    );
  }
}

/// The agent's view of the steps: created, verified, loaded, done.
class _TimelineSection extends StatelessWidget {
  const _TimelineSection({required this.state, required this.transfer});

  final TransferRequestDetailState state;
  final TransferModel? transfer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rejected = state == TransferRequestDetailState.rejected;
    final loading = state == TransferRequestDetailState.waitingForLoading;
    final completed = state == TransferRequestDetailState.completed;
    final verified = loading || completed;

    return DetailSection(
      title: l10n.transferStatusTimeline,
      child: AppDetailTimeline(
        steps: [
          AppDetailStep(
            title: l10n.transferTimelineCreated,
            subtitle: transfer == null
                ? l10n.transferTimelineCreatedDate
                : _formatTransferDateTime(transfer!.requestedAt),
          ),
          AppDetailStep(
            title: rejected
                ? l10n.transferTimelineRejected
                : l10n.transferTimelinePendingVerification,
            subtitle: rejected
                ? l10n.transferTimelineRejectedSubtitle
                : verified
                ? l10n.transferTimelineVerificationCompleted
                : l10n.transferTimelineWaitingVerification,
            tone: rejected
                ? AppDetailTone.rejected
                : verified
                ? AppDetailTone.done
                : AppDetailTone.pending,
          ),
          AppDetailStep(
            title: l10n.transferTimelinePendingLoading,
            subtitle: completed
                ? l10n.transferTimelineLoadingCompleted
                : l10n.transferTimelineWaitingLoading,
            tone: completed ? AppDetailTone.done : AppDetailTone.pending,
            reached: completed || loading,
          ),
          AppDetailStep(
            title: l10n.transferTimelineVerified,
            subtitle: completed
                ? l10n.transferTimelineCompletedSubtitle
                : l10n.transferTimelineVerifiedSubtitle,
            reached: completed,
          ),
        ],
      ),
    );
  }
}

String? _text(String? value) =>
    value?.trim().isNotEmpty == true ? value!.trim() : null;

/// Request Information date, as designed: "22 October • 11:15 AM".
String _formatRequestDate(String value) {
  final date = DateTime.tryParse(value)?.toLocal();
  return date == null ? value : DateFormat('d MMMM • hh:mm a').format(date);
}

String _formatTransferDateTime(String value) {
  final date = DateTime.tryParse(value)?.toLocal();
  return date == null ? value : DateFormat('dd MMM yyyy, hh:mm a').format(date);
}
