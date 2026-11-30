enum DriverLabourKind { driver, labour }

/// Static person row used by the Driver & Labour directory screens.
class DriverLabourPerson {
  const DriverLabourPerson({
    required this.name,
    required this.code,
    required this.idNumber,
    required this.dateTime,
    required this.kind,
    this.phone,
    this.warehouse,
    this.active = true,
    this.inUseRoute,
    this.id,
    this.warehouseId,
    this.photoUrl,
    this.idProofUrl,
  });

  /// Live: the driver's user id or the labourer's id, and their warehouse.
  final String? id;
  final String? warehouseId;

  /// Live: the profile and ID proof photos (URLs); null when none.
  final String? photoUrl;
  final String? idProofUrl;

  final String name;
  final String code;
  final String? phone;
  final String idNumber;
  final String dateTime;
  final String? warehouse;
  final DriverLabourKind kind;
  final bool active;

  /// The route this person is on (or a coming trip of): deactivating is
  /// refused (IN_USE) until the route's team changes.
  final String? inUseRoute;
}
