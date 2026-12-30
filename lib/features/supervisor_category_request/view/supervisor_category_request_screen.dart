import 'dart:async';

import 'package:eerl_app/core/utils/input_formatters.dart';
import 'package:eerl_app/core/utils/input_validators.dart';
import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/supervisor_category_request/model/supervisor_category_request.dart';
import 'package:eerl_app/features/supervisor_category_request/widgets/supervisor_category_request_widgets.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/reload_after_sync.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/wallet/widgets/wallet_screen_header.dart';
import 'package:eerl_app/shared/widgets/app_screen_header.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:eerl_app/core/theme/app_layout.dart';

enum _CategoryRequestPage { list, detail, reject }

class SupervisorCategoryRequestScreen extends StatefulWidget {
  const SupervisorCategoryRequestScreen({
    super.key,
    required this.onBack,
    this.loadRequests,
    this.syncAfterDecision,
  });

  final VoidCallback onBack;
  final Future<List<CategoryRequestModel>> Function()? loadRequests;
  final Future<void> Function()? syncAfterDecision;

  @override
  State<SupervisorCategoryRequestScreen> createState() =>
      _SupervisorCategoryRequestScreenState();
}

class _SupervisorCategoryRequestScreenState
    extends State<SupervisorCategoryRequestScreen> {
  _CategoryRequestPage _page = _CategoryRequestPage.list;
  CategoryRequestModel? _selectedRequest;
  bool _closedTab = false;

  void _openDetail(CategoryRequestModel request) => setState(() {
    _selectedRequest = request;
    _page = _CategoryRequestPage.detail;
  });

  Future<void> _decideSelected(String outcome, {String? reason}) async {
    final request = _selectedRequest;
    if (request == null) return;
    await EerlLocalRepository.instance.decideCategoryRequest(
      requestId: request.id,
      outcome: outcome,
      reason: reason,
    );
    // Saved on the phone; the API call goes in the background.
    unawaited(
      (widget.syncAfterDecision ??
          BootstrapSyncService.instance.triggerAfterLocalMutation)(),
    );
  }

  void _backToClosedList({bool rejected = false}) {
    setState(() {
      _closedTab = true;
      _page = _CategoryRequestPage.list;
    });
    if (rejected) {
      AppTopNotification.show(
        context,
        key: const Key('supervisor-category-rejected-notification'),
        title: context.l10n.supervisorCategoryRejectedBannerTitle,
        subtitle: context.l10n.supervisorCategoryRejectedBannerMessage,
        tone: AppTopNotificationTone.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _page == _CategoryRequestPage.list,
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) return;
      setState(() {
        _page = _page == _CategoryRequestPage.reject
            ? _CategoryRequestPage.detail
            : _CategoryRequestPage.list;
      });
    },
    child: switch (_page) {
      _CategoryRequestPage.list => _CategoryRequestListScreen(
        closedTab: _closedTab,
        onBack: widget.onBack,
        onTabChanged: (closed) => setState(() {
          _closedTab = closed;
        }),
        loadRequests: widget.loadRequests,
        onOpenDetail: _openDetail,
      ),
      _CategoryRequestPage.detail => _CategoryRequestDetailScreen(
        request: _selectedRequest!,
        onBack: () => setState(() => _page = _CategoryRequestPage.list),
        onApprove: () => _decideSelected('APPROVED'),
        onReject: () => setState(() => _page = _CategoryRequestPage.reject),
        onApproved: () => _backToClosedList(),
      ),
      _CategoryRequestPage.reject => _CategoryRequestRejectScreen(
        onBack: () => setState(() => _page = _CategoryRequestPage.detail),
        onConfirm: (reason) async {
          await _decideSelected('REJECTED', reason: reason);
          if (!mounted) return;
          _backToClosedList(rejected: true);
        },
      ),
    },
  );
}

class _CategoryRequestListScreen extends StatefulWidget {
  const _CategoryRequestListScreen({
    required this.closedTab,
    required this.onBack,
    required this.onTabChanged,
    required this.loadRequests,
    required this.onOpenDetail,
  });

  final bool closedTab;
  final VoidCallback onBack;
  final ValueChanged<bool> onTabChanged;
  final Future<List<CategoryRequestModel>> Function()? loadRequests;
  final ValueChanged<CategoryRequestModel> onOpenDetail;

  @override
  State<_CategoryRequestListScreen> createState() =>
      _CategoryRequestListScreenState();
}

