/// Who the IEC Executive asks.
enum IecSendTo { supervisor, collectionHead }

/// What the approval is for.
enum IecApprovalKind {
  startPickups,
  scheduleChange,
  pausePickups,
  routeOrVehicle,
  other,
}

/// A pickup point that can be asked about, with its Pickup Supervisor.
class IecApprovalPoint {
  const IecApprovalPoint({
    required this.name,
    required this.area,
    required this.supervisorName,
  });

  final String name;
  final String area;
  final String supervisorName;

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
