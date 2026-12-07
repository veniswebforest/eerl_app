/// The signed-in IEC Executive, as Profile shows it.
class IecProfile {
  const IecProfile({
    required this.name,
    required this.areas,
    required this.mobile,
    required this.headName,
    required this.headPhone,
    this.signedInUntil,
  });

  final String name;
  final List<String> areas;
  final String mobile;
  final String headName;
  final String headPhone;

  /// Null hides the row.
  final DateTime? signedInUntil;
}

/// What is saved on the phone and not sent yet. Drafts are not counted.
class IecUnsent {
  const IecUnsent({this.visits = 0, this.registrations = 0, this.changes = 0});

  /// The outbox count, when it is not split by kind.
  final int changes;

  final int visits;
  final int registrations;

  bool get nothing => visits == 0 && registrations == 0 && changes == 0;
}

enum IecNoteKind { offline, done, due, rejected }

/// Where tapping a notification leads.
enum IecNoteTarget { none, myRequests, myVisits, registrations }

class IecNote {
  const IecNote({
    required this.kind,
    required this.title,
    required this.message,
    required this.time,
    this.target = IecNoteTarget.none,
  });

  final IecNoteKind kind;
  final String title;
  final String message;
  final String time;
  final IecNoteTarget target;
}

class IecNotifications {
  const IecNotifications({this.today = const [], this.earlier = const []});

  final List<IecNote> today;
  final List<IecNote> earlier;

  bool get isEmpty => today.isEmpty && earlier.isEmpty;
}
