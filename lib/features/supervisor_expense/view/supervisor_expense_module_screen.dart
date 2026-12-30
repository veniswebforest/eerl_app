import 'dart:async';

import 'package:eerl_app/core/utils/input_formatters.dart';
import 'package:eerl_app/core/utils/input_validators.dart';
import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:flutter/material.dart';
import 'package:eerl_app/shared/widgets/status_accent.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_required_text.dart';
import 'package:eerl_app/features/supervisor_expense/model/supervisor_expense_item.dart';
import 'package:eerl_app/features/supervisor_expense/widgets/supervisor_expense_widgets.dart';
import 'package:eerl_app/features/supervisor_category_request/view/supervisor_category_request_screen.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/reload_after_sync.dart';
import 'package:eerl_app/features/wallet/widgets/wallet_assets.dart';
import 'package:eerl_app/features/wallet/widgets/wallet_screen_header.dart';
import 'package:eerl_app/shared/widgets/app_screen_header.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/core/theme/app_layout.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';

enum _ExpensePage {
  list,
  expenseDetail,
  expenseReject,
  cashDetail,
  cashReject,
  categoryRequests,
}

class SupervisorExpenseModuleScreen extends StatefulWidget {
  const SupervisorExpenseModuleScreen({
    super.key,
    this.syncAfterDecision,
    this.loadExpenses,
    this.loadCashRequests,
    this.loadCategoryRequests,
    this.pendingOnly = false,
  });

  /// Opened from Home's "Pending expenses": the Pending filter is on.
  final bool pendingOnly;

  final Future<void> Function()? syncAfterDecision;
  final Future<List<ExpenseModel>> Function()? loadExpenses;
  final Future<List<CashRequestModel>> Function()? loadCashRequests;
  final Future<List<CategoryRequestModel>> Function()? loadCategoryRequests;

  @override
  State<SupervisorExpenseModuleScreen> createState() =>
      _SupervisorExpenseModuleScreenState();
}

