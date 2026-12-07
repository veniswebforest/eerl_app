import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';

enum IecRegistrationStatus { waiting, approved, rejected, draft }

/// One source registration and where it stands. Null text means not chosen
/// or not given.
class IecRegistration {
  const IecRegistration({
    required this.name,
    required this.status,
    required this.on,
    this.area,
    this.number,
    this.fromLead,
    this.type,
    this.contact = '',
    this.role,
    this.mobile = '',
    this.warehouse,
    this.schedule,
    this.material,
    this.payment,
    this.documents,
    this.agreement,
    this.rejectionReason,
    this.supervisorName,
    this.form,
    this.id,
    this.categoryName,
  });

  /// The server record's id and type name; null for sample data.
  final String? id;
  final String? categoryName;

  final String name;
  final IecRegistrationStatus status;

  /// Sent, approved, rejected or saved on.
  final DateTime on;
  final String? area;
  final String? number;
  final String? fromLead;
  final IecLeadType? type;
  final String contact;
  final IecContactRole? role;
  final String mobile;
  final String? warehouse;
  final String? schedule;
  final String? material;
  final String? payment;
  final String? documents;
  final String? agreement;
  final String? rejectionReason;
  final String? supervisorName;

  /// The filled form, for one made while the app was open.
  final IecSourceDraft? form;

  /// What the form is filled from when there is no kept [form].
  IecLead asLead() => IecLead(
    name: name,
    type: type ?? IecLeadType.other,
    contact: contact,
    role: role,
    mobile: mobile,
    address: '',
    street: '',
    area: area ?? '',
    visits: [IecLeadVisit(date: on, state: IecLeadState.interested, note: '')],
  );
}
