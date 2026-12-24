/// The icons the Customer screens draw. `_own` are the module's files (no
/// other project has them); the rest are the main app's files, loaded from
/// their main-app path, so nothing is copied.
abstract final class CustomerAssets {
  static const _own = 'packages/customer/assets/icons';

  static const profile = '$_own/profile.svg';
  static const chevron = '$_own/chevron.svg';
  static const extraPickup = '$_own/action_extra_pickup.svg';
  static const schedule = '$_own/action_schedule.svg';
  static const requests = '$_own/action_requests.svg';
  static const complaint = '$_own/action_complaint.svg';
  static const calendar = '$_own/row_calendar.svg';
  static const truck = '$_own/row_truck.svg';
  static const share = '$_own/share.svg';
  static const medal = '$_own/medal.svg';
  static const trophy = '$_own/trophy.svg';
  static const pause = '$_own/action_pause.svg';
  static const flag = '$_own/flag.svg';
  static const pin = '$_own/pin.svg';
  static const locate = '$_own/locate.svg';
  static const checkCircle = '$_own/check_circle.svg';

  /// Profile: the pin of My pickup point and the list of My requests.
  static const profilePin = '$_own/profile_pin.svg';
  static const profileList = '$_own/profile_list.svg';

  /// The corner drawings of the Profile card (top right, bottom left).
  static const profileDecoTop = '$_own/profile_deco_top.svg';
  static const profileDecoBottom = '$_own/profile_deco_bottom.svg';

  /// The pencil of an "Edit …" button.
  static const edit = '$_own/edit.svg';

  /// The speech bubble of an Answered request.
  static const answered = '$_own/answered.svg';

  /// The sample pickup point's photo (sample data only).
  static const samplePhoto =
      'packages/customer/assets/images/sample_pickup_point.png';

  /// The Pickup Supervisor module's files (one copy, used from there).
  static const _supervisor = 'packages/pickup_supervisor/assets/icons';
  static const camera = '$_supervisor/stop_detail/camera.svg';
  static const check = '$_supervisor/route_actions/check_green.svg';
  static const clock = '$_supervisor/route_detail/clock.svg';
  static const dashedCircle = '$_supervisor/driver/stops/pending.svg';
  static const approved = '$_supervisor/supervisor/attention/approved.svg';
  static const declined = '$_supervisor/supervisor/attention/declined.svg';

  /// The main app's green calendar of a date field.
  static const dateField = 'assets/icons/tasks/calendar.svg';

  /// The main app's stock box (purple): tinted orange on the collection card.
  static const box = 'assets/icons/home/supervisor/total_stocks.svg';

  /// The company logo of the login screen.
  static const logo = 'assets/images/ic_logo.png';
}
