import 'package:eerl_app/core/utils/phone_dialer.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_page_header.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_search_field.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_segment_chips.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_navigation.dart';
import 'package:iec_executive/features/source/data/iec_source_mock_data.dart';
import 'package:iec_executive/features/source/view/iec_source_detail_screen.dart';
import 'package:iec_executive/features/pickup_points/model/iec_pickup_point.dart';
import 'package:iec_executive/features/pickup_points/widgets/iec_pickup_point_card.dart';
import 'package:iec_executive/features/pickup_points/widgets/iec_pickup_points_empty.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:iec_executive/core/iec_layout.dart';

/// IEC-M03 My Pickup Points. Opens from Home › See my pickup points and the
/// side drawer; back returns there.
class IecPickupPointsScreen extends StatefulWidget {
  const IecPickupPointsScreen({super.key, required this.data, this.onOpen});

  final IecPickupPointsData data;

  /// Opens a pickup point on the phone's data. Left out on sample data,
  /// where the sample detail opens.
  final void Function(IecPickupPoint point)? onOpen;

  @override
  State<IecPickupPointsScreen> createState() => _IecPickupPointsScreenState();
}

class _IecPickupPointsScreenState extends State<IecPickupPointsScreen> {
  var _tab = 0;
  var _query = '';

  List<IecPickupPoint> get _shown {
    final all = _tab == 0
        ? widget.data.registeredByMe
        : widget.data.assignedToMe;
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return all;
    return [
      for (final point in all)
        if (point.name.toLowerCase().contains(query) ||
            point.area.toLowerCase().contains(query))
          point,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final data = widget.data;
    final padding = MediaQuery.paddingOf(context);
    final shown = _shown;
    final tabIsEmpty =
        (_tab == 0 ? data.registeredByMe : data.assignedToMe).isEmpty;

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardPageHeader(
          title: l10n.myPickupPoints,
          subtitle: l10n.pickupPointsSubtitle,
          largeSubtitle: true,
          onBack: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(height: 24),
        DashboardSearchField(
          key: const Key('iec-pickup-search'),
          icon: IecAssets.search,
          hint: l10n.searchByNameOrArea,
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 16),
        DashboardSegmentChips(
          labels: [
            l10n.registeredByMeTab(data.registeredByMeCount),
            l10n.assignedToMeTab(data.assignedToMeCount),
          ],
          selectedIndex: _tab,
          onSelected: (i) => setState(() => _tab = i),
        ),
      ],
    );

    return Scaffold(
      key: const Key('iec-pickup-points-screen'),
      backgroundColor: AppColors.backgroundColor,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: IecLayout.pageMaxWidth),
          // The header scrolls with the list.
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20, padding.top + 18, 20, 24),
                sliver: SliverToBoxAdapter(child: header),
              ),
              if (tabIsEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: IecPickupPointsEmpty(),
                )
              else if (shown.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      l10n.noSearchResults,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.mediumSH8_14.copyWith(
                        color: AppColors.neutral700,
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, padding.bottom + 20),
                  sliver: SliverList.separated(
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 24),
                    itemBuilder: (context, i) => IecPickupPointCard(
                      point: shown[i],
                      onTap: () {
                        final open = widget.onOpen;
                        if (open != null) {
                          open(shown[i]);
                          return;
                        }
                        pushIecScreen<void>(
                          context,
                          (_) => IecSourceDetailScreen(
                            source: IecSourceMockData.active(shown[i].name),
                          ),
                        );
                      },
                      onCall: (who) => PhoneDialer.call(context, who.phone),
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
