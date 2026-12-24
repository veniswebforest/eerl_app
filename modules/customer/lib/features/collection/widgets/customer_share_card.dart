import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/customer_format.dart';
import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// The green card that is shared as a picture: the logo, the milestone and
/// who reached it.
class CustomerShareCard extends StatelessWidget {
  const CustomerShareCard({
    super.key,
    required this.milestone,
    required this.pickupPointName,
    this.area,
    this.city,
  });

  final CustomerMilestone milestone;
  final String pickupPointName;
  final String? area;
  final String? city;

  /// The share card's own greens.
  static const _card = Color(0xFF1F7A35);
  static const _body = Color(0xFFE6F6EA);
  static const _footer = Color(0xFFA6DCB2);

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final place = [?area, ?city].where((part) => part.isNotEmpty).join(', ');
    return Container(
      width: 315,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.neutral50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.asset(
              CustomerAssets.logo,
              width: 127,
              height: 45,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l10n.milestoneRecycled(milestone.reached),
              maxLines: 1,
              style: AppTextStyles.boldH4_28.copyWith(
                color: AppColors.neutral50,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.shareCardBody(
              pickupPointName,
              milestone.reached,
              CustomerFormat.monthYear(context, milestone.since),
            ),
            textAlign: TextAlign.center,
            style: AppTextStyles.mediumSH8_14.copyWith(color: _body),
          ),
          if (place.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              l10n.shareCardFooter(place),
              textAlign: TextAlign.center,
              style: AppTextStyles.boldH9_12.copyWith(color: _footer),
            ),
          ],
        ],
      ),
    );
  }
}
