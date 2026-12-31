import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/customer_format.dart';
import 'package:customer/features/pickups/model/customer_pickup_record.dart';
import 'package:customer/features/pickups/widgets/customer_pickup_widgets.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/shared/widgets/app_image_source_provider.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/shared/widgets/cached_app_image.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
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

    final tone = switch (state) {
      CustomerPickupState.scheduled => AppDetailTone.moving,
      CustomerPickupState.requested => AppDetailTone.pending,
      CustomerPickupState.confirmed ||
      CustomerPickupState.collected => AppDetailTone.done,
      CustomerPickupState.declined ||
      CustomerPickupState.skipped ||
      CustomerPickupState.notCollected ||
      CustomerPickupState.notAnswered => AppDetailTone.rejected,
      CustomerPickupState.nothingCollected ||
      CustomerPickupState.cancelled => AppDetailTone.inactive,
    };
    // Why it did not happen sits inside the status banner, with the next
    // pickup under it.
    final why = [
      ?pickup.skipReason,
      ?pickup.skipNote,
    ].where((part) => part.trim().isNotEmpty).join('\n');
    final next = nextDate == null
        ? null
        : l10n.whenComma(
            CustomerFormat.day(context, nextDate),
            CustomerFormat.window(
                  context,
                  pickup.nextWindowStart,
                  pickup.nextWindowEnd,
                ) ??
                l10n.anyTime,
          );
    final facts = <(String, String)>[
      if (collected && collectedAt != null)
        (
          l10n.collectedOn,
          '${DateFormat('EEE d MMM yyyy', locale).format(collectedAt)}, '
              '${CustomerFormat.clock(context, TimeOfDay.fromDateTime(collectedAt))}',
        )
      else
        (l10n.whenLabel, l10n.whenValue(whenDay, window)),
      if (collected || state.isUpcoming)
        (
          l10n.vehicleAndDriver,
          vehicle.isEmpty ? l10n.vehicleShownDayBefore : vehicle,
        ),
    ];
    // The docs: hidden while a mistake report on this pickup is waiting.
    final reportWaiting = pickup.asks.any(
      (ask) =>
          ask.kind == CustomerPickupAskKind.correction &&
          ask.status == CustomerPickupAskStatus.waiting,
    );
    final Widget? button =
        collected && onReportMistake != null && !reportWaiting
        ? _FlagButton(
            key: const Key('customer-report-mistake'),
            label: l10n.reportMistake,
            onTap: onReportMistake!,
          )
        : state == CustomerPickupState.skipped && onComplain != null
        ? _FlagButton(
            key: const Key('customer-complain-pickup'),
            label: l10n.complainAboutPickup,
            onTap: onComplain!,
          )
        : null;

    // The shared detail page: header, status banner, the weight as the one
    // main figure, the facts, photos, then what was asked about it; the
    // screen's one button is pinned at the bottom.
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        bottom: button == null,
        child: AppDetailBody(
          scrollKey: const Key('customer-pickup-detail'),
          header: AppDetailHeader(
            title: collected ? l10n.pickupRecord : l10n.pickupDetails,
            subtitle: l10n.pickupOn(date),
            backKey: const Key('customer-pickup-back'),
          ),
          actions: button == null
              ? null
              : AppDetailActionBar(children: [button]),
          children: [
            AppDetailStatusBanner(
              key: state == CustomerPickupState.skipped
                  ? const Key('customer-pickup-skip')
                  : null,
              tone: tone,
              title: CustomerPickupStatusPill.label(l10n, state),
              detailLabel: why.isEmpty
                  ? null
                  : state == CustomerPickupState.skipped
                  ? l10n.whySkipped
                  : null,
              detail: why.isEmpty ? null : why,
              extraLabel: next == null ? null : l10n.nextPickup,
              extra: next,
            ),
            if (collected)
              AppDetailHero(
                icon: Icons.scale_outlined,
                label: l10n.itemsCollected,
                value: CustomerFormat.kg(context, pickup.totalKg),
                chips: [
                  for (final item in pickup.items)
                    AppDetailChip(
                      icon: Icons.inventory_2_outlined,
                      label:
                          '${item.name} ${CustomerFormat.kg(context, item.kg)}',
                    ),
                ],
              ),
            DetailSection(child: DetailInfoGrid(entries: facts)),
            if (collected && pickup.photos > 0)
              // The strip carries its own "Photos" label.
              DetailSection(
                child: _Photos(count: pickup.photos, urls: pickup.photoUrls),
              ),
            if (collected && pickup.asks.isNotEmpty)
              DetailSection(
                title: l10n.correctionsAndComplaints,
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
          ],
        ),
      ),
    );
  }
}

/// The pickup's photos: each one opens full size. One with no link (sample
/// data), or that cannot be loaded, is a grey tile with a camera.
class _Photos extends StatelessWidget {
  const _Photos({required this.count, this.urls = const []});

  final int count;
  final List<String> urls;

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
              ClipRRect(
                key: Key('customer-pickup-photo-$i'),
                borderRadius: BorderRadius.circular(8),
                child: Material(
                  color: AppColors.cool200,
                  child: InkWell(
                    onTap: i < urls.length
                        ? () => AppImagePreviewDialog.show(
                            context,
                            imageProvider: appImageSourceProvider(urls[i]),
                          )
                        : null,
                    child: SizedBox(
                      width: 90,
                      height: 70,
                      child: i < urls.length
                          ? CachedAppImage(
                              source: urls[i],
                              width: 90,
                              height: 70,
                              placeholder: const _PhotoBlank(),
                            )
                          : const _PhotoBlank(),
                    ),
                  ),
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

class _PhotoBlank extends StatelessWidget {
  const _PhotoBlank();

  @override
  Widget build(BuildContext context) => Center(
    child: SvgPicture.asset(
      CustomerAssets.camera,
      width: 20,
      height: 20,
      colorFilter: SharedIcons.tint(AppColors.mutedText),
    ),
  );
}
