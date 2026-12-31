import 'package:flutter/widgets.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// Whose a labourer's alternative number is (outbound doc, 23 Dec 2026). The
/// list is fixed in the app; the code is what is sent.
const altPhoneRelations = [
  'WIFE',
  'HUSBAND',
  'SON',
  'DAUGHTER',
  'FATHER',
  'MOTHER',
  'BROTHER',
  'SISTER',
  'RELATIVE',
  'FRIEND',
  'OTHER',
];

/// The code in words; one the app does not know shows as it is.
String altPhoneRelationLabel(DriverLocalizations l10n, String code) =>
    switch (code) {
      'WIFE' => l10n.dlRelWife,
      'HUSBAND' => l10n.dlRelHusband,
      'SON' => l10n.dlRelSon,
      'DAUGHTER' => l10n.dlRelDaughter,
      'FATHER' => l10n.dlRelFather,
      'MOTHER' => l10n.dlRelMother,
      'BROTHER' => l10n.dlRelBrother,
      'SISTER' => l10n.dlRelSister,
      'RELATIVE' => l10n.dlRelRelative,
      'FRIEND' => l10n.dlRelFriend,
      'OTHER' => l10n.dlRelOther,
      _ => code,
    };

/// "98765 00011 · Son"; null when there is no second number.
String? altPhoneLine(DriverLocalizations l10n, String? phone, String? code) {
  final number = phone?.trim() ?? '';
  if (number.isEmpty) return null;
  return [
    number,
    if (code != null && code.trim().isNotEmpty)
      altPhoneRelationLabel(l10n, code.trim()),
  ].join(' · ');
}

/// The two fields while they are being filled: the number, and whose it is.
/// Emptying the number clears whose it is.
class AltPhoneDraft extends ChangeNotifier {
  AltPhoneDraft({String? phone, String? relation})
    : number = TextEditingController(text: phone ?? '') {
    _relation = relation;
    number.addListener(_changed);
  }

  final TextEditingController number;
  String? _relation;

  String? get relation => _relation;
  set relation(String? code) {
    _relation = code;
    notifyListeners();
  }

  String get phone => number.text.trim();
  bool get isEmpty => phone.isEmpty;

  void _changed() {
    if (isEmpty) _relation = null;
    notifyListeners();
  }

  static String _digits(String text) => text.replaceAll(RegExp(r'\D'), '');

  static String _last10(String text) {
    final digits = _digits(text);
    return digits.length <= 10 ? digits : digits.substring(digits.length - 10);
  }

  /// 10 to 15 digits, an optional leading +, spaces allowed; not the
  /// labourer's [own] number (the last 10 digits of each).
  String? numberError(DriverLocalizations l10n, {required String own}) {
    if (isEmpty) return null;
    if (!RegExp(r'^\+?\d{10,15}$').hasMatch(phone.replaceAll(' ', ''))) {
      return l10n.dlAltInvalid;
    }
    return _digits(own).isNotEmpty && _last10(own) == _last10(phone)
        ? l10n.dlAltSameAsMobile
        : null;
  }

  String? relationError(DriverLocalizations l10n) =>
      isEmpty || _relation != null ? null : l10n.dlAltRelationNeeded;

  @override
  void dispose() {
    number.dispose();
    super.dispose();
  }
}
