import 'package:customer/core/widgets/customer_form_page.dart';
import 'package:customer/core/widgets/customer_info_note.dart';
import 'package:customer/core/widgets/customer_submit_button.dart';
import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// CS-M04 Person at the pickup point: the name, the role, the mobile the
/// driver calls and the email. The change is a request; the current details
/// stay until it is confirmed.
class CustomerEditPersonScreen extends StatefulWidget {
  const CustomerEditPersonScreen({
    super.key,
    required this.pickupPointName,
    required this.point,
    this.checkedBy,
    required this.onSubmit,
    this.onSent,
  });

  final String pickupPointName;
  final CustomerPickupPoint point;

  /// The IEC Executive who checks it, named in the note.
  final String? checkedBy;
  final Future<void> Function(CustomerPersonChange change) onSubmit;
  final void Function(BuildContext context)? onSent;

  @override
  State<CustomerEditPersonScreen> createState() =>
      _CustomerEditPersonScreenState();
}

class _CustomerEditPersonScreenState extends State<CustomerEditPersonScreen> {
  late final _name = TextEditingController(text: widget.point.contactName);
  late final _role = TextEditingController(text: widget.point.contactRole);
  late final _phone = TextEditingController(
    text: _tenDigits(widget.point.contactPhone),
  );
  late final _email = TextEditingController(text: widget.point.contactEmail);
  var _saving = false;

  List<TextEditingController> get _all => [_name, _role, _phone, _email];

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

  /// The mobile number as its ten digits: the server keeps it with the
  /// country code ("+919876543265"), and the form wants exactly ten.
  static String _tenDigits(String? number) {
    final digits = (number ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 && digits.startsWith('91')) {
      return digits.substring(2);
    }
    if (digits.length == 11 && digits.startsWith('0')) {
      return digits.substring(1);
    }
    return digits;
  }

  String get _digits => _tenDigits(_phone.text);

  bool get _emailOk {
    final email = _email.text.trim();
    return email.isEmpty || RegExp(r'^\S+@\S+\.\S+$').hasMatch(email);
  }

  /// Something must differ from what is on record.
  bool get _changedSomething {
    final point = widget.point;
    String digits(String? s) => _tenDigits(s);
    return _name.text.trim() != (point.contactName ?? '').trim() ||
        _role.text.trim() != (point.contactRole ?? '').trim() ||
        _digits != digits(point.contactPhone) ||
        _email.text.trim() != (point.contactEmail ?? '').trim();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      _digits.length == 10 &&
      _emailOk &&
      _changedSomething;

  Future<void> _submit() async {
    if (!_valid || _saving) return;
    String? optional(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    setState(() => _saving = true);
    try {
      await widget.onSubmit(
        CustomerPersonChange(
          name: _name.text.trim(),
          role: optional(_role),
          phone: _digits,
          email: optional(_email),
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
    const gap = SizedBox(height: 24);
    const small = SizedBox(height: 8);
    return CustomerFormPage(
      title: l10n.personAtPoint,
      subtitle: widget.pickupPointName,
      scrollKey: const Key('customer-edit-person-scroll'),
      button: CustomerSubmitButton(
        buttonKey: const Key('customer-person-submit'),
        label: l10n.sendRequest,
        enabled: _valid,
        saving: _saving,
        onPressed: _submit,
      ),
      children: [
        DashboardFieldLabel(l10n.nameLabel),
        small,
        DashboardTextField(
          key: const Key('customer-person-name'),
          controller: _name,
          hint: l10n.contactPersonHint,
        ),
        gap,
        DashboardFieldLabel(l10n.roleOptional, required: false),
        small,
        DashboardTextField(
          key: const Key('customer-person-role'),
          controller: _role,
          hint: l10n.roleHint,
        ),
        gap,
        DashboardFieldLabel(l10n.mobileNumber),
        small,
        DashboardTextField(
          key: const Key('customer-person-phone'),
          controller: _phone,
          hint: l10n.mobileNumberHint,
          maxLength: 11,
          keyboardType: TextInputType.phone,
          formatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d ]'))],
        ),
        small,
        Text(
          l10n.driverCallsNote,
          style: AppTextStyles.mediumSH9_12.copyWith(
            height: 17 / 12,
            color: AppColors.neutral600,
          ),
        ),
        gap,
        DashboardFieldLabel(l10n.emailLabel, required: false),
        small,
        DashboardTextField(
          key: const Key('customer-person-email'),
          controller: _email,
          hint: l10n.emailHint,
          hasError: !_emailOk,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        CustomerInfoNote(
          text: checker.isEmpty
              ? l10n.personChangeInfoOffice
              : l10n.personChangeInfo(checker),
        ),
      ],
    );
  }
}
