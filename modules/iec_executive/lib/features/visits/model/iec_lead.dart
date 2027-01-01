import 'package:image_picker/image_picker.dart';

enum IecLeadType {
  hotel,
  dairy,
  housingSociety,
  shop,
  office,
  institution,
  event,
  other,
}

enum IecContactRole { owner, manager, secretary, staff, other }

enum IecVisitOutcome { interested, needsFollowUp, notInterested }

enum IecNoReason { hasBuyer, betterRate, tooLittleWaste, other }

/// What the last visit says about a lead.
enum IecLeadState { newLead, needsFollowUp, interested, notInterested }

/// One visit to a lead.
class IecLeadVisit {
  const IecLeadVisit({
    required this.date,
    required this.state,
    required this.note,
    this.reason,
    this.photo,
    this.photoAsset,
  });

  final DateTime date;
  final IecLeadState state;
  final String note;

  /// Why they said no.
  final IecNoReason? reason;
  final XFile? photo;

  /// A bundled sample picture, for the mock data.
  final String? photoAsset;
}

/// A business the IEC Executive has met.
class IecLead {
  const IecLead({
    required this.name,
    required this.type,
    required this.contact,
    required this.mobile,
    required this.address,
    required this.street,
    required this.area,
    required this.visits,
    this.role,
    this.recommendedBy,
    this.followUpOn,
    this.id,
    this.categoryName,
    this.lat,
    this.lng,
    this.registered = false,
    this.newThisWeek = false,
  });

  /// The pin, when the lead has one.
  final double? lat;
  final double? lng;

  /// It is a pickup point already (`CONVERTED`): nothing is left to follow
  /// up or register.
  final bool registered;

  /// Counted in Home's "New leads this week".
  final bool newThisWeek;

  /// The server record's id; null for sample data.
  final String? id;

  /// The type as the server names it; [type] is only for sample data.
  final String? categoryName;

  final String name;
  final IecLeadType type;
  final String contact;
  final IecContactRole? role;
  final String mobile;
  final String address;
  final String street;
  final String area;
  final String? recommendedBy;

  /// Newest first; never empty.
  final List<IecLeadVisit> visits;
  final DateTime? followUpOn;

  DateTime get visitedOn => visits.first.date;

  IecLeadState get state => visits.first.state;

  bool get closed => state == IecLeadState.notInterested;

  bool dueBy(DateTime today) =>
      !closed &&
      !registered &&
      followUpOn != null &&
      !followUpOn!.isAfter(today);

  /// The same lead once the phone has given it an id.
  IecLead withId(String id) =>
      _copy(id: id, visits: visits, followUpOn: followUpOn);

  /// The lead after another visit; the follow-up date is that visit's.
  IecLead afterVisit(IecLeadVisit visit, {DateTime? followUpOn}) =>
      _copy(id: id, visits: [visit, ...visits], followUpOn: followUpOn);

  /// The same lead with the pin read at the visit.
  IecLead pinnedAt(double? lat, double? lng) =>
      _copy(id: id, visits: visits, followUpOn: followUpOn, lat: lat, lng: lng);

  IecLead _copy({
    required String? id,
    required List<IecLeadVisit> visits,
    required DateTime? followUpOn,
    double? lat,
    double? lng,
  }) => IecLead(
    name: name,
    type: type,
    contact: contact,
    role: role,
    mobile: mobile,
    address: address,
    street: street,
    area: area,
    recommendedBy: recommendedBy,
    visits: visits,
    followUpOn: followUpOn,
    id: id,
    categoryName: categoryName,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    registered: registered,
    newThisWeek: newThisWeek,
  );
}

/// A server list entry: a source category or an area.
typedef IecChoice = ({String id, String name});

class IecVisitsData {
  const IecVisitsData({
    required this.today,
    required this.leads,
    required this.areas,
    required this.knownMobiles,
    this.categories = const [],
    this.areaChoices = const [],
  });

  /// The server's types and areas; empty for sample data.
  final List<IecChoice> categories;
  final List<IecChoice> areaChoices;

  bool get live => categories.isNotEmpty || areaChoices.isNotEmpty;

  final DateTime today;
  final List<IecLead> leads;

  /// Areas the pin's area can be changed to.
  final List<String> areas;

  /// Ten-digit numbers the phone already holds, with whose they are.
  final Map<String, String> knownMobiles;

  IecVisitsData withLeads(List<IecLead> leads) => IecVisitsData(
    today: today,
    leads: leads,
    areas: areas,
    knownMobiles: knownMobiles,
    categories: categories,
    areaChoices: areaChoices,
  );
}
