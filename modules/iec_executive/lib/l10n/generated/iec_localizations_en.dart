// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'iec_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class IecLocalizationsEn extends IecLocalizations {
  IecLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get openMenu => 'Open menu';

  @override
  String get notifications => 'Notifications';

  @override
  String get onlineStatus => 'You’re Online';

  @override
  String get lastSyncedJustNow => 'Last synced just now';

  @override
  String lastSyncedMinutes(int count) {
    return 'Last synced $count min ago';
  }

  @override
  String get syncNow => 'Sync Now';

  @override
  String get todaysSummary => 'Today’s summary';

  @override
  String get newLeadsThisWeek => 'New leads this week';

  @override
  String get followUpsDueToday => 'Follow-ups due today';

  @override
  String get waitingForApproval => 'Waiting for approval';

  @override
  String get rejected => 'Rejected';

  @override
  String get collectionHead => 'Collection Head';

  @override
  String get call => 'Call';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get inbox => 'Inbox';

  @override
  String inboxToApprove(int count) {
    return '$count to approve';
  }

  @override
  String inboxComplaints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count complaints',
      one: '$count complaint',
    );
    return '$_temp0';
  }

  @override
  String inboxEscalations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count escalations',
      one: '$count escalation',
    );
    return '$_temp0';
  }

  @override
  String get inboxEmpty => 'Nothing waiting yet';

  @override
  String get openInbox => 'Open Inbox';

  @override
  String get myPickupPoints => 'My pickup points';

  @override
  String pickupPointsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pickup points',
      one: '$count pickup point',
    );
    return '$_temp0';
  }

  @override
  String pickupPointsRegistered(int count) {
    return '$count registered by you';
  }

  @override
  String pickupPointsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count need your attention',
      one: '$count needs your attention',
    );
    return '$_temp0';
  }

  @override
  String get pickupPointsEmpty =>
      'None yet · they show up once your registrations are approved';

  @override
  String get seeMyPickupPoints => 'See my pickup points';

  @override
  String get askForApproval => 'Ask for approval';

  @override
  String get askForApprovalDescription =>
      'Ask the supervisor or the Collection Head';

  @override
  String get myRequests => 'My requests';

  @override
  String get newRequest => 'New request';

  @override
  String get logVisit => 'Log a visit';

  @override
  String get logVisitDescription => 'A new lead or a follow-up visit';

  @override
  String get registerSource => 'Register a source';

  @override
  String get registerSourceDescription => 'For a business that agreed today';

  @override
  String get navHome => 'Home';

  @override
  String get navMyVisits => 'My visits';

  @override
  String get navMyRegistrations => 'My registrations';

  @override
  String get navProfile => 'Profile';

  @override
  String get comingSoon => 'This screen is coming soon.';

  @override
  String get logout => 'Log out';

  @override
  String get drawerSyncStatus => 'Sync status';

  @override
  String get drawerHelpSupport => 'Help & support';

  @override
  String get drawerLogout => 'Logout';

  @override
  String get drawerPoweredBy => 'Powered by Eco Vision';

  @override
  String get iecExecutiveRole => 'IEC Executive';

  @override
  String get inboxSubtitle => 'From your sources and their Pickup Supervisor';

  @override
  String get inboxTabToApprove => 'To approve';

  @override
  String get inboxTabComplaints => 'Complaints';

  @override
  String get inboxTabEscalations => 'Escalations';

  @override
  String get inboxTabRecommendations => 'Recommendations';

  @override
  String get inboxTabDone => 'Done';

  @override
  String get statusWaiting => 'Waiting';

  @override
  String get requestScheduleChange => 'Schedule change';

  @override
  String get requestLocationChange => 'Location change';

  @override
  String get requestPersonAtPickupPoint => 'Person at the pickup point';

  @override
  String requestSentOn(String date) {
    return 'Sent $date';
  }

  @override
  String get inboxEmptyTitle => 'Nothing to approve';

  @override
  String get inboxEmptyMessage =>
      'When a source asks to change its pickups, address or contact person, it shows up here.';

  @override
  String get askedBy => 'Asked by';

  @override
  String get sentLabel => 'Sent';

  @override
  String get whatChanges => 'What changes';

  @override
  String get changeNow => 'Now';

  @override
  String get changeAskedFor => 'Asked for';

  @override
  String get reasonLabel => 'Reason';

  @override
  String get noteLabel => 'Note';

  @override
  String get fromLabel => 'From';

  @override
  String get categoryWeekly => 'Weekly';

  @override
  String get categoryDaily => 'Daily';

  @override
  String scheduleApproveInfo(String name, String route) {
    return 'If you approve, $name (Pickup Supervisor) is told to check the $route route.';
  }

  @override
  String get decline => 'Decline';

  @override
  String get approve => 'Approve';

  @override
  String metersApart(int meters) {
    return '$meters m apart';
  }

  @override
  String mapLegendNow(String place) {
    return 'Now · $place';
  }

  @override
  String mapLegendAsked(String place, int meters) {
    return 'Asked for · $place, $meters m away';
  }

  @override
  String get viewOnMap => 'View on map';

  @override
  String get newAddress => 'New address';

  @override
  String get fromNewPin => 'From the new pin';

  @override
  String areaAndSupervisorUnchanged(String area, String name) {
    return 'Area: $area (no change) · Pickup Supervisor: $name (no change)';
  }

  @override
  String get checkNewPin =>
      'Check the new pin on your next visit if you’re not sure. The driver’s phone will look for the stop at this pin.';

  @override
  String get approvedTitle => 'Request approved';

  @override
  String approvedMessage(String source) {
    return '$source sees it in My requests.';
  }

  @override
  String approvedScheduleExtra(String name, String route) {
    return '$name (Pickup Supervisor) is told to check the $route route.';
  }

  @override
  String get approvedLocationExtra =>
      'The driver’s phone looks for the stop at the new pin from tomorrow.';

  @override
  String get backToInbox => 'Back to Inbox';

  @override
  String get declineSheetTitle => 'Decline the request';

  @override
  String declineSheetSubtitle(String source) {
    return '$source sees your reply in My requests.';
  }

  @override
  String get declineReplyHint => 'Write your reply';

  @override
  String get declineAndReply => 'Decline and reply';

  @override
  String get cancel => 'Cancel';

  @override
  String get declinedToastTitle => 'Request Declined!';

  @override
  String declinedToastMessage(String source) {
    return '$source sees your reply.';
  }

  @override
  String get pickupPointsSubtitle => 'Registered by you or assigned to you';

  @override
  String get searchByNameOrArea => 'Search by name or area';

  @override
  String registeredByMeTab(int count) {
    return 'Registered by me · $count';
  }

  @override
  String assignedToMeTab(int count) {
    return 'Assigned to me · $count';
  }

  @override
  String get statusActive => 'Active';

  @override
  String get categoryOnCall => 'On call';

  @override
  String get materialSorted => 'Sorted';

  @override
  String get materialMixed => 'Mixed';

  @override
  String lastPickup(String date, String kg) {
    return 'Last pickup $date · $kg kg';
  }

  @override
  String requestsWaitingForYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requests waiting for you',
      one: '$count request waiting for you',
    );
    return '$_temp0';
  }

  @override
  String missedPickupsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missed pickups this week',
      one: '$count missed pickup this week',
    );
    return '$_temp0';
  }

  @override
  String get noOpenIssues => 'No open issues';

  @override
  String get personAtPickupPoint => 'Person at the pickup point';

  @override
  String get pickupSupervisor => 'Pickup Supervisor';

  @override
  String registeredBy(String name) {
    return 'Registered by $name';
  }

  @override
  String get noPickupPointsTitle => 'No pickup points yet';

  @override
  String get noPickupPointsMessage =>
      'Sources you register show up here once approved, with any pickup points assigned to you.';

  @override
  String get noSearchResults => 'No pickup point matches your search.';

  @override
  String get askApprovalSubtitle => 'Nothing changes until they approve';

  @override
  String get pickupPointLabel => 'Pickup point';

  @override
  String get sendToLabel => 'Send to';

  @override
  String get whatForLabel => 'What for';

  @override
  String get kindStartPickups => 'Start pickups';

  @override
  String get kindPausePickups => 'Pause pickups';

  @override
  String get kindRouteOrVehicle => 'Route or vehicle';

  @override
  String get kindOther => 'Other';

  @override
  String get toLabel => 'To';

  @override
  String get selectDate => 'Select date';

  @override
  String get detailsAndReasonLabel => 'Details and reason';

  @override
  String get detailsHint => 'Write the details';

  @override
  String get detailsRequired => 'Write the details and reason.';

  @override
  String supervisorGetsIt(String name) {
    return '$name gets it in the app. You’ll see the reply in My requests.';
  }

  @override
  String headGetsIt(String name) {
    return '$name gets it. You’ll see the reply in My requests.';
  }

  @override
  String get sendRequest => 'Send request';

  @override
  String get requestSentTitle => 'Request sent';

  @override
  String requestSentToSupervisor(String name) {
    return '$name (Pickup Supervisor) gets it in the app. You’ll see the reply in My requests.';
  }

  @override
  String requestSentToHead(String name) {
    return '$name (Collection Head) gets it. You’ll see the reply in My requests.';
  }

  @override
  String get seeMyRequests => 'See my requests';

  @override
  String get backToHome => 'Back to home';

  @override
  String get myRequestsSubtitle =>
      'To the Pickup Supervisor and the Collection Head';

  @override
  String get filterAll => 'All';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusDeclined => 'Declined';

  @override
  String withSupervisor(String name, int count) {
    return 'With $name (Pickup Supervisor) · Follow-ups: $count';
  }

  @override
  String withHead(String name, int count) {
    return 'With $name (Collection Head) · Follow-ups: $count';
  }

  @override
  String requestReply(String name, String reply) {
    return '$name: “$reply”';
  }

  @override
  String get sentToday => 'Sent today';

  @override
  String sentOn(String date) {
    return 'Sent $date';
  }

  @override
  String get followUp => 'Follow up';

  @override
  String escalateAfter(int count) {
    return 'Escalate after $count';
  }

  @override
  String get escalate => 'Escalate';

  @override
  String get followUpSentTitle => 'Follow-up sent';

  @override
  String followUpSentMessage(String name) {
    return '$name is reminded.';
  }

  @override
  String get escalatedTitle => 'Escalated';

  @override
  String escalatedMessage(String name) {
    return '$name gets it now.';
  }

  @override
  String get noRequestsTitle => 'No requests yet';

  @override
  String noRequestsMessage(String name) {
    return 'When you ask $name or a Pickup Supervisor for approval, it shows up here with the answer.';
  }

  @override
  String get noRequestsInFilter => 'No requests here.';

  @override
  String get myVisitsSubtitle => 'Leads you met and their follow-ups';

  @override
  String get followUpsDue => 'Follow-ups due';

  @override
  String get filterClosed => 'Closed';

  @override
  String get logVisitCardDescription => 'A new lead or a follow-up visit';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get leadNew => 'New lead';

  @override
  String get outcomeInterested => 'Interested';

  @override
  String get outcomeNeedsFollowUp => 'Needs follow-up';

  @override
  String get outcomeNotInterested => 'Not interested';

  @override
  String get closedNotInterested => 'Closed · not interested';

  @override
  String get followUpToday => 'Follow-up today';

  @override
  String followUpOn(String date) {
    return 'Follow-up $date';
  }

  @override
  String followUpOverdue(String date) {
    return 'Follow-up overdue · $date';
  }

  @override
  String get noVisitsTitle => 'No visits yet';

  @override
  String get noVisitsMessage =>
      'Each business you visit shows up here once you log the visit, with its follow-ups.';

  @override
  String get noVisitsHere => 'No visits here.';

  @override
  String get logVisitStepSubtitle => 'A new lead or a visit to one you know';

  @override
  String get businessNameLabel => 'Business name';

  @override
  String get businessNameHint => 'Enter business name';

  @override
  String get typeLabel => 'Type';

  @override
  String get select => 'Select';

  @override
  String get contactPersonLabel => 'Contact person';

  @override
  String get contactPersonHint => 'Enter name';

  @override
  String get roleLabel => 'Role (optional)';

  @override
  String get mobileLabel => 'Mobile';

  @override
  String get mobileHint => 'Enter mobile number';

  @override
  String get mobileInvalid => 'Enter a 10-digit mobile number.';

  @override
  String mobileAlreadyWith(String name) {
    return 'This number is already with $name.';
  }

  @override
  String get addressLabel => 'Address';

  @override
  String get addressHint => 'Enter address';

  @override
  String maxCharacters(int count) {
    return 'Max $count Characters';
  }

  @override
  String get useCurrentLocation => 'Use current location';

  @override
  String pinSet(String lat, String lng) {
    return 'Pin set · $lat° N, $lng° E';
  }

  @override
  String get pinRequired => 'Set the location pin.';

  @override
  String get areaFromPin => 'Area (from the pin)';

  @override
  String areaFromPinValue(String area) {
    return '$area (from the pin)';
  }

  @override
  String get change => 'Change';

  @override
  String get fieldRequired => 'This is required.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get typeHotel => 'Hotel';

  @override
  String get typeDairy => 'Dairy';

  @override
  String get typeHousingSociety => 'Housing society';

  @override
  String get typeShop => 'Shop';

  @override
  String get typeOffice => 'Office';

  @override
  String get typeInstitution => 'Institution';

  @override
  String get typeEvent => 'Event';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleStaff => 'Staff';

  @override
  String get outcomeLabel => 'Outcome';

  @override
  String get reasonHasBuyer => 'Has a buyer or dealer';

  @override
  String get reasonBetterRate => 'Wants a better rate';

  @override
  String get reasonTooLittleWaste => 'Too little waste';

  @override
  String get notesLabel => 'Notes';

  @override
  String get notesHint => 'What was said';

  @override
  String get nextFollowUpDateLabel => 'Next follow-up date';

  @override
  String get pastDaysNote => 'Past days can’t be chosen.';

  @override
  String get done => 'Done';

  @override
  String get photoOptionalLabel => 'Photo (optional)';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get photoHelp => 'A photo of the place or its waste.';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get checkAndSave => 'Check and save';

  @override
  String get businessLabel => 'Business';

  @override
  String get areaLabel => 'Area';

  @override
  String get nextFollowUpLabel => 'Next follow-up';

  @override
  String get photoLabel => 'Photo';

  @override
  String get saveVisit => 'Save visit';

  @override
  String get saveAndRegister => 'Save and register';

  @override
  String get visitSavedTitle => 'Visit saved';

  @override
  String visitSavedFollowUp(String name, String date) {
    return '$name: follow up on $date. It’s in My visits.';
  }

  @override
  String visitSavedClosed(String name) {
    return '$name is saved as not interested. It’s in My visits.';
  }

  @override
  String get seeMyVisits => 'See my visits';

  @override
  String get roleSecretary => 'Secretary';

  @override
  String get leadDetailsTitle => 'Lead details';

  @override
  String get statusLabel => 'Status';

  @override
  String dueTodaySuffix(String state) {
    return '$state · due today';
  }

  @override
  String overdueSuffix(String state) {
    return '$state · overdue';
  }

  @override
  String get recommendedByLabel => 'Recommended by';

  @override
  String todayDate(String date) {
    return 'Today, $date';
  }

  @override
  String get visitsTitle => 'Visits';

  @override
  String get noteOptionalLabel => 'Note (optional)';

  @override
  String get closedOnLabel => 'Closed on';

  @override
  String get reopen => 'Reopen';

  @override
  String get registerSourceButton => 'Register a source';

  @override
  String get updateFollowUp => 'Update follow-up';

  @override
  String get leadLabel => 'Lead';

  @override
  String get whatWasOutcome => 'What was the outcome?';

  @override
  String get answerAgreed => 'Customer agreed';

  @override
  String get answerAgreedHelp => 'Register them as a source now';

  @override
  String get answerMoreTime => 'Need more time';

  @override
  String get answerMoreTimeHelp => 'Set a new follow-up date';

  @override
  String get answerNoHelp => 'Close the lead with a reason';

  @override
  String get save => 'Save';

  @override
  String get back => 'Back';

  @override
  String get closeTheLead => 'Close the lead';

  @override
  String followUpSetTitle(String date) {
    return 'Follow-up set for $date';
  }

  @override
  String leadClosedTitle(String name) {
    return '$name closed';
  }

  @override
  String get leadClosedMessage => 'It’s under Closed. You can reopen it.';

  @override
  String fromYourLead(String name) {
    return 'From your lead: $name';
  }

  @override
  String get fromLeadHelp => 'From your lead. You can change them here.';

  @override
  String get personSection => 'Person at the pickup point';

  @override
  String get personSectionHelp =>
      'They get the EERL app and log in with this mobile number or email.';

  @override
  String get nameLabel => 'Name';

  @override
  String get roleOnlyLabel => 'Role';

  @override
  String get mobileNumberLabel => 'Mobile number';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'Enter email';

  @override
  String get locationSection => 'Location';

  @override
  String get locationHelp =>
      'Place the pin on the gate. The driver’s phone finds the stop from it.';

  @override
  String get warehouseLabel => 'Warehouse';

  @override
  String get scheduleSection => 'Schedule';

  @override
  String get pickupPatternLabel => 'Pickup pattern';

  @override
  String get patternWeekly => 'Weekly (choose days)';

  @override
  String get patternOneTime => 'One time';

  @override
  String get patternDaily => 'Daily';

  @override
  String get patternOnCall => 'On call';

  @override
  String categoryFromSchedule(String name) {
    return 'Category: $name (from the schedule)';
  }

  @override
  String get daysLabel => 'Days';

  @override
  String get dateLabel => 'Date';

  @override
  String get timeWindowLabel => 'Time window';

  @override
  String get windowAnyTime => 'Any time';

  @override
  String get windowMorning => 'Morning 8 am–12 pm';

  @override
  String get windowAfternoon => 'Afternoon 12–4 pm';

  @override
  String get windowEvening => 'Evening 4–7 pm';

  @override
  String get windowChoose => 'Choose times';

  @override
  String get timeToLabel => 'To';

  @override
  String get startingFromLabel => 'Starting from';

  @override
  String get endDateLabel => 'End date';

  @override
  String get allowExtraTitle => 'Allow extra pickups';

  @override
  String get allowExtraHelp =>
      'The Pickup Supervisor can add one when they ask.';

  @override
  String get nextPickupsCaption => 'Next pickups';

  @override
  String get pickupCaption => 'Pickup';

  @override
  String onePickup(String when) {
    return 'One pickup: $when';
  }

  @override
  String get materialSection => 'Material';

  @override
  String get sortedOrMixedLabel => 'Sorted or mixed';

  @override
  String get sorted => 'Sorted';

  @override
  String get mixed => 'Mixed';

  @override
  String get itemsLabel => 'Items it gives';

  @override
  String itemsInKg(String items) {
    return '$items (all in kg)';
  }

  @override
  String get paymentSection => 'Payment terms';

  @override
  String get noPayment => 'No payment';

  @override
  String get perKg => 'Per kg';

  @override
  String get fixedAmount => 'Fixed amount';

  @override
  String get ratePerKgLabel => 'Rate per kg';

  @override
  String get rateHint => '₹ for every item';

  @override
  String get amountLabel => 'Amount';

  @override
  String get amountHint => '₹ each payment day';

  @override
  String get howOftenLabel => 'How often';

  @override
  String get howLabel => 'How';

  @override
  String get payMonday => 'Weekly, every Monday';

  @override
  String get paySaturday => 'Weekly, every Saturday';

  @override
  String get payMonthStart => 'Monthly, on the 1st';

  @override
  String get payMonthEnd => 'Monthly, on the last day';

  @override
  String get methodCash => 'Cash';

  @override
  String get methodUpi => 'UPI';

  @override
  String get methodBank => 'Bank transfer';

  @override
  String get upiIdLabel => 'UPI ID';

  @override
  String get bankNameLabel => 'Bank name';

  @override
  String get accountNameLabel => 'Account holder';

  @override
  String get accountNumberLabel => 'Account number';

  @override
  String get ifscLabel => 'IFSC';

  @override
  String get noPaymentSummary => 'No payment: we collect free of charge';

  @override
  String perKgFigure(String rate) {
    return '₹$rate per kg';
  }

  @override
  String paidSummary(String what, String when, String method) {
    return 'Paid $what · $when · $method';
  }

  @override
  String get documentsSection => 'Documents (optional)';

  @override
  String get documentsHelp => 'GSTIN, PAN and the agreement';

  @override
  String get documentsHelpShort => 'GSTIN and PAN';

  @override
  String stillToFill(String sections) {
    return 'Still to fill: $sections';
  }

  @override
  String get gstinLabel => 'GSTIN (if they have one)';

  @override
  String get panLabel => 'PAN (if they have one)';

  @override
  String get agreementSection => 'Agreement (optional)';

  @override
  String get agreementHelp =>
      'If there is one. The source sees “Agreement till” in the app.';

  @override
  String get uploadAgreement => 'Upload the agreement';

  @override
  String fileUploaded(String file) {
    return '$file · uploaded';
  }

  @override
  String get agreementTillLabel => 'Agreement till';

  @override
  String get submitForApproval => 'Submit for approval';

  @override
  String get saveAsDraft => 'Save as draft';

  @override
  String get draftSavedTitle => 'Saved as draft';

  @override
  String get draftSavedMessage => 'Finish it later from My registrations.';

  @override
  String get sentForApprovalTitle => 'Sent for approval';

  @override
  String sentForApprovalMessage(String name) {
    return '$name waits for the office’s approval. You’ll get a notification; it’s under Waiting for approval in My registrations.';
  }

  @override
  String get seeMyRegistrations => 'See my registrations';

  @override
  String get statusDraft => 'Draft';

  @override
  String get myRegistrationsSubtitle => 'Where each registration stands';

  @override
  String get noRegistrationsTitle => 'No registrations yet';

  @override
  String get noRegistrationsMessage =>
      'Each source you register or save as a draft shows up here with where it stands.';

  @override
  String get noRegistrationsHere => 'No registrations here.';

  @override
  String sentOnDay(String date) {
    return 'sent $date';
  }

  @override
  String approvedOnDay(String date) {
    return 'approved $date';
  }

  @override
  String rejectedOnDay(String date) {
    return 'rejected $date';
  }

  @override
  String savedOnDay(String date) {
    return 'saved $date';
  }

  @override
  String get unnamedSource => 'Unnamed source';

  @override
  String get draftNotSent => 'Draft · not sent';

  @override
  String get numberPending => 'Number comes after sync';

  @override
  String get whyRejected => 'Why the office rejected it';

  @override
  String get whatWasRegistered => 'What was registered';

  @override
  String goesToSupervisor(String name) {
    return 'It goes to $name (Pickup Supervisor), who adds it to a route.';
  }

  @override
  String get draftOnPhone => 'Only on this phone until you send it.';

  @override
  String get areaAndWarehouse => 'Area and warehouse';

  @override
  String get notChosenYet => 'Not chosen yet';

  @override
  String get gstinAndPan => 'GSTIN and PAN';

  @override
  String get notGiven => 'Not given';

  @override
  String get agreementShort => 'Agreement';

  @override
  String get none => 'None';

  @override
  String get openTheSource => 'Open the source';

  @override
  String get delete => 'Delete';

  @override
  String get continueDraft => 'Continue the draft';

  @override
  String get edit => 'Edit';

  @override
  String get editAndResubmit => 'Edit and resubmit';

  @override
  String get deleteDraftTitle => 'Delete this draft?';

  @override
  String deleteDraftMessage(String name) {
    return '$name’s draft is deleted from this phone. The lead stays in My visits.';
  }

  @override
  String get keepIt => 'Keep it';

  @override
  String activeSince(String number, String date) {
    return '$number · active since $date';
  }

  @override
  String get active => 'Active';

  @override
  String get routeAndVehicle => 'Route and vehicle';

  @override
  String collectedIn(String month) {
    return 'Collected in $month';
  }

  @override
  String get upcomingPickups => 'Upcoming pickups';

  @override
  String get recentPickups => 'Recent pickups';

  @override
  String get waitingForYou => 'Waiting for you';

  @override
  String get noPickupsPlanned => 'No pickups planned yet.';

  @override
  String get noPickupsYet => 'No pickups yet.';

  @override
  String get nothingWaiting => 'Nothing waiting.';

  @override
  String get changeSchedule => 'Change schedule';

  @override
  String get cancelForSource => 'Cancel a pickup for the source';

  @override
  String get stateScheduled => 'Scheduled';

  @override
  String get extraTag => 'Extra';

  @override
  String get extra => 'extra';

  @override
  String get stateCollected => 'Collected';

  @override
  String get stateSkipped => 'Skipped';

  @override
  String get cancelledBySource => 'Cancelled by source';

  @override
  String get cancelPickupTitle => 'Cancel a pickup';

  @override
  String theyCalledYou(String name) {
    return '$name · they called you';
  }

  @override
  String get whichPickup => 'Which pickup?';

  @override
  String get cancelClosed => 'Closed or holiday';

  @override
  String get cancelNoWaste => 'No waste this time';

  @override
  String get cancelRenovation => 'Renovation';

  @override
  String cancelInfo(String name) {
    return '$name and the driver see it as “Cancelled by source”. The next pickups stay as planned.';
  }

  @override
  String get cancelThisPickup => 'Cancel this pickup';

  @override
  String get pickupCancelledTitle => 'Pickup cancelled';

  @override
  String pickupCancelledMessage(String date, String source, String supervisor) {
    return '$date is cancelled for $source. $supervisor and the driver are told; the next pickups stay as planned.';
  }

  @override
  String get backToSource => 'Back to the source';

  @override
  String pickupsCount(int count) {
    return '$count pickups';
  }

  @override
  String pickupsOf(int done, int total) {
    return '$done of $total pickups';
  }

  @override
  String get navRegister => 'Register';

  @override
  String get navActivity => 'Activity';

  @override
  String get myAreas => 'My areas';

  @override
  String get signedInUntil => 'Signed in until';

  @override
  String get yourAccount => 'Your account';

  @override
  String get accountInformation => 'Account information';

  @override
  String get actions => 'Actions';

  @override
  String get account => 'Account';

  @override
  String get syncNowHelp => 'Send what’s saved on this phone';

  @override
  String get logoutHelp => 'Sign out of the app';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountHelp => 'Permanently delete your account';

  @override
  String get everythingSent => 'Everything is sent';

  @override
  String get sendSaved => 'Send what’s saved';

  @override
  String notSent(String what) {
    return '$what not sent';
  }

  @override
  String get logoutQuestion => 'Log out?';

  @override
  String logoutAllSent(String name) {
    return 'Everything is sent. You’ll need a code from $name (Collection Head) to sign in again.';
  }

  @override
  String logoutNotSent(String what) {
    return '$what not sent yet. It stays on this phone and is sent when you sign in again.';
  }

  @override
  String get staySignedIn => 'Stay signed in';

  @override
  String get areYouSure => 'Are you sure?';

  @override
  String headGetsCode(String name) {
    return '$name (Collection Head) gets a code to approve it.';
  }

  @override
  String get deleteYourAccount => 'Delete your account?';

  @override
  String get actionPermanent => 'This action is permanent.';

  @override
  String get loseAccess => 'You will lose access to the mobile application.';

  @override
  String get dataRemoved => 'Your name and number are removed from the app.';

  @override
  String get cannotUndo => 'This action cannot be undone.';

  @override
  String get enterTheCode => 'Enter the code';

  @override
  String codeSentTo(String name, String phone) {
    return 'We sent a code to $name (Collection Head), who approves it ($phone).';
  }

  @override
  String get verify => 'Verify';

  @override
  String get resendCode => 'Didn’t get the code? Resend';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get accountDeletedMessage =>
      'You are signed out of this phone. Your visits and registrations stay with the office.';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get earlierThisWeek => 'Earlier';

  @override
  String get noNotificationsTitle => 'No notifications';

  @override
  String get noNotificationsMessage =>
      'Approvals, answers to your requests and follow-up reminders show here.';

  @override
  String get callSupport => 'Call Support';

  @override
  String get callSupportHelp => 'Available 24/7 for field issues';

  @override
  String get instantHelp => 'Instant Help';

  @override
  String get instantHelpHelp => 'Chat with a support agent';

  @override
  String get commonQuestions => 'Common questions';

  @override
  String get faqNotSentQ =>
      'A visit or registration didn’t send. What do I do?';

  @override
  String get faqNotSentA =>
      'Open Sync status in the side drawer and tap Sync now. Until then it stays safe on this phone; nothing is lost.';

  @override
  String get faqRejectedQ => 'How do I fix a rejected registration?';

  @override
  String get faqRejectedA =>
      'Open My registrations › Rejected, then Edit and resubmit.';

  @override
  String get faqNeedsQ => 'What does a registration need?';

  @override
  String get faqNeedsA =>
      'The business, the person at the pickup point, the pin, the warehouse, the schedule and the material. GSTIN and PAN only if they have one.';

  @override
  String get faqRequestsQ => 'Where are my requests to the supervisor?';

  @override
  String get faqRequestsA => 'Home › Ask for approval › My requests.';

  @override
  String get faqGpsQ => 'Can I register a source without GPS?';

  @override
  String get faqGpsA => 'Yes. Place the pin by hand on the gate on the map.';

  @override
  String visitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visits',
      one: '1 visit',
    );
    return '$_temp0';
  }

  @override
  String registrationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrations',
      one: '1 registration',
    );
    return '$_temp0';
  }

  @override
  String changesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes',
      one: '1 change',
    );
    return '$_temp0';
  }

  @override
  String get stateZeroKg => '0 kg';

  @override
  String get stateMissed => 'Missed';

  @override
  String logVisitStep(int step, int total, String name) {
    return 'Step $step of $total · $name';
  }

  @override
  String get visitStepDetails => 'Visit details';

  @override
  String get comingSoonTitle => 'Coming Soon';

  @override
  String get noPickupsPlannedTitle => 'No Pickups Yet';

  @override
  String get requestNotSent => 'Request Not Sent';

  @override
  String get requestNotSentMessage => 'Please try again.';

  @override
  String get noSupervisorForPoint =>
      'This pickup point has no Pickup Supervisor yet. Send it to the Collection Head.';

  @override
  String get requestPausePickups => 'Pause pickups';

  @override
  String get requestPointDetails => 'Pickup point details';

  @override
  String get requestComplaint => 'Complaint';

  @override
  String get answer => 'Answer';

  @override
  String get answerSheetTitle => 'Answer the complaint';

  @override
  String get answerReplyHint => 'Write your answer';

  @override
  String get answerAndSend => 'Send answer';

  @override
  String get answeredToastTitle => 'Complaint Answered!';

  @override
  String answeredToastMessage(String source) {
    return '$source sees your answer.';
  }

  @override
  String get statusAnswered => 'Answered';

  @override
  String get pauseNone => 'No pause now';

  @override
  String pauseRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String pauseUntilResumed(String from) {
    return 'From $from, until resumed';
  }

  @override
  String get reqReasonHours => 'Business hours changed';

  @override
  String get reqReasonMore => 'More waste';

  @override
  String get reqReasonLess => 'Less waste';

  @override
  String get reqReasonClosed => 'Closed or renovation';

  @override
  String get reqReasonFestival => 'Festival or holiday';

  @override
  String get reqReasonOther => 'Other';

  @override
  String get aboutMissed => 'Missed pickup';

  @override
  String get aboutStaff => 'Staff behaviour';

  @override
  String get aboutWeight => 'Wrong weight';

  @override
  String get aboutFeedback => 'Feedback or suggestion';

  @override
  String get complaintAbout => 'What it is about';

  @override
  String get complaintWhat => 'What happened';

  @override
  String get complaintPickup => 'Pickup';

  @override
  String get complaintPhoto => 'A photo is attached';

  @override
  String get yourReply => 'Your reply';

  @override
  String get inboxTabEmptyTitle => 'Nothing here';

  @override
  String get inboxTabEmptyMessage => 'This list is empty right now.';

  @override
  String get decisionNotSaved => 'Decision Not Saved';

  @override
  String recommendedByName(String name) {
    return 'Recommended by $name';
  }

  @override
  String lastPickupOn(String date) {
    return 'Last pickup $date';
  }

  @override
  String get noPickupYetLine => 'No pickup yet';

  @override
  String get statusPaused => 'Paused';

  @override
  String get categoryBiWeekly => 'Bi-weekly';

  @override
  String get categoryMonthly => 'Monthly';

  @override
  String get categoryOneTime => 'One time';

  @override
  String get pickupNotCancelled => 'Pickup Not Cancelled';

  @override
  String numberOnly(String number) {
    return '$number';
  }

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get gstinInvalid => 'A GSTIN has 15 characters, like 24ABCDE1234F1Z5.';

  @override
  String get panInvalid => 'A PAN has 10 characters, like ABCDE1234F.';

  @override
  String get gstinPanMismatch => 'This PAN is not the one inside the GSTIN.';

  @override
  String get upiInvalid => 'Enter a UPI ID like name@bank.';

  @override
  String get accountInvalid => 'Enter 6 to 20 digits.';

  @override
  String get ifscInvalid => 'Enter an IFSC like SBIN0001234.';

  @override
  String get dateHasPassed => 'This day has passed. Choose a new one.';

  @override
  String get endDateInvalid =>
      'Choose a day after the start, at most 60 days later.';

  @override
  String get endTimeInvalid => 'The end time must be after the start time.';

  @override
  String get visitNotSaved => 'Visit Not Saved';

  @override
  String get registrationNotSent => 'Registration Not Sent';

  @override
  String get couldNotOpen => 'Could Not Open';

  @override
  String get locationNotFound => 'Location Not Found';

  @override
  String get locationNotFoundMessage =>
      'Turn on location for this app and try again.';

  @override
  String get noMatchTitle => 'Nothing matches';

  @override
  String get noVisitsMatch => 'No visit under this filter or search.';

  @override
  String get noRegistrationsMatch =>
      'No registration under this filter or search.';

  @override
  String get filterNewThisWeek => 'New this week';

  @override
  String get leadRegistered => 'Registered as a source';

  @override
  String get pointNotOnPhoneTitle => 'Pickup Point Not Found';

  @override
  String get pointNotOnPhoneMessage =>
      'It is not on this phone yet. Sync and try again.';

  @override
  String get decisionRefusedTitle => 'Request Not Approved';

  @override
  String get stateCancelled => 'Cancelled';

  @override
  String get skipSourceClosed => 'Pickup point closed';

  @override
  String get skipHoliday => 'Holiday';

  @override
  String get skipSourceAsked => 'They asked to skip';

  @override
  String get skipVehicle => 'Vehicle not available';

  @override
  String get skipCapacity => 'Vehicle full';

  @override
  String get skipTime => 'Not enough time';

  @override
  String get cancelShifted => 'Moved to another place';

  @override
  String lastSyncedHours(int count) {
    return 'Last synced $count h ago';
  }

  @override
  String get scheduleNow => 'Schedule now';

  @override
  String get patternWeekdays => 'Weekdays (Mon–Sat)';

  @override
  String get patternAlternate => 'Alternate days';

  @override
  String get patternBiWeekly => 'Bi-weekly (every 2 weeks)';

  @override
  String get patternMonthly => 'Monthly (choose dates)';

  @override
  String get datesLabel => 'Dates';

  @override
  String get lastDay => 'Last day';

  @override
  String get monthDaysNote =>
      'A month without the date you pick uses its last day.';

  @override
  String get addAnotherTime => 'Add another time';

  @override
  String get removeTime => 'Remove this time';

  @override
  String get timesOverlap => 'Two times cannot overlap.';

  @override
  String get scheduleDateNote =>
      'The new schedule can start today or on any later day.';

  @override
  String get moreOptions => 'More options';

  @override
  String get holidaysSkip => 'Holidays: skip';

  @override
  String get holidaysNextDay => 'Holidays: next working day';

  @override
  String get extraAllowed => 'Extra pickups allowed';

  @override
  String get extraNotAllowed => 'No extra pickups';

  @override
  String endsOnDay(String date) {
    return 'Ends on $date';
  }

  @override
  String get endsOnOptional => 'Ends on (optional)';

  @override
  String get endsOnLabel => 'Ends on';

  @override
  String get noEndDate => 'No end date';

  @override
  String get removeEndDate => 'Remove the end date';

  @override
  String get endBeforeStart => 'Choose a day after the start.';

  @override
  String get onHoliday => 'On a warehouse holiday';

  @override
  String get holidaySkip => 'Skip the pickup';

  @override
  String get holidayNextDay => 'Next working day';

  @override
  String get planExtraHelp => 'You and the source can ask for one more.';

  @override
  String get oneTimePlanNote =>
      'One pickup on this date, then no regular pickups. To stop for a while instead, use Pause pickups.';

  @override
  String newScheduleFrom(String date) {
    return 'New schedule from $date';
  }

  @override
  String nextPickupsOn(String days) {
    return 'Next pickups: $days';
  }

  @override
  String get scheduleKeepsNote =>
      'Pickups already moved, skipped or asked for as extra stay as they are.';

  @override
  String replacesPlanned(String date) {
    return 'This takes the place of the change planned from $date.';
  }

  @override
  String get saveSchedule => 'Save the schedule';

  @override
  String get scheduleChangedTitle => 'Schedule changed';

  @override
  String scheduleChangedLater(String source, String date, String supervisor) {
    return '$source’s new schedule starts on $date. Until then its pickups stay as they are. $supervisor is told to check the route.';
  }

  @override
  String scheduleChangedToday(String source, String supervisor) {
    return '$source’s new schedule starts today. $supervisor is told to check the route.';
  }

  @override
  String get scheduleNotSaved => 'Schedule Not Saved';

  @override
  String plannedFrom(String date, String summary) {
    return 'From $date: $summary';
  }

  @override
  String get everyDay => 'Every day';

  @override
  String get everyDayButSunday => 'Every day except Sun';

  @override
  String get everyTwoDays => 'Every 2 days';

  @override
  String everyDays(String days) {
    return 'Every $days';
  }

  @override
  String everyTwoWeeksOn(String days) {
    return 'Every 2 weeks on $days';
  }

  @override
  String everyMonthOn(String dates) {
    return 'Every month on the $dates';
  }

  @override
  String get lastDayInList => 'last day';

  @override
  String oneTimeOn(String date) {
    return 'One time, on $date';
  }

  @override
  String listAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String dayRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String get changePauseTitle => 'Change the pause';

  @override
  String get pausePlanned => 'Pause planned';

  @override
  String get pausedNow => 'Paused now';

  @override
  String get pauseUntilLabel => 'Until';

  @override
  String get untilDate => 'A date';

  @override
  String get untilResumed => 'Until resumed';

  @override
  String get pauseHasBegun => 'The pause has begun, so its first day stays.';

  @override
  String get pauseDateNote => 'Pickups can pause from today or any later day.';

  @override
  String pauseOverlap(String range) {
    return 'Already paused: $range. Pick other days, or change that pause.';
  }

  @override
  String get addNote => 'Add a note';

  @override
  String get noteTooShort => 'Write at least 3 letters.';

  @override
  String noPickupsOn(String days) {
    return 'No pickups on $days';
  }

  @override
  String noPickupsInRange(String range) {
    return 'No pickups: $range';
  }

  @override
  String get noneInPause => 'No regular pickup falls on these days';

  @override
  String noPickupsFromUntilResumed(String date) {
    return 'No pickups from $date until you resume them';
  }

  @override
  String get noPickupsFromToday =>
      'No pickups from today until you resume them';

  @override
  String pickupsStartAgain(String date) {
    return 'Pickups start again on $date';
  }

  @override
  String pickupsCancelled(String days) {
    return 'Cancelled: $days';
  }

  @override
  String pickupsCancelledCount(String count) {
    return 'Planned pickups cancelled: $count';
  }

  @override
  String pauseEndsOn(String date) {
    return 'The pause ends on $date';
  }

  @override
  String get pauseSavedTitle => 'Pause saved';

  @override
  String get pickupsPausedTitle => 'Pickups paused';

  @override
  String pauseSavedRange(String source, String range, String supervisor) {
    return '$source has no pickups: $range. $supervisor is told.';
  }

  @override
  String pauseSavedOpen(String source, String date, String supervisor) {
    return '$source has no pickups from $date. Resume them on its page when it opens again. $supervisor is told.';
  }

  @override
  String pauseSavedToday(String source, String supervisor) {
    return '$source has no pickups from today. Resume them on its page when it opens again. $supervisor is told.';
  }

  @override
  String get saveChanges => 'Save changes';

  @override
  String get removePause => 'Remove the pause';

  @override
  String get removePauseTitle => 'Remove the pause?';

  @override
  String removePauseMessage(String source) {
    return 'It has not begun yet. $source’s pickups go on as planned.';
  }

  @override
  String get resumePickups => 'Resume pickups';

  @override
  String get resumeTitle => 'Resume pickups?';

  @override
  String resumeMessage(String source, String pickup) {
    return 'The pause ends now. $source’s next pickup is $pickup.';
  }

  @override
  String resumeMessagePlain(String source) {
    return 'The pause ends now and $source’s pickups start again from today.';
  }

  @override
  String get resumeShort => 'Resume';

  @override
  String get removeShort => 'Remove';

  @override
  String get resumedTitle => 'Pickups resumed';

  @override
  String resumedMessage(String source, String pickup) {
    return '$source’s next pickup is $pickup.';
  }

  @override
  String resumedMessagePlain(String source) {
    return '$source’s pickups start again from today.';
  }

  @override
  String get pauseChangedTitle => 'Pause Changed';

  @override
  String get pauseRemovedTitle => 'Pause Removed';

  @override
  String get pauseNotSaved => 'Pause Not Saved';

  @override
  String sinceUntilResumed(String date) {
    return 'Since $date, until resumed';
  }

  @override
  String pausedTill(String date) {
    return 'Till $date';
  }

  @override
  String get noPickupsPaused => 'No pickups while it is paused.';

  @override
  String get paymentNow => 'Payment now';

  @override
  String get newTerms => 'New terms';

  @override
  String get rateLabel => 'Rate';

  @override
  String get oneRate => 'One rate';

  @override
  String get ratePerItem => 'A rate per item';

  @override
  String get itemRateHint => '₹ per kg';

  @override
  String get paymentDay => 'Payment day';

  @override
  String get lastDayOfMonth => 'Last day of the month';

  @override
  String dayOfMonth(String day) {
    return 'Day $day of the month';
  }

  @override
  String get paidBy => 'Paid by';

  @override
  String get amountEachDay => 'Amount each payment day';

  @override
  String get bankNameOptional => 'Bank name (optional)';

  @override
  String newTermsFrom(String date) {
    return 'New terms from $date';
  }

  @override
  String payEvery(String day) {
    return 'every $day';
  }

  @override
  String payOnMonthDay(String day) {
    return 'on day $day of every month';
  }

  @override
  String get payOnLastDay => 'on the last day of every month';

  @override
  String get byCash => 'in cash';

  @override
  String get byUpi => 'by UPI';

  @override
  String get byBank => 'to the bank';

  @override
  String get byItem => 'by item';

  @override
  String paidPlan(String what, String when, String method) {
    return 'Paid $what, $when, $method';
  }

  @override
  String get termsDateNote =>
      'The new terms can start today or on any later day.';

  @override
  String get savePaymentTerms => 'Save payment terms';

  @override
  String get termsSavedTitle => 'Payment terms saved';

  @override
  String termsSavedLater(String source, String date) {
    return '$source’s new terms start on $date. Until then the payment stays as it is.';
  }

  @override
  String termsSavedToday(String source) {
    return '$source’s new terms start today.';
  }

  @override
  String get termsNotSaved => 'Payment Terms Not Saved';
}
