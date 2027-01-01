import 'package:iec_executive/features/source/model/iec_source_detail.dart';
import 'package:iec_executive/features/source/model/iec_source_plan.dart';

/// Static values of the "Source Detail" frames.
abstract final class IecSourceMockData {
  /// The frames' day is Thu 22 Oct.
  static final _plan = IecSourcePlan(
    today: DateTime(2026, 10, 22),
    schedules: [
      IecScheduleVersion(
        from: DateTime(2026, 3, 12),
        summary: 'Every Mon, Wed and Fri, 8–10 am',
        schedule: IecSchedule(
          pattern: IecSchedulePattern.weekly,
          startsOn: DateTime(2026, 3, 12),
          weekdays: const {1, 3, 5},
          slots: const [('08:00', '10:00')],
        ),
      ),
    ],
    terms: [
      IecTermsVersion(
        from: DateTime(2026, 3, 12),
        summary: 'No payment',
        terms: const IecPaymentTerms(),
      ),
    ],
    items: const [
      (id: 'milk-pouch', name: 'Milk pouch'),
      (id: 'cardboard', name: 'Cardboard'),
    ],
  );

  /// Any active source looks like the Shree Sai Dairy frame.
  static IecSourceDetail active(String name) => IecSourceDetail(
    name: name,
    number: 'SUR-SRC-0087',
    activeSince: DateTime(2026, 3, 12),
    area: 'Adajan',
    category: 'Weekly',
    materialMode: 'Sorted',
    material: 'Sorted: Milk pouch, Cardboard',
    schedule: 'Every Mon, Wed and Fri, 8–10 am',
    route: 'Adajan Morning · GJ-05-AB-1234 · own vehicle',
    agreementTill: DateTime(2027, 3, 31),
    payment: 'No payment',
    contactName: 'Rakesh Shah',
    contactRole: 'Manager',
    contactPhone: '98765 43214',
    supervisorName: 'Kiran Shah',
    supervisorPhone: '98765 43210',
    month: DateTime(2026, 10),
    collectedKg: '133.0 kg',
    collected: 9,
    planned: 10,
    plan: _plan,
    waiting: const [
      IecWaitingRow(requestIndex: 0, detail: 'Mon, Wed, Fri → Weekdays'),
      IecWaitingRow(requestIndex: 1, detail: 'New mobile 98250 11111'),
    ],
    upcoming: [
      IecPickupRow(
        date: DateTime(2026, 10, 23),
        state: IecPickupState.scheduled,
        detail: '8–10 am',
        time: '8–10 am',
      ),
      IecPickupRow(
        date: DateTime(2026, 10, 24),
        state: IecPickupState.extra,
        detail: '11 am–12 pm · about 80 kg',
        time: '11 am–12 pm',
      ),
      IecPickupRow(
        date: DateTime(2026, 10, 26),
        state: IecPickupState.scheduled,
        detail: '8–10 am',
        time: '8–10 am',
      ),
    ],
    recent: [
      IecPickupRow(
        date: DateTime(2026, 10, 21),
        state: IecPickupState.collected,
        detail: '18.5 kg',
      ),
      IecPickupRow(
        date: DateTime(2026, 10, 19),
        state: IecPickupState.collected,
        detail: '20.0 kg · corrected',
      ),
      IecPickupRow(
        date: DateTime(2026, 10, 15),
        state: IecPickupState.collected,
        detail: '13.5 kg',
      ),
      IecPickupRow(
        date: DateTime(2026, 10, 14),
        state: IecPickupState.skipped,
        detail: 'Vehicle breakdown · came Thu 15',
      ),
    ],
  );

  /// Just approved: no pickups done or planned yet.
  static IecSourceDetail fresh(String name) {
    final full = active(name);
    return IecSourceDetail(
      name: name,
      number: full.number,
      activeSince: DateTime(2026, 10, 22),
      area: full.area,
      category: full.category,
      materialMode: full.materialMode,
      material: full.material,
      schedule: full.schedule,
      route: full.route,
      agreementTill: full.agreementTill,
      payment: full.payment,
      contactName: full.contactName,
      contactRole: full.contactRole,
      contactPhone: full.contactPhone,
      supervisorName: full.supervisorName,
      supervisorPhone: full.supervisorPhone,
      month: full.month,
      collectedKg: '0 kg',
      collected: 0,
      planned: 0,
      plan: full.plan,
    );
  }
}
