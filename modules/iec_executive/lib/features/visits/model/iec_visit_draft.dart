import 'package:flutter/material.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:image_picker/image_picker.dart';

/// What the three steps collect. It outlives the step widgets, so going back
/// keeps every answer.
class IecVisitDraft {
  final business = TextEditingController();
  final contact = TextEditingController();
  final mobile = TextEditingController();
  final address = TextEditingController();
  final notes = TextEditingController();

  IecLeadType? type;

  /// With server data: the chosen category and the pin read from GPS.
  IecChoice? category;
  double? lat;
  double? lng;
  IecContactRole? role;

  /// Set with the pin; [area] starts from it and can be changed.
  bool pinned = false;
  String? area;

  IecVisitOutcome? outcome;
  IecNoReason? reason;
  DateTime? followUpOn;
  XFile? photo;

  bool get needsFollowUpDate =>
      outcome == IecVisitOutcome.interested ||
      outcome == IecVisitOutcome.needsFollowUp;

  String get mobileDigits => mobile.text.replaceAll(RegExp(r'\D'), '');

  bool get detailsComplete =>
      business.text.trim().isNotEmpty &&
      (type != null || category != null) &&
      contact.text.trim().isNotEmpty &&
      mobileDigits.length == 10 &&
      address.text.trim().isNotEmpty &&
      pinned &&
      area != null;

  bool get outcomeComplete =>
      outcome != null &&
      notes.text.trim().isNotEmpty &&
      (!needsFollowUpDate || followUpOn != null) &&
      (outcome != IecVisitOutcome.notInterested || reason != null);

  void dispose() {
    business.dispose();
    contact.dispose();
    mobile.dispose();
    address.dispose();
    notes.dispose();
  }
}
