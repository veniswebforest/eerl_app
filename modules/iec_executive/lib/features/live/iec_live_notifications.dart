import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:iec_executive/features/profile/model/iec_profile.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';

/// The IEC's notifications on the phone's own data (`notifications`, rows
/// for the role `IEC`). The title and the words come ready from the server;
/// the type says the colour and what a tap opens (docs, Notifications).
abstract final class IecLiveNotifications {
  static const role = 'IEC';

  /// Today's, then the earlier ones, newest first.
  static Future<IecNotifications> load(
    OutboundLiveSession session, {
    required String locale,
  }) async {
    final today = session.clock.today;
    final now = <IecNote>[], earlier = <IecNote>[];
    for (final row in await session.queries.roleNotifications(role)) {
      final at = _ist(row['created_at']);
      final isToday = at != null && _ymd(at) == today;
      final type = '${row['type'] ?? ''}';
      final title = '${row['title'] ?? ''}'.trim();
      final link = '${row['deep_link'] ?? ''}';
      final note = IecNote(
        id: '${row['id']}',
        kind: _kind(type, title),
        title: title,
        message: '${row['body'] ?? ''}'.trim(),
        time: at == null
            ? ''
            : DateFormat(isToday ? 'h:mm a' : 'd MMM', locale).format(at),
        target: _target(type),
        recordId: _lastPart(link),
        unread: row['read_at'] == null,
      );
      (isToday ? now : earlier).add(note);
    }
    return IecNotifications(today: now, earlier: earlier);
  }

  /// Read on the phone and queued for the server (`@main`'s own write).
  static Future<void> markRead(OutboundLiveSession session, IecNote note) {
    final id = note.id;
    if (id == null || !note.unread) return Future.value();
    return session.change(
      () => EerlLocalRepository.instance.markNotificationRead(id),
    );
  }

  /// A refusal reads red, something waiting for me amber, the rest green.
  static IecNoteKind _kind(String type, String title) {
    final words = title.toLowerCase();
    final refused =
        words.contains('declined') ||
        words.contains('rejected') ||
        words.contains('not approved');
    return switch (type) {
      'SOURCE_REJECTED' => IecNoteKind.rejected,
      'PICKUP_REQUEST_DECIDED' || 'OUTBOUND_REQUEST_DECIDED' =>
        refused ? IecNoteKind.rejected : IecNoteKind.done,
      'LEAD_RECOMMENDED' ||
      'OUTBOUND_REQUEST_RAISED' ||
      'OUTBOUND_REQUEST_FOLLOWED_UP' ||
      'ISSUE_ESCALATED' => IecNoteKind.due,
      _ => IecNoteKind.done,
    };
  }

  /// What a tap opens. An escalated issue is not on an IEC's phone and an
  /// extra pickup has no page here: their words stay in the list.
  static IecNoteTarget _target(String type) => switch (type) {
    'SOURCE_APPROVED' => IecNoteTarget.source,
    'SOURCE_REJECTED' => IecNoteTarget.registrations,
    'LEAD_RECOMMENDED' => IecNoteTarget.lead,
    'OUTBOUND_REQUEST_RAISED' ||
    'OUTBOUND_REQUEST_FOLLOWED_UP' => IecNoteTarget.inbox,
    'OUTBOUND_REQUEST_DECIDED' => IecNoteTarget.myRequests,
    _ => IecNoteTarget.none,
  };

  /// `eerl://source-leads/<id>` → the id.
  static String? _lastPart(String link) {
    final uri = Uri.tryParse(link);
    final parts = uri?.pathSegments.where((p) => p.isNotEmpty).toList();
    return parts == null || parts.isEmpty ? null : parts.last;
  }

  static DateTime? _ist(Object? iso) => DateTime.tryParse(
    '${iso ?? ''}',
  )?.toUtc().add(const Duration(hours: 5, minutes: 30));

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