class _CategoryRequestListScreenState extends State<_CategoryRequestListScreen>
    with ReloadAfterSync {
  List<CategoryRequestModel> _requests = const [];
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(covariant _CategoryRequestListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.closedTab != widget.closedTab) _loadData();
  }

  @override
  void reloadAfterSync() => _loadData();

  Future<void> _loadData() async {
    try {
      final requests =
          await (widget.loadRequests?.call() ??
              EerlLocalRepository.instance.getCategoryRequests(
                supervisor: true,
              ));
      if (!mounted) return;
      setState(() {
        _requests = requests;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pendingCount = _requests
        .where((request) => request.status.toUpperCase() == 'PENDING')
        .length;
    final closedCount = _requests
        .where(
          (request) => const {
            'APPROVED',
            'REJECTED',
          }.contains(request.status.toUpperCase()),
        )
        .length;
    final entries = _requests
        .where((request) {
          final status = request.status.toUpperCase();
          return widget.closedTab
              ? const {'APPROVED', 'REJECTED'}.contains(status)
              : status == 'PENDING';
        })
        .map((request) => (model: request, item: _presentationItem(request)))
        .toList(growable: false);

    Widget listContent({required double topPadding}) => LayoutBuilder(
      builder: (context, constraints) {
        const headerHeight = AppScreenHeaderMetrics.height;
        const tabsHeight = 52.0;
        const verticalGaps = 24.0 + 24.0;
        const bottomPadding = 32.0;
        final emptyAreaHeight =
            (constraints.maxHeight -
                    topPadding -
                    headerHeight -
                    tabsHeight -
                    verticalGaps -
                    bottomPadding)
                .clamp(236.0, double.infinity)
                .toDouble();

        return RefreshIndicator(
          key: const Key('supervisor-category-request-refresh'),
          onRefresh: _loadData,
          child: ListView(
            key: const Key('supervisor-category-request-list'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20, topPadding, 20, bottomPadding),
            children: [
              AppScreenHeader(
                leading: WalletBackButton(onPressed: widget.onBack),
                title: l.supervisorCategoryTitle,
              ),
              const SizedBox(height: 24),
              _CategoryTabs(
                closed: widget.closedTab,
                pendingLabel: l.supervisorCategoryPendingTab(pendingCount),
                closedLabel: l.supervisorCategoryClosedTab(closedCount),
                onChanged: widget.onTabChanged,
              ),
              const SizedBox(height: 24),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                Center(
                  child: TextButton(
                    onPressed: _loadData,
                    child: Text(context.l10n.uiTryAgain),
                  ),
                )
              else if (entries.isEmpty)
                SizedBox(
                  height: emptyAreaHeight,
                  child: _CategoryRequestEmptyState(
                    label: l.supervisorCategoryEmpty,
                  ),
                ),
              if (!_loading && _error == null)
                for (final entry in entries.asMap().entries) ...[
                  SupervisorCategoryRequestCard(
                    item: entry.value.item,
                    cardKey: ValueKey(
                      'category-request-${entry.value.item.status.name}-${entry.key}',
                    ),
                    statusLabel: switch (entry.value.item.status) {
                      SupervisorCategoryRequestStatus.pending =>
                        l.supervisorCategoryRequestPending,
                      SupervisorCategoryRequestStatus.resolved =>
                        l.supervisorCategoryRequestResolved,
                      SupervisorCategoryRequestStatus.rejected =>
                        l.supervisorCategoryRequestRejected,
                    },
                    onTap: () => widget.onOpenDetail(entry.value.model),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        );
      },
    );

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.pageMaxWidth),
            child: listContent(topPadding: AppScreenHeaderMetrics.topInset),
          ),
        ),
      ),
    );
  }

  SupervisorCategoryRequest _presentationItem(CategoryRequestModel request) {
    final status = switch (request.status.toUpperCase()) {
      'REJECTED' => SupervisorCategoryRequestStatus.rejected,
      'PENDING' => SupervisorCategoryRequestStatus.pending,
      _ => SupervisorCategoryRequestStatus.resolved,
    };
    final createdAt = DateTime.tryParse(request.createdAt)?.toLocal();
    return SupervisorCategoryRequest(
      agent: _displayValue(request.requestedByName, request.requestedBy),
      facility: _displayValue(request.centerName, request.centerId),
      category: request.name,
      description: _displayValue(request.reason, '—'),
      date: createdAt == null
          ? request.createdAt
          : DateFormat('dd MMM yyyy, hh:mm a').format(createdAt),
      status: status,
    );
  }

  String _displayValue(String? value, String fallback) {
    final normalized = value?.trim();
    return normalized?.isNotEmpty == true ? normalized! : fallback;
  }
}

class _CategoryRequestEmptyState extends StatelessWidget {
  const _CategoryRequestEmptyState({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      key: const Key('supervisor-category-request-empty-state'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Opacity(
          opacity: 0.4,
          child: SvgPicture.asset(
            'assets/images/category_request_empty.svg',
            width: 200.135,
            height: 200,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.semiboldH8_16.copyWith(
            color: AppColors.neutral400,
          ),
        ),
      ],
    ),
  );
}

class _CategoryTabs extends StatelessWidget {
  const _CategoryTabs({
    required this.closed,
    required this.pendingLabel,
    required this.closedLabel,
    required this.onChanged,
  });

  final bool closed;
  final String pendingLabel;
  final String closedLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    height: 52,
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [HomeStyles.cardShadow],
    ),
    child: Row(
      children: [
        Expanded(
          child: _CategoryTab(
            label: pendingLabel,
            selected: !closed,
            onTap: () => onChanged(false),
          ),
        ),
        Expanded(
          child: _CategoryTab(
            label: closedLabel,
            selected: closed,
            onTap: () => onChanged(true),
          ),
        ),
      ],
    ),
  );
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? AppColors.primary500 : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: AppTextStyles.mediumSH8_14.copyWith(
          color: selected ? Colors.white : AppColors.neutral900,
        ),
      ),
    ),
  );
}

