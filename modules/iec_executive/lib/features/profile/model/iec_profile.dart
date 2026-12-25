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
enum IecNoteTarget {
  none,
  myRequests,
  myVisits,
  registrations,

  /// What is sent to me: the Inbox.
  inbox,

  /// The lead a customer recommended ([IecNote.recordId]).
  lead,

  /// The pickup point's page ([IecNote.recordId]).
  source,
}

class IecNote {
  const IecNote({
    required this.kind,
    required this.title,
    required this.message,
    required this.time,
    this.target = IecNoteTarget.none,
    this.id,
    this.recordId,
    this.unread = false,
  });

  /// The notification's own id, on the phone's data.
  final String? id;

  /// The id at the end of its link: the lead, the pickup point, the request.
  final String? recordId;

  /// Not opened yet: its title is bold.
  final bool unread;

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
