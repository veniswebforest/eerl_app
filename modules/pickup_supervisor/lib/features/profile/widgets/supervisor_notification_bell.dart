import 'package:eerl_app/shared/widgets/app_unread_bell.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/features/profile/view/pickup_supervisor_profile_screens.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';

/// The header bell of every Pickup Supervisor screen: how many notifications
/// are unread, nothing at 0; a tap opens them. Without a live session it
/// keeps the design's dot.
class SupervisorNotificationBell extends StatefulWidget {
  const SupervisorNotificationBell({
    super.key,
    this.background = DriverColors.cool200,
  });

  final Color background;

  @override
  State<SupervisorNotificationBell> createState() =>
      _SupervisorNotificationBellState();
}

class _SupervisorNotificationBellState
    extends State<SupervisorNotificationBell> {
  OutboundLiveSession? _session;
  int _unread = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = OutboundLiveSession.of(context);
    if (session == _session) return;
    _session?.changes.removeListener(_read);
    _session = session;
    session?.changes.addListener(_read);
    _read();
  }

  @override
  void dispose() {
    _session?.changes.removeListener(_read);
    super.dispose();
  }

  Future<void> _read() async {
    final session = _session;
    if (session == null) return;
    final unread = await session.queries.roleUnreadCount('PICKUP_SUPERVISOR');
    if (mounted && session == _session && unread != _unread) {
      setState(() => _unread = unread);
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const DriverLocalizationScope(
            child: PickupSupervisorNotificationsScreen(),
          ),
        ),
      ),
      child: AppUnreadBell(
        background: widget.background,
        count: _session == null ? null : _unread,
      ),
    ),
  );
}
