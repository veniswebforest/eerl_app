import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_required_text.dart';
import 'package:eerl_app/shared/widgets/app_mobile_number_field.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/visits/data/iec_visits_mock_data.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/model/iec_visit_draft.dart';
import 'package:iec_executive/features/visits/widgets/iec_dashed_box.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_labels.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';

/// Step 1: who the business is and where.
class IecVisitDetailsStep extends StatefulWidget {
  const IecVisitDetailsStep({
    super.key,
    required this.draft,
    required this.data,
    required this.showErrors,
    required this.locate,
  });

  /// Reads the pin from GPS; used with server data.
  final Future<({double lat, double lng})?> Function() locate;
  final IecVisitDraft draft;
  final IecVisitsData data;
  final bool showErrors;

  @override
  State<IecVisitDetailsStep> createState() => _IecVisitDetailsStepState();
}

class _IecVisitDetailsStepState extends State<IecVisitDetailsStep> {
  /// The one open dropdown.
  String? _open;

  void _toggle(String id) => setState(() => _open = _open == id ? null : id);

  var _locating = false;

  Future<void> _setPin() async {
    final draft = widget.draft;
    if (!widget.data.live) {
      setState(() {
        draft.pinned = true;
        draft.area ??= IecVisitsMockData.pin.area;
      });
      return;
    }
    if (_locating) return;
    setState(() => _locating = true);
    ({double lat, double lng})? fix;
    try {
      fix = await widget.locate();
    } catch (_) {
      // Said below, as when the phone finds no position.
    }
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (fix != null) {
        draft.pinned = true;
        draft.lat = fix.lat;
        draft.lng = fix.lng;
      }
    });
    if (fix == null) {
      final l10n = IecLocalizations.of(context);
      ModuleToast.show(
        context,
        kind: ModuleToastKind.error,
        title: l10n.locationNotFound,
        message: l10n.locationNotFoundMessage,
      );
    }
  }

  Future<void> _changeArea() async {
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
            for (final area in widget.data.areas)
              ListTile(
                title: Text(
                  area,
                  style: AppTextStyles.mediumSH8_14.copyWith(
                    color: AppColors.neutral950,
                  ),
                ),
                selected: area == widget.draft.area,
                onTap: () => Navigator.of(sheet).pop(area),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) setState(() => widget.draft.area = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final draft = widget.draft;
    String? missing(bool isMissing) =>
        widget.showErrors && isMissing ? l10n.fieldRequired : null;
    const gap = SizedBox(height: 24);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The page title ("Log a visit") is in the header above the steps.
        Text(
          l10n.logVisitStepSubtitle,
          style: AppTextStyles.mediumSH8_14.copyWith(
            color: AppColors.neutral600,
          ),
        ),
        gap,
        ListenableBuilder(
          listenable: draft.business,
          builder: (_, _) {
            final error = missing(draft.business.text.trim().isEmpty);
            return IecField(
              label: l10n.businessNameLabel,
              error: error,
              child: DashboardTextField(
                key: const Key('iec-visit-business'),
                controller: draft.business,
                hint: l10n.businessNameHint,
                hasError: error != null,
              ),
            );
          },
        ),
        gap,
        if (widget.data.live)
          IecDropdown<IecChoice>(
            id: 'visit-type',
            label: l10n.typeLabel,
            hint: l10n.select,
            values: widget.data.categories,
            value: draft.category,
            labelOf: (category) => category.name,
            expanded: _open == 'type',
            onToggle: () => _toggle('type'),
            onSelected: (category) => setState(() {
              draft.category = category;
              _open = null;
            }),
            error: missing(draft.category == null),
          )
        else
          IecDropdown<IecLeadType>(
            id: 'visit-type',
            label: l10n.typeLabel,
            hint: l10n.select,
            values: IecLeadType.values,
            value: draft.type,
            labelOf: (type) => iecLeadTypeLabel(l10n, type),
            expanded: _open == 'type',
            onToggle: () => _toggle('type'),
            onSelected: (type) => setState(() {
              draft.type = type;
              _open = null;
            }),
            error: missing(draft.type == null),
          ),
        gap,
        ListenableBuilder(
          listenable: draft.contact,
          builder: (_, _) {
            final error = missing(draft.contact.text.trim().isEmpty);
            return IecField(
              label: l10n.contactPersonLabel,
              error: error,
              child: DashboardTextField(
                key: const Key('iec-visit-contact'),
                controller: draft.contact,
                hint: l10n.contactPersonHint,
                hasError: error != null,
              ),
            );
          },
        ),
        // A lead has no role column on the server.
        if (!widget.data.live) ...[
          gap,
          IecDropdown<IecContactRole>(
            id: 'visit-role',
            label: l10n.roleLabel,
            required: false,
            hint: l10n.select,
            values: IecContactRole.values,
            value: draft.role,
            labelOf: (role) => iecRoleLabel(l10n, role),
            expanded: _open == 'role',
            onToggle: () => _toggle('role'),
            onSelected: (role) => setState(() {
              draft.role = role;
              _open = null;
            }),
          ),
        ],
        gap,
        ListenableBuilder(
          listenable: draft.mobile,
          builder: (_, _) {
            final digits = draft.mobileDigits;
            final error = widget.showErrors && digits.length != 10
                ? l10n.mobileInvalid
                : null;
            final owner = widget.data.knownMobiles[digits];
            return IecField(
              label: l10n.mobileLabel,
              error: error,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppMobileNumberField(
                    key: const Key('iec-visit-mobile'),
                    controller: draft.mobile,
                    hintText: l10n.mobileHint,
                    hasError: error != null,
                    height: 55,
                    countryCodeWidth: 55,
                    spacing: 6,
                    countryCodeStyle: AppTextStyles.mediumSH8_14.copyWith(
                      color: AppColors.neutral900,
                    ),
                  ),
                  if (owner != null) _Warning(l10n.mobileAlreadyWith(owner)),
                ],
              ),
            );
          },
        ),
        gap,
        ListenableBuilder(
          listenable: draft.address,
          builder: (_, _) {
            final error = missing(draft.address.text.trim().isEmpty);
            return IecField(
              label: l10n.addressLabel,
              error: error,
              child: DashboardTextArea(
                key: const Key('iec-visit-address'),
                controller: draft.address,
                hint: l10n.addressHint,
                height: 104,
                maxLength: 150,
                footnote: l10n.maxCharacters(150),
                hasError: error != null,
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        _PinButton(
          busy: _locating,
          required: !draft.pinned,
          label: draft.pinned
              ? l10n.pinSet(
                  (draft.lat ?? IecVisitsMockData.pin.lat).toStringAsFixed(4),
                  (draft.lng ?? IecVisitsMockData.pin.lng).toStringAsFixed(4),
                )
              : l10n.useCurrentLocation,
          onTap: _setPin,
        ),
        if (missing(!draft.pinned) != null) IecFieldError(l10n.pinRequired),
        // With server data the area is picked: no geocoder fills it in yet.
        if (draft.area != null || widget.data.live) ...[
          const SizedBox(height: 16),
          _AreaRow(area: draft.area ?? l10n.select, onChange: _changeArea),
        ],
        if (draft.pinned && missing(draft.area == null) != null)
          IecFieldError(l10n.fieldRequired),
      ],
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.warnBackground,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.warnBorder),
    ),
    child: Row(
      children: [
        SvgPicture.asset(IecAssets.info, width: 20, height: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.warnText,
            ),
          ),
        ),
      ],
    ),
  );
}

class _PinButton extends StatelessWidget {
  const _PinButton({
    required this.busy,
    required this.label,
    required this.required,
    required this.onTap,
  });

  /// The phone is finding its position.
  final bool busy;
  final String label;

  /// A red "*" until the pin is set.
  final bool required;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IecDashedBox(
    key: const Key('iec-visit-pin'),
    minHeight: 55,
    onTap: onTap,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy)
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
        const SizedBox(width: 10),
        Flexible(
          child: AppRequiredText(
            label,
            required: required,
            textAlign: TextAlign.center,
            style: AppTextStyles.mediumSH8_14.copyWith(
              color: AppColors.primary500,
            ),
          ),
        ),
      ],
    ),
  );
}

class _AreaRow extends StatelessWidget {
  const _AreaRow({required this.area, required this.onChange});

  final String area;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    return Container(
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
                AppRequiredText(
                  l10n.areaFromPin,
                  required: true,
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  area,
                  style: AppTextStyles.semiboldH9_14.copyWith(
                    color: AppColors.neutral950,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            key: const Key('iec-visit-change-area'),
            onPressed: onChange,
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
    );
  }
}
