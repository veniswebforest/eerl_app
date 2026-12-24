import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/customer_format.dart';
import 'package:customer/core/customer_layout.dart';
import 'package:customer/features/pickups/model/customer_pickup_record.dart';
import 'package:customer/features/pickups/widgets/customer_pickup_widgets.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

/// CS-M05 one pickup. An upcoming or called-off one shows "Pickup details";
/// a collected one its record, with Report a mistake. A skipped one says why
/// and offers Complain about this pickup.
class CustomerPickupDetailScreen extends StatelessWidget {
  const CustomerPickupDetailScreen({
    super.key,
    required this.pickup,
    required this.today,
    this.onComplain,
    this.onReportMistake,
  });

  final CustomerPickupRecord pickup;
  final DateTime today;
  final VoidCallback? onComplain;
  final VoidCallback? onReportMistake;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final day = DateUtils.dateOnly(today);
    final past = !pickup.state.isUpcoming || pickup.date.isBefore(day);
    final state = past && pickup.state.isUpcoming
        ? CustomerPickupState.notCollected
        : pickup.state;
    final collected = state == CustomerPickupState.collected;
    final date = CustomerFormat.day(context, pickup.date);
    final window =
        CustomerFormat.window(context, pickup.windowStart, pickup.windowEnd) ??
        l10n.anyTime;
    final days = pickup.date.difference(day).inDays;
    final whenDay = switch (days) {
      0 => l10n.dayTodayComma(date),
      1 => l10n.dayTomorrowComma(date),
      _ => date,
    };
    final vehicle = [
      ?pickup.vehicleNumber,
      ?pickup.driverName,
    ].where((part) => part.isNotEmpty).join(' · ');
    final collectedAt = pickup.collectedAt;
    final nextDate = pickup.nextDate;

