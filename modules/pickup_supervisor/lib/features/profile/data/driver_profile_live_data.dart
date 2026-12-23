import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/auth/data/auth_session_storage.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/profile/data/supervisor_profile_live_data.dart';

/// The driver's profile, read on the phone (outbound doc, Driver screens ·
/// Profile): `me.user`, the role, the home warehouse, the driver code
/// (`sync_meta.outbound_driver_code`) and the session.
class DriverProfileLive {
  const DriverProfileLive({
    required this.name,
    required this.phone,
    required this.photoUrl,
    required this.roleName,
    required this.warehouse,
    required this.driverCode,
    required this.sessionExpires,
  });

  final String name;
  final String phone;
  final String? photoUrl;
  final String? roleName;
  final String warehouse;
  final String driverCode;

  /// "27 Nov 2026, 09:30 PM" (IST), or empty.
  final String sessionExpires;

  static Future<DriverProfileLive> load(
    OutboundLiveSession session, {
    AppDatabase? database,
    AuthSessionStorage? sessionStorage,
  }) async {
    final db = database ?? AppDatabase.instance;
    final roles = await db.query(
      DatabaseTables.myRoles,
      columns: const ['role_name'],
      where: 'role_key = ?',
      whereArgs: const ['DRIVER'],
      limit: 1,
    );
    var expires = await db.getSyncMeta('session_expires_at');
    if (expires == null || expires.trim().isEmpty) {
      expires =
          (await (sessionStorage ?? AuthSessionStorage()).getSessionExpiresAt())
              ?.toIso8601String();
    }
    final warehouse = await session.queries.homeWarehouse();
    final help = await session.queries.helpAndSupport();
    return DriverProfileLive(
      name: await db.getSyncMeta('user_name') ?? session.actor.name,
      phone: await db.getSyncMeta('user_phone') ?? session.actor.phone ?? '',
      photoUrl: await db.getSyncMeta('user_photo_url'),
      roleName: roles.isEmpty ? null : roles.single['role_name'] as String?,
      warehouse: warehouse?['name'] as String? ?? '',
      driverCode: help?['driver_code'] as String? ?? '',
      sessionExpires: formatSessionExpiry(expires),
    );
  }
}