class _SupervisorExpenseModuleScreenState
    extends State<SupervisorExpenseModuleScreen> {
  _ExpensePage _page = _ExpensePage.list;
  int _listType = 0;

  /// All / Pending / Closed, kept while a detail is open.
  late int _listFilter = widget.pendingOnly ? 1 : 0;
  ExpenseModel? _selectedExpense;
  CashRequestModel? _selectedCashRequest;

  void _openDetail(ExpenseModel expense) => setState(() {
    _listType = 0;
    _selectedExpense = expense;
    _page = _ExpensePage.expenseDetail;
  });

  Future<void> _decideExpense(
    String outcome, {
    String? reason,
    String? remarks,
  }) async {
    final expense = _selectedExpense;
    if (expense == null) return;
    await EerlLocalRepository.instance.decideExpense(
      expenseId: expense.id,
      outcome: outcome,
      reason: reason,
      remarks: remarks,
    );
    // Saved on the phone; the API call goes in the background.
    unawaited(
      (widget.syncAfterDecision ??
          BootstrapSyncService.instance.triggerAfterLocalMutation)(),
    );
  }

  void _openCashDetail(CashRequestModel request) => setState(() {
    _listType = 1;
    _selectedCashRequest = request;
    _page = _ExpensePage.cashDetail;
  });

  void _showDecisionNotification(bool approved, {bool cashRequest = false}) =>
      AppTopNotification.show(
        context,
        key: Key(
          cashRequest
              ? 'supervisor-cash-request-toast'
              : 'supervisor-expense-toast',
        ),
        title: cashRequest
            ? (approved
                  ? context.l10n.supervisorCashApprovedTitle
                  : context.l10n.supervisorCashRejectedTitle)
            : (approved
                  ? context.l10n.supervisorExpenseApprovedTitle
                  : context.l10n.supervisorExpenseRejectedTitle),
        subtitle: cashRequest
            ? (approved
                  ? context.l10n.supervisorCashApprovedMessage
                  : context.l10n.supervisorCashRejectedMessage)
            : (approved
                  ? context.l10n.supervisorExpenseApprovedMessage
                  : context.l10n.supervisorExpenseRejectedMessage),
        tone: approved
            ? AppTopNotificationTone.success
            : AppTopNotificationTone.error,
      );

  Future<void> _decideCashRequest(
    String outcome, {
    String? reason,
    String? remarks,
  }) async {
    final request = _selectedCashRequest;
    if (request == null) return;
    await EerlLocalRepository.instance.decideCashRequest(
      requestId: request.id,
      outcome: outcome,
      reason: reason,
      remarks: remarks,
    );
    // Saved on the phone; the API call goes in the background.
    unawaited(
      (widget.syncAfterDecision ??
          BootstrapSyncService.instance.triggerAfterLocalMutation)(),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _page == _ExpensePage.list,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _handleBack();
    },
    child: switch (_page) {
      _ExpensePage.list => _ExpenseListScreen(
        initialType: _listType,
        initialFilter: _listFilter,
        onFilterChanged: (value) => _listFilter = value,
        onTap: _openDetail,
        onCashTap: _openCashDetail,
        onCategoryRequests: () =>
            setState(() => _page = _ExpensePage.categoryRequests),
        loadExpenses: widget.loadExpenses,
        loadCashRequests: widget.loadCashRequests,
        loadCategoryRequests: widget.loadCategoryRequests,
      ),
      _ExpensePage.expenseDetail => _ExpenseDetailScreen(
        expenseId: _selectedExpense!.id,
        onBack: () => setState(() => _page = _ExpensePage.list),
        onApprove: () async {
          await _decideExpense('APPROVED');
          if (!mounted) return;
          setState(() {
            _listType = 0;
            _page = _ExpensePage.list;
          });
          _showDecisionNotification(true);
        },
        onReject: () => setState(() => _page = _ExpensePage.expenseReject),
      ),
      _ExpensePage.expenseReject => _RejectExpenseScreen(
        cashRequest: false,
        onBack: () => setState(() => _page = _ExpensePage.expenseDetail),
        onConfirm: (decision) async {
          await _decideExpense(
            'REJECTED',
            reason: decision.reason,
            remarks: decision.remarks,
          );
          if (!mounted) return;
          setState(() {
            _listType = 0;
            _page = _ExpensePage.list;
          });
          _showDecisionNotification(false);
        },
      ),
      _ExpensePage.cashDetail => _CashRequestDetailScreen(
        request: _selectedCashRequest!,
        onBack: () => setState(() {
          _listType = 1;
          _page = _ExpensePage.list;
        }),
        onApprove: () async {
          await _decideCashRequest('APPROVED');
          if (!mounted) return;
          setState(() {
            _listType = 1;
            _page = _ExpensePage.list;
          });
          _showDecisionNotification(true, cashRequest: true);
        },
        onReject: () => setState(() => _page = _ExpensePage.cashReject),
      ),
      _ExpensePage.cashReject => _RejectExpenseScreen(
        cashRequest: true,
        onBack: () => setState(() => _page = _ExpensePage.cashDetail),
        onConfirm: (decision) async {
          await _decideCashRequest(
            'REJECTED',
            reason: decision.reason,
            remarks: decision.remarks,
          );
          if (!mounted) return;
          setState(() {
            _listType = 1;
            _page = _ExpensePage.list;
          });
          _showDecisionNotification(false, cashRequest: true);
        },
      ),
      _ExpensePage.categoryRequests => SupervisorCategoryRequestScreen(
        onBack: () => setState(() => _page = _ExpensePage.list),
      ),
    },
  );

  void _handleBack() => setState(() {
    _page = switch (_page) {
      _ExpensePage.expenseReject => _ExpensePage.expenseDetail,
      _ExpensePage.cashReject => _ExpensePage.cashDetail,
      _ => _ExpensePage.list,
    };
  });
}

class _ExpenseListScreen extends StatefulWidget {
  const _ExpenseListScreen({
    required this.initialType,
    this.initialFilter = 0,
    this.onFilterChanged,
    required this.onTap,
    required this.onCashTap,
    required this.onCategoryRequests,
    this.loadExpenses,
    this.loadCashRequests,
    this.loadCategoryRequests,
  });

  final int initialType;
  final int initialFilter;
  final ValueChanged<int>? onFilterChanged;
  final ValueChanged<ExpenseModel> onTap;
  final ValueChanged<CashRequestModel> onCashTap;
  final VoidCallback onCategoryRequests;
  final Future<List<ExpenseModel>> Function()? loadExpenses;
  final Future<List<CashRequestModel>> Function()? loadCashRequests;
  final Future<List<CategoryRequestModel>> Function()? loadCategoryRequests;

