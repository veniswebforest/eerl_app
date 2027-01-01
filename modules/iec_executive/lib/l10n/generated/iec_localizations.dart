import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'iec_localizations_en.dart';
import 'iec_localizations_gu.dart';
import 'iec_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of IecLocalizations
/// returned by `IecLocalizations.of(context)`.
///
/// Applications need to include `IecLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/iec_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: IecLocalizations.localizationsDelegates,
///   supportedLocales: IecLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the IecLocalizations.supportedLocales
/// property.
abstract class IecLocalizations {
  IecLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static IecLocalizations of(BuildContext context) {
    return Localizations.of<IecLocalizations>(context, IecLocalizations)!;
  }

  static const LocalizationsDelegate<IecLocalizations> delegate =
      _IecLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
  ];

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @openMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get openMenu;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @onlineStatus.
  ///
  /// In en, this message translates to:
  /// **'You’re Online'**
  String get onlineStatus;

  /// No description provided for @lastSyncedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Last synced just now'**
  String get lastSyncedJustNow;

  /// No description provided for @lastSyncedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Last synced {count} min ago'**
  String lastSyncedMinutes(int count);

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get syncNow;

  /// No description provided for @todaysSummary.
  ///
  /// In en, this message translates to:
  /// **'Today’s summary'**
  String get todaysSummary;

  /// No description provided for @newLeadsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'New leads this week'**
  String get newLeadsThisWeek;

  /// No description provided for @followUpsDueToday.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups due today'**
  String get followUpsDueToday;

  /// No description provided for @waitingForApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get waitingForApproval;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @collectionHead.
  ///
  /// In en, this message translates to:
  /// **'Collection Head'**
  String get collectionHead;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @inbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inbox;

  /// No description provided for @inboxToApprove.
  ///
  /// In en, this message translates to:
  /// **'{count} to approve'**
  String inboxToApprove(int count);

  /// No description provided for @inboxComplaints.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} complaint} other{{count} complaints}}'**
  String inboxComplaints(int count);

  /// No description provided for @inboxEscalations.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} escalation} other{{count} escalations}}'**
  String inboxEscalations(int count);

  /// No description provided for @inboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting yet'**
  String get inboxEmpty;

  /// No description provided for @openInbox.
  ///
  /// In en, this message translates to:
  /// **'Open Inbox'**
  String get openInbox;

  /// No description provided for @myPickupPoints.
  ///
  /// In en, this message translates to:
  /// **'My pickup points'**
  String get myPickupPoints;

  /// No description provided for @pickupPointsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} pickup point} other{{count} pickup points}}'**
  String pickupPointsCount(int count);

  /// No description provided for @pickupPointsRegistered.
  ///
  /// In en, this message translates to:
  /// **'{count} registered by you'**
  String pickupPointsRegistered(int count);

  /// No description provided for @pickupPointsNeedAttention.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} needs your attention} other{{count} need your attention}}'**
  String pickupPointsNeedAttention(int count);

  /// No description provided for @pickupPointsEmpty.
  ///
  /// In en, this message translates to:
  /// **'None yet · they show up once your registrations are approved'**
  String get pickupPointsEmpty;

  /// No description provided for @seeMyPickupPoints.
  ///
  /// In en, this message translates to:
  /// **'See my pickup points'**
  String get seeMyPickupPoints;

  /// No description provided for @askForApproval.
  ///
  /// In en, this message translates to:
  /// **'Ask for approval'**
  String get askForApproval;

  /// No description provided for @askForApprovalDescription.
  ///
  /// In en, this message translates to:
  /// **'Ask the supervisor or the Collection Head'**
  String get askForApprovalDescription;

  /// No description provided for @myRequests.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get myRequests;

  /// No description provided for @newRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get newRequest;

  /// No description provided for @logVisit.
  ///
  /// In en, this message translates to:
  /// **'Log a visit'**
  String get logVisit;

  /// No description provided for @logVisitDescription.
  ///
  /// In en, this message translates to:
  /// **'A new lead or a follow-up visit'**
  String get logVisitDescription;

  /// No description provided for @registerSource.
  ///
  /// In en, this message translates to:
  /// **'Register a source'**
  String get registerSource;

  /// No description provided for @registerSourceDescription.
  ///
  /// In en, this message translates to:
  /// **'For a business that agreed today'**
  String get registerSourceDescription;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMyVisits.
  ///
  /// In en, this message translates to:
  /// **'My visits'**
  String get navMyVisits;

  /// No description provided for @navMyRegistrations.
  ///
  /// In en, this message translates to:
  /// **'My registrations'**
  String get navMyRegistrations;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'This screen is coming soon.'**
  String get comingSoon;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @drawerSyncStatus.
  ///
  /// In en, this message translates to:
  /// **'Sync status'**
  String get drawerSyncStatus;

  /// No description provided for @drawerHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get drawerHelpSupport;

  /// No description provided for @drawerLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get drawerLogout;

  /// No description provided for @drawerPoweredBy.
  ///
  /// In en, this message translates to:
  /// **'Powered by Eco Vision'**
  String get drawerPoweredBy;

  /// No description provided for @iecExecutiveRole.
  ///
  /// In en, this message translates to:
  /// **'IEC Executive'**
  String get iecExecutiveRole;

  /// No description provided for @inboxSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From your sources and their Pickup Supervisor'**
  String get inboxSubtitle;

  /// No description provided for @inboxTabToApprove.
  ///
  /// In en, this message translates to:
  /// **'To approve'**
  String get inboxTabToApprove;

  /// No description provided for @inboxTabComplaints.
  ///
  /// In en, this message translates to:
  /// **'Complaints'**
  String get inboxTabComplaints;

  /// No description provided for @inboxTabEscalations.
  ///
  /// In en, this message translates to:
  /// **'Escalations'**
  String get inboxTabEscalations;

  /// No description provided for @inboxTabRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get inboxTabRecommendations;

  /// No description provided for @inboxTabDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get inboxTabDone;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get statusWaiting;

  /// No description provided for @requestScheduleChange.
  ///
  /// In en, this message translates to:
  /// **'Schedule change'**
  String get requestScheduleChange;

  /// No description provided for @requestLocationChange.
  ///
  /// In en, this message translates to:
  /// **'Location change'**
  String get requestLocationChange;

  /// No description provided for @requestPersonAtPickupPoint.
  ///
  /// In en, this message translates to:
  /// **'Person at the pickup point'**
  String get requestPersonAtPickupPoint;

  /// No description provided for @requestSentOn.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String requestSentOn(String date);

  /// No description provided for @inboxEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to approve'**
  String get inboxEmptyTitle;

  /// No description provided for @inboxEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'When a source asks to change its pickups, address or contact person, it shows up here.'**
  String get inboxEmptyMessage;

  /// No description provided for @askedBy.
  ///
  /// In en, this message translates to:
  /// **'Asked by'**
  String get askedBy;

  /// No description provided for @sentLabel.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sentLabel;

  /// No description provided for @whatChanges.
  ///
  /// In en, this message translates to:
  /// **'What changes'**
  String get whatChanges;

  /// No description provided for @changeNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get changeNow;

  /// No description provided for @changeAskedFor.
  ///
  /// In en, this message translates to:
  /// **'Asked for'**
  String get changeAskedFor;

  /// No description provided for @reasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reasonLabel;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteLabel;

  /// No description provided for @fromLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromLabel;

  /// No description provided for @categoryWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get categoryWeekly;

  /// No description provided for @categoryDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get categoryDaily;

  /// No description provided for @scheduleApproveInfo.
  ///
  /// In en, this message translates to:
  /// **'If you approve, {name} (Pickup Supervisor) is told to check the {route} route.'**
  String scheduleApproveInfo(String name, String route);

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @metersApart.
  ///
  /// In en, this message translates to:
  /// **'{meters} m apart'**
  String metersApart(int meters);

  /// No description provided for @mapLegendNow.
  ///
  /// In en, this message translates to:
  /// **'Now · {place}'**
  String mapLegendNow(String place);

  /// No description provided for @mapLegendAsked.
  ///
  /// In en, this message translates to:
  /// **'Asked for · {place}, {meters} m away'**
  String mapLegendAsked(String place, int meters);

  /// No description provided for @viewOnMap.
  ///
  /// In en, this message translates to:
  /// **'View on map'**
  String get viewOnMap;

  /// No description provided for @newAddress.
  ///
  /// In en, this message translates to:
  /// **'New address'**
  String get newAddress;

  /// No description provided for @fromNewPin.
  ///
  /// In en, this message translates to:
  /// **'From the new pin'**
  String get fromNewPin;

  /// No description provided for @areaAndSupervisorUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Area: {area} (no change) · Pickup Supervisor: {name} (no change)'**
  String areaAndSupervisorUnchanged(String area, String name);

  /// No description provided for @checkNewPin.
  ///
  /// In en, this message translates to:
  /// **'Check the new pin on your next visit if you’re not sure. The driver’s phone will look for the stop at this pin.'**
  String get checkNewPin;

  /// No description provided for @approvedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request approved'**
  String get approvedTitle;

  /// No description provided for @approvedMessage.
  ///
  /// In en, this message translates to:
  /// **'{source} sees it in My requests.'**
  String approvedMessage(String source);

  /// No description provided for @approvedScheduleExtra.
  ///
  /// In en, this message translates to:
  /// **'{name} (Pickup Supervisor) is told to check the {route} route.'**
  String approvedScheduleExtra(String name, String route);

  /// No description provided for @approvedLocationExtra.
  ///
  /// In en, this message translates to:
  /// **'The driver’s phone looks for the stop at the new pin from tomorrow.'**
  String get approvedLocationExtra;

  /// No description provided for @backToInbox.
  ///
  /// In en, this message translates to:
  /// **'Back to Inbox'**
  String get backToInbox;

  /// No description provided for @declineSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline the request'**
  String get declineSheetTitle;

  /// No description provided for @declineSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{source} sees your reply in My requests.'**
  String declineSheetSubtitle(String source);

  /// No description provided for @declineReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Write your reply'**
  String get declineReplyHint;

  /// No description provided for @declineAndReply.
  ///
  /// In en, this message translates to:
  /// **'Decline and reply'**
  String get declineAndReply;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @declinedToastTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Declined!'**
  String get declinedToastTitle;

  /// No description provided for @declinedToastMessage.
  ///
  /// In en, this message translates to:
  /// **'{source} sees your reply.'**
  String declinedToastMessage(String source);

  /// No description provided for @pickupPointsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Registered by you or assigned to you'**
  String get pickupPointsSubtitle;

  /// No description provided for @searchByNameOrArea.
  ///
  /// In en, this message translates to:
  /// **'Search by name or area'**
  String get searchByNameOrArea;

  /// No description provided for @registeredByMeTab.
  ///
  /// In en, this message translates to:
  /// **'Registered by me · {count}'**
  String registeredByMeTab(int count);

  /// No description provided for @assignedToMeTab.
  ///
  /// In en, this message translates to:
  /// **'Assigned to me · {count}'**
  String assignedToMeTab(int count);

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @categoryOnCall.
  ///
  /// In en, this message translates to:
  /// **'On call'**
  String get categoryOnCall;

  /// No description provided for @materialSorted.
  ///
  /// In en, this message translates to:
  /// **'Sorted'**
  String get materialSorted;

  /// No description provided for @materialMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get materialMixed;

  /// No description provided for @lastPickup.
  ///
  /// In en, this message translates to:
  /// **'Last pickup {date} · {kg} kg'**
  String lastPickup(String date, String kg);

  /// No description provided for @requestsWaitingForYou.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} request waiting for you} other{{count} requests waiting for you}}'**
  String requestsWaitingForYou(int count);

  /// No description provided for @missedPickupsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} missed pickup this week} other{{count} missed pickups this week}}'**
  String missedPickupsThisWeek(int count);

  /// No description provided for @noOpenIssues.
  ///
  /// In en, this message translates to:
  /// **'No open issues'**
  String get noOpenIssues;

  /// No description provided for @personAtPickupPoint.
  ///
  /// In en, this message translates to:
  /// **'Person at the pickup point'**
  String get personAtPickupPoint;

  /// No description provided for @pickupSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Pickup Supervisor'**
  String get pickupSupervisor;

  /// No description provided for @registeredBy.
  ///
  /// In en, this message translates to:
  /// **'Registered by {name}'**
  String registeredBy(String name);

  /// No description provided for @noPickupPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'No pickup points yet'**
  String get noPickupPointsTitle;

  /// No description provided for @noPickupPointsMessage.
  ///
  /// In en, this message translates to:
  /// **'Sources you register show up here once approved, with any pickup points assigned to you.'**
  String get noPickupPointsMessage;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No pickup point matches your search.'**
  String get noSearchResults;

  /// No description provided for @askApprovalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing changes until they approve'**
  String get askApprovalSubtitle;

  /// No description provided for @pickupPointLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup point'**
  String get pickupPointLabel;

  /// No description provided for @sendToLabel.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get sendToLabel;

  /// No description provided for @whatForLabel.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get whatForLabel;

  /// No description provided for @kindStartPickups.
  ///
  /// In en, this message translates to:
  /// **'Start pickups'**
  String get kindStartPickups;

  /// No description provided for @kindPausePickups.
  ///
  /// In en, this message translates to:
  /// **'Pause pickups'**
  String get kindPausePickups;

  /// No description provided for @kindRouteOrVehicle.
  ///
  /// In en, this message translates to:
  /// **'Route or vehicle'**
  String get kindRouteOrVehicle;

  /// No description provided for @kindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get kindOther;

  /// No description provided for @toLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toLabel;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @detailsAndReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Details and reason'**
  String get detailsAndReasonLabel;

  /// No description provided for @detailsHint.
  ///
  /// In en, this message translates to:
  /// **'Write the details'**
  String get detailsHint;

  /// No description provided for @detailsRequired.
  ///
  /// In en, this message translates to:
  /// **'Write the details and reason.'**
  String get detailsRequired;

  /// No description provided for @supervisorGetsIt.
  ///
  /// In en, this message translates to:
  /// **'{name} gets it in the app. You’ll see the reply in My requests.'**
  String supervisorGetsIt(String name);

  /// No description provided for @headGetsIt.
  ///
  /// In en, this message translates to:
  /// **'{name} gets it. You’ll see the reply in My requests.'**
  String headGetsIt(String name);

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @requestSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get requestSentTitle;

  /// No description provided for @requestSentToSupervisor.
  ///
  /// In en, this message translates to:
  /// **'{name} (Pickup Supervisor) gets it in the app. You’ll see the reply in My requests.'**
  String requestSentToSupervisor(String name);

  /// No description provided for @requestSentToHead.
  ///
  /// In en, this message translates to:
  /// **'{name} (Collection Head) gets it. You’ll see the reply in My requests.'**
  String requestSentToHead(String name);

  /// No description provided for @seeMyRequests.
  ///
  /// In en, this message translates to:
  /// **'See my requests'**
  String get seeMyRequests;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @myRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'To the Pickup Supervisor and the Collection Head'**
  String get myRequestsSubtitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get statusDeclined;

  /// No description provided for @withSupervisor.
  ///
  /// In en, this message translates to:
  /// **'With {name} (Pickup Supervisor) · Follow-ups: {count}'**
  String withSupervisor(String name, int count);

  /// No description provided for @withHead.
  ///
  /// In en, this message translates to:
  /// **'With {name} (Collection Head) · Follow-ups: {count}'**
  String withHead(String name, int count);

  /// No description provided for @requestReply.
  ///
  /// In en, this message translates to:
  /// **'{name}: “{reply}”'**
  String requestReply(String name, String reply);

  /// No description provided for @sentToday.
  ///
  /// In en, this message translates to:
  /// **'Sent today'**
  String get sentToday;

  /// No description provided for @sentOn.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String sentOn(String date);

  /// No description provided for @followUp.
  ///
  /// In en, this message translates to:
  /// **'Follow up'**
  String get followUp;

  /// No description provided for @escalateAfter.
  ///
  /// In en, this message translates to:
  /// **'Escalate after {count}'**
  String escalateAfter(int count);

  /// No description provided for @escalate.
  ///
  /// In en, this message translates to:
  /// **'Escalate'**
  String get escalate;

  /// No description provided for @followUpSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow-up sent'**
  String get followUpSentTitle;

  /// No description provided for @followUpSentMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} is reminded.'**
  String followUpSentMessage(String name);

  /// No description provided for @escalatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Escalated'**
  String get escalatedTitle;

  /// No description provided for @escalatedMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} gets it now.'**
  String escalatedMessage(String name);

  /// No description provided for @noRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get noRequestsTitle;

  /// No description provided for @noRequestsMessage.
  ///
  /// In en, this message translates to:
  /// **'When you ask {name} or a Pickup Supervisor for approval, it shows up here with the answer.'**
  String noRequestsMessage(String name);

  /// No description provided for @noRequestsInFilter.
  ///
  /// In en, this message translates to:
  /// **'No requests here.'**
  String get noRequestsInFilter;

  /// No description provided for @myVisitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Leads you met and their follow-ups'**
  String get myVisitsSubtitle;

  /// No description provided for @followUpsDue.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups due'**
  String get followUpsDue;

  /// No description provided for @filterClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get filterClosed;

  /// No description provided for @logVisitCardDescription.
  ///
  /// In en, this message translates to:
  /// **'A new lead or a follow-up visit'**
  String get logVisitCardDescription;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @leadNew.
  ///
  /// In en, this message translates to:
  /// **'New lead'**
  String get leadNew;

  /// No description provided for @outcomeInterested.
  ///
  /// In en, this message translates to:
  /// **'Interested'**
  String get outcomeInterested;

  /// No description provided for @outcomeNeedsFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Needs follow-up'**
  String get outcomeNeedsFollowUp;

  /// No description provided for @outcomeNotInterested.
  ///
  /// In en, this message translates to:
  /// **'Not interested'**
  String get outcomeNotInterested;

  /// No description provided for @closedNotInterested.
  ///
  /// In en, this message translates to:
  /// **'Closed · not interested'**
  String get closedNotInterested;

  /// No description provided for @followUpToday.
  ///
  /// In en, this message translates to:
  /// **'Follow-up today'**
  String get followUpToday;

  /// No description provided for @followUpOn.
  ///
  /// In en, this message translates to:
  /// **'Follow-up {date}'**
  String followUpOn(String date);

  /// No description provided for @followUpOverdue.
  ///
  /// In en, this message translates to:
  /// **'Follow-up overdue · {date}'**
  String followUpOverdue(String date);

  /// No description provided for @noVisitsTitle.
  ///
  /// In en, this message translates to:
  /// **'No visits yet'**
  String get noVisitsTitle;

  /// No description provided for @noVisitsMessage.
  ///
  /// In en, this message translates to:
  /// **'Each business you visit shows up here once you log the visit, with its follow-ups.'**
  String get noVisitsMessage;

  /// No description provided for @noVisitsHere.
  ///
  /// In en, this message translates to:
  /// **'No visits here.'**
  String get noVisitsHere;

  /// No description provided for @logVisitStepSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A new lead or a visit to one you know'**
  String get logVisitStepSubtitle;

  /// No description provided for @businessNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get businessNameLabel;

  /// No description provided for @businessNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter business name'**
  String get businessNameHint;

  /// No description provided for @typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get typeLabel;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @contactPersonLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get contactPersonLabel;

  /// No description provided for @contactPersonHint.
  ///
  /// In en, this message translates to:
  /// **'Enter name'**
  String get contactPersonHint;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role (optional)'**
  String get roleLabel;

  /// No description provided for @mobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobileLabel;

  /// No description provided for @mobileHint.
  ///
  /// In en, this message translates to:
  /// **'Enter mobile number'**
  String get mobileHint;

  /// No description provided for @mobileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile number.'**
  String get mobileInvalid;

  /// No description provided for @mobileAlreadyWith.
  ///
  /// In en, this message translates to:
  /// **'This number is already with {name}.'**
  String mobileAlreadyWith(String name);

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @addressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter address'**
  String get addressHint;

  /// No description provided for @maxCharacters.
  ///
  /// In en, this message translates to:
  /// **'Max {count} Characters'**
  String maxCharacters(int count);

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get useCurrentLocation;

  /// No description provided for @pinSet.
  ///
  /// In en, this message translates to:
  /// **'Pin set · {lat}° N, {lng}° E'**
  String pinSet(String lat, String lng);

  /// No description provided for @pinRequired.
  ///
  /// In en, this message translates to:
  /// **'Set the location pin.'**
  String get pinRequired;

  /// No description provided for @areaFromPin.
  ///
  /// In en, this message translates to:
  /// **'Area (from the pin)'**
  String get areaFromPin;

  /// No description provided for @areaFromPinValue.
  ///
  /// In en, this message translates to:
  /// **'{area} (from the pin)'**
  String areaFromPinValue(String area);

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This is required.'**
  String get fieldRequired;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @typeHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get typeHotel;

  /// No description provided for @typeDairy.
  ///
  /// In en, this message translates to:
  /// **'Dairy'**
  String get typeDairy;

  /// No description provided for @typeHousingSociety.
  ///
  /// In en, this message translates to:
  /// **'Housing society'**
  String get typeHousingSociety;

  /// No description provided for @typeShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get typeShop;

  /// No description provided for @typeOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get typeOffice;

  /// No description provided for @typeInstitution.
  ///
  /// In en, this message translates to:
  /// **'Institution'**
  String get typeInstitution;

  /// No description provided for @typeEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get typeEvent;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get roleStaff;

  /// No description provided for @outcomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get outcomeLabel;

  /// No description provided for @reasonHasBuyer.
  ///
  /// In en, this message translates to:
  /// **'Has a buyer or dealer'**
  String get reasonHasBuyer;

  /// No description provided for @reasonBetterRate.
  ///
  /// In en, this message translates to:
  /// **'Wants a better rate'**
  String get reasonBetterRate;

  /// No description provided for @reasonTooLittleWaste.
  ///
  /// In en, this message translates to:
  /// **'Too little waste'**
  String get reasonTooLittleWaste;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'What was said'**
  String get notesHint;

  /// No description provided for @nextFollowUpDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Next follow-up date'**
  String get nextFollowUpDateLabel;

  /// No description provided for @pastDaysNote.
  ///
  /// In en, this message translates to:
  /// **'Past days can’t be chosen.'**
  String get pastDaysNote;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @photoOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo (optional)'**
  String get photoOptionalLabel;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @photoHelp.
  ///
  /// In en, this message translates to:
  /// **'A photo of the place or its waste.'**
  String get photoHelp;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @checkAndSave.
  ///
  /// In en, this message translates to:
  /// **'Check and save'**
  String get checkAndSave;

  /// No description provided for @businessLabel.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get businessLabel;

  /// No description provided for @areaLabel.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get areaLabel;

  /// No description provided for @nextFollowUpLabel.
  ///
  /// In en, this message translates to:
  /// **'Next follow-up'**
  String get nextFollowUpLabel;

  /// No description provided for @photoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photoLabel;

  /// No description provided for @saveVisit.
  ///
  /// In en, this message translates to:
  /// **'Save visit'**
  String get saveVisit;

  /// No description provided for @saveAndRegister.
  ///
  /// In en, this message translates to:
  /// **'Save and register'**
  String get saveAndRegister;

  /// No description provided for @visitSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Visit saved'**
  String get visitSavedTitle;

  /// No description provided for @visitSavedFollowUp.
  ///
  /// In en, this message translates to:
  /// **'{name}: follow up on {date}. It’s in My visits.'**
  String visitSavedFollowUp(String name, String date);

  /// No description provided for @visitSavedClosed.
  ///
  /// In en, this message translates to:
  /// **'{name} is saved as not interested. It’s in My visits.'**
  String visitSavedClosed(String name);

  /// No description provided for @seeMyVisits.
  ///
  /// In en, this message translates to:
  /// **'See my visits'**
  String get seeMyVisits;

  /// No description provided for @roleSecretary.
  ///
  /// In en, this message translates to:
  /// **'Secretary'**
  String get roleSecretary;

  /// No description provided for @leadDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Lead details'**
  String get leadDetailsTitle;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @dueTodaySuffix.
  ///
  /// In en, this message translates to:
  /// **'{state} · due today'**
  String dueTodaySuffix(String state);

  /// No description provided for @overdueSuffix.
  ///
  /// In en, this message translates to:
  /// **'{state} · overdue'**
  String overdueSuffix(String state);

  /// No description provided for @recommendedByLabel.
  ///
  /// In en, this message translates to:
  /// **'Recommended by'**
  String get recommendedByLabel;

  /// No description provided for @todayDate.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String todayDate(String date);

  /// No description provided for @visitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get visitsTitle;

  /// No description provided for @noteOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptionalLabel;

  /// No description provided for @closedOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Closed on'**
  String get closedOnLabel;

  /// No description provided for @reopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get reopen;

  /// No description provided for @registerSourceButton.
  ///
  /// In en, this message translates to:
  /// **'Register a source'**
  String get registerSourceButton;

  /// No description provided for @updateFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Update follow-up'**
  String get updateFollowUp;

  /// No description provided for @leadLabel.
  ///
  /// In en, this message translates to:
  /// **'Lead'**
  String get leadLabel;

  /// No description provided for @whatWasOutcome.
  ///
  /// In en, this message translates to:
  /// **'What was the outcome?'**
  String get whatWasOutcome;

  /// No description provided for @answerAgreed.
  ///
  /// In en, this message translates to:
  /// **'Customer agreed'**
  String get answerAgreed;

  /// No description provided for @answerAgreedHelp.
  ///
  /// In en, this message translates to:
  /// **'Register them as a source now'**
  String get answerAgreedHelp;

  /// No description provided for @answerMoreTime.
  ///
  /// In en, this message translates to:
  /// **'Need more time'**
  String get answerMoreTime;

  /// No description provided for @answerMoreTimeHelp.
  ///
  /// In en, this message translates to:
  /// **'Set a new follow-up date'**
  String get answerMoreTimeHelp;

  /// No description provided for @answerNoHelp.
  ///
  /// In en, this message translates to:
  /// **'Close the lead with a reason'**
  String get answerNoHelp;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @closeTheLead.
  ///
  /// In en, this message translates to:
  /// **'Close the lead'**
  String get closeTheLead;

  /// No description provided for @followUpSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow-up set for {date}'**
  String followUpSetTitle(String date);

  /// No description provided for @leadClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} closed'**
  String leadClosedTitle(String name);

  /// No description provided for @leadClosedMessage.
  ///
  /// In en, this message translates to:
  /// **'It’s under Closed. You can reopen it.'**
  String get leadClosedMessage;

  /// No description provided for @fromYourLead.
  ///
  /// In en, this message translates to:
  /// **'From your lead: {name}'**
  String fromYourLead(String name);

  /// No description provided for @fromLeadHelp.
  ///
  /// In en, this message translates to:
  /// **'From your lead. You can change them here.'**
  String get fromLeadHelp;

  /// No description provided for @personSection.
  ///
  /// In en, this message translates to:
  /// **'Person at the pickup point'**
  String get personSection;

  /// No description provided for @personSectionHelp.
  ///
  /// In en, this message translates to:
  /// **'They get the EERL app and log in with this mobile number or email.'**
  String get personSectionHelp;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @roleOnlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleOnlyLabel;

  /// No description provided for @mobileNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumberLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter email'**
  String get emailHint;

  /// No description provided for @locationSection.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationSection;

  /// No description provided for @locationHelp.
  ///
  /// In en, this message translates to:
  /// **'Place the pin on the gate. The driver’s phone finds the stop from it.'**
  String get locationHelp;

  /// No description provided for @warehouseLabel.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get warehouseLabel;

  /// No description provided for @scheduleSection.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleSection;

  /// No description provided for @pickupPatternLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup pattern'**
  String get pickupPatternLabel;

  /// No description provided for @patternWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly (choose days)'**
  String get patternWeekly;

  /// No description provided for @patternOneTime.
  ///
  /// In en, this message translates to:
  /// **'One time'**
  String get patternOneTime;

  /// No description provided for @patternDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get patternDaily;

  /// No description provided for @patternOnCall.
  ///
  /// In en, this message translates to:
  /// **'On call'**
  String get patternOnCall;

  /// No description provided for @categoryFromSchedule.
  ///
  /// In en, this message translates to:
  /// **'Category: {name} (from the schedule)'**
  String categoryFromSchedule(String name);

  /// No description provided for @daysLabel.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get daysLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @timeWindowLabel.
  ///
  /// In en, this message translates to:
  /// **'Time window'**
  String get timeWindowLabel;

  /// No description provided for @windowAnyTime.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get windowAnyTime;

  /// No description provided for @windowMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning 8 am–12 pm'**
  String get windowMorning;

  /// No description provided for @windowAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon 12–4 pm'**
  String get windowAfternoon;

  /// No description provided for @windowEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening 4–7 pm'**
  String get windowEvening;

  /// No description provided for @windowChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose times'**
  String get windowChoose;

  /// No description provided for @timeToLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get timeToLabel;

  /// No description provided for @startingFromLabel.
  ///
  /// In en, this message translates to:
  /// **'Starting from'**
  String get startingFromLabel;

  /// No description provided for @endDateLabel.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDateLabel;

  /// No description provided for @allowExtraTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow extra pickups'**
  String get allowExtraTitle;

  /// No description provided for @allowExtraHelp.
  ///
  /// In en, this message translates to:
  /// **'The Pickup Supervisor can add one when they ask.'**
  String get allowExtraHelp;

  /// No description provided for @nextPickupsCaption.
  ///
  /// In en, this message translates to:
  /// **'Next pickups'**
  String get nextPickupsCaption;

  /// No description provided for @pickupCaption.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickupCaption;

  /// No description provided for @onePickup.
  ///
  /// In en, this message translates to:
  /// **'One pickup: {when}'**
  String onePickup(String when);

  /// No description provided for @materialSection.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get materialSection;

  /// No description provided for @sortedOrMixedLabel.
  ///
  /// In en, this message translates to:
  /// **'Sorted or mixed'**
  String get sortedOrMixedLabel;

  /// No description provided for @sorted.
  ///
  /// In en, this message translates to:
  /// **'Sorted'**
  String get sorted;

  /// No description provided for @mixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get mixed;

  /// No description provided for @itemsLabel.
  ///
  /// In en, this message translates to:
  /// **'Items it gives'**
  String get itemsLabel;

  /// No description provided for @itemsInKg.
  ///
  /// In en, this message translates to:
  /// **'{items} (all in kg)'**
  String itemsInKg(String items);

  /// No description provided for @paymentSection.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get paymentSection;

  /// No description provided for @noPayment.
  ///
  /// In en, this message translates to:
  /// **'No payment'**
  String get noPayment;

  /// No description provided for @perKg.
  ///
  /// In en, this message translates to:
  /// **'Per kg'**
  String get perKg;

  /// No description provided for @fixedAmount.
  ///
  /// In en, this message translates to:
  /// **'Fixed amount'**
  String get fixedAmount;

  /// No description provided for @ratePerKgLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate per kg'**
  String get ratePerKgLabel;

  /// No description provided for @rateHint.
  ///
  /// In en, this message translates to:
  /// **'₹ for every item'**
  String get rateHint;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @amountHint.
  ///
  /// In en, this message translates to:
  /// **'₹ each payment day'**
  String get amountHint;

  /// No description provided for @howOftenLabel.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get howOftenLabel;

  /// No description provided for @howLabel.
  ///
  /// In en, this message translates to:
  /// **'How'**
  String get howLabel;

  /// No description provided for @payMonday.
  ///
  /// In en, this message translates to:
  /// **'Weekly, every Monday'**
  String get payMonday;

  /// No description provided for @paySaturday.
  ///
  /// In en, this message translates to:
  /// **'Weekly, every Saturday'**
  String get paySaturday;

  /// No description provided for @payMonthStart.
  ///
  /// In en, this message translates to:
  /// **'Monthly, on the 1st'**
  String get payMonthStart;

  /// No description provided for @payMonthEnd.
  ///
  /// In en, this message translates to:
  /// **'Monthly, on the last day'**
  String get payMonthEnd;

  /// No description provided for @methodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get methodCash;

  /// No description provided for @methodUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get methodUpi;

  /// No description provided for @methodBank.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get methodBank;

  /// No description provided for @upiIdLabel.
  ///
  /// In en, this message translates to:
  /// **'UPI ID'**
  String get upiIdLabel;

  /// No description provided for @bankNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank name'**
  String get bankNameLabel;

  /// No description provided for @accountNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Account holder'**
  String get accountNameLabel;

  /// No description provided for @accountNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get accountNumberLabel;

  /// No description provided for @ifscLabel.
  ///
  /// In en, this message translates to:
  /// **'IFSC'**
  String get ifscLabel;

  /// No description provided for @noPaymentSummary.
  ///
  /// In en, this message translates to:
  /// **'No payment: we collect free of charge'**
  String get noPaymentSummary;

  /// No description provided for @perKgFigure.
  ///
  /// In en, this message translates to:
  /// **'₹{rate} per kg'**
  String perKgFigure(String rate);

  /// No description provided for @paidSummary.
  ///
  /// In en, this message translates to:
  /// **'Paid {what} · {when} · {method}'**
  String paidSummary(String what, String when, String method);

  /// No description provided for @documentsSection.
  ///
  /// In en, this message translates to:
  /// **'Documents (optional)'**
  String get documentsSection;

  /// No description provided for @documentsHelp.
  ///
  /// In en, this message translates to:
  /// **'GSTIN, PAN and the agreement'**
  String get documentsHelp;

  /// No description provided for @documentsHelpShort.
  ///
  /// In en, this message translates to:
  /// **'GSTIN and PAN'**
  String get documentsHelpShort;

  /// No description provided for @stillToFill.
  ///
  /// In en, this message translates to:
  /// **'Still to fill: {sections}'**
  String stillToFill(String sections);

  /// No description provided for @gstinLabel.
  ///
  /// In en, this message translates to:
  /// **'GSTIN (if they have one)'**
  String get gstinLabel;

  /// No description provided for @panLabel.
  ///
  /// In en, this message translates to:
  /// **'PAN (if they have one)'**
  String get panLabel;

  /// No description provided for @agreementSection.
  ///
  /// In en, this message translates to:
  /// **'Agreement (optional)'**
  String get agreementSection;

  /// No description provided for @agreementHelp.
  ///
  /// In en, this message translates to:
  /// **'If there is one. The source sees “Agreement till” in the app.'**
  String get agreementHelp;

  /// No description provided for @uploadAgreement.
  ///
  /// In en, this message translates to:
  /// **'Upload the agreement'**
  String get uploadAgreement;

  /// No description provided for @fileUploaded.
  ///
  /// In en, this message translates to:
  /// **'{file} · uploaded'**
  String fileUploaded(String file);

  /// No description provided for @agreementTillLabel.
  ///
  /// In en, this message translates to:
  /// **'Agreement till'**
  String get agreementTillLabel;

  /// No description provided for @submitForApproval.
  ///
  /// In en, this message translates to:
  /// **'Submit for approval'**
  String get submitForApproval;

  /// No description provided for @saveAsDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get saveAsDraft;

  /// No description provided for @draftSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved as draft'**
  String get draftSavedTitle;

  /// No description provided for @draftSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Finish it later from My registrations.'**
  String get draftSavedMessage;

  /// No description provided for @sentForApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Sent for approval'**
  String get sentForApprovalTitle;

  /// No description provided for @sentForApprovalMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} waits for the office’s approval. You’ll get a notification; it’s under Waiting for approval in My registrations.'**
  String sentForApprovalMessage(String name);

  /// No description provided for @seeMyRegistrations.
  ///
  /// In en, this message translates to:
  /// **'See my registrations'**
  String get seeMyRegistrations;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @myRegistrationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where each registration stands'**
  String get myRegistrationsSubtitle;

  /// No description provided for @noRegistrationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No registrations yet'**
  String get noRegistrationsTitle;

  /// No description provided for @noRegistrationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Each source you register or save as a draft shows up here with where it stands.'**
  String get noRegistrationsMessage;

  /// No description provided for @noRegistrationsHere.
  ///
  /// In en, this message translates to:
  /// **'No registrations here.'**
  String get noRegistrationsHere;

  /// No description provided for @sentOnDay.
  ///
  /// In en, this message translates to:
  /// **'sent {date}'**
  String sentOnDay(String date);

  /// No description provided for @approvedOnDay.
  ///
  /// In en, this message translates to:
  /// **'approved {date}'**
  String approvedOnDay(String date);

  /// No description provided for @rejectedOnDay.
  ///
  /// In en, this message translates to:
  /// **'rejected {date}'**
  String rejectedOnDay(String date);

  /// No description provided for @savedOnDay.
  ///
  /// In en, this message translates to:
  /// **'saved {date}'**
  String savedOnDay(String date);

  /// No description provided for @unnamedSource.
  ///
  /// In en, this message translates to:
  /// **'Unnamed source'**
  String get unnamedSource;

  /// No description provided for @draftNotSent.
  ///
  /// In en, this message translates to:
  /// **'Draft · not sent'**
  String get draftNotSent;

  /// No description provided for @numberPending.
  ///
  /// In en, this message translates to:
  /// **'Number comes after sync'**
  String get numberPending;

  /// No description provided for @whyRejected.
  ///
  /// In en, this message translates to:
  /// **'Why the office rejected it'**
  String get whyRejected;

  /// No description provided for @whatWasRegistered.
  ///
  /// In en, this message translates to:
  /// **'What was registered'**
  String get whatWasRegistered;

  /// No description provided for @goesToSupervisor.
  ///
  /// In en, this message translates to:
  /// **'It goes to {name} (Pickup Supervisor), who adds it to a route.'**
  String goesToSupervisor(String name);

  /// No description provided for @draftOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Only on this phone until you send it.'**
  String get draftOnPhone;

  /// No description provided for @areaAndWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Area and warehouse'**
  String get areaAndWarehouse;

  /// No description provided for @notChosenYet.
  ///
  /// In en, this message translates to:
  /// **'Not chosen yet'**
  String get notChosenYet;

  /// No description provided for @gstinAndPan.
  ///
  /// In en, this message translates to:
  /// **'GSTIN and PAN'**
  String get gstinAndPan;

  /// No description provided for @notGiven.
  ///
  /// In en, this message translates to:
  /// **'Not given'**
  String get notGiven;

  /// No description provided for @agreementShort.
  ///
  /// In en, this message translates to:
  /// **'Agreement'**
  String get agreementShort;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @openTheSource.
  ///
  /// In en, this message translates to:
  /// **'Open the source'**
  String get openTheSource;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @continueDraft.
  ///
  /// In en, this message translates to:
  /// **'Continue the draft'**
  String get continueDraft;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editAndResubmit.
  ///
  /// In en, this message translates to:
  /// **'Edit and resubmit'**
  String get editAndResubmit;

  /// No description provided for @deleteDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this draft?'**
  String get deleteDraftTitle;

  /// No description provided for @deleteDraftMessage.
  ///
  /// In en, this message translates to:
  /// **'{name}’s draft is deleted from this phone. The lead stays in My visits.'**
  String deleteDraftMessage(String name);

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @activeSince.
  ///
  /// In en, this message translates to:
  /// **'{number} · active since {date}'**
  String activeSince(String number, String date);

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @routeAndVehicle.
  ///
  /// In en, this message translates to:
  /// **'Route and vehicle'**
  String get routeAndVehicle;

  /// No description provided for @collectedIn.
  ///
  /// In en, this message translates to:
  /// **'Collected in {month}'**
  String collectedIn(String month);

  /// No description provided for @upcomingPickups.
  ///
  /// In en, this message translates to:
  /// **'Upcoming pickups'**
  String get upcomingPickups;

  /// No description provided for @recentPickups.
  ///
  /// In en, this message translates to:
  /// **'Recent pickups'**
  String get recentPickups;

  /// No description provided for @waitingForYou.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get waitingForYou;

  /// No description provided for @noPickupsPlanned.
  ///
  /// In en, this message translates to:
  /// **'No pickups planned yet.'**
  String get noPickupsPlanned;

  /// No description provided for @noPickupsYet.
  ///
  /// In en, this message translates to:
  /// **'No pickups yet.'**
  String get noPickupsYet;

  /// No description provided for @nothingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting.'**
  String get nothingWaiting;

  /// No description provided for @changeSchedule.
  ///
  /// In en, this message translates to:
  /// **'Change schedule'**
  String get changeSchedule;

  /// No description provided for @cancelForSource.
  ///
  /// In en, this message translates to:
  /// **'Cancel a pickup for the source'**
  String get cancelForSource;

  /// No description provided for @stateScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get stateScheduled;

  /// No description provided for @extraTag.
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get extraTag;

  /// No description provided for @extra.
  ///
  /// In en, this message translates to:
  /// **'extra'**
  String get extra;

  /// No description provided for @stateCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get stateCollected;

  /// No description provided for @stateSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get stateSkipped;

  /// No description provided for @cancelledBySource.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by source'**
  String get cancelledBySource;

  /// No description provided for @cancelPickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel a pickup'**
  String get cancelPickupTitle;

  /// No description provided for @theyCalledYou.
  ///
  /// In en, this message translates to:
  /// **'{name} · they called you'**
  String theyCalledYou(String name);

  /// No description provided for @whichPickup.
  ///
  /// In en, this message translates to:
  /// **'Which pickup?'**
  String get whichPickup;

  /// No description provided for @cancelClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed or holiday'**
  String get cancelClosed;

  /// No description provided for @cancelNoWaste.
  ///
  /// In en, this message translates to:
  /// **'No waste this time'**
  String get cancelNoWaste;

  /// No description provided for @cancelRenovation.
  ///
  /// In en, this message translates to:
  /// **'Renovation'**
  String get cancelRenovation;

  /// No description provided for @cancelInfo.
  ///
  /// In en, this message translates to:
  /// **'{name} and the driver see it as “Cancelled by source”. The next pickups stay as planned.'**
  String cancelInfo(String name);

  /// No description provided for @cancelThisPickup.
  ///
  /// In en, this message translates to:
  /// **'Cancel this pickup'**
  String get cancelThisPickup;

  /// No description provided for @pickupCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup cancelled'**
  String get pickupCancelledTitle;

  /// No description provided for @pickupCancelledMessage.
  ///
  /// In en, this message translates to:
  /// **'{date} is cancelled for {source}. {supervisor} and the driver are told; the next pickups stay as planned.'**
  String pickupCancelledMessage(String date, String source, String supervisor);

  /// No description provided for @backToSource.
  ///
  /// In en, this message translates to:
  /// **'Back to the source'**
  String get backToSource;

  /// No description provided for @pickupsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pickups'**
  String pickupsCount(int count);

  /// No description provided for @pickupsOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} pickups'**
  String pickupsOf(int done, int total);

  /// No description provided for @navRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get navRegister;

  /// No description provided for @navActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get navActivity;

  /// No description provided for @myAreas.
  ///
  /// In en, this message translates to:
  /// **'My areas'**
  String get myAreas;

  /// No description provided for @signedInUntil.
  ///
  /// In en, this message translates to:
  /// **'Signed in until'**
  String get signedInUntil;

  /// No description provided for @yourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get yourAccount;

  /// No description provided for @accountInformation.
  ///
  /// In en, this message translates to:
  /// **'Account information'**
  String get accountInformation;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @syncNowHelp.
  ///
  /// In en, this message translates to:
  /// **'Send what’s saved on this phone'**
  String get syncNowHelp;

  /// No description provided for @logoutHelp.
  ///
  /// In en, this message translates to:
  /// **'Sign out of the app'**
  String get logoutHelp;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountHelp.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account'**
  String get deleteAccountHelp;

  /// No description provided for @everythingSent.
  ///
  /// In en, this message translates to:
  /// **'Everything is sent'**
  String get everythingSent;

  /// No description provided for @sendSaved.
  ///
  /// In en, this message translates to:
  /// **'Send what’s saved'**
  String get sendSaved;

  /// No description provided for @notSent.
  ///
  /// In en, this message translates to:
  /// **'{what} not sent'**
  String notSent(String what);

  /// No description provided for @logoutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutQuestion;

  /// No description provided for @logoutAllSent.
  ///
  /// In en, this message translates to:
  /// **'Everything is sent. You’ll need a code from {name} (Collection Head) to sign in again.'**
  String logoutAllSent(String name);

  /// No description provided for @logoutNotSent.
  ///
  /// In en, this message translates to:
  /// **'{what} not sent yet. It stays on this phone and is sent when you sign in again.'**
  String logoutNotSent(String what);

  /// No description provided for @staySignedIn.
  ///
  /// In en, this message translates to:
  /// **'Stay signed in'**
  String get staySignedIn;

  /// No description provided for @areYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// No description provided for @headGetsCode.
  ///
  /// In en, this message translates to:
  /// **'{name} (Collection Head) gets a code to approve it.'**
  String headGetsCode(String name);

  /// No description provided for @deleteYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteYourAccount;

  /// No description provided for @actionPermanent.
  ///
  /// In en, this message translates to:
  /// **'This action is permanent.'**
  String get actionPermanent;

  /// No description provided for @loseAccess.
  ///
  /// In en, this message translates to:
  /// **'You will lose access to the mobile application.'**
  String get loseAccess;

  /// No description provided for @dataRemoved.
  ///
  /// In en, this message translates to:
  /// **'Your name and number are removed from the app.'**
  String get dataRemoved;

  /// No description provided for @cannotUndo.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get cannotUndo;

  /// No description provided for @enterTheCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get enterTheCode;

  /// No description provided for @codeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {name} (Collection Head), who approves it ({phone}).'**
  String codeSentTo(String name, String phone);

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Didn’t get the code? Resend'**
  String get resendCode;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get accountDeleted;

  /// No description provided for @accountDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'You are signed out of this phone. Your visits and registrations stay with the office.'**
  String get accountDeletedMessage;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @earlierThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlierThisWeek;

  /// No description provided for @noNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotificationsTitle;

  /// No description provided for @noNotificationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Approvals, answers to your requests and follow-up reminders show here.'**
  String get noNotificationsMessage;

  /// No description provided for @callSupport.
  ///
  /// In en, this message translates to:
  /// **'Call Support'**
  String get callSupport;

  /// No description provided for @callSupportHelp.
  ///
  /// In en, this message translates to:
  /// **'Available 24/7 for field issues'**
  String get callSupportHelp;

  /// No description provided for @instantHelp.
  ///
  /// In en, this message translates to:
  /// **'Instant Help'**
  String get instantHelp;

  /// No description provided for @instantHelpHelp.
  ///
  /// In en, this message translates to:
  /// **'Chat with a support agent'**
  String get instantHelpHelp;

  /// No description provided for @commonQuestions.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get commonQuestions;

  /// No description provided for @faqNotSentQ.
  ///
  /// In en, this message translates to:
  /// **'A visit or registration didn’t send. What do I do?'**
  String get faqNotSentQ;

  /// No description provided for @faqNotSentA.
  ///
  /// In en, this message translates to:
  /// **'Open Sync status in the side drawer and tap Sync now. Until then it stays safe on this phone; nothing is lost.'**
  String get faqNotSentA;

  /// No description provided for @faqRejectedQ.
  ///
  /// In en, this message translates to:
  /// **'How do I fix a rejected registration?'**
  String get faqRejectedQ;

  /// No description provided for @faqRejectedA.
  ///
  /// In en, this message translates to:
  /// **'Open My registrations › Rejected, then Edit and resubmit.'**
  String get faqRejectedA;

  /// No description provided for @faqNeedsQ.
  ///
  /// In en, this message translates to:
  /// **'What does a registration need?'**
  String get faqNeedsQ;

  /// No description provided for @faqNeedsA.
  ///
  /// In en, this message translates to:
  /// **'The business, the person at the pickup point, the pin, the warehouse, the schedule and the material. GSTIN and PAN only if they have one.'**
  String get faqNeedsA;

  /// No description provided for @faqRequestsQ.
  ///
  /// In en, this message translates to:
  /// **'Where are my requests to the supervisor?'**
  String get faqRequestsQ;

  /// No description provided for @faqRequestsA.
  ///
  /// In en, this message translates to:
  /// **'Home › Ask for approval › My requests.'**
  String get faqRequestsA;

  /// No description provided for @faqGpsQ.
  ///
  /// In en, this message translates to:
  /// **'Can I register a source without GPS?'**
  String get faqGpsQ;

  /// No description provided for @faqGpsA.
  ///
  /// In en, this message translates to:
  /// **'Yes. Place the pin by hand on the gate on the map.'**
  String get faqGpsA;

  /// No description provided for @visitsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 visit} other{{count} visits}}'**
  String visitsCount(int count);

  /// No description provided for @registrationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 registration} other{{count} registrations}}'**
  String registrationsCount(int count);

  /// No description provided for @changesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change} other{{count} changes}}'**
  String changesCount(int count);

  /// No description provided for @stateZeroKg.
  ///
  /// In en, this message translates to:
  /// **'0 kg'**
  String get stateZeroKg;

  /// No description provided for @stateMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get stateMissed;

  /// Caption under the Log a visit step dots.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total} · {name}'**
  String logVisitStep(int step, int total, String name);

  /// No description provided for @visitStepDetails.
  ///
  /// In en, this message translates to:
  /// **'Visit details'**
  String get visitStepDetails;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoonTitle;

  /// No description provided for @noPickupsPlannedTitle.
  ///
  /// In en, this message translates to:
  /// **'No Pickups Yet'**
  String get noPickupsPlannedTitle;

  /// No description provided for @requestNotSent.
  ///
  /// In en, this message translates to:
  /// **'Request Not Sent'**
  String get requestNotSent;

  /// No description provided for @requestNotSentMessage.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get requestNotSentMessage;

  /// No description provided for @noSupervisorForPoint.
  ///
  /// In en, this message translates to:
  /// **'This pickup point has no Pickup Supervisor yet. Send it to the Collection Head.'**
  String get noSupervisorForPoint;

  /// No description provided for @requestPausePickups.
  ///
  /// In en, this message translates to:
  /// **'Pause pickups'**
  String get requestPausePickups;

  /// No description provided for @requestPointDetails.
  ///
  /// In en, this message translates to:
  /// **'Pickup point details'**
  String get requestPointDetails;

  /// No description provided for @requestComplaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint'**
  String get requestComplaint;

  /// No description provided for @answer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get answer;

  /// No description provided for @answerSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Answer the complaint'**
  String get answerSheetTitle;

  /// No description provided for @answerReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Write your answer'**
  String get answerReplyHint;

  /// No description provided for @answerAndSend.
  ///
  /// In en, this message translates to:
  /// **'Send answer'**
  String get answerAndSend;

  /// No description provided for @answeredToastTitle.
  ///
  /// In en, this message translates to:
  /// **'Complaint Answered!'**
  String get answeredToastTitle;

  /// No description provided for @answeredToastMessage.
  ///
  /// In en, this message translates to:
  /// **'{source} sees your answer.'**
  String answeredToastMessage(String source);

  /// No description provided for @statusAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get statusAnswered;

  /// No description provided for @pauseNone.
  ///
  /// In en, this message translates to:
  /// **'No pause now'**
  String get pauseNone;

  /// No description provided for @pauseRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String pauseRange(String from, String to);

  /// No description provided for @pauseUntilResumed.
  ///
  /// In en, this message translates to:
  /// **'From {from}, until resumed'**
  String pauseUntilResumed(String from);

  /// No description provided for @reqReasonHours.
  ///
  /// In en, this message translates to:
  /// **'Business hours changed'**
  String get reqReasonHours;

  /// No description provided for @reqReasonMore.
  ///
  /// In en, this message translates to:
  /// **'More waste'**
  String get reqReasonMore;

  /// No description provided for @reqReasonLess.
  ///
  /// In en, this message translates to:
  /// **'Less waste'**
  String get reqReasonLess;

  /// No description provided for @reqReasonClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed or renovation'**
  String get reqReasonClosed;

  /// No description provided for @reqReasonFestival.
  ///
  /// In en, this message translates to:
  /// **'Festival or holiday'**
  String get reqReasonFestival;

  /// No description provided for @reqReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reqReasonOther;

  /// No description provided for @aboutMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed pickup'**
  String get aboutMissed;

  /// No description provided for @aboutStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff behaviour'**
  String get aboutStaff;

  /// No description provided for @aboutWeight.
  ///
  /// In en, this message translates to:
  /// **'Wrong weight'**
  String get aboutWeight;

  /// No description provided for @aboutFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback or suggestion'**
  String get aboutFeedback;

  /// No description provided for @complaintAbout.
  ///
  /// In en, this message translates to:
  /// **'What it is about'**
  String get complaintAbout;

  /// No description provided for @complaintWhat.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get complaintWhat;

  /// No description provided for @complaintPickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get complaintPickup;

  /// No description provided for @complaintPhoto.
  ///
  /// In en, this message translates to:
  /// **'A photo is attached'**
  String get complaintPhoto;

  /// No description provided for @yourReply.
  ///
  /// In en, this message translates to:
  /// **'Your reply'**
  String get yourReply;

  /// No description provided for @inboxTabEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get inboxTabEmptyTitle;

  /// No description provided for @inboxTabEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'This list is empty right now.'**
  String get inboxTabEmptyMessage;

  /// No description provided for @decisionNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Decision Not Saved'**
  String get decisionNotSaved;

  /// No description provided for @recommendedByName.
  ///
  /// In en, this message translates to:
  /// **'Recommended by {name}'**
  String recommendedByName(String name);

  /// No description provided for @lastPickupOn.
  ///
  /// In en, this message translates to:
  /// **'Last pickup {date}'**
  String lastPickupOn(String date);

  /// No description provided for @noPickupYetLine.
  ///
  /// In en, this message translates to:
  /// **'No pickup yet'**
  String get noPickupYetLine;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @categoryBiWeekly.
  ///
  /// In en, this message translates to:
  /// **'Bi-weekly'**
  String get categoryBiWeekly;

  /// No description provided for @categoryMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get categoryMonthly;

  /// No description provided for @categoryOneTime.
  ///
  /// In en, this message translates to:
  /// **'One time'**
  String get categoryOneTime;

  /// No description provided for @pickupNotCancelled.
  ///
  /// In en, this message translates to:
  /// **'Pickup Not Cancelled'**
  String get pickupNotCancelled;

  /// No description provided for @numberOnly.
  ///
  /// In en, this message translates to:
  /// **'{number}'**
  String numberOnly(String number);

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @gstinInvalid.
  ///
  /// In en, this message translates to:
  /// **'A GSTIN has 15 characters, like 24ABCDE1234F1Z5.'**
  String get gstinInvalid;

  /// No description provided for @panInvalid.
  ///
  /// In en, this message translates to:
  /// **'A PAN has 10 characters, like ABCDE1234F.'**
  String get panInvalid;

  /// No description provided for @gstinPanMismatch.
  ///
  /// In en, this message translates to:
  /// **'This PAN is not the one inside the GSTIN.'**
  String get gstinPanMismatch;

  /// No description provided for @upiInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a UPI ID like name@bank.'**
  String get upiInvalid;

  /// No description provided for @accountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 6 to 20 digits.'**
  String get accountInvalid;

  /// No description provided for @ifscInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an IFSC like SBIN0001234.'**
  String get ifscInvalid;

  /// No description provided for @dateHasPassed.
  ///
  /// In en, this message translates to:
  /// **'This day has passed. Choose a new one.'**
  String get dateHasPassed;

  /// No description provided for @endDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a day after the start, at most 60 days later.'**
  String get endDateInvalid;

  /// No description provided for @endTimeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The end time must be after the start time.'**
  String get endTimeInvalid;

  /// No description provided for @visitNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Visit Not Saved'**
  String get visitNotSaved;

  /// No description provided for @registrationNotSent.
  ///
  /// In en, this message translates to:
  /// **'Registration Not Sent'**
  String get registrationNotSent;

  /// No description provided for @couldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could Not Open'**
  String get couldNotOpen;

  /// No description provided for @locationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Location Not Found'**
  String get locationNotFound;

  /// No description provided for @locationNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn on location for this app and try again.'**
  String get locationNotFoundMessage;

  /// No description provided for @noMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get noMatchTitle;

  /// No description provided for @noVisitsMatch.
  ///
  /// In en, this message translates to:
  /// **'No visit under this filter or search.'**
  String get noVisitsMatch;

  /// No description provided for @noRegistrationsMatch.
  ///
  /// In en, this message translates to:
  /// **'No registration under this filter or search.'**
  String get noRegistrationsMatch;

  /// No description provided for @filterNewThisWeek.
  ///
  /// In en, this message translates to:
  /// **'New this week'**
  String get filterNewThisWeek;

  /// No description provided for @leadRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered as a source'**
  String get leadRegistered;

  /// No description provided for @pointNotOnPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup Point Not Found'**
  String get pointNotOnPhoneTitle;

  /// No description provided for @pointNotOnPhoneMessage.
  ///
  /// In en, this message translates to:
  /// **'It is not on this phone yet. Sync and try again.'**
  String get pointNotOnPhoneMessage;

  /// No description provided for @decisionRefusedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Not Approved'**
  String get decisionRefusedTitle;

  /// No description provided for @stateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get stateCancelled;

  /// No description provided for @skipSourceClosed.
  ///
  /// In en, this message translates to:
  /// **'Pickup point closed'**
  String get skipSourceClosed;

  /// No description provided for @skipHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get skipHoliday;

  /// No description provided for @skipSourceAsked.
  ///
  /// In en, this message translates to:
  /// **'They asked to skip'**
  String get skipSourceAsked;

  /// No description provided for @skipVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle not available'**
  String get skipVehicle;

  /// No description provided for @skipCapacity.
  ///
  /// In en, this message translates to:
  /// **'Vehicle full'**
  String get skipCapacity;

  /// No description provided for @skipTime.
  ///
  /// In en, this message translates to:
  /// **'Not enough time'**
  String get skipTime;

  /// No description provided for @cancelShifted.
  ///
  /// In en, this message translates to:
  /// **'Moved to another place'**
  String get cancelShifted;

  /// No description provided for @lastSyncedHours.
  ///
  /// In en, this message translates to:
  /// **'Last synced {count} h ago'**
  String lastSyncedHours(int count);

  /// No description provided for @scheduleNow.
  ///
  /// In en, this message translates to:
  /// **'Schedule now'**
  String get scheduleNow;

  /// No description provided for @patternWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays (Mon–Sat)'**
  String get patternWeekdays;

  /// No description provided for @patternAlternate.
  ///
  /// In en, this message translates to:
  /// **'Alternate days'**
  String get patternAlternate;

  /// No description provided for @patternBiWeekly.
  ///
  /// In en, this message translates to:
  /// **'Bi-weekly (every 2 weeks)'**
  String get patternBiWeekly;

  /// No description provided for @patternMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly (choose dates)'**
  String get patternMonthly;

  /// No description provided for @datesLabel.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get datesLabel;

  /// No description provided for @lastDay.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get lastDay;

  /// No description provided for @monthDaysNote.
  ///
  /// In en, this message translates to:
  /// **'A month without the date you pick uses its last day.'**
  String get monthDaysNote;

  /// No description provided for @addAnotherTime.
  ///
  /// In en, this message translates to:
  /// **'Add another time'**
  String get addAnotherTime;

  /// No description provided for @removeTime.
  ///
  /// In en, this message translates to:
  /// **'Remove this time'**
  String get removeTime;

  /// No description provided for @timesOverlap.
  ///
  /// In en, this message translates to:
  /// **'Two times cannot overlap.'**
  String get timesOverlap;

  /// No description provided for @scheduleDateNote.
  ///
  /// In en, this message translates to:
  /// **'The new schedule can start today or on any later day.'**
  String get scheduleDateNote;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @holidaysSkip.
  ///
  /// In en, this message translates to:
  /// **'Holidays: skip'**
  String get holidaysSkip;

  /// No description provided for @holidaysNextDay.
  ///
  /// In en, this message translates to:
  /// **'Holidays: next working day'**
  String get holidaysNextDay;

  /// No description provided for @extraAllowed.
  ///
  /// In en, this message translates to:
  /// **'Extra pickups allowed'**
  String get extraAllowed;

  /// No description provided for @extraNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'No extra pickups'**
  String get extraNotAllowed;

  /// No description provided for @endsOnDay.
  ///
  /// In en, this message translates to:
  /// **'Ends on {date}'**
  String endsOnDay(String date);

  /// No description provided for @endsOnOptional.
  ///
  /// In en, this message translates to:
  /// **'Ends on (optional)'**
  String get endsOnOptional;

  /// No description provided for @endsOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Ends on'**
  String get endsOnLabel;

  /// No description provided for @noEndDate.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get noEndDate;

  /// No description provided for @removeEndDate.
  ///
  /// In en, this message translates to:
  /// **'Remove the end date'**
  String get removeEndDate;

  /// No description provided for @endBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'Choose a day after the start.'**
  String get endBeforeStart;

  /// No description provided for @onHoliday.
  ///
  /// In en, this message translates to:
  /// **'On a warehouse holiday'**
  String get onHoliday;

  /// No description provided for @holidaySkip.
  ///
  /// In en, this message translates to:
  /// **'Skip the pickup'**
  String get holidaySkip;

  /// No description provided for @holidayNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next working day'**
  String get holidayNextDay;

  /// No description provided for @planExtraHelp.
  ///
  /// In en, this message translates to:
  /// **'You and the source can ask for one more.'**
  String get planExtraHelp;

  /// No description provided for @oneTimePlanNote.
  ///
  /// In en, this message translates to:
  /// **'One pickup on this date, then no regular pickups. To stop for a while instead, use Pause pickups.'**
  String get oneTimePlanNote;

  /// No description provided for @newScheduleFrom.
  ///
  /// In en, this message translates to:
  /// **'New schedule from {date}'**
  String newScheduleFrom(String date);

  /// No description provided for @nextPickupsOn.
  ///
  /// In en, this message translates to:
  /// **'Next pickups: {days}'**
  String nextPickupsOn(String days);

  /// No description provided for @scheduleKeepsNote.
  ///
  /// In en, this message translates to:
  /// **'Pickups already moved, skipped or asked for as extra stay as they are.'**
  String get scheduleKeepsNote;

  /// No description provided for @replacesPlanned.
  ///
  /// In en, this message translates to:
  /// **'This takes the place of the change planned from {date}.'**
  String replacesPlanned(String date);

  /// No description provided for @saveSchedule.
  ///
  /// In en, this message translates to:
  /// **'Save the schedule'**
  String get saveSchedule;

  /// No description provided for @scheduleChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule changed'**
  String get scheduleChangedTitle;

  /// No description provided for @scheduleChangedLater.
  ///
  /// In en, this message translates to:
  /// **'{source}’s new schedule starts on {date}. Until then its pickups stay as they are. {supervisor} is told to check the route.'**
  String scheduleChangedLater(String source, String date, String supervisor);

  /// No description provided for @scheduleChangedToday.
  ///
  /// In en, this message translates to:
  /// **'{source}’s new schedule starts today. {supervisor} is told to check the route.'**
  String scheduleChangedToday(String source, String supervisor);

  /// No description provided for @scheduleNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Schedule Not Saved'**
  String get scheduleNotSaved;

  /// No description provided for @plannedFrom.
  ///
  /// In en, this message translates to:
  /// **'From {date}: {summary}'**
  String plannedFrom(String date, String summary);

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @everyDayButSunday.
  ///
  /// In en, this message translates to:
  /// **'Every day except Sun'**
  String get everyDayButSunday;

  /// No description provided for @everyTwoDays.
  ///
  /// In en, this message translates to:
  /// **'Every 2 days'**
  String get everyTwoDays;

  /// No description provided for @everyDays.
  ///
  /// In en, this message translates to:
  /// **'Every {days}'**
  String everyDays(String days);

  /// No description provided for @everyTwoWeeksOn.
  ///
  /// In en, this message translates to:
  /// **'Every 2 weeks on {days}'**
  String everyTwoWeeksOn(String days);

  /// No description provided for @everyMonthOn.
  ///
  /// In en, this message translates to:
  /// **'Every month on the {dates}'**
  String everyMonthOn(String dates);

  /// No description provided for @lastDayInList.
  ///
  /// In en, this message translates to:
  /// **'last day'**
  String get lastDayInList;

  /// No description provided for @oneTimeOn.
  ///
  /// In en, this message translates to:
  /// **'One time, on {date}'**
  String oneTimeOn(String date);

  /// No description provided for @listAnd.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String listAnd(String first, String last);

  /// No description provided for @dayRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String dayRange(String from, String to);

  /// No description provided for @changePauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the pause'**
  String get changePauseTitle;

  /// No description provided for @pausePlanned.
  ///
  /// In en, this message translates to:
  /// **'Pause planned'**
  String get pausePlanned;

  /// No description provided for @pausedNow.
  ///
  /// In en, this message translates to:
  /// **'Paused now'**
  String get pausedNow;

  /// No description provided for @pauseUntilLabel.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get pauseUntilLabel;

  /// No description provided for @untilDate.
  ///
  /// In en, this message translates to:
  /// **'A date'**
  String get untilDate;

  /// No description provided for @untilResumed.
  ///
  /// In en, this message translates to:
  /// **'Until resumed'**
  String get untilResumed;

  /// No description provided for @pauseHasBegun.
  ///
  /// In en, this message translates to:
  /// **'The pause has begun, so its first day stays.'**
  String get pauseHasBegun;

  /// No description provided for @pauseDateNote.
  ///
  /// In en, this message translates to:
  /// **'Pickups can pause from today or any later day.'**
  String get pauseDateNote;

  /// No description provided for @pauseOverlap.
  ///
  /// In en, this message translates to:
  /// **'Already paused: {range}. Pick other days, or change that pause.'**
  String pauseOverlap(String range);

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get addNote;

  /// No description provided for @noteTooShort.
  ///
  /// In en, this message translates to:
  /// **'Write at least 3 letters.'**
  String get noteTooShort;

  /// No description provided for @noPickupsOn.
  ///
  /// In en, this message translates to:
  /// **'No pickups on {days}'**
  String noPickupsOn(String days);

  /// No description provided for @noPickupsInRange.
  ///
  /// In en, this message translates to:
  /// **'No pickups: {range}'**
  String noPickupsInRange(String range);

  /// No description provided for @noneInPause.
  ///
  /// In en, this message translates to:
  /// **'No regular pickup falls on these days'**
  String get noneInPause;

  /// No description provided for @noPickupsFromUntilResumed.
  ///
  /// In en, this message translates to:
  /// **'No pickups from {date} until you resume them'**
  String noPickupsFromUntilResumed(String date);

  /// No description provided for @noPickupsFromToday.
  ///
  /// In en, this message translates to:
  /// **'No pickups from today until you resume them'**
  String get noPickupsFromToday;

  /// No description provided for @pickupsStartAgain.
  ///
  /// In en, this message translates to:
  /// **'Pickups start again on {date}'**
  String pickupsStartAgain(String date);

  /// No description provided for @pickupsCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled: {days}'**
  String pickupsCancelled(String days);

  /// No description provided for @pickupsCancelledCount.
  ///
  /// In en, this message translates to:
  /// **'Planned pickups cancelled: {count}'**
  String pickupsCancelledCount(String count);

  /// No description provided for @pauseEndsOn.
  ///
  /// In en, this message translates to:
  /// **'The pause ends on {date}'**
  String pauseEndsOn(String date);

  /// No description provided for @pauseSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause saved'**
  String get pauseSavedTitle;

  /// No description provided for @pickupsPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickups paused'**
  String get pickupsPausedTitle;

  /// No description provided for @pauseSavedRange.
  ///
  /// In en, this message translates to:
  /// **'{source} has no pickups: {range}. {supervisor} is told.'**
  String pauseSavedRange(String source, String range, String supervisor);

  /// No description provided for @pauseSavedOpen.
  ///
  /// In en, this message translates to:
  /// **'{source} has no pickups from {date}. Resume them on its page when it opens again. {supervisor} is told.'**
  String pauseSavedOpen(String source, String date, String supervisor);

  /// No description provided for @pauseSavedToday.
  ///
  /// In en, this message translates to:
  /// **'{source} has no pickups from today. Resume them on its page when it opens again. {supervisor} is told.'**
  String pauseSavedToday(String source, String supervisor);

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @removePause.
  ///
  /// In en, this message translates to:
  /// **'Remove the pause'**
  String get removePause;

  /// No description provided for @removePauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the pause?'**
  String get removePauseTitle;

  /// No description provided for @removePauseMessage.
  ///
  /// In en, this message translates to:
  /// **'It has not begun yet. {source}’s pickups go on as planned.'**
  String removePauseMessage(String source);

  /// No description provided for @resumePickups.
  ///
  /// In en, this message translates to:
  /// **'Resume pickups'**
  String get resumePickups;

  /// No description provided for @resumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Resume pickups?'**
  String get resumeTitle;

  /// No description provided for @resumeMessage.
  ///
  /// In en, this message translates to:
  /// **'The pause ends now. {source}’s next pickup is {pickup}.'**
  String resumeMessage(String source, String pickup);

  /// No description provided for @resumeMessagePlain.
  ///
  /// In en, this message translates to:
  /// **'The pause ends now and {source}’s pickups start again from today.'**
  String resumeMessagePlain(String source);

  /// No description provided for @resumeShort.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeShort;

  /// No description provided for @removeShort.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeShort;

  /// No description provided for @resumedTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickups resumed'**
  String get resumedTitle;

  /// No description provided for @resumedMessage.
  ///
  /// In en, this message translates to:
  /// **'{source}’s next pickup is {pickup}.'**
  String resumedMessage(String source, String pickup);

  /// No description provided for @resumedMessagePlain.
  ///
  /// In en, this message translates to:
  /// **'{source}’s pickups start again from today.'**
  String resumedMessagePlain(String source);

  /// No description provided for @pauseChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause Changed'**
  String get pauseChangedTitle;

  /// No description provided for @pauseRemovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause Removed'**
  String get pauseRemovedTitle;

  /// No description provided for @pauseNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Pause Not Saved'**
  String get pauseNotSaved;

  /// No description provided for @sinceUntilResumed.
  ///
  /// In en, this message translates to:
  /// **'Since {date}, until resumed'**
  String sinceUntilResumed(String date);

  /// No description provided for @pausedTill.
  ///
  /// In en, this message translates to:
  /// **'Till {date}'**
  String pausedTill(String date);

  /// No description provided for @noPickupsPaused.
  ///
  /// In en, this message translates to:
  /// **'No pickups while it is paused.'**
  String get noPickupsPaused;

  /// No description provided for @paymentNow.
  ///
  /// In en, this message translates to:
  /// **'Payment now'**
  String get paymentNow;

  /// No description provided for @newTerms.
  ///
  /// In en, this message translates to:
  /// **'New terms'**
  String get newTerms;

  /// No description provided for @rateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rateLabel;

  /// No description provided for @oneRate.
  ///
  /// In en, this message translates to:
  /// **'One rate'**
  String get oneRate;

  /// No description provided for @ratePerItem.
  ///
  /// In en, this message translates to:
  /// **'A rate per item'**
  String get ratePerItem;

  /// No description provided for @itemRateHint.
  ///
  /// In en, this message translates to:
  /// **'₹ per kg'**
  String get itemRateHint;

  /// No description provided for @paymentDay.
  ///
  /// In en, this message translates to:
  /// **'Payment day'**
  String get paymentDay;

  /// No description provided for @lastDayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Last day of the month'**
  String get lastDayOfMonth;

  /// No description provided for @dayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of the month'**
  String dayOfMonth(String day);

  /// No description provided for @paidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get paidBy;

  /// No description provided for @amountEachDay.
  ///
  /// In en, this message translates to:
  /// **'Amount each payment day'**
  String get amountEachDay;

  /// No description provided for @bankNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Bank name (optional)'**
  String get bankNameOptional;

  /// No description provided for @newTermsFrom.
  ///
  /// In en, this message translates to:
  /// **'New terms from {date}'**
  String newTermsFrom(String date);

  /// No description provided for @payEvery.
  ///
  /// In en, this message translates to:
  /// **'every {day}'**
  String payEvery(String day);

  /// No description provided for @payOnMonthDay.
  ///
  /// In en, this message translates to:
  /// **'on day {day} of every month'**
  String payOnMonthDay(String day);

  /// No description provided for @payOnLastDay.
  ///
  /// In en, this message translates to:
  /// **'on the last day of every month'**
  String get payOnLastDay;

  /// No description provided for @byCash.
  ///
  /// In en, this message translates to:
  /// **'in cash'**
  String get byCash;

  /// No description provided for @byUpi.
  ///
  /// In en, this message translates to:
  /// **'by UPI'**
  String get byUpi;

  /// No description provided for @byBank.
  ///
  /// In en, this message translates to:
  /// **'to the bank'**
  String get byBank;

  /// No description provided for @byItem.
  ///
  /// In en, this message translates to:
  /// **'by item'**
  String get byItem;

  /// No description provided for @paidPlan.
  ///
  /// In en, this message translates to:
  /// **'Paid {what}, {when}, {method}'**
  String paidPlan(String what, String when, String method);

  /// No description provided for @termsDateNote.
  ///
  /// In en, this message translates to:
  /// **'The new terms can start today or on any later day.'**
  String get termsDateNote;

  /// No description provided for @savePaymentTerms.
  ///
  /// In en, this message translates to:
  /// **'Save payment terms'**
  String get savePaymentTerms;

  /// No description provided for @termsSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment terms saved'**
  String get termsSavedTitle;

  /// No description provided for @termsSavedLater.
  ///
  /// In en, this message translates to:
  /// **'{source}’s new terms start on {date}. Until then the payment stays as it is.'**
  String termsSavedLater(String source, String date);

  /// No description provided for @termsSavedToday.
  ///
  /// In en, this message translates to:
  /// **'{source}’s new terms start today.'**
  String termsSavedToday(String source);

  /// No description provided for @termsNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Payment Terms Not Saved'**
  String get termsNotSaved;
}

class _IecLocalizationsDelegate
    extends LocalizationsDelegate<IecLocalizations> {
  const _IecLocalizationsDelegate();

  @override
  Future<IecLocalizations> load(Locale locale) {
    return SynchronousFuture<IecLocalizations>(lookupIecLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'gu', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_IecLocalizationsDelegate old) => false;
}

IecLocalizations lookupIecLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return IecLocalizationsEn();
    case 'gu':
      return IecLocalizationsGu();
    case 'hi':
      return IecLocalizationsHi();
  }

  throw FlutterError(
    'IecLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
