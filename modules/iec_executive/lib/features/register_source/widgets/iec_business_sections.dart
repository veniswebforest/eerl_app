import 'package:eerl_app/core/location/device_location_service.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_required_text.dart';
import 'package:eerl_app/core/utils/input_formatters.dart';
import 'package:eerl_app/shared/widgets/app_mobile_number_field.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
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
import 'package:pickup_supervisor/core/widgets/module_toast.dart';

/// The business: its name and type.
class IecBusinessSection extends StatelessWidget {
  const IecBusinessSection({super.key, required this.draft});

  final IecSourceDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    return IecFormSection(
      icon: Icons.storefront_outlined,
      title: l10n.businessLabel,
      help: draft.lead == null ? null : l10n.fromLeadHelp,
      complete: draft.businessComplete,
      children: [
        IecFieldPair(
          IecTextRow(
            id: 'business',
            label: l10n.businessNameLabel,
            controller: draft.business,
            hint: l10n.businessNameHint,
          ),
          draft.live
              ? IecDropdown<IecChoice>(
                  id: 'source-type',
                  label: l10n.typeLabel,
                  hint: l10n.select,
                  compact: true,
                  values: draft.options!.categories,
                  value: draft.category,
                  labelOf: (category) => category.name,
                  expanded: draft.open == 'type',
                  onToggle: () => draft.toggle('type'),
                  onSelected: (category) => draft.update(() {
                    draft.category = category;
                    draft.open = null;
                    // An event pickup point cannot be on call.
                    if (draft.isEvent &&
                        draft.pattern == IecPickupPattern.onCall) {
                      draft.pattern = null;
                    }
                  }),
                )
              : IecDropdown<IecLeadType>(
                  id: 'source-type',
                  label: l10n.typeLabel,
                  hint: l10n.select,
                  compact: true,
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
        ),
      ],
    );
  }
}

/// The person at the pickup point, who will log in to the source's app.
class IecPersonSection extends StatelessWidget {
  const IecPersonSection({super.key, required this.draft});

  final IecSourceDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    return IecFormSection(
      icon: Icons.person_outline_rounded,
      title: l10n.personSection,
      help: l10n.personSectionHelp,
      complete: draft.personComplete,
      children: [
        IecFieldPair(
          IecTextRow(
            id: 'contact',
            label: l10n.nameLabel,
            controller: draft.contact,
            hint: l10n.contactPersonHint,
          ),
          IecDropdown<IecContactRole>(
            id: 'source-role',
            label: l10n.roleOnlyLabel,
            required: false,
            hint: l10n.select,
            compact: true,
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
        ),
        IecFieldPair(
          IecField(
            label: l10n.mobileNumberLabel,
            compact: true,
            child: AppMobileNumberField(
              key: const Key('iec-source-mobile'),
              controller: draft.mobile,
              hintText: l10n.mobileHint,
              height: dashboardCompactFieldHeight,
              countryCodeWidth: 52,
              spacing: 6,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              countryCodeStyle: AppTextStyles.mediumSH8_14.copyWith(
                color: AppColors.neutral900,
              ),
            ),
          ),
          IecTextRow(
            id: 'email',
            label: l10n.emailLabel,
            required: false,
            controller: draft.email,
            hint: l10n.emailHint,
            maxLength: AppInputLimits.email,
            keyboardType: AppKeyboards.email,
            formatters: AppInputFormatters.email,
            error: draft.emailInvalid ? l10n.emailInvalid : null,
          ),
        ),
      ],
    );
  }
}

/// The pin, its area and the warehouse.
class IecLocationSection extends StatefulWidget {
  const IecLocationSection({super.key, required this.draft, this.locate});

  final IecSourceDraft draft;

  /// Reads the pin; the device's GPS when left out.
  final Future<({double lat, double lng})?> Function()? locate;

  @override
  State<IecLocationSection> createState() => _IecLocationSectionState();
}

class _IecLocationSectionState extends State<IecLocationSection> {
  var _locating = false;

  IecSourceDraft get draft => widget.draft;

  Future<void> _changeArea(BuildContext context) async {
    // Else the keyboard comes back when the sheet closes.
    FocusManager.instance.primaryFocus?.unfocus();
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
    return IecFormSection(
      icon: Icons.location_on_outlined,
      title: l10n.locationSection,
      help: l10n.locationHelp,
      required: true,
      complete: draft.locationComplete,
      children: [
        _pin(l10n),
        if (draft.area != null || draft.live) _area(context, l10n),
        IecDropdown<String>(
          id: 'source-warehouse',
          label: l10n.warehouseLabel,
          hint: l10n.select,
          compact: true,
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

  Future<void> _usePosition() async {
    if (!draft.live) {
      draft.update(() {
        draft.pinned = true;
        draft.area ??= IecVisitsMockData.pin.area;
      });
      return;
    }
    if (_locating) return;
    setState(() => _locating = true);
    ({double lat, double lng})? fix;
    try {
      fix = await (widget.locate ?? _gps)();
    } catch (_) {
      // Said below, as when the phone finds no position.
    }
    if (!mounted) return;
    setState(() => _locating = false);
    if (fix == null) {
      final l10n = IecLocalizations.of(context);
      ModuleToast.show(
        context,
        kind: ModuleToastKind.error,
        title: l10n.locationNotFound,
        message: l10n.locationNotFoundMessage,
      );
      return;
    }
    final (:lat, :lng) = fix;
    draft.update(() {
      draft.pinned = true;
      draft.lat = lat;
      draft.lng = lng;
    });
  }

  static Future<({double lat, double lng})?> _gps() async {
    final fix = await DeviceLocationService().bestAvailableCoordinates();
    return fix == null ? null : (lat: fix.latitude, lng: fix.longitude);
  }

  /// The pin, in one row: tap to set it to where the phone is, and tap again
  /// to move it.
  Widget _pin(IecLocalizations l10n) {
    final action = AppTextStyles.semiboldH9_14.copyWith(
      color: AppColors.primary600,
    );
    return Semantics(
      button: true,
      child: Material(
        color: draft.pinned ? AppColors.primary50 : AppColors.neutral50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: draft.pinned ? AppColors.primary500 : AppColors.cool400,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('iec-source-pin'),
          onTap: _usePosition,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                if (_locating)
                  const SizedBox.square(
                    dimension: 24,
                    child: Padding(
                      padding: EdgeInsets.all(2),
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primary500,
                      ),
                    ),
                  )
                else
                  SvgPicture.asset(IecAssets.pinTarget, width: 24, height: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: draft.pinned
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.pinSet(
                                (draft.lat ?? IecVisitsMockData.pin.lat)
                                    .toStringAsFixed(4),
                                (draft.lng ?? IecVisitsMockData.pin.lng)
                                    .toStringAsFixed(4),
                              ),
                              style: AppTextStyles.mediumSH9_12.copyWith(
                                color: AppColors.neutral600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(l10n.useCurrentLocation, style: action),
                          ],
                        )
                      : Text(l10n.useCurrentLocation, style: action),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _area(BuildContext context, IecLocalizations l10n) => Container(
    padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
    decoration: BoxDecoration(
      color: AppColors.cool100,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppRequiredText(
                l10n.areaFromPin,
                required: true,
                style: AppTextStyles.mediumSH9_12.copyWith(
                  color: AppColors.neutral600,
                ),
              ),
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
            style: AppTextStyles.semiboldH9_14.copyWith(
              color: AppColors.primary600,
            ),
          ),
        ),
      ],
    ),
  );
}
