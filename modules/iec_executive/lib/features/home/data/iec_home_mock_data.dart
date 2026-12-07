import 'package:iec_executive/features/home/model/iec_home_data.dart';

/// Static figures of the two IEC Executive Home frames.
abstract final class IecHomeMockData {
  static const _previewFirstDay = bool.fromEnvironment('IEC_FIRST_DAY');

  static const _collectionHead = IecContact(
    name: 'Arvind Desai',
    phone: '98250 22233',
  );

  static const _areas = ['Adajan', 'Vesu', 'Pal'];

  static IecHomeData get current => _previewFirstDay ? firstDay : workingDay;

  static final workingDay = IecHomeData(
    userName: 'Nisha Mehta',
    today: DateTime(2026, 10, 22),
    areas: _areas,
    minutesSinceSync: 2,
    unreadNotifications: 2,
    newLeadsThisWeek: 5,
    followUpsDueToday: 3,
    waitingForApproval: 2,
    rejected: 1,
    collectionHead: _collectionHead,
    inbox: const IecInboxCounts(toApprove: 3, complaints: 1, escalations: 1),
    pickupPoints: const IecPickupPointCounts(
      total: 42,
      registeredByMe: 18,
      needAttention: 2,
    ),
  );

  /// A new IEC Executive: no visits, registrations or requests yet.
  static final firstDay = IecHomeData(
    userName: 'Nisha Mehta',
    today: DateTime(2026, 10, 22),
    areas: _areas,
    minutesSinceSync: 0,
    unreadNotifications: 0,
    newLeadsThisWeek: 0,
    followUpsDueToday: 0,
    waitingForApproval: 0,
    rejected: 0,
    collectionHead: _collectionHead,
    inbox: const IecInboxCounts(),
    pickupPoints: const IecPickupPointCounts(),
  );
}
