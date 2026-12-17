import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/prices/model/price_ui_models.dart';
import 'package:eerl_app/features/prices/view/ask_price_change_screen.dart';
import 'package:eerl_app/features/prices/widgets/prices_ui.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';

/// One price change request: its decision first, then the price asked for
/// against today's price, why, and who asked.
class PriceRequestDetailScreen extends StatelessWidget {
  const PriceRequestDetailScreen({required this.request, super.key});

  final PriceRequestModel request;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = _state(request.status);
    final unit = request.unitCode ?? 'KG';
    final item = request.itemName ?? request.itemId;
    final centre = request.centerName?.trim();
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: AppDetailBody(
          header: AppDetailHeader(
            title: l10n.priceRequestTitle,
            subtitle: centre == null || centre.isEmpty
                ? item
                : l10n.priceRequestItemCentre(item, centre),
          ),
          actions: state == PriceRequestState.rejected
              ? AppDetailActionBar(
                  children: [
                    PrimaryPriceButton(
                      label: l10n.priceRequestAskAgain,
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => AskPriceChangeScreen(
                            requestContext: PriceRequestContext(
                              itemId: request.itemId,
                              itemName: item,
                              unitCode: unit,
                              currentRate: request.currentRate,
                              fromName: request.currentFromName,
                              fromLevel: request.currentFromLevel,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : null,
          children: [
            _RequestStatusBanner(request: request, state: state),
            AppDetailHero(
              icon: Icons.currency_rupee_rounded,
              label: l10n.priceRequestYouAskedFor,
              value: '₹${_rate(request.requestedRate)}/$unit',
              valueColor: AppColors.primary600,
              chips: [
                AppDetailChip(
                  icon: Icons.trending_up_rounded,
                  label: _percent(request.currentRate, request.requestedRate),
                ),
                AppDetailChip(icon: Icons.inventory_2_outlined, label: item),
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
                        l10n.priceRequestPriceNow,
                        l10n.priceRequestCurrentValueDynamic(
                          _rate(request.currentRate),
                          unit,
                          _source(context, request),
                        ),
                      ),
                      (
                        l10n.priceRequestAsked,
                        l10n.priceRequestAskedByDynamic(
                          request.raisedByName,
                          _dateTime(context, request.raisedAt),
                        ),
                      ),
                    ],
                  ),
                  if (request.reason.trim().isNotEmpty) ...[
                    const Divider(height: 28, color: AppColors.cool200),
                    AppDetailNote(
                      label: l10n.priceRequestWhy,
                      text: request.reason,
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

class _RequestStatusBanner extends StatelessWidget {
  const _RequestStatusBanner({required this.request, required this.state});
  final PriceRequestModel request;
  final PriceRequestState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final decidedBy = request.decidedByName?.trim();
    final hasDecider = decidedBy?.isNotEmpty == true;
    return switch (state) {
      PriceRequestState.waiting => AppDetailStatusBanner(
        tone: AppDetailTone.pending,
        title: l10n.priceRequestWaitingForHead,
        detail: l10n.priceRequestWaitingMessageDynamic(
          _rate(request.currentRate),
          request.unitCode ?? 'KG',
          request.itemName ?? request.itemId,
        ),
      ),
      PriceRequestState.approved => AppDetailStatusBanner(
        tone: AppDetailTone.done,
        title: l10n.priceRequestApproved,
        subtitle: hasDecider
            ? l10n.priceRequestApprovedByPerson(decidedBy!)
            : null,
      ),
      _ => AppDetailStatusBanner(
        tone: AppDetailTone.rejected,
        title: l10n.priceRequestRejected,
        subtitle: hasDecider
            ? l10n.priceRequestRejectedByPerson(
                decidedBy!,
                _dateTime(context, request.decidedAt ?? request.updatedAt),
              )
            : null,
        detailLabel: l10n.expenseRejectReasonLabel,
        detail: request.rejectionReason,
      ),
    };
  }
}

PriceRequestState _state(String value) => switch (value) {
  'PENDING' => PriceRequestState.waiting,
  'APPROVED' => PriceRequestState.approved,
  _ => PriceRequestState.rejected,
};

String _rate(double? value) => value?.toStringAsFixed(2) ?? '0.00';

String _percent(double? current, double requested) {
  if (current == null || current == 0) return '+0.0%';
  final value = ((requested - current) / current) * 100;
  return '${value >= 0 ? '+' : ''}${value.toStringAsFixed(1)}%';
}

String _source(BuildContext context, PriceRequestModel request) {
  final name = request.currentFromName?.trim();
  if (name == null || name.isEmpty) return context.l10n.pricesOwnPrice;
  final level = request.currentFromLevel?.trim().replaceAll('_', ' ') ?? '';
  return context.l10n.pricesFromSource(name, level);
}

String _dateTime(BuildContext context, String value) {
  final parsed = DateTime.tryParse(value)?.toLocal();
  if (parsed == null) return value;
  return DateFormat(
    'd MMM, h:mm a',
    Localizations.localeOf(context).toString(),
  ).format(parsed);
}
