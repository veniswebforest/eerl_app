import 'package:iec_executive/features/pickup_points/model/iec_pickup_point.dart';

/// Static figures of the two "My pickup points" frames.
abstract final class IecPickupPointsMockData {
  static const _previewFirstDay = bool.fromEnvironment('IEC_FIRST_DAY');

  static IecPickupPointsData get current => _previewFirstDay ? empty : points;

  static const empty = IecPickupPointsData(
    registeredByMe: [],
    registeredByMeCount: 0,
    assignedToMe: [],
    assignedToMeCount: 0,
  );

  static const _supervisor = IecPerson(
    name: 'Kiran Shah',
    phone: '98765 43210',
  );

  static final points = IecPickupPointsData(
    registeredByMe: _list(),
    registeredByMeCount: 18,
    assignedToMe: _list(registeredBy: 'Nisha Mehta'),
    assignedToMeCount: 24,
  );

  static List<IecPickupPoint> _list({String? registeredBy}) => [
    IecPickupPoint(
      name: 'Shree Sai Dairy',
      category: IecPickupCategory.weekly,
      material: IecMaterialMode.sorted,
      area: 'Adajan',
      lastPickupOn: DateTime(2026, 10, 21),
      lastPickupKg: 18.5,
      attention: const IecRequestsWaiting(2),
      contact: const IecPerson(
        name: 'Rakesh Shah · Manager',
        phone: '98765 43214',
      ),
      supervisor: _supervisor,
      registeredBy: registeredBy,
    ),
    IecPickupPoint(
      name: 'Green Park Society',
      category: IecPickupCategory.weekly,
      material: IecMaterialMode.mixed,
      area: 'Pal',
      lastPickupOn: DateTime(2026, 10, 20),
      lastPickupKg: 60,
      attention: const IecRequestsWaiting(1),
      contact: const IecPerson(
        name: 'Mehul Patel · Secretary',
        phone: '98980 45612',
      ),
      supervisor: _supervisor,
      registeredBy: registeredBy,
    ),
    IecPickupPoint(
      name: 'Sunrise School',
      category: IecPickupCategory.onCall,
      material: IecMaterialMode.mixed,
      area: 'Vesu',
      lastPickupOn: DateTime(2026, 10, 19),
      lastPickupKg: 25,
      attention: const IecMissedPickups(1),
      contact: const IecPerson(
        name: 'Priya Desai · Admin office',
        phone: '98251 67890',
      ),
      supervisor: _supervisor,
      registeredBy: registeredBy,
    ),
  ];
}
