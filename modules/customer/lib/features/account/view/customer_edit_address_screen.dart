import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/widgets/customer_form_page.dart';
import 'package:customer/core/widgets/customer_info_note.dart';
import 'package:customer/core/widgets/customer_submit_button.dart';
import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/features/account/widgets/customer_pin_map.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/features/recommend/widgets/customer_area_picker.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/location/device_location_service.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Where the phone is now; null when the location is off or not allowed.
typedef CustomerLocate = Future<(double lat, double lng)?> Function();

/// The server keeps one address line: its first part fills Building and the
/// rest Street, so the customer corrects it instead of typing it all again.
(String, String) customerAddressParts(String? address) {
  final text = (address ?? '').trim();
  final cut = text.indexOf(',');
  return cut < 0
      ? (text, '')
      : (text.substring(0, cut).trim(), text.substring(cut + 1).trim());
}

/// CS-M04 Address and location: the pin on the gate, then the building, the
/// street, the area and the PIN code. The change is a request; the current
/// address stays until it is confirmed.
class CustomerEditAddressScreen extends StatefulWidget {
  const CustomerEditAddressScreen({
    super.key,
    required this.pickupPointName,
    required this.point,
    required this.areas,
    this.areaName,
    this.checkedBy,
    required this.onSubmit,
    this.onSent,
    this.locate,
  });

  final String pickupPointName;
  final CustomerPickupPoint point;
  final List<CustomerOption> areas;

  /// The area the pickup point is in now.
  final String? areaName;

  /// The IEC Executive who checks it, named in the note.
  final String? checkedBy;
  final Future<void> Function(CustomerAddressChange change) onSubmit;
  final void Function(BuildContext context)? onSent;

  /// The phone's location, for "Use my current location"; the device's GPS
  /// when left out.
  final CustomerLocate? locate;

  /// Surat's centre: where the map opens for a pickup point with no pin yet.
  static const _fallback = (21.1702, 72.8311);

  @override
  State<CustomerEditAddressScreen> createState() =>
      _CustomerEditAddressScreenState();
}

class _CustomerEditAddressScreenState extends State<CustomerEditAddressScreen> {
  final _map = CustomerPinMapController();

  late final _addressParts = customerAddressParts(widget.point.address);

  late final _building = TextEditingController(
    text: widget.point.building ?? _addressParts.$1,
  );
  late final _street = TextEditingController(
    text: widget.point.street ?? _addressParts.$2,
  );
  late final _pinCode = TextEditingController(text: _startPin);
  late final CustomerOption? _startArea = widget.areas
      .where((a) => a.name == widget.areaName)
      .firstOrNull;
  late CustomerOption? _area = _startArea;
  late final double _startLat =
      widget.point.lat ?? CustomerEditAddressScreen._fallback.$1;
  late final double _startLng =
      widget.point.lng ?? CustomerEditAddressScreen._fallback.$2;
  late double _lat = _startLat;
  late double _lng = _startLng;
  var _areaOpen = false;
  var _locating = false;
  var _saving = false;

  /// The PIN code on record, or the six digits that end the address.
  String get _startPin =>
      widget.point.pinCode ??
      RegExp(
        r'\b\d{6}\b',
      ).allMatches(widget.point.address ?? '').lastOrNull?.group(0) ??
      '';

  List<TextEditingController> get _all => [_building, _street, _pinCode];

