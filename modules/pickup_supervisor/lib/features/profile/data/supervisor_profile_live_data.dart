import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/core/utils/ist_date_time.dart';
import 'package:eerl_app/features/auth/data/auth_session_storage.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';

/// The Pickup Supervisor's profile, read on the phone: who is signed in
/// (`me.user`), the role, the areas they cover, the session and what is
/// still waiting to be sent.
class SupervisorProfileLive {
  const SupervisorProfileLive({
    required this.name,
    required this.phone,
    required this.photoUrl,
    required this.roleName,
    required this.areas,
    required this.sessionExpires,
    required this.unsent,
  });

  final String name;
  final String phone;
  final String? photoUrl;
  final String? roleName;

  /// "Adajan, Vesu, Pal".
  final String areas;

  /// As the main profile shows it: "27 Nov 2026, 09:30 PM" (IST).
  final String sessionExpires;

  /// Outbox items not sent yet.
  final int unsent;

  static Future<SupervisorProfileLive> load(
    OutboundLiveSession session, {
    AppDatabase? database,
    AuthSessionStorage? sessionStorage,
  }) async {
    final db = database ?? AppDatabase.instance;
    final roles = await db.query(
      DatabaseTables.myRoles,
      columns: const ['role_name'],
      where: 'role_key = ?',
      whereArgs: const ['PICKUP_SUPERVISOR'],
      limit: 1,
    );
    var expires = await db.getSyncMeta('session_expires_at');
    if (expires == null || expires.trim().isEmpty) {
      expires =
          (await (sessionStorage ?? AuthSessionStorage()).getSessionExpiresAt())
              ?.toIso8601String();
    }
    final areas = await session.queries.supervisorAreas();
    return SupervisorProfileLive(
      name: await db.getSyncMeta('user_name') ?? session.actor.name,
      phone: await db.getSyncMeta('user_phone') ?? session.actor.phone ?? '',
      photoUrl: await db.getSyncMeta('user_photo_url'),
      roleName: roles.isEmpty ? null : roles.single['role_name'] as String?,
      areas: areas.map((a) => a['name']).whereType<String>().join(', '),
      sessionExpires: formatSessionExpiry(expires),
      unsent: await session.queries.unsentChanges(),
    );
  }
}

/// The main profile's session format: "dd MMM yyyy, hh:mm a", in IST.
String formatSessionExpiry(String? value) {
  if (value == null || value.trim().isEmpty) return '';
  final parsed = DateTime.tryParse(value.trim());
  if (parsed == null) return value;
  final display = parsed.isUtc ? IstDateTime.fromUtc(parsed) : parsed;
  return DateFormat('dd MMM yyyy, hh:mm a').format(display);
}
