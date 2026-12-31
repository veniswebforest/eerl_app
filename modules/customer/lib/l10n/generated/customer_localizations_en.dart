// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'customer_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class CustomerLocalizationsEn extends CustomerLocalizations {
  CustomerLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get notifications => 'Notifications';

  @override
  String get profile => 'Profile';

  @override
  String get myCollection => 'My collection';

  @override
  String get periodToday => 'Today';

  @override
  String get periodYesterday => 'Yesterday';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodYear => 'Year';

  @override
  String get seeDetails => 'See details';

  @override
  String get collectionToday => 'Today';

  @override
  String get collectionThisWeek => 'This week';

  @override
  String get collectionThisMonth => 'This month';

  @override
  String get collectionThisYear => 'This year';

  @override
  String weightKg(String value) {
    return '$value kg';
  }

  @override
  String pickupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pickups',
      one: '1 pickup',
    );
    return '$_temp0';
  }

  @override
  String get noPickupsYet => 'No pickups yet';

  @override
  String changeOn(String change, String period) {
    return '$change on $period';
  }

  @override
  String changeComparedWith(String change, String period) {
    return '$change compared with $period';
  }

  @override
  String get previousYesterday => 'yesterday';

  @override
  String get previousDayBefore => 'the day before';

  @override
  String get previousWeek => 'last week';

  @override
  String get milestoneReached => 'Milestone reached';

  @override
  String milestoneThanks(String amount) {
    return 'You’ve recycled $amount. Thank you!';
  }

  @override
  String get share => 'Share';

  @override
  String get nextPickup => 'Next pickup';

  @override
  String get allPickups => 'All pickups';

  @override
  String dayToday(String date) {
    return 'Today · $date';
  }

  @override
  String dayTomorrow(String date) {
    return 'Tomorrow · $date';
  }

  @override
  String get anyTime => 'Any time';

  @override
  String get timeAm => 'am';

  @override
  String get timePm => 'pm';

  @override
  String usualVehicle(String number) {
    return 'Usual vehicle · $number';
  }

  @override
  String lastPickup(String date, String weight) {
    return 'Last pickup · $date · $weight';
  }

  @override
  String get firstPickupTitle => 'Planning your first pickup';

  @override
  String get firstPickupBody => 'Our team will tell you the day and time.';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get extraPickup => 'Extra pickup';

  @override
  String get extraPickupHint => 'Ask for a pickup outside your schedule';

  @override
  String get myRequests => 'My requests';

  @override
  String get myRequestsHint => 'See the status of everything you’ve asked for';

  @override
  String waitingCount(int count) {
    return '$count waiting';
  }

  @override
  String get recommendBusiness => 'Recommend a business';

  @override
  String get recommendBusinessHint =>
      'Know a business with waste to recycle? Tell us';

  @override
  String get complaint => 'Complaint or feedback';

  @override
  String get complaintHint => 'Report a problem, or tell us how we’re doing';

  @override
  String get myPickups => 'My pickups';

  @override
  String get byDay => 'By day';

  @override
  String get byWeek => 'By week';

  @override
  String get byMonth => 'By month';

  @override
  String get chartNoteDay => 'kg collected each day';

  @override
  String get chartNoteWeek => 'kg collected each week';

  @override
  String get chartNoteMonth => 'kg collected each month';

  @override
  String chartNoteWaiting(String note, String label) {
    return '$note · $label has no pickup yet';
  }

  @override
  String get byItem => 'By item';

  @override
  String milestoneRecycled(String amount) {
    return '$amount recycled';
  }

  @override
  String milestoneSince(String month) {
    return 'Since $month';
  }

  @override
  String milestoneNext(String amount) {
    return 'Next: $amount';
  }

  @override
  String get nothingCollectedTitle => 'Nothing collected yet';

  @override
  String get nothingCollectedBody =>
      'After your first pickup, the total and each item we collect show up here.';

  @override
  String shareCardBody(String name, String amount, String month) {
    return '$name has recycled $amount of waste with Ecovision since $month.';
  }

  @override
  String shareCardFooter(String place) {
    return 'ECOVISION · $place';
  }

  @override
  String shareMessage(String amount, String city) {
    return 'We’ve recycled $amount of waste with Ecovision! ♻️ #Recycle$city';
  }

  @override
  String get noValue => '—';

  @override
  String get back => 'Back';

  @override
  String get comingSoonTitle => 'Coming Soon';

  @override
  String get comingSoon => 'This screen is coming soon.';

  @override
  String get logout => 'Logout';

  @override
  String usualDays(String name, String days) {
    return '$name · usual days $days';
  }

  @override
  String get dateLabel => 'Date';

  @override
  String get chooseDate => 'Choose a date';

  @override
  String get dateNote =>
      'Greyed days can’t be chosen: past days, more than 60 days ahead, days the warehouse is closed (red dot) and days your pickups are paused. Tap one to see why.';

  @override
  String get cancel => 'Cancel';

  @override
  String get done => 'Done';

  @override
  String get dayNotAvailable => 'Day not available';

  @override
  String dayPast(String date) {
    return '$date has already passed.';
  }

  @override
  String dayTooFar(String date) {
    return '$date is more than 60 days ahead.';
  }

  @override
  String dayClosed(String date) {
    return 'The warehouse is closed on $date.';
  }

  @override
  String dayPaused(String date) {
    return 'Your pickups are paused on $date.';
  }

  @override
  String get timeLabel => 'Time';

  @override
  String timeMorning(String window) {
    return 'Morning $window';
  }

  @override
  String timeAfternoon(String window) {
    return 'Afternoon $window';
  }

  @override
  String timeEvening(String window) {
    return 'Evening $window';
  }

  @override
  String get chooseTimes => 'Choose times';

  @override
  String get timeFrom => 'From';

  @override
  String get timeTo => 'To';

  @override
  String get chooseTime => 'Choose';

  @override
  String get timeOrderError => 'The end time must be after the start time.';

  @override
  String get kgLabel => 'About how many kg?';

  @override
  String get kgHint => 'e.g. 80';

  @override
  String get sizeSmall => 'Small';

  @override
  String get sizeMedium => 'Medium';

  @override
  String get sizeLarge => 'Large';

  @override
  String get sizeNote =>
      'Not sure? Tap a size and we fill it in: Small up to 50 kg · Medium 50–200 kg · Large over 200 kg.';

  @override
  String get noteLabel => 'Note (optional)';

  @override
  String get noteHint => 'e.g. Extra cardboard boxes from the festival stock';

  @override
  String noteCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String get askForPickup => 'Ask for this pickup';

  @override
  String get requestSent => 'Request sent';

  @override
  String requestSentBody(String name) {
    return '$name, your Pickup Supervisor, will confirm it. You’ll get a notification, and you can follow it in My requests.';
  }

  @override
  String get requestSentBodyNoName =>
      'Your Pickup Supervisor will confirm it. You’ll get a notification, and you can follow it in My requests.';

  @override
  String get seeMyRequests => 'See my requests';

  @override
  String get changeScheduleTitle => 'Change schedule';

  @override
  String get changeScheduleBody => 'Change your pickup days or time';

  @override
  String get pausePickups => 'Pause pickups';

  @override
  String get pausePickupsBody =>
      'Stop pickups for a while, for a holiday or a closure';

  @override
  String get currentSchedule => 'Current schedule';

  @override
  String get howOften => 'How often';

  @override
  String get choose => 'Choose';

  @override
  String get patternDaily => 'Daily';

  @override
  String get patternWeekdays => 'Weekdays (Mon–Sat)';

  @override
  String get patternAlternate => 'Alternate days';

  @override
  String get patternWeekly => 'Weekly (choose days)';

  @override
  String get patternBiWeekly => 'Bi-weekly (every 2 weeks)';

  @override
  String get patternMonthly => 'Monthly (choose dates)';

  @override
  String get patternOneTime => 'One time';

  @override
  String get oneTimeNote =>
      'One pickup on this date, then no regular pickups. To stop for a while instead, use Pause.';

  @override
  String get daysLabel => 'Days';

  @override
  String get datesLabel => 'Dates';

  @override
  String get startsFrom => 'Starts from';

  @override
  String nextPickups(String days) {
    return 'Your next pickups: $days…';
  }

  @override
  String get reasonForChange => 'Reason for the change';

  @override
  String get reasonHoursChanged => 'Business hours changed';

  @override
  String get reasonMoreWaste => 'More waste now';

  @override
  String get reasonLessWaste => 'Less waste';

  @override
  String get reasonOther => 'Other';

  @override
  String get addNote => 'Add a note (optional)';

  @override
  String get sendRequest => 'Send request';

  @override
  String requestCheckedBy(String name) {
    return '$name from our team will check it and let you know.';
  }

  @override
  String get requestCheckedByOffice =>
      'Our office will check it and let you know.';

  @override
  String get untilPickupsStay => 'Until then, your pickups stay as they are.';

  @override
  String get untilPickupsGoOn => 'Until then, pickups go on as usual.';

  @override
  String get pauseFrom => 'From';

  @override
  String get pauseTo => 'To';

  @override
  String pauseNoPickupsOn(String days) {
    return 'No pickups on $days.';
  }

  @override
  String get pauseNoneInRange => 'No pickup falls in these days.';

  @override
  String pauseStartAgain(String date) {
    return 'Pickups start again on $date.';
  }

  @override
  String listAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String get reasonForPause => 'Reason for the pause';

  @override
  String get reasonClosed => 'Closed / renovation';

  @override
  String get reasonFestival => 'Festival / holiday';

  @override
  String get sendTo => 'Send to';

  @override
  String sendToSupervisor(String name) {
    return 'Pickup Supervisor · $name';
  }

  @override
  String sendToIec(String name) {
    return 'IEC Executive · $name';
  }

  @override
  String get aboutLabel => 'What is it about?';

  @override
  String get aboutMissed => 'Missed pickup';

  @override
  String get aboutStaff => 'Staff behaviour';

  @override
  String get aboutWeight => 'Wrong weight';

  @override
  String get aboutFeedback => 'Feedback or suggestion';

  @override
  String get whichPickup => 'Which pickup? (optional)';

  @override
  String get choosePickup => 'Choose a pickup';

  @override
  String get noPickupChosen => 'No pickup';

  @override
  String get whatHappened => 'What happened?';

  @override
  String get whatHappenedHint => 'e.g. The vehicle didn’t come on Wed 14 Oct';

  @override
  String get addPhoto => 'Add a photo (optional)';

  @override
  String get escalateNote =>
      'No answer after 3 follow-ups? You can take it to the Collection Head from My requests.';

  @override
  String get send => 'Send';

  @override
  String complaintSentTo(String name) {
    return 'Complaint sent to $name';
  }

  @override
  String get complaintSent => 'Complaint sent';

  @override
  String get followInRequests => 'Follow it in My requests.';

  @override
  String get recommendSubtitle =>
      'Know a business with waste to recycle? Our team will contact them.';

  @override
  String get businessName => 'Business name';

  @override
  String get businessNameHint => 'e.g. Hotel Rajdhani';

  @override
  String get contactPerson => 'Contact person (optional)';

  @override
  String get contactPersonHint => 'e.g. Rakesh Joshi';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get mobileNumberHint => 'e.g. 98765 43210';

  @override
  String get areaLabel => 'Area';

  @override
  String get chooseArea => 'Choose an area';

  @override
  String get addressLabel => 'Address or landmark (optional)';

  @override
  String get addressHint => 'e.g. Near Vesu Char Rasta';

  @override
  String get businessType => 'Type of business (optional)';

  @override
  String get recommendNoteHint => 'e.g. About 50 kg of cardboard a week';

  @override
  String get thankYou => 'Thank you!';

  @override
  String teamWillContact(String name) {
    return 'Our team will contact $name soon.';
  }

  @override
  String get recommendAnother => 'Recommend another';

  @override
  String get tabUpcoming => 'Upcoming';

  @override
  String get tabPast => 'Past';

  @override
  String get groupThisWeek => 'This week';

  @override
  String get groupNextWeek => 'Next week';

  @override
  String get groupLastWeek => 'Last week';

  @override
  String get groupLater => 'Later';

  @override
  String get groupEarlier => 'Earlier';

  @override
  String pickupExtra(String date) {
    return '$date · Extra pickup';
  }

  @override
  String aboutKg(String weight) {
    return 'About $weight';
  }

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusWaiting => 'Waiting';

  @override
  String get statusDeclined => 'Declined';

  @override
  String get statusCollected => 'Collected';

  @override
  String get statusSkipped => 'Skipped';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusNotCollected => 'Not collected';

  @override
  String get statusNothingCollected => 'Nothing collected';

  @override
  String collectedAtTime(String time) {
    return 'Collected $time';
  }

  @override
  String skippedBecause(String reason) {
    return 'Skipped · $reason';
  }

  @override
  String get tagWeightCorrected => 'Weight corrected';

  @override
  String tagComplaint(String status) {
    return 'Complaint · $status';
  }

  @override
  String tagCorrection(String status) {
    return 'Correction · $status';
  }

  @override
  String get tagWaiting => 'waiting';

  @override
  String get tagAnswered => 'answered';

  @override
  String get tagApproved => 'approved';

  @override
  String get tagDeclined => 'declined';

  @override
  String get noUpcomingTitle => 'No pickups planned yet';

  @override
  String get noUpcomingBody =>
      'Your pickups show up here once our team sets the day and time of your first one.';

  @override
  String get noPastTitle => 'No past pickups yet';

  @override
  String get noPastBody =>
      'Each pickup shows up here once it is done, with what we collected and how much it weighed.';

  @override
  String pickupOn(String date) {
    return 'Pickup · $date';
  }

  @override
  String get pickupDetails => 'Pickup details';

  @override
  String get pickupRecord => 'Pickup record';

  @override
  String get whenLabel => 'When';

  @override
  String whenValue(String day, String time) {
    return '$day · $time';
  }

  @override
  String dayTodayComma(String date) {
    return 'Today, $date';
  }

  @override
  String dayTomorrowComma(String date) {
    return 'Tomorrow, $date';
  }

  @override
  String get vehicleAndDriver => 'Vehicle and driver';

  @override
  String get vehicleShownDayBefore => 'Shown the day before';

  @override
  String get statusLabel => 'Status';

  @override
  String get collectedOn => 'Collected on';

  @override
  String get itemsCollected => 'Items collected';

  @override
  String totalKg(String weight) {
    return 'Total $weight';
  }

  @override
  String get photos => 'Photos';

  @override
  String get correctionsAndComplaints => 'Corrections and complaints';

  @override
  String get whySkipped => 'Why it was skipped';

  @override
  String nextPickupOn(String when) {
    return 'Next pickup: $when';
  }

  @override
  String whenComma(String date, String time) {
    return '$date, $time';
  }

  @override
  String get complainAboutPickup => 'Complain about this pickup';

  @override
  String get reportMistake => 'Report a mistake';

  @override
  String pickupOnAt(String when) {
    return 'Pickup on $when';
  }

  @override
  String get whatIsWrong => 'What is wrong?';

  @override
  String get wrongWeight => 'Weight';

  @override
  String get wrongItem => 'Item';

  @override
  String get wrongDateTime => 'Date or time';

  @override
  String get wrongVehicle => 'Vehicle number';

  @override
  String get itemLabel => 'Item';

  @override
  String get recordedLabel => 'Recorded';

  @override
  String get correctWeight => 'Correct weight';

  @override
  String get correctWeightHint => 'e.g. 10.5';

  @override
  String get mistakeNote => 'Note';

  @override
  String get mistakeNoteHint => 'Tell us what is wrong';

  @override
  String mistakeInfo(String name) {
    return '$name will check it against the weighbridge slip and let you know. The record changes once it’s confirmed.';
  }

  @override
  String get mistakeInfoNoName =>
      'Our team will check it against the weighbridge slip and let you know. The record changes once it’s confirmed.';

  @override
  String get untilRecordStays => 'Until then, the record stays as it is.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get noticeToday => 'Today';

  @override
  String get noticeEarlier => 'Earlier';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String yesterdayAt(String time) {
    return 'Yesterday, $time';
  }

  @override
  String get noNotificationsTitle => 'No notifications yet';

  @override
  String get noNotificationsBody =>
      'News about your pickups and requests will show here.';

  @override
  String get yourDetails => 'Your details';

  @override
  String get addressShort => 'Address';

  @override
  String get signedInWith => 'Signed in with';

  @override
  String get account => 'Account';

  @override
  String get myPickupPoint => 'My pickup point';

  @override
  String get myPickupPointBody => 'Details, people and location';

  @override
  String get myRequestsBody => 'Your requests and the replies';

  @override
  String get logoutBody => 'Sign out from your account';

  @override
  String get logoutQuestion => 'Log out?';

  @override
  String get logoutMessage =>
      'To sign in again you’ll need a code sent to your phone or email.';

  @override
  String get logOut => 'Log out';

  @override
  String get aboutTitle => 'About';

  @override
  String get categoryLabel => 'Category';

  @override
  String get scheduleLabel => 'Schedule';

  @override
  String get materialLabel => 'Material';

  @override
  String get zoneAndArea => 'Zone and area';

  @override
  String get registeredOn => 'Registered on';

  @override
  String get agreementTill => 'Agreement till';

  @override
  String get ourTeam => 'Our team for you';

  @override
  String get roleIec => 'IEC Executive';

  @override
  String get roleSupervisor => 'Pickup Supervisor';

  @override
  String get roleHead => 'Collection Head';

  @override
  String get call => 'Call';

  @override
  String get usualVehicleLabel => 'Vehicle that usually comes';

  @override
  String get personAtPoint => 'Person at the pickup point';

  @override
  String get nameAndRole => 'Name and role';

  @override
  String get mobileLabel => 'Mobile';

  @override
  String get emailLabel => 'Email';

  @override
  String waitingToBeConfirmed(String change) {
    return 'Waiting to be confirmed: $change';
  }

  @override
  String get editPerson => 'Edit person';

  @override
  String get addressAndLocation => 'Address and location';

  @override
  String get editAddress => 'Edit address and location';

  @override
  String get nameLabel => 'Name';

  @override
  String get roleOptional => 'Role (optional)';

  @override
  String get roleHint => 'e.g. Manager';

  @override
  String get driverCallsNote =>
      'This is who the driver calls. It doesn’t change the number you sign in with.';

  @override
  String get emailHint => 'e.g. manager@example.in';

  @override
  String personChangeInfo(String name) {
    return '$name from our team will check this and let you know. Until then, your current details stay.';
  }

  @override
  String get personChangeInfoOffice =>
      'Our office will check this and let you know. Until then, your current details stay.';

  @override
  String get untilDetailsStay => 'Until then, your current details stay.';

  @override
  String get myRequestsSubtitle =>
      'Everything you’ve asked for, and the replies';

  @override
  String get filterAll => 'All';

  @override
  String get filterWaiting => 'Waiting';

  @override
  String get filterApproved => 'Approved';

  @override
  String get filterDeclined => 'Declined';

  @override
  String get filterAnswered => 'Answered';

  @override
  String withPerson(String name, String role) {
    return 'With $name ($role)';
  }

  @override
  String get withOffice => 'With our office';

  @override
  String followUpsCount(int count) {
    return 'Follow-ups: $count';
  }

  @override
  String noAnswerSince(String date) {
    return 'no answer since $date';
  }

  @override
  String sentOn(String date) {
    return 'Sent $date';
  }

  @override
  String get followUp => 'Follow up';

  @override
  String get escalate => 'Escalate';

  @override
  String get noRequestsTitle => 'No requests yet';

  @override
  String get noRequestsBody =>
      'Extra pickups, changes and complaints you send us show up here, with our reply.';

  @override
  String get followUpSent => 'Follow-up sent';

  @override
  String followUpSentBody(String name, String subject, int count, int limit) {
    return 'We’ve reminded $name about your $subject (follow-up $count). If there’s still no answer after $limit, you can take it to the Collection Head.';
  }

  @override
  String get ok => 'OK';

  @override
  String get escalateTitle => 'Escalate complaint';

  @override
  String escalateSubtitle(String subject) {
    return 'To the Collection Head · $subject';
  }

  @override
  String notAnswered(String name, String role, int count, String dates) {
    return '$name ($role) has not answered after $count follow-ups: $dates.';
  }

  @override
  String get stillWrong => 'What is still wrong (optional)';

  @override
  String get stillWrongHint => 'Tell us what has not been put right';

  @override
  String goesToHead(String name) {
    return 'Goes to $name (Collection Head), with your follow-ups. You see the reply in My requests.';
  }

  @override
  String get goesToHeadNoName =>
      'Goes to our Collection Head, with your follow-ups. You see the reply in My requests.';

  @override
  String get sendToHead => 'Send to the Collection Head';

  @override
  String get sentToHead => 'Sent to the Collection Head';

  @override
  String sentToHeadBody(String name, int count) {
    return '$name, our Collection Head, can see your complaint and your $count follow-ups. The reply will show in My requests.';
  }

  @override
  String sentToHeadBodyNoName(int count) {
    return 'Our Collection Head can see your complaint and your $count follow-ups. The reply will show in My requests.';
  }

  @override
  String get dragPinNote =>
      'Drag the map so the pin sits on your gate. The vehicle uses this pin to find you.';

  @override
  String get useMyLocation => 'Use my current location';

  @override
  String get locationUnavailableTitle => 'Location not found';

  @override
  String get locationUnavailable =>
      'Turn on location and allow the app to use it, then try again.';

  @override
  String get buildingLabel => 'Building';

  @override
  String get buildingHint => 'e.g. U 9, 10, Siddhgiri Tower';

  @override
  String get streetLabel => 'Street';

  @override
  String get streetHint => 'e.g. B/H Navyug College Rd';

  @override
  String get newAreaNote => 'A new area may change your Pickup Supervisor.';

  @override
  String get pinCodeLabel => 'PIN code';

  @override
  String get pinCodeHint => 'e.g. 395009';

  @override
  String addressChangeInfo(String name) {
    return '$name from our team will check the new address and pin before the vehicle uses them. Until then, your current address stays.';
  }

  @override
  String get addressChangeInfoOffice =>
      'Our office will check the new address and pin before the vehicle uses them. Until then, your current address stays.';

  @override
  String get untilAddressStays => 'Until then, your current address stays.';

  @override
  String get requestSchedule => 'Schedule change';

  @override
  String get requestPause => 'Pause';

  @override
  String get requestPoint => 'Pickup point details';

  @override
  String requestCorrection(String day) {
    return 'Correction · pickup on $day';
  }

  @override
  String get requestCorrectionPlain => 'Correction';

  @override
  String get requestComplaint => 'Complaint';

  @override
  String requestComplaintAbout(String about) {
    return 'Complaint · $about';
  }

  @override
  String get requestExtra => 'Extra pickup';

  @override
  String get requestOther => 'Request';

  @override
  String pauseRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String pauseUntilResumed(String from) {
    return 'From $from, until resumed';
  }

  @override
  String replyBy(String name, String reply) {
    return '$name: “$reply”';
  }

  @override
  String reasonWith(String summary, String reason) {
    return '$summary · Reason: $reason';
  }

  @override
  String get skipSourceClosed => 'The pickup point was closed';

  @override
  String get skipHoliday => 'Holiday';

  @override
  String get skipSourceAsked => 'You asked us to skip it';

  @override
  String get skipVehicle => 'No vehicle was available';

  @override
  String get skipCapacity => 'The vehicle was full';

  @override
  String get skipTime => 'Not enough time';

  @override
  String get skipOther => 'Other reason';

  @override
  String get cancelledPaused => 'Paused';

  @override
  String get cancelledHoliday => 'Warehouse holiday';

  @override
  String get modeSorted => 'Sorted';

  @override
  String get modeMixed => 'Mixed';

  @override
  String materialSorted(String items) {
    return 'Sorted: $items';
  }

  @override
  String get mixedWaste => 'Mixed waste';

  @override
  String get couldNotSend => 'Could not send';

  @override
  String get tryAgain => 'Please try again.';

  @override
  String get offlineTitle => 'You’re offline';

  @override
  String get offlineRecommend =>
      'Recommending a business needs the internet. Connect and try again.';

  @override
  String get changePointDetails => 'Change the pickup point details';

  @override
  String get callYourContact => 'Please call your Ecovision contact.';

  @override
  String pointChangePerson(String value) {
    return 'Person: $value';
  }

  @override
  String pointChangeMobile(String value) {
    return 'Mobile: $value';
  }

  @override
  String pointChangeEmail(String value) {
    return 'Email: $value';
  }

  @override
  String pointChangeAddress(String value) {
    return 'Address: $value';
  }

  @override
  String get summaryTitle => 'Summary';

  @override
  String get summaryUpcoming => 'Upcoming pickups';

  @override
  String get summaryPast => 'Past pickups';

  @override
  String get summaryWaiting => 'Requests waiting';

  @override
  String get escalateTitleRequest => 'Escalate request';

  @override
  String notAnsweredPlain(String name, String role, int count) {
    return '$name ($role) has not answered after $count follow-ups.';
  }

  @override
  String sentToHeadBodyRequest(String name, int count) {
    return '$name, our Collection Head, can see your request and your $count follow-ups. The reply will show in My requests.';
  }

  @override
  String sentToHeadBodyRequestNoName(int count) {
    return 'Our Collection Head can see your request and your $count follow-ups. The reply will show in My requests.';
  }

  @override
  String get statusNotAnswered => 'Not answered';

  @override
  String scheduleFrom(String date) {
    return 'New schedule from $date';
  }

  @override
  String escalateHint(int limit, int done) {
    return 'Escalate opens after $limit follow-ups with no answer. Done so far: $done of $limit. You can follow up once a day.';
  }

  @override
  String get extraCallSupervisor =>
      'Call your Pickup Supervisor for an extra pickup.';

  @override
  String get escalateNotYet => 'Escalate Not Open Yet';

  @override
  String decidedByName(String name) {
    return 'By $name';
  }

  @override
  String iecWillContact(String name) {
    return '$name from our team will contact them.';
  }
}
