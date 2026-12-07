/// SVG exports from the IEC Executive Home Figma frames. Keys carry the
/// package prefix, so the host's shared widgets load them as they are.
abstract final class IecAssets {
  static const _home = 'packages/iec_executive/assets/icons/home';
  static const _nav = 'packages/iec_executive/assets/icons/nav';

  static const notification = '$_home/notification.svg';
  static const notificationUnread =
      'packages/pickup_supervisor/assets/icons/supervisor/home/notification.svg';
  static const online =
      'packages/pickup_supervisor/assets/icons/driver/home_v2/online.svg';
  static const newLeads = '$_home/new_leads.svg';
  static const followUps = '$_home/follow_ups.svg';
  static const waitingApproval = '$_home/waiting_approval.svg';
  static const rejected = '$_home/rejected.svg';
  static const call = '$_home/call.svg';
  static const inbox = '$_home/inbox.svg';
  static const pickupPoints = '$_home/pickup_points.svg';
  static const askApproval = '$_home/ask_approval.svg';
  static const logVisit = '$_home/log_visit.svg';
  static const registerSource = '$_home/register_source.svg';

  static const navHome =
      'packages/pickup_supervisor/assets/icons/supervisor/home/nav_home.svg';
  static const navVisits = '$_nav/nav_visits.svg';
  static const navRegistrations = '$_nav/nav_registrations.svg';
  static const navProfile =
      'packages/pickup_supervisor/assets/icons/supervisor/home/nav_profile.svg';
}
