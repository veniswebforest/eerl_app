/// Outcome chip of a pickup.
enum IecPickupState {
  scheduled,
  extra,
  collected,
  zeroKg,
  missed,
  skipped,
  cancelled,
}

class IecPickupRow {
  const IecPickupRow({
    required this.date,
    required this.state,
    required this.detail,
    this.time,
  });

  final DateTime date;
  final IecPickupState state;

  /// Time window, weight or reason, as the server words it.
  final String detail;

  /// The window of an upcoming pickup, for the cancel form.
  final String? time;
}

/// A request of this source waiting for the IEC, as its row words it.
class IecWaitingRow {
  const IecWaitingRow({required this.requestIndex, required this.detail});

  /// Which inbox request it opens.
  final int requestIndex;
  final String detail;
}

/// An active source. The text values are shown as the server sends them.
class IecSourceDetail {
  const IecSourceDetail({
    required this.name,
    required this.number,
    required this.activeSince,
    required this.area,
    required this.category,
    required this.materialMode,
    required this.material,
    required this.schedule,
    required this.route,
    required this.agreementTill,
    required this.payment,
    required this.contactName,
    required this.contactRole,
    required this.contactPhone,
    required this.supervisorName,
    required this.supervisorPhone,
    required this.month,
    required this.collectedKg,
    required this.collected,
    required this.planned,
    this.upcoming = const [],
    this.recent = const [],
    this.waiting = const [],
  });

  final String name;
  final String number;
  final DateTime activeSince;
  final String area;
  final String category;
  final String materialMode;
  final String material;
  final String schedule;
  final String route;
  final DateTime agreementTill;
  final String payment;
  final String contactName;
  final String contactRole;
  final String contactPhone;
  final String supervisorName;
  final String supervisorPhone;
  final DateTime month;
  final String collectedKg;
  final int collected;
  final int planned;
  final List<IecPickupRow> upcoming;
  final List<IecPickupRow> recent;

  /// Requests of this source that wait in the IEC's inbox.
  final List<IecWaitingRow> waiting;
}
