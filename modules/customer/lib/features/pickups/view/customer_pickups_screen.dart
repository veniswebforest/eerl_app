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
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_flags_screens.dart'
    show PickupFlagsEmptyIllustration;
import 'package:pickup_supervisor/core/widgets/module_empty_state.dart'
    show TruckEmptyIllustration;

/// CS-M05 My pickups: Upcoming (soonest first) and Past (newest first), each
/// grouped by week. A card opens the pickup.
class CustomerPickupsScreen extends StatefulWidget {
  const CustomerPickupsScreen({
    super.key,
    required this.pickups,
    required this.today,
    required this.onOpen,
    this.showPast = false,
  });

  final List<CustomerPickupRecord> pickups;
  final DateTime today;
  final ValueChanged<CustomerPickupRecord> onOpen;

  /// Opens on the Past tab.
  final bool showPast;

  @override
  State<CustomerPickupsScreen> createState() => _CustomerPickupsScreenState();
}

class _CustomerPickupsScreenState extends State<CustomerPickupsScreen> {
  late var _past = widget.showPast;

  DateTime get _today => DateUtils.dateOnly(widget.today);

  bool _isPast(CustomerPickupRecord p) =>
      !p.state.isUpcoming || p.date.isBefore(_today);

  /// The Monday of [day]'s week.
  DateTime _monday(DateTime day) =>
      DateTime(day.year, day.month, day.day - (day.weekday - 1));