  @override
  void initState() {
    super.initState();
    for (final controller in _all) {
      controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    for (final controller in _all) {
      controller.dispose();
    }
    super.dispose();
  }

  void _changed() => setState(() {});

  /// The pin moved by more than a few metres.
  bool get _pinMoved =>
      (_lat - _startLat).abs() > .00005 || (_lng - _startLng).abs() > .00005;

  bool get _changedSomething =>
      _pinMoved ||
      widget.point.lat == null ||
      _building.text.trim() !=
          (widget.point.building ?? _addressParts.$1).trim() ||
      _street.text.trim() != (widget.point.street ?? _addressParts.$2).trim() ||
      _pinCode.text.trim() != _startPin ||
      _area?.id != _startArea?.id;

  bool get _valid =>
      _building.text.trim().isNotEmpty &&
      _street.text.trim().isNotEmpty &&
      _area != null &&
      _pinCode.text.trim().length == 6 &&
      _changedSomething;

  Future<void> _useMyLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final locate =
          widget.locate ??
          () async {
            final fix = await DeviceLocationService.instance
                .bestAvailableCoordinates(requestPermission: true);
            return fix == null ? null : (fix.latitude, fix.longitude);
          };
      final fix = await locate();
      if (!mounted) return;
      if (fix == null) {
        final l10n = CustomerLocalizations.of(context);
        AppSnackbar.error(
          context,
          title: l10n.locationUnavailableTitle,
          message: l10n.locationUnavailable,
        );
        return;
      }
      await _map.moveTo(fix.$1, fix.$2);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _submit() async {
    final area = _area;
    if (!_valid || area == null || _saving) return;
    setState(() => _saving = true);
    try {
      await widget.onSubmit(
        CustomerAddressChange(
          building: _building.text.trim(),
          street: _street.text.trim(),
          areaId: area.id,
          areaName: area.name,
          pinCode: _pinCode.text.trim(),
          lat: _lat,
          lng: _lng,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (mounted) widget.onSent?.call(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final checker = widget.checkedBy?.trim() ?? '';
    const gap = SizedBox(height: 16);
    const small = SizedBox(height: 6);
    return CustomerFormPage(
      title: l10n.addressAndLocation,
      subtitle: widget.pickupPointName,
      scrollKey: const Key('customer-edit-address-scroll'),
      button: CustomerSubmitButton(
        buttonKey: const Key('customer-address-submit'),
        label: l10n.sendRequest,
        enabled: _valid,
        saving: _saving,
        onPressed: _submit,
      ),
      children: [
        DashboardCard(
          radius: 12,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomerPinMap(
                key: const Key('customer-address-map'),
                controller: _map,
                lat: _startLat,
                lng: _startLng,
                onChanged: (lat, lng) => setState(() {
                  _lat = lat;
                  _lng = lng;
                }),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.dragPinNote,
                style: AppTextStyles.mediumSH9_12.copyWith(
                  color: AppColors.neutral600,
                ),
              ),
              const SizedBox(height: 10),
              Material(
                color: AppColors.neutral50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: AppColors.primary500),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const Key('customer-use-my-location'),
                  onTap: _locating ? null : _useMyLocation,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_locating)
                          const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary500,
                            ),
                          )
                        else
                          SvgPicture.asset(
                            CustomerAssets.locate,
                            width: 20,
                            height: 20,
                          ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l10n.useMyLocation,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.boldH8_14.copyWith(
                              color: AppColors.primary500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        gap,
        DashboardFieldLabel(l10n.buildingLabel),
        small,
        DashboardTextField(
          key: const Key('customer-address-building'),
          controller: _building,
          hint: l10n.buildingHint,
          maxLength: 100,
        ),
        gap,
        DashboardFieldLabel(l10n.streetLabel),
        small,
        DashboardTextField(
          key: const Key('customer-address-street'),
          controller: _street,
          hint: l10n.streetHint,
          maxLength: 100,
        ),
        gap,
        CustomerAreaPicker(
          areas: widget.areas,
          selected: _area,
          open: _areaOpen,
          onToggle: () => setState(() => _areaOpen = !_areaOpen),
          onSelected: (area) => setState(() {
            _area = area;
            _areaOpen = false;
          }),
        ),
        small,
        Text(
          l10n.newAreaNote,
          style: AppTextStyles.mediumSH9_12.copyWith(
            color: AppColors.neutral600,
          ),
        ),
        gap,
        DashboardFieldLabel(l10n.pinCodeLabel),
        small,
        DashboardTextField(
          key: const Key('customer-address-pin-code'),
          controller: _pinCode,
          hint: l10n.pinCodeHint,
          maxLength: 6,
          keyboardType: TextInputType.number,
          formatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        gap,
        CustomerInfoNote(
          text: checker.isEmpty
              ? l10n.addressChangeInfoOffice
              : l10n.addressChangeInfo(checker),
        ),
      ],
    );
  }
}
