/// Who the IEC Executive asks.
enum IecSendTo {
  supervisor('SUPERVISOR'),
  collectionHead('COLLECTION_HEAD');

  const IecSendTo(this.code);

  /// `outbound_requests.send_to`.
  final String code;
}

/// What the approval is for.
enum IecApprovalKind {
  startPickups('START_PICKUPS'),
  scheduleChange('SCHEDULE_CHANGE'),
  pausePickups('PAUSE_PICKUPS'),
  routeOrVehicle('ROUTE_OR_VEHICLE'),
  other('OTHER');

  const IecApprovalKind(this.code);

  /// `outbound_requests.kind`.
  final String code;
}

/// A pickup point that can be asked about, with its Pickup Supervisor.
class IecApprovalPoint {
  const IecApprovalPoint({
    required this.name,
    required this.area,
    required this.supervisorName,
    this.id,
    this.supervisorId,
  });

  final String name;
  final String area;
  final String supervisorName;

  /// The pickup point's id on the phone (`outbound_sources.id`); null on
  /// sample data.
  final String? id;

  /// Its Pickup Supervisor, who has a request sent to them meanwhile.
  final String? supervisorId;

  String get label => '$name · $area';
}

/// What the form is filled from.
class IecApprovalFormData {
  const IecApprovalFormData({
    required this.today,
    required this.from,
    required this.points,
    required this.collectionHeadName,
  });

  final DateTime today;

  /// Start date offered first.
  final DateTime from;
  final List<IecApprovalPoint> points;
  final String collectionHeadName;
}

/// What Ask for approval sends: whom, about which pickup point, what for,
/// from when, and the details.
class IecApprovalRequest {
  const IecApprovalRequest({
    required this.point,
    required this.sendTo,
    required this.kind,
    required this.from,
    required this.details,
    this.to,
  });

  final IecApprovalPoint point;
  final IecSendTo sendTo;
  final IecApprovalKind kind;
  final DateTime from;

  /// The last day of a pause; null for the other kinds.
  final DateTime? to;
  final String details;
}