  String _group(CustomerLocalizations l10n, DateTime day) {
    final weeks = _monday(day).difference(_monday(_today)).inDays ~/ 7;
    return switch (weeks) {
      0 => l10n.groupThisWeek,
      1 => l10n.groupNextWeek,
      -1 => l10n.groupLastWeek,
      > 1 => l10n.groupLater,
      _ => l10n.groupEarlier,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final shown = widget.pickups.where((p) => _isPast(p) == _past).toList()
      ..sort(
        (a, b) => _past ? b.date.compareTo(a.date) : a.date.compareTo(b.date),
      );
    final rows = <Widget>[];
    String? group;
    for (final pickup in shown) {
      final name = _group(l10n, pickup.date);
      if (name != group) {
        group = name;
        rows.add(
          Padding(
            padding: EdgeInsets.only(top: rows.isEmpty ? 0 : 4, bottom: 16),
            child: Text(
              name,
              style: AppTextStyles.mediumSH8_14.copyWith(
                color: AppColors.neutral950,
              ),
            ),
          ),
        );
      }
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _PickupCard(
            pickup: pickup,
            today: _today,
            past: _past,
            onTap: () => widget.onOpen(pickup),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: CustomerLayout.pageMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Row(
                    children: [
                      AppSquareBackButton(
                        key: const Key('customer-pickups-back'),
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          l10n.myPickups,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.semiboldH6_20.copyWith(
                            color: AppColors.neutral950,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  child: _Tabs(
                    past: _past,
                    onChanged: (past) => setState(() => _past = past),
                  ),
                ),
                Expanded(
                  child: shown.isEmpty
                      ? _Empty(past: _past, today: _today)
                      : ListView(
                          key: Key(
                            _past
                                ? 'customer-pickups-past'
                                : 'customer-pickups-upcoming',
                          ),
                          padding: EdgeInsets.fromLTRB(
                            20,
                            0,
                            20,
                            MediaQuery.paddingOf(context).bottom + 16,
                          ),
                          children: rows,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Upcoming | Past: one white bar, the picked half green.
class _Tabs extends StatelessWidget {
  const _Tabs({required this.past, required this.onChanged});

  final bool past;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    Widget tab(String key, String label, bool value) {
      final selected = past == value;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: Material(
            color: selected ? AppColors.primary500 : AppColors.neutral50,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: Key(key),
              onTap: () => onChanged(value),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      (selected
                              ? AppTextStyles.boldH8_14
                              : AppTextStyles.mediumSH8_14)
                          .copyWith(
                            color: selected
                                ? AppColors.neutral50
                                : AppColors.neutral900,
                          ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(12),
        boxShadow: dashboardCardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            tab('customer-pickups-tab-upcoming', l10n.tabUpcoming, false),
            const SizedBox(width: 7),
            tab('customer-pickups-tab-past', l10n.tabPast, true),
          ],
        ),
      ),
    );
  }
}

class _PickupCard extends StatelessWidget {
  const _PickupCard({
    required this.pickup,
    required this.today,
    required this.past,
    required this.onTap,
  });

  final CustomerPickupRecord pickup;
  final DateTime today;
  final bool past;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final date = CustomerFormat.day(context, pickup.date);
    final days = pickup.date.difference(today).inDays;
    final day = switch (days) {
      0 => l10n.dayToday(date),
      1 => l10n.dayTomorrow(date),
      _ => date,
    };
    // A scheduled pickup whose day passed with nothing recorded.
    final state = past && pickup.state.isUpcoming
        ? CustomerPickupState.notCollected
        : pickup.state;
    final window =
        CustomerFormat.window(context, pickup.windowStart, pickup.windowEnd) ??
        l10n.anyTime;
    final collectedAt = pickup.collectedAt;
    final lines = <Widget>[
      if (state == CustomerPickupState.collected) ...[
        CustomerIconLine(
          icon: SharedIcons.scale,
          text: CustomerFormat.kg(context, pickup.totalKg),
          sub: pickup.items
              .map(
                (item) =>
                    '${item.name} '
                    '${NumberFormat('0.0', locale).format(item.kg)}',
              )
              .join(' · '),
        ),
        if (collectedAt != null)
          CustomerIconLine(
            icon: CustomerAssets.clock,
            text: l10n.collectedAtTime(
              CustomerFormat.clock(
                context,
                TimeOfDay.fromDateTime(collectedAt),
              ),
            ),
          ),
      ] else if (state == CustomerPickupState.skipped &&
          pickup.skipReason != null)
        CustomerIconLine(
          icon: CustomerAssets.clock,
          text: l10n.skippedBecause(pickup.skipReason!.toLowerCase()),
        )
      else ...[
        if (pickup.expectedKg != null)
          CustomerIconLine(
            icon: SharedIcons.scale,
            text: l10n.aboutKg(
              CustomerFormat.kgShort(context, pickup.expectedKg!),
            ),
          ),
        CustomerIconLine(icon: CustomerAssets.clock, text: window),
      ],
    ];
    final asks = pickup.asks;
    return DashboardCard(
      key: Key('customer-pickup-${pickup.id}'),
      radius: 14,
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      accent: CustomerPickupStatusPill.accent(state),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  pickup.isExtra ? l10n.pickupExtra(day) : day,
                  style: AppTextStyles.semiboldH9_14.copyWith(
                    color: AppColors.cool950,
                  ),
                ),
              ),
              SvgPicture.asset(CustomerAssets.chevron, width: 18, height: 18),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cool100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                for (final line in lines) ...[
                  if (line != lines.first) const SizedBox(height: 8),
                  line,
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          // The status on the left, the request about it on the right; the
          // second drops under the first on a narrow phone.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 8,
              children: [
                CustomerPickupStatusPill(state: state),
                if (asks.isNotEmpty)
                  CustomerPickupAskPill(ask: asks.first, short: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.past, required this.today});

  final bool past;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (past)
              // The Pickup Supervisor module's truck drawing (one copy).
              const TruckEmptyIllustration()
            else
              // The little calendar on the drawing names this month.
              PickupFlagsEmptyIllustration(
                month: DateFormat(
                  'MMMM',
                  Localizations.localeOf(context).toString(),
                ).format(today).toLowerCase(),
              ),
            const SizedBox(height: 32),
            Text(
              past ? l10n.noPastTitle : l10n.noUpcomingTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.boldH5_24.copyWith(
                color: AppColors.neutral950,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              past ? l10n.noPastBody : l10n.noUpcomingBody,
              textAlign: TextAlign.center,
              style: AppTextStyles.mediumSH8_14.copyWith(
                color: AppColors.neutral700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
