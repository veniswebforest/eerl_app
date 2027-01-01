import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/source/model/iec_source_plan.dart';

/// Outcome chip of a pickup.
enum IecPickupState {
  scheduled,
  extra,
  collected,
  zeroKg,
  missed,
  skipped,

  /// The source called it off.
  cancelled,

  /// The schedule, a pause or a holiday took it away.
  calledOff,

  /// The supervisor said no to an extra pickup.
  declined,
}

class IecPickupRow {
  const IecPickupRow({
    required this.date,
    required this.state,
    required this.detail,
    this.time,
    this.id,
  });

  final DateTime date;
  final IecPickupState state;

  /// Time window, weight or reason, as the server words it.
  final String detail;

  /// The window of an upcoming pickup, for the cancel form.
  final String? time;

  /// The pickup's id on the phone (`due_pickups.id`); null on sample data.
  final String? id;
}

/// A request of this source waiting for the IEC, as its row words it.
class IecWaitingRow {
  const IecWaitingRow({
    this.requestIndex = 0,
    required this.detail,
    this.request,
  });

  /// On sample data: which sample request it opens.
  final int requestIndex;

  /// On the phone's data: the request itself.
  final IecInboxRequest? request;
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
    this.id,
    this.paused = false,
    this.plan,
  });

  final String name;
  final String number;

  /// The pickup point's id on the phone; null on sample data.
  final String? id;

  /// Pickups are paused now.
  final bool paused;

  /// Null when the phone does not know the day.
  final DateTime? activeSince;
  final String area;
  final String category;
  final String materialMode;
  final String material;
  final String schedule;
  final String route;

  /// Null with no agreement.
  final DateTime? agreementTill;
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

  /// What Change schedule, Pause pickups and Payment terms work on; null
  /// when the page was opened without it.
  final IecSourcePlan? plan;

  IecSourceDetail copyWith({
    List<IecPickupRow>? upcoming,
    bool? paused,
    IecSourcePlan? plan,
  }) => IecSourceDetail(
    name: name,
    number: number,
    id: id,
    paused: paused ?? this.paused,
    activeSince: activeSince,
    area: area,
    category: category,
    materialMode: materialMode,
    material: material,
    schedule: schedule,
    route: route,
    agreementTill: agreementTill,
    payment: payment,
    contactName: contactName,
    contactRole: contactRole,
    contactPhone: contactPhone,
    supervisorName: supervisorName,
    supervisorPhone: supervisorPhone,
    month: month,
    collectedKg: collectedKg,
    collected: collected,
    planned: planned,
    upcoming: upcoming ?? this.upcoming,
    recent: recent,
    waiting: waiting,
    plan: plan ?? this.plan,
  );
}
