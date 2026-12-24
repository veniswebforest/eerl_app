import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// The period pills of My collection: the picked one green, the others white
/// with a border. A long row scrolls sideways.
class CustomerPeriodChips extends StatelessWidget {
  const CustomerPeriodChips({
    super.key,
    required this.periods,
    required this.selected,
    required this.onSelected,
    this.horizontalPadding = 12,
  });

  final List<CustomerPeriod> periods;
  final CustomerPeriod selected;
  final ValueChanged<CustomerPeriod> onSelected;

  /// 12 on Home, 10 on My collection, where five pills share the row.
  final double horizontalPadding;

  static String label(CustomerLocalizations l10n, CustomerPeriod period) =>
      switch (period) {
        CustomerPeriod.today => l10n.periodToday,
        CustomerPeriod.yesterday => l10n.periodYesterday,
        CustomerPeriod.week => l10n.periodWeek,
        CustomerPeriod.month => l10n.periodMonth,
        CustomerPeriod.year => l10n.periodYear,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final period in periods) ...[
            if (period != periods.first) const SizedBox(width: 6),
            _Chip(
              key: Key('customer-period-${period.name}'),
              label: label(l10n, period),
              selected: period == selected,
              horizontalPadding: horizontalPadding,
              onTap: () => onSelected(period),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.selected,
    required this.horizontalPadding,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final double horizontalPadding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.primary500 : AppColors.neutral50,
        shape: StadiumBorder(
          side: selected
              ? BorderSide.none
              : const BorderSide(color: AppColors.chipBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 6,
            ),
            child: Text(
              label,
              style: AppTextStyles.semiboldH10_12.copyWith(
                color: selected ? AppColors.neutral50 : AppColors.neutral900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
