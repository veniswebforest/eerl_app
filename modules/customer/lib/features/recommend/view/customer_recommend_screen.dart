import 'package:customer/core/widgets/customer_form_page.dart';
import 'package:customer/core/widgets/customer_submit_button.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/features/recommend/model/customer_recommendation.dart';
import 'package:customer/features/recommend/widgets/customer_area_picker.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/shared/widgets/app_mobile_number_field.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_choice_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';

/// CS-M03 Recommend a business: who they are, how to reach them and where.
/// "Send" stays grey until the name, the person, the mobile number and the
/// area are in.
class CustomerRecommendScreen extends StatefulWidget {
  const CustomerRecommendScreen({
    super.key,
    required this.areas,
    this.businessTypes = const [],
    required this.onSubmit,
    this.onSent,
  });

  final List<CustomerOption> areas;
  final List<CustomerOption> businessTypes;
  final Future<void> Function(CustomerRecommendation recommendation) onSubmit;

  /// Called once [onSubmit] has answered, with the business's name. Answer
  /// true to clear the form for another one.
  final Future<bool> Function(BuildContext context, String businessName)?
  onSent;

  @override
  State<CustomerRecommendScreen> createState() =>
      _CustomerRecommendScreenState();
}

class _CustomerRecommendScreenState extends State<CustomerRecommendScreen> {
  final _name = TextEditingController();
  final _person = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _note = TextEditingController();
  CustomerOption? _area;
  var _areaOpen = false;
  CustomerOption? _type;
  var _saving = false;

  List<TextEditingController> get _all => [
    _name,
    _person,
    _phone,
    _address,
    _note,
  ];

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

  String get _digits => _phone.text.replaceAll(RegExp(r'\D'), '');

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      // The contact person is optional, as the server takes it.
      _digits.length == 10 &&
      _area != null;

  void _clear() {
    for (final controller in _all) {
      controller.clear();
    }
    setState(() {
      _area = null;
      _areaOpen = false;
      _type = null;
    });
  }

  Future<void> _submit() async {
    final area = _area;
    if (!_valid || area == null || _saving) return;
    final name = _name.text.trim();
    String? optional(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    setState(() => _saving = true);
    try {
      await widget.onSubmit(
        CustomerRecommendation(
          businessName: name,
          contactName: _person.text.trim(),
          phone: _digits,
          areaId: area.id,
          address: optional(_address),
          categoryId: _type?.id,
          note: optional(_note),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (!mounted) return;
    final another = await widget.onSent?.call(context, name) ?? false;
    if (mounted && another) _clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    const gap = SizedBox(height: 24);
    const small = SizedBox(height: 8);
    return CustomerFormPage(
      title: l10n.recommendBusiness,
      subtitle: l10n.recommendSubtitle,
      scrollKey: const Key('customer-recommend-scroll'),
      button: CustomerSubmitButton(
        buttonKey: const Key('customer-recommend-submit'),
        label: l10n.send,
        enabled: _valid,
        saving: _saving,
        onPressed: _submit,
      ),
      children: [
        DashboardFieldLabel(l10n.businessName),
        small,
        DashboardTextField(
          key: const Key('customer-recommend-name'),
          controller: _name,
          hint: l10n.businessNameHint,
        ),
        gap,
        DashboardFieldLabel(l10n.contactPerson, required: false),
        small,
        DashboardTextField(
          key: const Key('customer-recommend-person'),
          controller: _person,
          hint: l10n.contactPersonHint,
        ),
        gap,
        DashboardFieldLabel(l10n.mobileNumber),
        small,
        AppMobileNumberField(
          controller: _phone,
          phoneFieldKey: const Key('customer-recommend-phone'),
          hintText: l10n.mobileNumberHint,
          height: 55,
          countryCodeWidth: 56,
          spacing: 6,
          textInputAction: TextInputAction.next,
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
        gap,
        DashboardFieldLabel(l10n.addressLabel, required: false),
        small,
        DashboardTextField(
          key: const Key('customer-recommend-address'),
          controller: _address,
          hint: l10n.addressHint,
          maxLength: 150,
        ),
        if (widget.businessTypes.isNotEmpty) ...[
          gap,
          DashboardFieldLabel(l10n.businessType, required: false),
          small,
          DashboardChoiceChips<CustomerOption?>(
            keyPrefix: 'customer-recommend-type',
            minHeight: 44,
            selected: _type,
            // A second tap takes the type off again: it is optional.
            onSelected: (type) =>
                setState(() => _type = type?.id == _type?.id ? null : type),
            choices: [
              for (final type in widget.businessTypes) (type, type.name),
            ],
          ),
        ],
        gap,
        DashboardFieldLabel(l10n.noteLabel, required: false),
        small,
        DashboardTextField(
          key: const Key('customer-recommend-note'),
          controller: _note,
          hint: l10n.recommendNoteHint,
          maxLength: 150,
        ),
      ],
    );
  }
}
