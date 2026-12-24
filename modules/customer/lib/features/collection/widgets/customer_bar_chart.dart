import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The kg bars of My collection: the figure over each bar, its label under
/// it. A bar with nothing in it is a flat grey line with a dash.
class CustomerBarChart extends StatelessWidget {
  const CustomerBarChart({super.key, required this.bars});

  final List<CustomerChartBar> bars;

  /// The tallest bar of the design.
  static const _maxBar = 156.0;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final top = bars.fold<double>(
      0,
      (max, bar) => (bar.kg ?? 0) > max ? bar.kg! : max,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final bar in bars)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    bar.kg == null
                        ? l10n.noValue
                        : NumberFormat('0.0', locale).format(bar.kg),
                    maxLines: 1,
                    style: AppTextStyles.semiboldH10_12.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  // 44 wide in the design; narrower when many bars share
                  // the row.
                  constraints: const BoxConstraints(maxWidth: 44),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: bar.kg == null || top == 0
                      ? 4
                      : (bar.kg! / top * _maxBar).clamp(4, _maxBar),
                  decoration: BoxDecoration(
                    color: bar.kg == null
                        ? AppColors.cool200
                        : AppColors.primary500,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    bar.label,
                    maxLines: 1,
                    style: AppTextStyles.mediumSH9_12.copyWith(
                      fontSize: 11,
                      color: AppColors.captionGrey,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