  @override
  State<_ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<_ExpenseListScreen>
    with ReloadAfterSync {
  late int _filter = widget.initialFilter;
  late int _type;
  bool _loading = true;
  Object? _error;
  String _search = '';
  List<ExpenseModel> _expenses = const [];
  List<CashRequestModel> _cashRequests = const [];
  int _pendingCategoryRequestCount = 0;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    _loadData();
  }

  @override
  void reloadAfterSync() => _loadData(quiet: true);

  Future<void> _loadData({bool quiet = false}) async {
    if (mounted && !quiet) setState(() => _loading = true);
    try {
      final values = await Future.wait([
        widget.loadExpenses?.call() ??
            EerlLocalRepository.instance.getExpenses(supervisor: true),
        widget.loadCashRequests?.call() ??
            EerlLocalRepository.instance.getCashRequests(supervisor: true),
        widget.loadCategoryRequests?.call() ??
            EerlLocalRepository.instance.getCategoryRequests(supervisor: true),
      ]);
      if (!mounted) return;
      setState(() {
        _expenses = values[0] as List<ExpenseModel>;
        _cashRequests = values[1] as List<CashRequestModel>;
        _pendingCategoryRequestCount = (values[2] as List<CategoryRequestModel>)
            .where((request) => request.status.toUpperCase() == 'PENDING')
            .length;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final expenseEntries = [
      for (final expense in _expenses)
        (
          model: expense,
          item: SupervisorExpenseItem(
            agentName: _displayValue(expense.userName, expense.userId),
            role: l.supervisorExpenseAgentRole,
            category: _displayValue(expense.categoryLabel, expense.categoryId),
            date: _formatExpenseDate(expense.createdAt),
            amount: _formatExpenseAmount(expense.amount),
            status: _supervisorExpenseStatus(expense.status),
          ),
        ),
    ];
    final cashEntries = [
      for (final request in _cashRequests)
        (
          model: request,
          item: SupervisorExpenseItem(
            agentName: _displayValue(
              request.requestedByName,
              request.requestedBy,
            ),
            role: l.supervisorExpenseAgentRole,
            category: _displayValue(request.reason, 'Cash request'),
            date: _formatExpenseDate(request.createdAt),
            amount: _formatExpenseAmount(request.amount),
            status: _supervisorExpenseStatus(request.status),
          ),
        ),
    ];
    final sourceItems = _type == 0 ? expenseEntries : cashEntries;
    final shown = sourceItems
        .where(
          (e) =>
              (_filter == 0 ||
                  (_filter == 1
                      ? e.item.status == SupervisorExpenseStatus.pending
                      : e.item.status != SupervisorExpenseStatus.pending)) &&
              (_search.isEmpty ||
                  '${e.item.agentName} ${e.item.category} ${e.item.amount}'
                      .toLowerCase()
                      .contains(_search)),
        )
        .toList();
    return Scaffold(
      key: const Key('supervisor-expense-list-screen'),
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.pageMaxWidth),
            child: RefreshIndicator(
              key: const Key('supervisor-expense-refresh'),
              onRefresh: _loadData,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  20,
                  AppScreenHeaderMetrics.topInset,
                  20,
                  32,
                ),
                children: [
                  AppScreenHeader(
                    leading: WalletBackButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    title: l.supervisorApprovalsClaims,
                  ),
                  const SizedBox(height: 16),
                  _ExpenseSegmentedControl(
                    key: Key(
                      _type == 1
                          ? 'supervisor-cash-request-tab-active'
                          : 'supervisor-expense-tab-active',
                    ),
                    selectedIndex: _type,
                    expenseLabel: l.expenseTypeExpense,
                    cashRequestLabel: l.expenseTypeCashRequest,
                    onSelected: (value) => setState(() => _type = value),
                  ),
                  const SizedBox(height: 16),
                  _ExpenseSearchField(
                    hint: l.supervisorExpenseSearchHint,
                    onChanged: (value) =>
                        setState(() => _search = value.trim().toLowerCase()),
                  ),
                  const SizedBox(height: 12),
                  _ExpenseFilters(
                    labels: [l.filterAll, l.filterPending, l.filterClosed],
                    selectedIndex: _filter,
                    onSelected: (value) {
                      setState(() => _filter = value);
                      widget.onFilterChanged?.call(value);
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_error != null)
                    _ExpenseLoadError(onRetry: _loadData)
                  else if (_type == 0) ...[
                    _CategoryRequestsCard(
                      title: l.supervisorExpenseNewCategories,
                      subtitle: l.supervisorExpenseReviewCategories,
                      buttonLabel: l.supervisorExpenseViewRequests,
                      pendingCount: _pendingCategoryRequestCount,
                      onPressed: widget.onCategoryRequests,
                    ),
                    const SizedBox(height: 16),
                    if (shown.isEmpty) const _ExpenseEmptyState(),
                    for (final entry in shown) ...[
                      SupervisorExpenseCard(
                        item: entry.item,
                        statusLabel: switch (entry.item.status) {
                          SupervisorExpenseStatus.pending =>
                            l.supervisorExpensePendingReview,
                          SupervisorExpenseStatus.approved =>
                            l.transferStatusApproved,
                          SupervisorExpenseStatus.rejected =>
                            l.transferStatusRejected,
                        },
                        onTap: () => widget.onTap(entry.model as ExpenseModel),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ] else ...[
                    if (shown.isEmpty) const _ExpenseEmptyState(),
                    for (final entry in shown.asMap().entries) ...[
                      SupervisorExpenseCard(
                        item: entry.value.item,
                        cardKey: ValueKey(
                          'supervisor-cash-${entry.value.item.status.name}-${entry.key}',
                        ),
                        statusLabel: switch (entry.value.item.status) {
                          SupervisorExpenseStatus.pending =>
                            l.supervisorExpensePendingReview,
                          SupervisorExpenseStatus.approved =>
                            l.supervisorCashApprovedCredited,
                          SupervisorExpenseStatus.rejected =>
                            l.transferStatusRejected,
                        },
                        onTap: () => widget.onCashTap(
                          entry.value.model as CashRequestModel,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpenseSegmentedControl extends StatelessWidget {
  const _ExpenseSegmentedControl({
    super.key,
    required this.selectedIndex,
    required this.expenseLabel,
    required this.cashRequestLabel,
    required this.onSelected,
  });

  final int selectedIndex;
  final String expenseLabel;
  final String cashRequestLabel;
  final ValueChanged<int> onSelected;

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
          child: _Segment(
            label: expenseLabel,
            selected: selectedIndex == 0,
            onTap: () => onSelected(0),
          ),
        ),
        Expanded(
          child: _Segment(
            label: cashRequestLabel,
            selected: selectedIndex == 1,
            onTap: () => onSelected(1),
          ),
        ),
      ],
    ),
  );
}

class _Segment extends StatelessWidget {
  const _Segment({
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
      decoration: BoxDecoration(
        color: selected ? AppColors.primary500 : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: AppTextStyles.semiboldH9_14.copyWith(
          color: selected ? Colors.white : AppColors.neutral950,
        ),
      ),
    ),
  );
}

class _ExpenseSearchField extends StatelessWidget {
  const _ExpenseSearchField({required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 55,
    child: TextField(
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      style: AppTextStyles.mediumSH8_14,
      decoration: InputDecoration(
        prefixIcon: Padding(
          padding: const EdgeInsets.all(15),
          child: SvgPicture.asset(WalletAssets.search),
        ),
        hintText: hint,
        hintStyle: AppTextStyles.mediumSH8_14.copyWith(
          color: AppColors.neutral400,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cool400),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cool400),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary500),
        ),
      ),
    ),
  );
}

class _ExpenseFilters extends StatelessWidget {
  const _ExpenseFilters({
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    // spacing: 8,
    // runSpacing: 8,direction: Axis.horizontal,
    children: labels.asMap().entries.map((entry) {
      final selected = selectedIndex == entry.key;
      return InkWell(
        onTap: () => onSelected(entry.key),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          margin: EdgeInsetsGeometry.symmetric(horizontal: 4),
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary500 : AppColors.cool200,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            entry.value,
            style: AppTextStyles.semiboldH10_12.copyWith(
              color: selected ? Colors.white : AppColors.neutral950,
            ),
          ),
        ),
      );
    }).toList(),
  );
}

class _CategoryRequestsCard extends StatelessWidget {
  const _CategoryRequestsCard({
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.pendingCount,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final String buttonLabel;
  final int pendingCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [HomeStyles.cardShadow],
    ),
    child: Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.secondary100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: SvgPicture.asset(
                  WalletAssets.newCategoryRequest,
                  width: 24,
                  height: 24,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.semiboldH7_18),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTextStyles.regularB8_12.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              key: const Key('category-request-pending-count'),
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppStatusColors.pending,
                shape: BoxShape.circle,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    '$pendingCount',
                    style: AppTextStyles.boldH8_14.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: AppColors.primary500,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(buttonLabel, style: AppTextStyles.semiboldH8_16),
          ),
        ),
      ],
    ),
  );
}

class _ExpenseDetailScreen extends StatefulWidget {
  const _ExpenseDetailScreen({
    required this.expenseId,
    required this.onBack,
    required this.onApprove,
    required this.onReject,
  });

  final String expenseId;
  final VoidCallback onBack;
  final Future<void> Function() onApprove;
  final VoidCallback onReject;

  @override
  State<_ExpenseDetailScreen> createState() => _ExpenseDetailScreenState();
}

class _ExpenseDetailScreenState extends State<_ExpenseDetailScreen> {
  late Future<ExpenseModel?> _expense;
  late Future<List<String>> _receipts;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _expense = EerlLocalRepository.instance.getExpense(widget.expenseId);
    _receipts = EerlLocalRepository.instance.getExpenseReceiptSources(
      widget.expenseId,
    );
  }

  void _retry() {
    setState(_load);
  }

  Future<void> _approve() async {
    setState(() => _submitting = true);
    try {
      await widget.onApprove();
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
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<ExpenseModel?>(
          future: _expense,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final expense = snapshot.data;
            if (snapshot.hasError || expense == null) {
              return Center(child: _ExpenseLoadError(onRetry: _retry));
            }
            return _ExpenseDetailContent(
              expense: expense,
              receipts: _receipts,
              submitting: _submitting,
              onBack: widget.onBack,
              onApprove: _approve,
              onReject: widget.onReject,
            );
          },
        ),
      ),
    );
  }
}

