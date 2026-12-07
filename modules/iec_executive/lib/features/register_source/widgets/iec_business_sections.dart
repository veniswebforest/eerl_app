import 'package:eerl_app/core/location/device_location_service.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/utils/input_formatters.dart';
import 'package:eerl_app/shared/widgets/app_mobile_number_field.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/register_source/widgets/iec_register_parts.dart';
import 'package:iec_executive/features/visits/data/iec_visits_mock_data.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_labels.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

const _gap = SizedBox(height: 16);

/// Business and the person at the pickup point.
class IecBusinessSection extends StatelessWidget {
  const IecBusinessSection({super.key, required this.draft});

  final IecSourceDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IecSectionHeading(
          l10n.businessLabel,
          help: draft.lead == null ? null : l10n.fromLeadHelp,
        ),
        _gap,
        IecTextRow(
          id: 'business',
          label: l10n.businessNameLabel,
          controller: draft.business,
          hint: l10n.businessNameHint,
        ),
        _gap,
        if (draft.live)
          IecDropdown<IecChoice>(
            id: 'source-type',
            label: l10n.typeLabel,
            hint: l10n.select,
            values: draft.options!.categories,
            value: draft.category,
            labelOf: (category) => category.name,
            expanded: draft.open == 'type',
            onToggle: () => draft.toggle('type'),
            onSelected: (category) => draft.update(() {
              draft.category = category;
              draft.open = null;
            }),
          )
        else
          IecDropdown<IecLeadType>(
            id: 'source-type',
            label: l10n.typeLabel,
            hint: l10n.select,
            values: IecLeadType.values,
            value: draft.type,
            labelOf: (type) => iecLeadTypeLabel(l10n, type),
            expanded: draft.open == 'type',
            onToggle: () => draft.toggle('type'),
            onSelected: (type) => draft.update(() {
              draft.type = type;
              draft.open = null;
            }),
          ),
        const SizedBox(height: 24),
        IecSectionHeading(l10n.personSection, help: l10n.personSectionHelp),
        _gap,
        IecTextRow(
          id: 'contact',
          label: l10n.nameLabel,
          controller: draft.contact,
          hint: l10n.contactPersonHint,
        ),
        _gap,
        IecDropdown<IecContactRole>(
          id: 'source-role',
          label: l10n.roleOnlyLabel,
          required: false,
          hint: l10n.select,
          values: IecContactRole.values,
          value: draft.role,
          labelOf: (role) => iecRoleLabel(l10n, role),
          expanded: draft.open == 'role',
          onToggle: () => draft.toggle('role'),
          onSelected: (role) => draft.update(() {
            draft.role = role;
            draft.open = null;
          }),
        ),
        _gap,
        IecField(
          label: l10n.mobileNumberLabel,
          child: AppMobileNumberField(
            key: const Key('iec-source-mobile'),
            controller: draft.mobile,
            hintText: l10n.mobileHint,
            height: 55,
            countryCodeWidth: 55,
            spacing: 6,
            countryCodeStyle: AppTextStyles.mediumSH8_14.copyWith(
              color: AppColors.neutral900,
            ),
          ),
        ),
        _gap,
        IecTextRow(
          id: 'email',
          label: l10n.emailLabel,
          required: false,
          controller: draft.email,
          hint: l10n.emailHint,
          keyboardType: AppKeyboards.email,
          formatters: AppInputFormatters.email,
        ),
      ],
    );
  }
}

/// The pin, its area and the warehouse.
class IecLocationSection extends StatelessWidget {
  const IecLocationSection({super.key, required this.draft});

  final IecSourceDraft draft;

