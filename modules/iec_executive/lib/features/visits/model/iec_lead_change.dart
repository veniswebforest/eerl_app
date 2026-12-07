import 'package:iec_executive/features/visits/model/iec_lead.dart';

/// What came out of a lead's screens.
class IecLeadChange {
  const IecLeadChange(this.lead, {this.register = false});

  /// The lead after today's visit.
  final IecLead lead;

  /// The customer agreed: "Register a source" comes next.
  final bool register;
}
