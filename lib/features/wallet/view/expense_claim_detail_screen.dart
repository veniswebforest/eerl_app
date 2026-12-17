import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import '../model/expense_claim_detail_status.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';

class ExpenseClaimDetailScreen extends StatefulWidget {
  const ExpenseClaimDetailScreen({
    super.key,
    required this.status,
    this.expense,
  });

  final ExpenseClaimDetailStatus status;
  final ExpenseModel? expense;

  @override
  State<ExpenseClaimDetailScreen> createState() =>
      _ExpenseClaimDetailScreenState();
}

class _ExpenseClaimDetailScreenState extends State<ExpenseClaimDetailScreen> {
  Future<List<String>>? _receiptSources;

  @override
  void initState() {
    super.initState();
    _loadReceiptSources();
  }

  @override
  void didUpdateWidget(covariant ExpenseClaimDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expense?.id != widget.expense?.id) {
      _loadReceiptSources();
    }
  }

  void _loadReceiptSources() {
    final expense = widget.expense;
    _receiptSources = expense == null
        ? null
        : EerlLocalRepository.instance.getExpenseReceiptSources(expense.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final expense = widget.expense;
    final category =
        _text(expense?.categoryLabel) ?? _text(expense?.categoryId);
    final note = _text(expense?.note);
    final reason = _text(expense?.decisionReason);
    final remarks = _text(expense?.decisionRemarks);

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: AppDetailBody(
          header: AppDetailHeader(
            title: l10n.walletExpenseDetailTitle,
            subtitle: _text(expense?.number) ?? _text(expense?.id),
          ),
          children: [
            switch (widget.status) {
              ExpenseClaimDetailStatus.pending => AppDetailStatusBanner(
                tone: AppDetailTone.pending,
                title: l10n.expenseWaitingSupervisor,
              ),
              ExpenseClaimDetailStatus.verified => AppDetailStatusBanner(
                tone: AppDetailTone.done,
                title: l10n.expenseVerifiedSupervisor,
                subtitle: _text(expense?.decidedByName),
              ),
              ExpenseClaimDetailStatus.rejected => AppDetailStatusBanner(
                tone: AppDetailTone.rejected,
                title: l10n.expenseRejectedSupervisor,
                subtitle: _text(expense?.decidedByName),
                detailLabel: l10n.expenseRejectReasonLabel,
                detail: reason,
                extraLabel: l10n.expenseRejectRemarksLabel,
                extra: remarks,
              ),
            },
            AppDetailHero(
              icon: Icons.receipt_long_outlined,
              label: l10n.expenseDetailAmount,
              value: expense == null
                  ? '—'
                  : NumberFormat.currency(
                      locale: 'en_IN',
                      symbol: '₹',
                      decimalDigits: 2,
                    ).format(expense.amount),
              chips: [
                if (category != null)
                  AppDetailChip(icon: Icons.category_outlined, label: category),
              ],
            ),
            DetailSection(
              title: l10n.details,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DetailInfoGrid(
                    entries: [
                      if (_text(expense?.userName) ?? _text(expense?.userId)
                          case final requestedBy?)
                        (l10n.expenseRequestedBy, requestedBy),
                      if (_formattedDate(expense?.createdAt) case final date?)
                        (l10n.expenseDateTime, date),
                    ],
                  ),
                  if (note != null) ...[
                    const Divider(height: 28, color: AppColors.cool200),
                    AppDetailNote(
                      label: l10n.expenseDescriptionLabel,
                      text: note,
                    ),
                  ],
                ],
              ),
            ),
            if (_receiptSources != null)
              _ExpensePhotosSection(sources: _receiptSources!),
          ],
        ),
      ),
    );
  }

  String? _text(String? value) =>
      value?.trim().isNotEmpty == true ? value!.trim() : null;

  String? _formattedDate(String? value) {
    final date = value == null ? null : DateTime.tryParse(value)?.toLocal();
    if (date == null) return _text(value);
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }
}

/// The receipt photos, loaded from the local table; hidden when there are
/// none.
class _ExpensePhotosSection extends StatelessWidget {
  const _ExpensePhotosSection({required this.sources});

  final Future<List<String>> sources;

  @override
  Widget build(BuildContext context) => FutureBuilder<List<String>>(
    future: sources,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const DetailCard(
          child: Center(child: CircularProgressIndicator()),
        );
      }
      final values = snapshot.data ?? const <String>[];
      if (values.isEmpty) return const SizedBox.shrink();
      return DetailSection(
        title: context.l10n.expenseUploadedPhoto,
        child: DetailPhotoStrip(
          paths: values,
          size: 88,
          onPhotoTap: (source) =>
              AppImagePreviewDialog.showSource(context, source),
        ),
      );
    },
  );
}
