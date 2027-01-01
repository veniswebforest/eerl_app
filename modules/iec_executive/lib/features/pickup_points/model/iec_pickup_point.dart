enum IecPickupCategory { weekly, onCall, daily, biWeekly, monthly, oneTime }

enum IecMaterialMode { sorted, mixed }

/// The line under the last pickup that says what needs attention.
sealed class IecAttention {
  const IecAttention();
}

class IecRequestsWaiting extends IecAttention {
  const IecRequestsWaiting(this.count);

  final int count;
}

class IecMissedPickups extends IecAttention {
  const IecMissedPickups(this.count);

  final int count;
}

class IecNoOpenIssues extends IecAttention {
  const IecNoOpenIssues();
}

class IecPerson {
  const IecPerson({required this.name, required this.phone});

  final String name;
  final String phone;
}

/// An approved pickup point of the IEC Executive.
class IecPickupPoint {
  const IecPickupPoint({
    required this.name,
    required this.category,
    required this.material,
    required this.area,
    required this.lastPickupOn,
    required this.lastPickupKg,
    required this.attention,
    required this.contact,
    required this.supervisor,
    this.registeredBy,
    this.id,
    this.paused = false,
  });

  /// Pickups are paused now.
  final bool paused;

  final String name;
  final IecPickupCategory category;
  final IecMaterialMode material;
  final String area;

  /// Null when nothing was collected yet.
  final DateTime? lastPickupOn;

  /// Null on the phone's data: an IEC's phone holds no weights.
  final double? lastPickupKg;
  final IecAttention attention;
  final IecPerson contact;
  final IecPerson supervisor;

  /// Shown on "Assigned to me" cards.
  final String? registeredBy;

  /// The pickup point's id on the phone (`outbound_sources.id`); null on
  /// sample data.
  final String? id;
}

class IecPickupPointsData {
  const IecPickupPointsData({
    required this.registeredByMe,
    required this.registeredByMeCount,
    required this.assignedToMe,
    required this.assignedToMeCount,
  });

  final List<IecPickupPoint> registeredByMe;
  final int registeredByMeCount;
  final List<IecPickupPoint> assignedToMe;
  final int assignedToMeCount;
}
