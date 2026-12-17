import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/wallet/model/cash_request_detail_status.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';

/// One cash request of the agent: the supervisor's decision first (with the
/// reason when rejected), the amount, then who asked, when and why.
class CashRequestDetailScreen extends StatelessWidget {
  const CashRequestDetailScreen({
    super.key,
    required this.status,
    required this.cashRequest,
  });

  final CashRequestDetailStatus status;
  final CashRequestModel cashRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final amount = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    ).format(cashRequest.amount);
    final reason = _text(cashRequest.reason);
    final description = _text(cashRequest.description);
    final remarks = _text(cashRequest.decisionRemarks);

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: AppDetailBody(
          header: AppDetailHeader(
            title: l10n.walletCashRequestDetailTitle,
            subtitle: _text(cashRequest.number) ?? cashRequest.id,
          ),
          children: [
            switch (status) {
              CashRequestDetailStatus.pending => AppDetailStatusBanner(
                tone: AppDetailTone.pending,
                title: l10n.cashDetailWaitingApproval,
              ),
              CashRequestDetailStatus.approved => AppDetailStatusBanner(
                tone: AppDetailTone.done,
                title: l10n.cashDetailApprovedSupervisor,
                subtitle: _text(cashRequest.decidedByName),
                detail: l10n.cashDetailApprovedNote(amount),
              ),
              CashRequestDetailStatus.rejected => AppDetailStatusBanner(
                tone: AppDetailTone.rejected,
                title: l10n.expenseRejectedSupervisor,
                subtitle: _text(cashRequest.decidedByName),
                detailLabel: l10n.expenseRejectReasonLabel,
                detail: _text(cashRequest.decisionNote) ?? '—',
                extraLabel: l10n.expenseRejectRemarksLabel,
                extra: remarks,
              ),
            },
            AppDetailHero(
              icon: Icons.currency_rupee_rounded,
              label: l10n.expenseDetailAmount,
              value: amount,
              chips: [
                if (reason != null)
                  AppDetailChip(icon: Icons.category_outlined, label: reason),
              ],
            ),
            DetailSection(
              title: l10n.details,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DetailInfoGrid(
                    entries: [
                      (
                        l10n.expenseRequestedBy,
                        _text(cashRequest.requestedByName) ??
                            cashRequest.requestedBy,
                      ),
                      (
                        l10n.expenseDateTime,
                        _formattedDate(cashRequest.createdAt),
                      ),
                    ],
                  ),
                  if (description != null) ...[
                    const Divider(height: 28, color: AppColors.cool200),
                    AppDetailNote(
                      label: l10n.expenseDescriptionLabel,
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

  String? _text(String? value) =>
      value?.trim().isNotEmpty == true ? value!.trim() : null;

  String _formattedDate(String value) {
    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return _text(value) ?? '—';
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }
}
