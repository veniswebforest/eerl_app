/// SVG exports from the IEC Executive Home Figma frames. Keys carry the
/// package prefix, so the host's shared widgets load them as they are.
abstract final class IecAssets {
  static const _home = 'packages/iec_executive/assets/icons/home';
  static const _nav = 'packages/iec_executive/assets/icons/nav';
  static const _drawer = 'packages/iec_executive/assets/icons/drawer';
  static const _shared =
      'packages/pickup_supervisor/assets/icons/supervisor/drawer';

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
  static const myRequests = '$_home/my_requests.svg';
  static const registerSource = '$_home/register_source.svg';

  static const drawerAvatar =
      'packages/iec_executive/assets/images/nisha_mehta.jpg';
  static const drawerMyVisits = '$_drawer/my_visits.svg';
  static const drawerMyRegistrations = '$_drawer/my_registrations.svg';
  static const drawerPickupPoints = '$_drawer/pickup_points.svg';
  static const drawerInbox = '$_drawer/inbox.svg';
  static const drawerMyRequests = '$_drawer/my_requests.svg';

  // Shared with the supervisor drawer (same files, one copy).
  static const drawerHeader = '$_shared/header_background.svg';
  static const drawerChevron = '$_shared/chevron_right.svg';
  static const drawerLogoutChevron = '$_shared/logout_chevron.svg';
  static const drawerSyncStatus = '$_shared/sync_status.svg';
  static const drawerNotifications = '$_shared/notifications.svg';
  static const drawerHelpSupport = '$_shared/help_support.svg';
  static const drawerLogout = '$_shared/logout.svg';

  static const waiting =
      'packages/pickup_supervisor/assets/icons/supervisor/attention/waiting.svg';
  static const listChevron =
      'packages/iec_executive/assets/icons/inbox/chevron_right.svg';

  static const _request = 'packages/iec_executive/assets/icons/request';
  static const changeArrow = '$_request/change_arrow.svg';
  static const mapPinPath = '$_request/pin_path.svg';
  static const mapPinNow = '$_request/pin_now.svg';
  static const mapPinAsked = '$_request/pin_asked.svg';
  static const mapLegendNow = '$_request/legend_now.svg';
  static const mapLegendAsked = '$_request/legend_asked.svg';

  static const waitingTag = '$_request/clock_waiting.svg';
  static const declinedStatus =
      'packages/pickup_supervisor/assets/icons/supervisor/attention/declined.svg';
  static const successTick = '$_request/success_tick.svg';

  static const search =
      'packages/pickup_supervisor/assets/icons/driver_labour/search.svg';
  static const activeStatus =
      'packages/pickup_supervisor/assets/icons/supervisor/attention/approved.svg';

  static const _supervisorModule = 'packages/pickup_supervisor/assets/icons';
  static const dropdown =
      '$_supervisorModule/supervisor/add_route/dropdown.svg';
  static const choiceCheck = '$_supervisorModule/route_actions/check_green.svg';
  static const calendar = '$_supervisorModule/supervisor/home/attention.svg';
  static const info = '$_supervisorModule/trips_plan/info.svg';

  static const _visits = 'packages/iec_executive/assets/icons/visits';
  static const visitLocation = '$_visits/location.svg';
  static const visitDate = '$_visits/visit_date.svg';
  static const pinTarget = '$_visits/pin_target.svg';
  static const monthPrev = '$_visits/month_prev.svg';
  static const leadRoute = '$_visits/lead_route.svg';
  static const sampleVisitPhoto =
      'packages/pickup_supervisor/assets/images/stop_detail/mixed.jpg';
  static const visitsNotification = '$_visits/notification_grey.svg';
  static const statusWaitingChip = '$_visits/status_waiting.svg';
  static const statusRejectedChip = '$_visits/status_rejected.svg';
  static const monthNext = '$_visits/month_next.svg';
  static const noVisits = 'packages/iec_executive/assets/images/no_visits.svg';

  // Same files the host app already ships.
  static const openArrowGreen = 'assets/icons/home/collection_open_details.svg';
  static const openArrow = 'assets/icons/tasks/open_details.svg';
  static const takePhoto = 'assets/icons/collection/capture_camera.svg';
  static const removePhoto = 'assets/icons/wallet/expense_remove.svg';
  static const continueArrow = 'assets/icons/role_switcher/arrow_right.svg';

  static const _own = 'packages/iec_executive/assets/icons/profile';
  static const deleteNoAccess = '$_own/delete_no_access.svg';
  static const deleteData = '$_own/delete_data.svg';
  static const deleteForever = '$_own/delete_forever.svg';
  static const deleteBadge = '$_own/delete_badge.svg';
  static const deleteConfirm = '$_own/delete_confirm.svg';
  static const noteOffline = '$_own/note_offline.svg';
  static const noteDue = '$_own/note_due.svg';
  static const noteDone = '$_own/note_done.svg';
  static const noteRejected = '$_own/note_rejected.svg';

  // The supervisor profile's own files.
  static const _profile = '$_supervisorModule/supervisor/profile';
  static const profileAreas = '$_profile/facility.svg';
  static const profileMobile = '$_profile/mobile.svg';
  static const profileRole = '$_profile/role.svg';
  static const profileSession = '$_profile/session_expiry.svg';
  static const profileSync = '$_profile/sync_data.svg';
  static const profileLogout = '$_profile/logout.svg';
  static const profileDelete = '$_profile/delete_account.svg';
  static const profileArrow = '$_profile/arrow_right.svg';
  static const profileArrowRed = '$_profile/logout_arrow_right.svg';
  static const logoutDialog = '$_profile/logout_dialog.svg';
  static const logoutWarning = '$_profile/logout_warning.svg';
  static const syncCloud = '$_profile/sync_cloud.svg';
  static const syncClose = '$_profile/sync_close.svg';
  static const syncPending = '$_profile/sync_pending_collection.svg';
  static const _help = '$_supervisorModule/supervisor/help_support';
  static const helpCall = '$_help/call.svg';
  static const helpWhatsapp = '$_help/whatsapp.svg';
  static const helpArrowBlue = '$_help/external_blue.svg';
  static const helpAdd = '$_help/add.svg';
  static const helpRemove = '$_help/remove.svg';

  static const _sourceIcons = 'packages/iec_executive/assets/icons/source';
  static const cancelPickup = '$_sourceIcons/cancel_pickup.svg';
  static const skippedPickup = '$_sourceIcons/skipped.svg';
  static const radioOn =
      '$_supervisorModule/driver/location_flow/radio_selected.svg';
  static const radioOff = '$_supervisorModule/driver/location_flow/radio.svg';

  static const navHome =
      'packages/pickup_supervisor/assets/icons/supervisor/home/nav_home.svg';
  static const navVisits = '$_nav/nav_visits.svg';
  static const navRegistrations = '$_nav/nav_registrations.svg';
  static const navProfile =
      'packages/pickup_supervisor/assets/icons/supervisor/home/nav_profile.svg';
}
