import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/customer_format.dart';
import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Home's collection figure for the picked period: "This month", the kg and
/// how it compares. Opens My collection.
class CustomerCollectionCard extends StatelessWidget {
  const CustomerCollectionCard({
    super.key,
    required this.collection,
    required this.onTap,
  });

  final CustomerCollection collection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final title = switch (collection.period) {
      CustomerPeriod.today => l10n.collectionToday,
      CustomerPeriod.yesterday => l10n.periodYesterday,
      CustomerPeriod.week => l10n.collectionThisWeek,
      CustomerPeriod.month => l10n.collectionThisMonth,
      CustomerPeriod.year => l10n.collectionThisYear,
    };
    return DashboardCard(
      key: const Key('customer-collection-card'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.orangeLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgPicture.asset(
              CustomerAssets.box,
              width: 24,
              height: 24,
              colorFilter: SharedIcons.tint(AppColors.orange),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.semiboldH9_14.copyWith(
                    color: AppColors.neutral900,
                  ),
                ),
                const SizedBox(height: 2),
                // The figure shrinks to fit; it is never cut.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    collection.isEmpty
                        ? CustomerFormat.kgShort(context, 0)
                        : CustomerFormat.kg(context, collection.totalKg),
                    key: const Key('customer-collection-kg'),
                    maxLines: 1,
                    style: AppTextStyles.semiboldH6_20.copyWith(
                      fontSize: 22,
                      height: 1,
                      color: AppColors.neutral950,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  CustomerFormat.summary(context, collection),
                  key: const Key('customer-collection-summary'),
                  style: AppTextStyles.semiboldH9_14.copyWith(
                    color: collection.isEmpty
                        ? AppColors.neutral700
                        : AppColors.primary500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
