/// Everything the IEC Executive's Home shows.
class IecHomeData {
  const IecHomeData({
    required this.userName,
    required this.today,
    required this.areas,
    required this.minutesSinceSync,
    required this.unreadNotifications,
    required this.newLeadsThisWeek,
    required this.followUpsDueToday,
    required this.waitingForApproval,
    required this.rejected,
    required this.collectionHead,
    required this.inbox,
    required this.pickupPoints,
  });

  /// Name shown in the drawer.
  final String userName;
  final DateTime today;
  final List<String> areas;

  /// 0: synced just now.
  final int minutesSinceSync;
  final int unreadNotifications;
  final int newLeadsThisWeek;
  final int followUpsDueToday;
  final int waitingForApproval;
  final int rejected;

  bool get hasUnreadNotifications => unreadNotifications > 0;

  /// Null hides the card (no Collection Head set).
  final IecContact? collectionHead;
  final IecInboxCounts inbox;
  final IecPickupPointCounts pickupPoints;
}

class IecContact {
  const IecContact({required this.name, required this.phone});

  final String name;
  final String phone;
}

class IecInboxCounts {
  const IecInboxCounts({
    this.toApprove = 0,
    this.complaints = 0,
    this.escalations = 0,
  });

  final int toApprove;
  final int complaints;
  final int escalations;

  bool get isEmpty => toApprove == 0 && complaints == 0 && escalations == 0;
}

class IecPickupPointCounts {
  const IecPickupPointCounts({
    this.total = 0,
    this.registeredByMe = 0,
    this.needAttention = 0,
  });

  final int total;
  final int registeredByMe;
  final int needAttention;

  bool get isEmpty => total == 0;
}