    final facts = <Widget>[
      if (collected && collectedAt != null)
        _Fact(
          label: l10n.collectedOn,
          value:
              '${DateFormat('EEE d MMM yyyy', locale).format(collectedAt)}, '
              '${CustomerFormat.clock(context, TimeOfDay.fromDateTime(collectedAt))}',
        )
      else
        _Fact(label: l10n.whenLabel, value: l10n.whenValue(whenDay, window)),
      if (collected || state.isUpcoming)
        _Fact(
          label: l10n.vehicleAndDriver,
          value: vehicle.isEmpty ? l10n.vehicleShownDayBefore : vehicle,
        ),
      if (collected && pickup.items.isNotEmpty)
        _Fact(
          label: l10n.itemsCollected,
          value: [
            for (final item in pickup.items)
              '${item.name} ${CustomerFormat.kg(context, item.kg)}',
            l10n.totalKg(CustomerFormat.kg(context, pickup.totalKg)),
          ].join(' · '),
        ),
      _Fact(
        label: l10n.statusLabel,
        // The photos sit right under the status, without a line between.
        below: collected && pickup.photoCount > 0
            ? _Photos(count: pickup.photoCount)
            : null,
        child: CustomerPickupStatusPill(state: state),
      ),
      if (collected && pickup.asks.isNotEmpty)
        _Fact(
          label: l10n.correctionsAndComplaints,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final ask in pickup.asks) ...[
                if (ask != pickup.asks.first) const SizedBox(height: 8),
                CustomerPickupAskPill(ask: ask),
                if (ask.text != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    ask.text!,
                    style: AppTextStyles.regularB7_14.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
    ];

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: CustomerLayout.pageMaxWidth,
            ),
            child: ListView(
              key: const Key('customer-pickup-detail'),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppSquareBackButton(
                    key: const Key('customer-pickup-back'),
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ),
                const SizedBox(height: 24),
                DashboardCard(
                  radius: 12,
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        // The module's van, in green.
                        child: SvgPicture.asset(
                          CustomerAssets.extraPickup,
                          colorFilter: SharedIcons.tint(AppColors.primary500),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.pickupOn(date),
                          style: AppTextStyles.semiboldH8_16.copyWith(
                            color: AppColors.neutral900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                DashboardCard(
                  radius: 12,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        collected ? l10n.pickupRecord : l10n.pickupDetails,
                        style: AppTextStyles.semiboldH7_18.copyWith(
                          color: AppColors.neutral950,
                        ),
                      ),
                      for (final fact in facts) ...[
                        const Divider(
                          height: 24,
                          thickness: 1,
                          color: AppColors.cool400,
                        ),
                        fact,
                      ],
                    ],
                  ),
                ),
                if (state == CustomerPickupState.skipped &&
                    (pickup.skipReason != null || pickup.skipNote != null)) ...[
                  const SizedBox(height: 16),
                  Container(
                    key: const Key('customer-pickup-skip'),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.neutral50,
                      border: Border.all(color: AppColors.red600),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.whySkipped,
                          style: AppTextStyles.semiboldH7_18.copyWith(
                            color: AppColors.neutral950,
                          ),
                        ),
                        const Divider(
                          height: 24,
                          thickness: 1,
                          color: AppColors.cool400,
                        ),
                        if (pickup.skipReason != null)
                          Text(
                            pickup.skipReason!,
                            style: AppTextStyles.mediumSH8_14.copyWith(
                              color: AppColors.neutral950,
                            ),
                          ),
                        if (pickup.skipNote != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            pickup.skipNote!,
                            style: AppTextStyles.mediumSH8_14.copyWith(
                              height: 22 / 14,
                              color: AppColors.neutral950,
                            ),
                          ),
                        ],
                        if (nextDate != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            l10n.nextPickupOn(
                              l10n.whenComma(
                                CustomerFormat.day(context, nextDate),
                                CustomerFormat.window(
                                      context,
                                      pickup.nextWindowStart,
                                      pickup.nextWindowEnd,
                                    ) ??
                                    l10n.anyTime,
                              ),
                            ),
                            style: AppTextStyles.mediumSH8_14.copyWith(
                              color: AppColors.primary500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (collected && onReportMistake != null) ...[
                  const SizedBox(height: 20),
                  _FlagButton(
                    key: const Key('customer-report-mistake'),
                    label: l10n.reportMistake,
                    onTap: onReportMistake!,
                  ),
                ],
                if (state == CustomerPickupState.skipped &&
                    onComplain != null) ...[
                  const SizedBox(height: 20),
                  _FlagButton(
                    key: const Key('customer-complain-pickup'),
                    label: l10n.complainAboutPickup,
                    onTap: onComplain!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A label with its value (or a widget) under it.
class _Fact extends StatelessWidget {
  const _Fact({required this.label, this.value, this.child, this.below});

  final String label;
  final String? value;
  final Widget? child;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.semiboldH9_14.copyWith(
            color: AppColors.neutral950,
          ),
        ),
        const SizedBox(height: 6),
        if (value != null)
          Text(
            value!,
            style: AppTextStyles.regularB7_14.copyWith(
              height: 22 / 14,
              color: AppColors.neutral950,
            ),
          ),
        ?child,
        if (below != null) ...[const SizedBox(height: 12), below!],
      ],
    );
  }
}

/// The pickup's photos. Until the pictures are downloaded each one is a grey
/// tile with a camera.
class _Photos extends StatelessWidget {
  const _Photos({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          CustomerLocalizations.of(context).photos,
          style: AppTextStyles.mediumSH8_14.copyWith(
            color: AppColors.neutral950,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < count; i++)
              Container(
                key: Key('customer-pickup-photo-$i'),
                width: 90,
                height: 70,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.cool200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SvgPicture.asset(
                  CustomerAssets.camera,
                  width: 20,
                  height: 20,
                  colorFilter: SharedIcons.tint(AppColors.mutedText),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The outlined green button with a flag, under a pickup.
class _FlagButton extends StatelessWidget {
  const _FlagButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.neutral50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.primary500),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(CustomerAssets.flag, width: 18, height: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.boldH8_14.copyWith(
                    fontSize: 15,
                    color: AppColors.primary500,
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
