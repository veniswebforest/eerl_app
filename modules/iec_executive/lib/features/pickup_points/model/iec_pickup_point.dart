enum IecPickupCategory { weekly, onCall }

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
  });

  final String name;
  final IecPickupCategory category;
  final IecMaterialMode material;
  final String area;
  final DateTime lastPickupOn;
  final double lastPickupKg;
  final IecAttention attention;
  final IecPerson contact;
  final IecPerson supervisor;

  /// Shown on "Assigned to me" cards.
  final String? registeredBy;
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