class _ExpenseDetailContent extends StatelessWidget {
  const _ExpenseDetailContent({
    required this.expense,
    required this.receipts,
    required this.submitting,
    required this.onBack,
    required this.onApprove,
    required this.onReject,
  });

  final ExpenseModel expense;
  final Future<List<String>> receipts;
  final bool submitting;
  final VoidCallback onBack;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final status = _supervisorExpenseStatus(expense.status);
    final pending = status == SupervisorExpenseStatus.pending;
    final statusText = switch (status) {
      SupervisorExpenseStatus.pending => l.supervisorExpensePendingReview,
      SupervisorExpenseStatus.approved => l.transferStatusApproved,
      SupervisorExpenseStatus.rejected => l.transferStatusRejected,
    };
    final note = expense.note?.trim();
    final reason = expense.decisionReason?.trim();
    return AppDetailBody(
      header: AppDetailHeader(
        title: l.walletExpenseDetailTitle,
        subtitle: _displayValue(expense.number, expense.id),
        onBack: onBack,
      ),
      actions: pending
          ? _DecisionBar(
              rejectKey: const Key('supervisor-expense-reject'),
              approveKey: const Key('supervisor-expense-approve'),
              submitting: submitting,
              onReject: onReject,
              onApprove: onApprove,
            )
          : null,
      children: [
        _DecisionBanner(
          status: status,
          title: statusText,
          reason:
              status == SupervisorExpenseStatus.rejected &&
                  reason?.isNotEmpty == true
              ? reason
              : null,
          remarks: expense.decisionRemarks,
        ),
        AppDetailHero(
          icon: Icons.currency_rupee_rounded,
          label: l.expenseDetailAmount,
          value: _formatExpenseAmount(expense.amount),
          chips: [
            AppDetailChip(
              icon: Icons.event_outlined,
              label: _formatExpenseDate(expense.createdAt),
            ),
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
                    l.expenseDetailCategory,
                    _displayValue(expense.categoryLabel, expense.categoryId),
                  ),
                  (
                    l.expenseRequestedBy,
                    _displayValue(expense.userName, expense.userId),
                  ),
                ],
              ),
              if (note?.isNotEmpty == true) ...[
                const SizedBox(height: 16),
                AppDetailNote(label: l.expenseDescriptionLabel, text: note!),
              ],
            ],
          ),
        ),
        FutureBuilder<List<String>>(
          future: receipts,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const DetailCard(
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final sources = snapshot.data ?? const <String>[];
            if (sources.isEmpty) return const SizedBox.shrink();
            return DetailSection(
              title: l.expenseUploadedPhoto,
              child: DetailPhotoStrip(
                paths: sources,
                size: 96,
                onPhotoTap: (source) =>
                    AppImagePreviewDialog.showSource(context, source),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _CashRequestDetailScreen extends StatefulWidget {
  const _CashRequestDetailScreen({
    required this.request,
    required this.onBack,
    required this.onApprove,
    required this.onReject,
  });

  final CashRequestModel request;
  final VoidCallback onBack;
  final Future<void> Function() onApprove;
  final VoidCallback onReject;

  @override
  State<_CashRequestDetailScreen> createState() =>
      _CashRequestDetailScreenState();
}

class _CashRequestDetailScreenState extends State<_CashRequestDetailScreen> {
  bool _submitting = false;

  /// The centre's name and what is in its wallet now, read from the phone:
  /// the supervisor sees both before sending money (they saw neither).
  String? _centreName;
  double? _centreBalance;

  @override
  void initState() {
    super.initState();
    _loadCentre();
  }

  Future<void> _loadCentre() async {
    try {
      final repository = EerlLocalRepository.instance;
      final centre = await repository.getCenter(widget.request.centerId);
      final wallet = await repository.getWalletSummary(
        centerId: widget.request.centerId,
      );
      if (!mounted) return;
      setState(() {
        _centreName = centre?.name;
        _centreBalance = wallet.balanceNow;
      });
    } catch (_) {
      // The two rows are left out when they cannot be read.
    }
  }

  Future<void> _approve() async {
    setState(() => _submitting = true);
    try {
      await widget.onApprove();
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
    final request = widget.request;
    final l = context.l10n;
    final status = _supervisorExpenseStatus(request.status);
    final pending = status == SupervisorExpenseStatus.pending;
    final description = request.description?.trim();
    final statusText = switch (status) {
      SupervisorExpenseStatus.pending => l.expenseWaitingSupervisor,
      SupervisorExpenseStatus.approved => l.expenseVerifiedSupervisor,
      SupervisorExpenseStatus.rejected => l.expenseRejectedSupervisor,
    };

    return Scaffold(
      key: const Key('supervisor-cash-detail-screen'),
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: AppDetailBody(
          header: AppDetailHeader(
            title: l.walletCashRequestDetailTitle,
            subtitle: _displayValue(request.number, request.id),
            onBack: widget.onBack,
          ),
          actions: pending
              ? _DecisionBar(
                  rejectKey: const Key('supervisor-cash-reject'),
                  approveKey: const Key('supervisor-cash-approve'),
                  submitting: _submitting,
                  onReject: widget.onReject,
                  onApprove: _approve,
                )
              : null,
          children: [
            _DecisionBanner(
              status: status,
              title: statusText,
              reason: status == SupervisorExpenseStatus.rejected
                  ? _displayValue(request.decisionNote, null)
                  : null,
              remarks: request.decisionRemarks,
            ),
            AppDetailHero(
              icon: Icons.currency_rupee_rounded,
              label: l.expenseDetailAmount,
              value: _formatExpenseAmount(request.amount),
              chips: [
                AppDetailChip(
                  icon: Icons.event_outlined,
                  label: _formatExpenseDate(request.createdAt),
                ),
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
                        l.cashDetailRequestReason,
                        _displayValue(request.reason, 'Cash request'),
                      ),
                      (
                        l.expenseRequestedBy,
                        _displayValue(
                          request.requestedByName,
                          request.requestedBy,
                        ),
                      ),
                      if (_centreName?.trim().isNotEmpty == true)
                        (l.profileAssignedFacility, _centreName!.trim()),
                      if (_centreBalance != null)
                        (
                          l.cashDetailCentreBalance,
                          _formatExpenseAmount(_centreBalance!),
                        ),
                    ],
                  ),
                  if (description?.isNotEmpty == true) ...[
                    const SizedBox(height: 16),
                    AppDetailNote(
                      label: l.expenseDescriptionLabel,
                      text: description!,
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
}

/// The status banner of an expense or a cash request: the kit's banner,
/// with room for the remarks under the rejection reason.
class _DecisionBanner extends StatelessWidget {
  const _DecisionBanner({
    required this.status,
    required this.title,
    this.reason,
    this.remarks,
  });

  final SupervisorExpenseStatus status;
  final String title;
  final String? reason;
  final String? remarks;

  @override
  Widget build(BuildContext context) {
    final tone = switch (status) {
      SupervisorExpenseStatus.pending => AppDetailTone.pending,
      SupervisorExpenseStatus.approved => AppDetailTone.done,
      SupervisorExpenseStatus.rejected => AppDetailTone.rejected,
    };
    final note = remarks?.trim();
    if (reason == null) {
      return AppDetailStatusBanner(tone: tone, title: title);
    }
    final label = AppTextStyles.mediumSH9_12.copyWith(
      color: AppColors.neutral600,
    );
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
                    title,
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: tone.color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(context.l10n.expenseRejectReasonLabel, style: label),
            const SizedBox(height: 2),
            Text(
              reason!,
              style: AppTextStyles.semiboldH9_14.copyWith(
                color: AppColors.neutral950,
              ),
            ),
            if (note != null && note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(context.l10n.expenseRejectRemarksLabel, style: label),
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

/// Reject and Approve, pinned to the bottom of a pending detail.
class _DecisionBar extends StatelessWidget {
  const _DecisionBar({
    required this.rejectKey,
    required this.approveKey,
    required this.onReject,
    required this.onApprove,
    this.submitting = false,
  });

  final Key rejectKey;
  final Key approveKey;
  final VoidCallback onReject;
  final VoidCallback onApprove;
  final bool submitting;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    return AppDetailActionBar(
      children: [
        OutlinedButton(
          key: rejectKey,
          onPressed: submitting ? null : onReject,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.red500),
            foregroundColor: AppColors.red500,
            textStyle: AppTextStyles.semiboldH8_16,
            shape: shape,
          ),
          child: Text(context.l10n.verificationDetailReject),
        ),
        ElevatedButton(
          key: approveKey,
          onPressed: submitting ? null : onApprove,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: AppColors.primary500,
            // Stays green while sending, so the white loader can be seen.
            disabledBackgroundColor: submitting ? AppColors.primary500 : null,
            foregroundColor: Colors.white,
            textStyle: AppTextStyles.semiboldH8_16,
            shape: shape,
          ),
          child: submitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(context.l10n.verificationDetailApprove),
        ),
      ],
    );
  }
}

class _RejectExpenseScreen extends StatefulWidget {
  const _RejectExpenseScreen({
    required this.cashRequest,
    required this.onBack,
    required this.onConfirm,
  });

  final bool cashRequest;
  final VoidCallback onBack;
  final Future<void> Function(_ExpenseRejectionDecision decision) onConfirm;

  @override
  State<_RejectExpenseScreen> createState() => _RejectExpenseScreenState();
}

class _RejectExpenseScreenState extends State<_RejectExpenseScreen> {
  final Set<int> selected = {};
  final TextEditingController _otherController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _otherController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  /// "Other" alone becomes the whole reason, which the server needs to be at
  /// least 3 characters.
  String? _otherReasonError() => InputValidators.text(
    _otherController.text,
    context.l10n,
    minLength: selected.length == 1 ? 3 : null,
    maxLength: AppInputLimits.longText,
  );

  Future<void> _confirm(List<String> reasons) async {
    final otherIndex = reasons.length - 1;
    final sortedSelection = selected.toList()..sort();
    final selectedReasons = [
      for (final index in sortedSelection)
        index == otherIndex ? _otherController.text.trim() : reasons[index],
    ];
    final remarks = _remarksController.text.trim();
    final reason = selectedReasons.join(', ').trim();
    if (reason.isEmpty) return;
    setState(() => _submitting = true);
    try {
      await widget.onConfirm(
        _ExpenseRejectionDecision(
          reason: reason,
          remarks: remarks.isEmpty ? null : remarks,
        ),
      );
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
    final reasons = widget.cashRequest
        ? [
            l.supervisorCashSufficientBalance,
            l.supervisorCashInvalidPurpose,
            l.supervisorCashExceedsLimit,
            l.verificationRejectOther,
          ]
        : [
            l.supervisorExpenseInvalidBill,
            l.supervisorExpenseDuplicateClaim,
            l.supervisorExpensePolicyViolation,
            l.verificationRejectOther,
          ];
    return Scaffold(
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
                          widget.cashRequest
                              ? l.supervisorCashRejectScreenTitle
                              : l.supervisorExpenseRejectScreenTitle,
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
                          for (var i = 0; i < reasons.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: InkWell(
                                key: ValueKey(
                                  widget.cashRequest
                                      ? 'supervisor-cash-reject-reason-$i'
                                      : 'supervisor-expense-reject-reason-$i',
                                ),
                                onTap: () => setState(
                                  () => selected.contains(i)
                                      ? selected.remove(i)
                                      : selected.add(i),
                                ),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  height: 52,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                      color: selected.contains(i)
                                          ? AppColors.red500
                                          : AppColors.cool400,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    children: [
                                      _RejectCheckbox(
                                        checked: selected.contains(i),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          reasons[i],
                                          style: AppTextStyles.mediumSH8_14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          if (selected.contains(reasons.length - 1)) ...[
                            const SizedBox(height: 4),
                            TextFormField(
                              key: Key(
                                widget.cashRequest
                                    ? 'supervisor-cash-reject-other'
                                    : 'supervisor-expense-reject-other',
                              ),
                              controller: _otherController,
                              maxLength: 150,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.next,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                label: AppRequiredText(
                                  l.verificationRejectOther,
                                  required: true,
                                ),
                                errorText: _otherReasonError(),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Text(
                            l.expenseRejectRemarksLabel,
                            style: AppTextStyles.mediumSH8_14,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 134,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              // border: Border.all(color: AppColors.cool400),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Stack(
                              children: [
                                TextFormField(
                                  controller: _remarksController,
                                  onChanged: (_) => setState(() {}),
                                  maxLength: 150,
                                  minLines: 4,
                                  maxLines: 4,
                                  keyboardType: AppKeyboards.multiline,
                                  textInputAction: TextInputAction.newline,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  style: AppTextStyles.mediumSH8_14,
                                  decoration: InputDecoration(
                                    hintText: widget.cashRequest
                                        ? l.supervisorCashRemarksHint
                                        : null,
                                    hintStyle: AppTextStyles.mediumSH8_14
                                        .copyWith(color: AppColors.neutral400),
                                    border: InputBorder.none,
                                    counterText: '',
                                    contentPadding: const EdgeInsets.fromLTRB(
                                      14,
                                      12,
                                      14,
                                      30,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 12,
                                  bottom: 4,
                                  child: Text(
                                    '${_remarksController.text.characters.length}/150',
                                    style: AppTextStyles.regularB8_12.copyWith(
                                      color: AppColors.neutral500,
                                    ),
                                  ),
                                ),
                              ],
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
                      key: Key(
                        widget.cashRequest
                            ? 'supervisor-cash-confirm-rejection'
                            : 'supervisor-expense-confirm-rejection',
                      ),
                      onPressed:
                          selected.isEmpty ||
                              (selected.contains(reasons.length - 1) &&
                                  (_otherController.text.trim().isEmpty ||
                                      _otherReasonError() != null)) ||
                              _submitting
                          ? null
                          : () => _confirm(reasons),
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

class _ExpenseRejectionDecision {
  const _ExpenseRejectionDecision({required this.reason, this.remarks});

  final String reason;
  final String? remarks;
}

class _RejectCheckbox extends StatelessWidget {
  const _RejectCheckbox({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      color: checked ? AppColors.red500 : Colors.white,
      border: Border.all(
        color: checked ? AppColors.red500 : AppColors.cool600,
        width: 1.5,
      ),
      borderRadius: BorderRadius.circular(3),
    ),
    child: checked
        ? const Icon(Icons.check, size: 15, color: Colors.white)
        : null,
  );
}

class _ExpenseLoadError extends StatelessWidget {
  const _ExpenseLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.error_outline_rounded,
          size: 40,
          color: AppColors.red500,
        ),
        const SizedBox(height: 12),
        Text(context.l10n.uiExpenseLoadFailed),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: onRetry,
          child: Text(context.l10n.uiTryAgain),
        ),
      ],
    ),
  );
}

class _ExpenseEmptyState extends StatelessWidget {
  const _ExpenseEmptyState();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Center(child: Text(context.l10n.uiNoExpenses)),
  );
}

SupervisorExpenseStatus _supervisorExpenseStatus(String value) {
  return switch (value.trim().toUpperCase()) {
    'APPROVED' || 'VERIFIED' => SupervisorExpenseStatus.approved,
    'REJECTED' || 'DECLINED' => SupervisorExpenseStatus.rejected,
    _ => SupervisorExpenseStatus.pending,
  };
}

String _displayValue(String? preferred, String? fallback) {
  final normalized = preferred?.trim();
  if (normalized?.isNotEmpty == true) return normalized!;
  final normalizedFallback = fallback?.trim();
  return normalizedFallback?.isNotEmpty == true ? normalizedFallback! : '—';
}

String _formatExpenseAmount(double value) => NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 2,
).format(value);

String _formatExpenseDate(String value) {
  final date = DateTime.tryParse(value)?.toLocal();
  return date == null
      ? _displayValue(value, null)
      : DateFormat('dd MMM yyyy, hh:mm a').format(date);
}