class _CategoryRequestDetailScreen extends StatefulWidget {
  const _CategoryRequestDetailScreen({
    required this.request,
    required this.onBack,
    required this.onApprove,
    required this.onReject,
    required this.onApproved,
  });

  final CategoryRequestModel request;
  final VoidCallback onBack;
  final Future<void> Function() onApprove;
  final VoidCallback onReject;
  final VoidCallback onApproved;

  @override
  State<_CategoryRequestDetailScreen> createState() =>
      _CategoryRequestDetailScreenState();
}

class _CategoryRequestDetailScreenState
    extends State<_CategoryRequestDetailScreen> {
  bool _submitting = false;

  /// Saved: neither button works again, also when the success dialog is
  /// closed by a tap outside it.
  bool _approved = false;

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final decided = _submitting || _approved;
    final l = context.l10n;
    final status = switch (request.status.toUpperCase()) {
      'REJECTED' => SupervisorCategoryRequestStatus.rejected,
      'PENDING' => SupervisorCategoryRequestStatus.pending,
      _ => SupervisorCategoryRequestStatus.resolved,
    };
    final pending = status == SupervisorCategoryRequestStatus.pending;
    final statusLabel = switch (status) {
      SupervisorCategoryRequestStatus.pending =>
        l.supervisorCategoryRequestPending,
      SupervisorCategoryRequestStatus.resolved =>
        l.supervisorCategoryRequestResolved,
      SupervisorCategoryRequestStatus.rejected =>
        l.supervisorCategoryRequestRejected,
    };
    String? text(String? value) =>
        value?.trim().isNotEmpty == true ? value!.trim() : null;
    final createdAt = _formatCategoryDate(request.createdAt);
    final decidedAt = text(request.decidedAt) == null
        ? null
        : _formatCategoryDate(request.decidedAt!);
    // Who decided and when, under the status, once it is decided.
    final decidedLine = pending
        ? null
        : [?text(request.decidedByName), ?decidedAt].join('  ·  ');
    final description = text(request.reason);
    return Scaffold(
      key: const Key('supervisor-category-request-detail'),
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: AppDetailBody(
          header: AppDetailHeader(
            title: l.supervisorCategoryTitle,
            subtitle: text(request.number) ?? createdAt,
            onBack: widget.onBack,
          ),
          actions: pending
              ? AppDetailActionBar(
                  children: [
                    OutlinedButton(
                      key: const Key('category-request-reject'),
                      onPressed: decided ? null : widget.onReject,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.red500),
                        foregroundColor: AppColors.red500,
                        textStyle: AppTextStyles.semiboldH8_16,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(l.verificationDetailReject),
                    ),
                    ElevatedButton(
                      key: const Key('category-request-approve'),
                      onPressed: decided
                          ? null
                          : () => _showApprovedDialog(context),
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: AppColors.primary500,
                        // Stays green while sending, so the white loader can be seen.
                        disabledBackgroundColor: _submitting
                            ? AppColors.primary500
                            : null,
                        foregroundColor: Colors.white,
                        textStyle: AppTextStyles.semiboldH8_16,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(l.verificationDetailApprove),
                    ),
                  ],
                )
              : null,
          children: [
            AppDetailStatusBanner(
              tone: switch (status) {
                SupervisorCategoryRequestStatus.pending =>
                  AppDetailTone.pending,
                SupervisorCategoryRequestStatus.resolved => AppDetailTone.done,
                SupervisorCategoryRequestStatus.rejected =>
                  AppDetailTone.rejected,
              },
              title: statusLabel,
              subtitle: decidedLine,
              detailLabel: l.expenseRejectReasonLabel,
              detail: status == SupervisorCategoryRequestStatus.rejected
                  ? text(request.decisionReason) ?? '—'
                  : null,
            ),
            AppDetailHero(
              icon: Icons.category_outlined,
              label: l.expenseCategoryName,
              value: request.name,
              chips: [
                AppDetailChip(icon: Icons.event_outlined, label: createdAt),
              ],
            ),
            DetailSection(
              title: l.details,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DetailInfoGrid(
                    entries: [
                      (
                        l.supervisorCategoryCollectionAgent,
                        text(request.requestedByName) ?? request.requestedBy,
                      ),
                      (
                        l.d2dCollectionCenter,
                        text(request.centerName) ?? request.centerId,
                      ),
                    ],
                  ),
                  if (description != null) ...[
                    const SizedBox(height: 16),
                    AppDetailNote(
                      label: l.expenseDescriptionLabel,
                      text: description,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCategoryDate(String value) {
    final parsed = DateTime.tryParse(value)?.toLocal();
    return parsed == null
        ? value
        : DateFormat('dd MMM yyyy, hh:mm a').format(parsed);
  }

  Future<void> _showApprovedDialog(BuildContext context) async {
    final l = context.l10n;
    setState(() => _submitting = true);
    try {
      await widget.onApprove();
    } catch (error) {
      if (!context.mounted) return;
      setState(() => _submitting = false);
      AppSnackbar.error(
        context,
        title: context.l10n.toastDecisionNotSaved,
        message: error.toString(),
      );
      return;
    }
    if (!context.mounted) return;
    setState(() {
      _submitting = false;
      _approved = true;
    });
    await showDialog<void>(
      context: context,
      barrierColor: const Color(0x99000000),
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'packages/pickup_supervisor/assets/images/driver/pickup_success_v2/success.gif',
                width: 130,
                height: 130,
              ),
              const SizedBox(height: 8),
              Text(
                l.supervisorCategoryApprovedTitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.semiboldH5_24,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  key: const Key('category-request-back-to-list'),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    widget.onApproved();
                  },
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.cool200,
                    foregroundColor: AppColors.neutral950,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l.supervisorCategoryBackToList,
                    style: AppTextStyles.semiboldH8_16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryRequestRejectScreen extends StatefulWidget {
  const _CategoryRequestRejectScreen({
    required this.onBack,
    required this.onConfirm,
  });

  final VoidCallback onBack;
  final Future<void> Function(String reason) onConfirm;

  @override
  State<_CategoryRequestRejectScreen> createState() =>
      _CategoryRequestRejectScreenState();
}

class _CategoryRequestRejectScreenState
    extends State<_CategoryRequestRejectScreen> {
  final TextEditingController _reasonController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final reason = _reasonController.text.trim();
    if (reason.length < 3 || _submitting) return;
    setState(() => _submitting = true);
    try {
      await widget.onConfirm(reason);
    } catch (error) {
      if (!mounted) return;
      setState(() => _submitting = false);
      AppSnackbar.error(
        context,
        title: context.l10n.toastDecisionNotSaved,
        message: error.toString(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      key: const Key('category-request-reject-screen'),
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.pageMaxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      WalletBackButton(onPressed: widget.onBack),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          l.supervisorCategoryRejectScreenTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.semiboldH6_20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: l.supervisorExpenseReasonForRejection,
                                  style: AppTextStyles.mediumSH8_14,
                                ),
                                TextSpan(
                                  text: ' *',
                                  style: AppTextStyles.mediumSH8_14.copyWith(
                                    color: AppColors.red600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            key: const Key('category-request-reject-reason'),
                            controller: _reasonController,
                            maxLength: 150,
                            minLines: 5,
                            maxLines: 5,
                            keyboardType: AppKeyboards.multiline,
                            textInputAction: TextInputAction.newline,
                            textCapitalization: TextCapitalization.sentences,
                            onChanged: (_) => setState(() {}),
                            style: AppTextStyles.mediumSH8_14,
                            decoration: InputDecoration(
                              hintText: l.expenseRejectReasonLabel,
                              hintStyle: AppTextStyles.mediumSH8_14.copyWith(
                                color: AppColors.neutral400,
                              ),
                              errorText: InputValidators.text(
                                _reasonController.text,
                                l,
                                minLength: 3,
                                maxLength: AppInputLimits.longText,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              counterStyle: AppTextStyles.regularB8_12.copyWith(
                                color: AppColors.neutral500,
                              ),
                              contentPadding: const EdgeInsets.all(14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.cool400,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.cool400,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.primary500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      key: const Key('category-request-confirm-reject'),
                      onPressed:
                          _reasonController.text.trim().length < 3 ||
                              _submitting
                          ? null
                          : _confirm,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: AppColors.red500,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              l.verificationRejectConfirm,
                              style: AppTextStyles.boldH7_16,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
