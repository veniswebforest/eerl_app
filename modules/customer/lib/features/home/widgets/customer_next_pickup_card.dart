import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/customer_format.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Home's "Next pickup": the day, then the time window, the usual vehicle
/// and the last pickup. A new pickup point has no pickup yet and is told so.
class CustomerNextPickupCard extends StatelessWidget {
  const CustomerNextPickupCard({
    super.key,
    required this.pickup,
    required this.lastPickup,
    required this.today,
    required this.onTap,
  });

  final CustomerPickup? pickup;
  final CustomerLastPickup? lastPickup;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final pickup = this.pickup, last = lastPickup;
    return DashboardCard(
      key: const Key('customer-next-pickup'),
      padding: const EdgeInsets.all(8),
      radius: 14,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.neutral100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              pickup == null ? l10n.firstPickupTitle : _day(context, pickup),
              style: AppTextStyles.semiboldH8_16.copyWith(
                color: AppColors.neutral950,
              ),
            ),
            const SizedBox(height: 8),
            if (pickup == null)
              Text(
                l10n.firstPickupBody,
                style: AppTextStyles.mediumSH8_14.copyWith(
                  color: AppColors.neutral700,
                ),
              )
            else ...[
              _Row(
                icon: CustomerAssets.calendar,
                text:
                    CustomerFormat.window(
                      context,
                      pickup.windowStart,
                      pickup.windowEnd,
                    ) ??
                    l10n.anyTime,
              ),
              if (pickup.vehicleNumber != null) ...[
                const SizedBox(height: 6),
                _Row(
                  icon: CustomerAssets.truck,
                  text: l10n.usualVehicle(pickup.vehicleNumber!),
                ),
              ],
              if (last != null) ...[
                const SizedBox(height: 6),
                _Row(
                  // The main app's shared scale, in the rows' dark green.
                  icon: SharedIcons.scale,
                  tint: AppColors.primary800,
                  text: l10n.lastPickup(
                    CustomerFormat.day(context, last.date),
                    CustomerFormat.kgShort(context, last.kg),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  String _day(BuildContext context, CustomerPickup pickup) {
    final l10n = CustomerLocalizations.of(context);
    final date = CustomerFormat.day(context, pickup.date);
    final days = DateUtils.dateOnly(
      pickup.date,
    ).difference(DateUtils.dateOnly(today)).inDays;
    return switch (days) {
      0 => l10n.dayToday(date),
      1 => l10n.dayTomorrow(date),
      _ => date,
    };
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.text, this.tint});

  final String icon;
  final String text;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          padding: const EdgeInsets.all(5),
          decoration: const BoxDecoration(
            color: AppColors.neutral50,
            shape: BoxShape.circle,
          ),
          child: SvgPicture.asset(
            icon,
            width: 20,
            height: 20,
            colorFilter: tint == null ? null : SharedIcons.tint(tint!),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.mediumSH8_14.copyWith(
              color: AppColors.neutral700,
            ),
          ),
        ),
      ],
    );
  }
}