  Future<void> _changeArea(BuildContext context) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.neutral50,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final area
                in draft.live
                    ? [for (final a in draft.options!.areas) a.name]
                    : IecVisitsMockData.visits.areas)
              ListTile(
                title: Text(area),
                selected: area == draft.area,
                onTap: () => Navigator.of(sheet).pop(area),
              ),
          ],
        ),
      ),
    );
    if (picked != null) draft.update(() => draft.area = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final small = AppTextStyles.mediumSH9_12.copyWith(
      color: AppColors.mutedText,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IecSectionHeading(l10n.locationSection, help: l10n.locationHelp),
        _gap,
        _SketchMap(label: draft.business.text.trim(), pinned: draft.pinned),
        if (draft.pinned) ...[
          const SizedBox(height: 12),
          Text(
            l10n.pinAt(
              (draft.lat ?? IecVisitsMockData.pin.lat).toStringAsFixed(4),
              (draft.lng ?? IecVisitsMockData.pin.lng).toStringAsFixed(4),
            ),
            style: small,
          ),
        ],
        const SizedBox(height: 12),
        DashboardButton(
          key: const Key('iec-source-pin'),
          label: l10n.useCurrentLocation,
          icon: IecAssets.pinTarget,
          variant: DashboardButtonVariant.outlined,
          height: 40,
          radius: 10,
          textStyle: AppTextStyles.boldH7_16.copyWith(fontSize: 14),
          onPressed: () async {
            if (!draft.live) {
              draft.update(() {
                draft.pinned = true;
                draft.area ??= IecVisitsMockData.pin.area;
              });
              return;
            }
            final fix = await DeviceLocationService()
                .bestAvailableCoordinates();
            if (fix == null) return;
            draft.update(() {
              draft.pinned = true;
              draft.lat = fix.latitude;
              draft.lng = fix.longitude;
            });
          },
        ),
        if (draft.area != null || draft.live) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.areaFromPin, style: small),
                      Text(
                        draft.area ?? l10n.select,
                        style: AppTextStyles.semiboldH9_14.copyWith(
                          color: AppColors.neutral950,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => _changeArea(context),
                  child: Text(
                    l10n.change,
                    style: AppTextStyles.boldH7_16.copyWith(
                      fontSize: 14,
                      color: AppColors.primary500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        _gap,
        IecDropdown<String>(
          id: 'source-warehouse',
          label: l10n.warehouseLabel,
          hint: l10n.select,
          values: draft.warehouseNames,
          value: draft.warehouse,
          labelOf: (name) => name,
          expanded: draft.open == 'warehouse',
          onToggle: () => draft.toggle('warehouse'),
          onSelected: (name) => draft.update(() {
            draft.warehouse = name;
            draft.open = null;
          }),
        ),
      ],
    );
  }
}

/// A drawn placeholder for the map: roads, the business and its pin.
class _SketchMap extends StatelessWidget {
  const _SketchMap({required this.label, required this.pinned});

  final String label;
  final bool pinned;

  @override
  Widget build(BuildContext context) {
    Widget road({double? top, double? bottom, double? right, bool v = false}) =>
        Positioned(
          top: v ? 0 : top,
          bottom: v ? 0 : bottom,
          left: v ? null : 0,
          right: v ? right : 0,
          width: v ? 12 : null,
          height: v ? null : 12,
          child: const ColoredBox(color: AppColors.neutral50),
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 150,
        child: ColoredBox(
          color: AppColors.mapLand,
          child: Stack(
            children: [
              road(top: 46),
              road(bottom: 8),
              road(right: 101, v: true),
              Positioned(
                left: 20,
                top: 72,
                width: 130,
                height: 50,
                child: Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.mapBuilding,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mediumSH9_12.copyWith(
                      fontSize: 10,
                      color: AppColors.mapBuildingText,
                    ),
                  ),
                ),
              ),
              if (pinned)
                Positioned(
                  left: 150,
                  top: 108,
                  child: SvgPicture.asset(
                    IecAssets.visitLocation,
                    width: 26,
                    height: 26,
                    colorFilter: const ColorFilter.mode(
                      AppColors.red600,
                      BlendMode.srcIn,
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
