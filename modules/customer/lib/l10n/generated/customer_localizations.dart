import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'customer_localizations_en.dart';
import 'customer_localizations_gu.dart';
import 'customer_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of CustomerLocalizations
/// returned by `CustomerLocalizations.of(context)`.
///
/// Applications need to include `CustomerLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/customer_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: CustomerLocalizations.localizationsDelegates,
///   supportedLocales: CustomerLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the CustomerLocalizations.supportedLocales
/// property.
abstract class CustomerLocalizations {
  CustomerLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static CustomerLocalizations of(BuildContext context) {
    return Localizations.of<CustomerLocalizations>(
      context,
      CustomerLocalizations,
    )!;
  }

  static const LocalizationsDelegate<CustomerLocalizations> delegate =
      _CustomerLocalizationsDelegate();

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

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @myCollection.
  ///
  /// In en, this message translates to:
  /// **'My collection'**
  String get myCollection;

  /// No description provided for @periodToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get periodToday;

  /// No description provided for @periodYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get periodYesterday;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// No description provided for @periodYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get periodYear;

  /// No description provided for @seeDetails.
  ///
  /// In en, this message translates to:
  /// **'See details'**
  String get seeDetails;

  /// No description provided for @collectionToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get collectionToday;

  /// No description provided for @collectionThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get collectionThisWeek;

  /// No description provided for @collectionThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get collectionThisMonth;

  /// No description provided for @collectionThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get collectionThisYear;

  /// No description provided for @weightKg.
  ///
  /// In en, this message translates to:
  /// **'{value} kg'**
  String weightKg(String value);

  /// No description provided for @pickupCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pickup} other{{count} pickups}}'**
  String pickupCount(int count);

  /// No description provided for @noPickupsYet.
  ///
  /// In en, this message translates to:
  /// **'No pickups yet'**
  String get noPickupsYet;

  /// No description provided for @changeOn.
  ///
  /// In en, this message translates to:
  /// **'{change} on {period}'**
  String changeOn(String change, String period);

  /// No description provided for @changeComparedWith.
  ///
  /// In en, this message translates to:
  /// **'{change} compared with {period}'**
  String changeComparedWith(String change, String period);

  /// No description provided for @previousYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get previousYesterday;

  /// No description provided for @previousDayBefore.
  ///
  /// In en, this message translates to:
  /// **'the day before'**
  String get previousDayBefore;

  /// No description provided for @previousWeek.
  ///
  /// In en, this message translates to:
  /// **'last week'**
  String get previousWeek;

  /// No description provided for @milestoneReached.
  ///
  /// In en, this message translates to:
  /// **'Milestone reached'**
  String get milestoneReached;

  /// No description provided for @milestoneThanks.
  ///
  /// In en, this message translates to:
  /// **'You’ve recycled {amount}. Thank you!'**
  String milestoneThanks(String amount);

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @nextPickup.
  ///
  /// In en, this message translates to:
  /// **'Next pickup'**
  String get nextPickup;

  /// No description provided for @allPickups.
  ///
  /// In en, this message translates to:
  /// **'All pickups'**
  String get allPickups;

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String dayToday(String date);

  /// No description provided for @dayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow · {date}'**
  String dayTomorrow(String date);

  /// No description provided for @anyTime.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get anyTime;

  /// No description provided for @timeAm.
  ///
  /// In en, this message translates to:
  /// **'am'**
  String get timeAm;

  /// No description provided for @timePm.
  ///
  /// In en, this message translates to:
  /// **'pm'**
  String get timePm;

  /// No description provided for @usualVehicle.
  ///
  /// In en, this message translates to:
  /// **'Usual vehicle · {number}'**
  String usualVehicle(String number);

  /// No description provided for @lastPickup.
  ///
  /// In en, this message translates to:
  /// **'Last pickup · {date} · {weight}'**
  String lastPickup(String date, String weight);

  /// No description provided for @firstPickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Planning your first pickup'**
  String get firstPickupTitle;

  /// No description provided for @firstPickupBody.
  ///
  /// In en, this message translates to:
  /// **'Our team will tell you the day and time.'**
  String get firstPickupBody;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @extraPickup.
  ///
  /// In en, this message translates to:
  /// **'Extra pickup'**
  String get extraPickup;

  /// No description provided for @extraPickupHint.
  ///
  /// In en, this message translates to:
  /// **'Ask for a pickup outside your schedule'**
  String get extraPickupHint;

  /// No description provided for @myRequests.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get myRequests;

  /// No description provided for @myRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'See the status of everything you’ve asked for'**
  String get myRequestsHint;

  /// No description provided for @waitingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting'**
  String waitingCount(int count);

  /// No description provided for @recommendBusiness.
  ///
  /// In en, this message translates to:
  /// **'Recommend a business'**
  String get recommendBusiness;

  /// No description provided for @recommendBusinessHint.
  ///
  /// In en, this message translates to:
  /// **'Know a business with waste to recycle? Tell us'**
  String get recommendBusinessHint;

  /// No description provided for @complaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint or feedback'**
  String get complaint;

  /// No description provided for @complaintHint.
  ///
  /// In en, this message translates to:
  /// **'Report a problem, or tell us how we’re doing'**
  String get complaintHint;

  /// No description provided for @myPickups.
  ///
  /// In en, this message translates to:
  /// **'My pickups'**
  String get myPickups;

  /// No description provided for @byDay.
  ///
  /// In en, this message translates to:
  /// **'By day'**
  String get byDay;

  /// No description provided for @byWeek.
  ///
  /// In en, this message translates to:
  /// **'By week'**
  String get byWeek;

  /// No description provided for @byMonth.
  ///
  /// In en, this message translates to:
  /// **'By month'**
  String get byMonth;

  /// No description provided for @chartNoteDay.
  ///
  /// In en, this message translates to:
  /// **'kg collected each day'**
  String get chartNoteDay;

  /// No description provided for @chartNoteWeek.
  ///
  /// In en, this message translates to:
  /// **'kg collected each week'**
  String get chartNoteWeek;

  /// No description provided for @chartNoteMonth.
  ///
  /// In en, this message translates to:
  /// **'kg collected each month'**
  String get chartNoteMonth;

  /// No description provided for @chartNoteWaiting.
  ///
  /// In en, this message translates to:
  /// **'{note} · {label} has no pickup yet'**
  String chartNoteWaiting(String note, String label);

  /// No description provided for @byItem.
  ///
  /// In en, this message translates to:
  /// **'By item'**
  String get byItem;

  /// No description provided for @milestoneRecycled.
  ///
  /// In en, this message translates to:
  /// **'{amount} recycled'**
  String milestoneRecycled(String amount);

  /// No description provided for @milestoneSince.
  ///
  /// In en, this message translates to:
  /// **'Since {month}'**
  String milestoneSince(String month);

  /// No description provided for @milestoneNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {amount}'**
  String milestoneNext(String amount);

  /// No description provided for @nothingCollectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing collected yet'**
  String get nothingCollectedTitle;

  /// No description provided for @nothingCollectedBody.
  ///
  /// In en, this message translates to:
  /// **'After your first pickup, the total and each item we collect show up here.'**
  String get nothingCollectedBody;

  /// No description provided for @shareCardBody.
  ///
  /// In en, this message translates to:
  /// **'{name} has recycled {amount} of waste with Ecovision since {month}.'**
  String shareCardBody(String name, String amount, String month);

  /// No description provided for @shareCardFooter.
  ///
  /// In en, this message translates to:
  /// **'ECOVISION · {place}'**
  String shareCardFooter(String place);

  /// No description provided for @shareMessage.
  ///
  /// In en, this message translates to:
  /// **'We’ve recycled {amount} of waste with Ecovision! ♻️ #Recycle{city}'**
  String shareMessage(String amount, String city);

  /// No description provided for @noValue.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get noValue;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoonTitle;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'This screen is coming soon.'**
  String get comingSoon;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @usualDays.
  ///
  /// In en, this message translates to:
  /// **'{name} · usual days {days}'**
  String usualDays(String name, String days);

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get chooseDate;

  /// No description provided for @dateNote.
  ///
  /// In en, this message translates to:
  /// **'Greyed days can’t be chosen: past days, more than 60 days ahead, days the warehouse is closed (red dot) and days your pickups are paused. Tap one to see why.'**
  String get dateNote;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @dayNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Day not available'**
  String get dayNotAvailable;

  /// No description provided for @dayPast.
  ///
  /// In en, this message translates to:
  /// **'{date} has already passed.'**
  String dayPast(String date);

  /// No description provided for @dayTooFar.
  ///
  /// In en, this message translates to:
  /// **'{date} is more than 60 days ahead.'**
  String dayTooFar(String date);

  /// No description provided for @dayClosed.
  ///
  /// In en, this message translates to:
  /// **'The warehouse is closed on {date}.'**
  String dayClosed(String date);

  /// No description provided for @dayPaused.
  ///
  /// In en, this message translates to:
  /// **'Your pickups are paused on {date}.'**
  String dayPaused(String date);

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @timeMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning {window}'**
  String timeMorning(String window);

  /// No description provided for @timeAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon {window}'**
  String timeAfternoon(String window);

  /// No description provided for @timeEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening {window}'**
  String timeEvening(String window);

  /// No description provided for @chooseTimes.
  ///
  /// In en, this message translates to:
  /// **'Choose times'**
  String get chooseTimes;

  /// No description provided for @timeFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get timeFrom;

  /// No description provided for @timeTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get timeTo;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get chooseTime;

  /// No description provided for @timeOrderError.
  ///
  /// In en, this message translates to:
  /// **'The end time must be after the start time.'**
  String get timeOrderError;

  /// No description provided for @kgLabel.
  ///
  /// In en, this message translates to:
  /// **'About how many kg?'**
  String get kgLabel;

  /// No description provided for @kgHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 80'**
  String get kgHint;

  /// No description provided for @sizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get sizeSmall;

  /// No description provided for @sizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get sizeMedium;

  /// No description provided for @sizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get sizeLarge;

  /// No description provided for @sizeNote.
  ///
  /// In en, this message translates to:
  /// **'Not sure? Tap a size and we fill it in: Small up to 50 kg · Medium 50–200 kg · Large over 200 kg.'**
  String get sizeNote;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteLabel;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Extra cardboard boxes from the festival stock'**
  String get noteHint;

  /// No description provided for @noteCount.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String noteCount(int count, int max);

  /// No description provided for @askForPickup.
  ///
  /// In en, this message translates to:
  /// **'Ask for this pickup'**
  String get askForPickup;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get requestSent;

  /// No description provided for @requestSentBody.
  ///
  /// In en, this message translates to:
  /// **'{name}, your Pickup Supervisor, will confirm it. You’ll get a notification, and you can follow it in My requests.'**
  String requestSentBody(String name);

  /// No description provided for @requestSentBodyNoName.
  ///
  /// In en, this message translates to:
  /// **'Your Pickup Supervisor will confirm it. You’ll get a notification, and you can follow it in My requests.'**
  String get requestSentBodyNoName;

  /// No description provided for @seeMyRequests.
  ///
  /// In en, this message translates to:
  /// **'See my requests'**
  String get seeMyRequests;

  /// No description provided for @changeScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Change schedule'**
  String get changeScheduleTitle;

  /// No description provided for @changeScheduleBody.
  ///
  /// In en, this message translates to:
  /// **'Change your pickup days or time'**
  String get changeScheduleBody;

  /// No description provided for @pausePickups.
  ///
  /// In en, this message translates to:
  /// **'Pause pickups'**
  String get pausePickups;

  /// No description provided for @pausePickupsBody.
  ///
  /// In en, this message translates to:
  /// **'Stop pickups for a while, for a holiday or a closure'**
  String get pausePickupsBody;

  /// No description provided for @currentSchedule.
  ///
  /// In en, this message translates to:
  /// **'Current schedule'**
  String get currentSchedule;

  /// No description provided for @howOften.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get howOften;

  /// No description provided for @choose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get choose;

  /// No description provided for @patternDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get patternDaily;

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

  /// No description provided for @patternWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly (choose days)'**
  String get patternWeekly;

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

  /// No description provided for @patternOneTime.
  ///
  /// In en, this message translates to:
  /// **'One time'**
  String get patternOneTime;

  /// No description provided for @oneTimeNote.
  ///
  /// In en, this message translates to:
  /// **'One pickup on this date, then no regular pickups. To stop for a while instead, use Pause.'**
  String get oneTimeNote;

  /// No description provided for @daysLabel.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get daysLabel;

  /// No description provided for @datesLabel.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get datesLabel;

  /// No description provided for @startsFrom.
  ///
  /// In en, this message translates to:
  /// **'Starts from'**
  String get startsFrom;

  /// No description provided for @nextPickups.
  ///
  /// In en, this message translates to:
  /// **'Your next pickups: {days}…'**
  String nextPickups(String days);

  /// No description provided for @reasonForChange.
  ///
  /// In en, this message translates to:
  /// **'Reason for the change'**
  String get reasonForChange;

  /// No description provided for @reasonHoursChanged.
  ///
  /// In en, this message translates to:
  /// **'Business hours changed'**
  String get reasonHoursChanged;

  /// No description provided for @reasonMoreWaste.
  ///
  /// In en, this message translates to:
  /// **'More waste now'**
  String get reasonMoreWaste;

  /// No description provided for @reasonLessWaste.
  ///
  /// In en, this message translates to:
  /// **'Less waste'**
  String get reasonLessWaste;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reasonOther;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note (optional)'**
  String get addNote;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @requestCheckedBy.
  ///
  /// In en, this message translates to:
  /// **'{name} from our team will check it and let you know.'**
  String requestCheckedBy(String name);

  /// No description provided for @requestCheckedByOffice.
  ///
  /// In en, this message translates to:
  /// **'Our office will check it and let you know.'**
  String get requestCheckedByOffice;

  /// No description provided for @untilPickupsStay.
  ///
  /// In en, this message translates to:
  /// **'Until then, your pickups stay as they are.'**
  String get untilPickupsStay;

  /// No description provided for @untilPickupsGoOn.
  ///
  /// In en, this message translates to:
  /// **'Until then, pickups go on as usual.'**
  String get untilPickupsGoOn;

  /// No description provided for @pauseFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get pauseFrom;

  /// No description provided for @pauseTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get pauseTo;

  /// No description provided for @pauseNoPickupsOn.
  ///
  /// In en, this message translates to:
  /// **'No pickups on {days}.'**
  String pauseNoPickupsOn(String days);

  /// No description provided for @pauseNoneInRange.
  ///
  /// In en, this message translates to:
  /// **'No pickup falls in these days.'**
  String get pauseNoneInRange;

  /// No description provided for @pauseStartAgain.
  ///
  /// In en, this message translates to:
  /// **'Pickups start again on {date}.'**
  String pauseStartAgain(String date);

  /// No description provided for @listAnd.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String listAnd(String first, String last);

  /// No description provided for @reasonForPause.
  ///
  /// In en, this message translates to:
  /// **'Reason for the pause'**
  String get reasonForPause;

  /// No description provided for @reasonClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed / renovation'**
  String get reasonClosed;

  /// No description provided for @reasonFestival.
  ///
  /// In en, this message translates to:
  /// **'Festival / holiday'**
  String get reasonFestival;

  /// No description provided for @sendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get sendTo;

  /// No description provided for @sendToSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Pickup Supervisor · {name}'**
  String sendToSupervisor(String name);

  /// No description provided for @sendToIec.
  ///
  /// In en, this message translates to:
  /// **'IEC Executive · {name}'**
  String sendToIec(String name);

  /// No description provided for @aboutLabel.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get aboutLabel;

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

  /// No description provided for @whichPickup.
  ///
  /// In en, this message translates to:
  /// **'Which pickup? (optional)'**
  String get whichPickup;

  /// No description provided for @choosePickup.
  ///
  /// In en, this message translates to:
  /// **'Choose a pickup'**
  String get choosePickup;

  /// No description provided for @noPickupChosen.
  ///
  /// In en, this message translates to:
  /// **'No pickup'**
  String get noPickupChosen;

  /// No description provided for @whatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get whatHappened;

  /// No description provided for @whatHappenedHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. The vehicle didn’t come on Wed 14 Oct'**
  String get whatHappenedHint;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo (optional)'**
  String get addPhoto;

  /// No description provided for @escalateNote.
  ///
  /// In en, this message translates to:
  /// **'No answer after 3 follow-ups? You can take it to the Collection Head from My requests.'**
  String get escalateNote;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @complaintSentTo.
  ///
  /// In en, this message translates to:
  /// **'Complaint sent to {name}'**
  String complaintSentTo(String name);

  /// No description provided for @complaintSent.
  ///
  /// In en, this message translates to:
  /// **'Complaint sent'**
  String get complaintSent;

  /// No description provided for @followInRequests.
  ///
  /// In en, this message translates to:
  /// **'Follow it in My requests.'**
  String get followInRequests;

  /// No description provided for @recommendSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Know a business with waste to recycle? Our team will contact them.'**
  String get recommendSubtitle;

  /// No description provided for @businessName.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get businessName;

  /// No description provided for @businessNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Hotel Rajdhani'**
  String get businessNameHint;

  /// No description provided for @contactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact person (optional)'**
  String get contactPerson;

  /// No description provided for @contactPersonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rakesh Joshi'**
  String get contactPersonHint;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @mobileNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 98765 43210'**
  String get mobileNumberHint;

  /// No description provided for @areaLabel.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get areaLabel;

  /// No description provided for @chooseArea.
  ///
  /// In en, this message translates to:
  /// **'Choose an area'**
  String get chooseArea;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address or landmark (optional)'**
  String get addressLabel;

  /// No description provided for @addressHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Near Vesu Char Rasta'**
  String get addressHint;

  /// No description provided for @businessType.
  ///
  /// In en, this message translates to:
  /// **'Type of business (optional)'**
  String get businessType;

  /// No description provided for @recommendNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. About 50 kg of cardboard a week'**
  String get recommendNoteHint;

  /// No description provided for @thankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get thankYou;

  /// No description provided for @teamWillContact.
  ///
  /// In en, this message translates to:
  /// **'Our team will contact {name} soon.'**
  String teamWillContact(String name);

  /// No description provided for @recommendAnother.
  ///
  /// In en, this message translates to:
  /// **'Recommend another'**
  String get recommendAnother;

  /// No description provided for @tabUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tabUpcoming;

  /// No description provided for @tabPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get tabPast;

  /// No description provided for @groupThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get groupThisWeek;

  /// No description provided for @groupNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get groupNextWeek;

  /// No description provided for @groupLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get groupLastWeek;

  /// No description provided for @groupLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get groupLater;

  /// No description provided for @groupEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get groupEarlier;

  /// No description provided for @pickupExtra.
  ///
  /// In en, this message translates to:
  /// **'{date} · Extra pickup'**
  String pickupExtra(String date);

  /// No description provided for @aboutKg.
  ///
  /// In en, this message translates to:
  /// **'About {weight}'**
  String aboutKg(String weight);

  /// No description provided for @statusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get statusScheduled;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get statusWaiting;

  /// No description provided for @statusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get statusDeclined;

  /// No description provided for @statusCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get statusCollected;

  /// No description provided for @statusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get statusSkipped;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusNotCollected.
  ///
  /// In en, this message translates to:
  /// **'Not collected'**
  String get statusNotCollected;

  /// No description provided for @statusNothingCollected.
  ///
  /// In en, this message translates to:
  /// **'Nothing collected'**
  String get statusNothingCollected;

  /// No description provided for @collectedAtTime.
  ///
  /// In en, this message translates to:
  /// **'Collected {time}'**
  String collectedAtTime(String time);

  /// No description provided for @skippedBecause.
  ///
  /// In en, this message translates to:
  /// **'Skipped · {reason}'**
  String skippedBecause(String reason);

  /// No description provided for @tagWeightCorrected.
  ///
  /// In en, this message translates to:
  /// **'Weight corrected'**
  String get tagWeightCorrected;

  /// No description provided for @tagComplaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint · {status}'**
  String tagComplaint(String status);

  /// No description provided for @tagCorrection.
  ///
  /// In en, this message translates to:
  /// **'Correction · {status}'**
  String tagCorrection(String status);

  /// No description provided for @tagWaiting.
  ///
  /// In en, this message translates to:
  /// **'waiting'**
  String get tagWaiting;

  /// No description provided for @tagAnswered.
  ///
  /// In en, this message translates to:
  /// **'answered'**
  String get tagAnswered;

  /// No description provided for @tagApproved.
  ///
  /// In en, this message translates to:
  /// **'approved'**
  String get tagApproved;

  /// No description provided for @tagDeclined.
  ///
  /// In en, this message translates to:
  /// **'declined'**
  String get tagDeclined;

  /// No description provided for @noUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'No pickups planned yet'**
  String get noUpcomingTitle;

  /// No description provided for @noUpcomingBody.
  ///
  /// In en, this message translates to:
  /// **'Your pickups show up here once our team sets the day and time of your first one.'**
  String get noUpcomingBody;

  /// No description provided for @noPastTitle.
  ///
  /// In en, this message translates to:
  /// **'No past pickups yet'**
  String get noPastTitle;

  /// No description provided for @noPastBody.
  ///
  /// In en, this message translates to:
  /// **'Each pickup shows up here once it is done, with what we collected and how much it weighed.'**
  String get noPastBody;

  /// No description provided for @pickupOn.
  ///
  /// In en, this message translates to:
  /// **'Pickup · {date}'**
  String pickupOn(String date);

  /// No description provided for @pickupDetails.
  ///
  /// In en, this message translates to:
  /// **'Pickup details'**
  String get pickupDetails;

  /// No description provided for @pickupRecord.
  ///
  /// In en, this message translates to:
  /// **'Pickup record'**
  String get pickupRecord;

  /// No description provided for @whenLabel.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get whenLabel;

  /// No description provided for @whenValue.
  ///
  /// In en, this message translates to:
  /// **'{day} · {time}'**
  String whenValue(String day, String time);

  /// No description provided for @dayTodayComma.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String dayTodayComma(String date);

  /// No description provided for @dayTomorrowComma.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow, {date}'**
  String dayTomorrowComma(String date);

  /// No description provided for @vehicleAndDriver.
  ///
  /// In en, this message translates to:
  /// **'Vehicle and driver'**
  String get vehicleAndDriver;

  /// No description provided for @vehicleShownDayBefore.
  ///
  /// In en, this message translates to:
  /// **'Shown the day before'**
  String get vehicleShownDayBefore;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @collectedOn.
  ///
  /// In en, this message translates to:
  /// **'Collected on'**
  String get collectedOn;

  /// No description provided for @itemsCollected.
  ///
  /// In en, this message translates to:
  /// **'Items collected'**
  String get itemsCollected;

  /// No description provided for @totalKg.
  ///
  /// In en, this message translates to:
  /// **'Total {weight}'**
  String totalKg(String weight);

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @correctionsAndComplaints.
  ///
  /// In en, this message translates to:
  /// **'Corrections and complaints'**
  String get correctionsAndComplaints;

  /// No description provided for @whySkipped.
  ///
  /// In en, this message translates to:
  /// **'Why it was skipped'**
  String get whySkipped;

  /// No description provided for @nextPickupOn.
  ///
  /// In en, this message translates to:
  /// **'Next pickup: {when}'**
  String nextPickupOn(String when);

  /// No description provided for @whenComma.
  ///
  /// In en, this message translates to:
  /// **'{date}, {time}'**
  String whenComma(String date, String time);

  /// No description provided for @complainAboutPickup.
  ///
  /// In en, this message translates to:
  /// **'Complain about this pickup'**
  String get complainAboutPickup;

  /// No description provided for @reportMistake.
  ///
  /// In en, this message translates to:
  /// **'Report a mistake'**
  String get reportMistake;

  /// No description provided for @pickupOnAt.
  ///
  /// In en, this message translates to:
  /// **'Pickup on {when}'**
  String pickupOnAt(String when);

  /// No description provided for @whatIsWrong.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get whatIsWrong;

  /// No description provided for @wrongWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get wrongWeight;

  /// No description provided for @wrongItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get wrongItem;

  /// No description provided for @wrongDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date or time'**
  String get wrongDateTime;

  /// No description provided for @wrongVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number'**
  String get wrongVehicle;

  /// No description provided for @itemLabel.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get itemLabel;

  /// No description provided for @recordedLabel.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get recordedLabel;

  /// No description provided for @correctWeight.
  ///
  /// In en, this message translates to:
  /// **'Correct weight'**
  String get correctWeight;

  /// No description provided for @correctWeightHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 10.5'**
  String get correctWeightHint;

  /// No description provided for @mistakeNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get mistakeNote;

  /// No description provided for @mistakeNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us what is wrong'**
  String get mistakeNoteHint;

  /// No description provided for @mistakeInfo.
  ///
  /// In en, this message translates to:
  /// **'{name} will check it against the weighbridge slip and let you know. The record changes once it’s confirmed.'**
  String mistakeInfo(String name);

  /// No description provided for @mistakeInfoNoName.
  ///
  /// In en, this message translates to:
  /// **'Our team will check it against the weighbridge slip and let you know. The record changes once it’s confirmed.'**
  String get mistakeInfoNoName;

  /// No description provided for @untilRecordStays.
  ///
  /// In en, this message translates to:
  /// **'Until then, the record stays as it is.'**
  String get untilRecordStays;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @noticeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get noticeToday;

  /// No description provided for @noticeEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get noticeEarlier;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String minutesAgo(int count);

  /// No description provided for @yesterdayAt.
  ///
  /// In en, this message translates to:
  /// **'Yesterday, {time}'**
  String yesterdayAt(String time);

  /// No description provided for @noNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotificationsTitle;

  /// No description provided for @noNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'News about your pickups and requests will show here.'**
  String get noNotificationsBody;

  /// No description provided for @yourDetails.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get yourDetails;

  /// No description provided for @addressShort.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressShort;

  /// No description provided for @signedInWith.
  ///
  /// In en, this message translates to:
  /// **'Signed in with'**
  String get signedInWith;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @myPickupPoint.
  ///
  /// In en, this message translates to:
  /// **'My pickup point'**
  String get myPickupPoint;

  /// No description provided for @myPickupPointBody.
  ///
  /// In en, this message translates to:
  /// **'Details, people and location'**
  String get myPickupPointBody;

  /// No description provided for @myRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'Your requests and the replies'**
  String get myRequestsBody;

  /// No description provided for @logoutBody.
  ///
  /// In en, this message translates to:
  /// **'Sign out from your account'**
  String get logoutBody;

  /// No description provided for @logoutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutQuestion;

  /// No description provided for @logoutMessage.
  ///
  /// In en, this message translates to:
  /// **'To sign in again you’ll need a code sent to your phone or email.'**
  String get logoutMessage;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @scheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleLabel;

  /// No description provided for @materialLabel.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get materialLabel;

  /// No description provided for @zoneAndArea.
  ///
  /// In en, this message translates to:
  /// **'Zone and area'**
  String get zoneAndArea;

  /// No description provided for @registeredOn.
  ///
  /// In en, this message translates to:
  /// **'Registered on'**
  String get registeredOn;

  /// No description provided for @agreementTill.
  ///
  /// In en, this message translates to:
  /// **'Agreement till'**
  String get agreementTill;

  /// No description provided for @ourTeam.
  ///
  /// In en, this message translates to:
  /// **'Our team for you'**
  String get ourTeam;

  /// No description provided for @roleIec.
  ///
  /// In en, this message translates to:
  /// **'IEC Executive'**
  String get roleIec;

  /// No description provided for @roleSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Pickup Supervisor'**
  String get roleSupervisor;

  /// No description provided for @roleHead.
  ///
  /// In en, this message translates to:
  /// **'Collection Head'**
  String get roleHead;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @usualVehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle that usually comes'**
  String get usualVehicleLabel;

  /// No description provided for @personAtPoint.
  ///
  /// In en, this message translates to:
  /// **'Person at the pickup point'**
  String get personAtPoint;

  /// No description provided for @nameAndRole.
  ///
  /// In en, this message translates to:
  /// **'Name and role'**
  String get nameAndRole;

  /// No description provided for @mobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobileLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @waitingToBeConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be confirmed: {change}'**
  String waitingToBeConfirmed(String change);

  /// No description provided for @editPerson.
  ///
  /// In en, this message translates to:
  /// **'Edit person'**
  String get editPerson;

  /// No description provided for @addressAndLocation.
  ///
  /// In en, this message translates to:
  /// **'Address and location'**
  String get addressAndLocation;

  /// No description provided for @editAddress.
  ///
  /// In en, this message translates to:
  /// **'Edit address and location'**
  String get editAddress;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @roleOptional.
  ///
  /// In en, this message translates to:
  /// **'Role (optional)'**
  String get roleOptional;

  /// No description provided for @roleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Manager'**
  String get roleHint;

  /// No description provided for @driverCallsNote.
  ///
  /// In en, this message translates to:
  /// **'This is who the driver calls. It doesn’t change the number you sign in with.'**
  String get driverCallsNote;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. manager@example.in'**
  String get emailHint;

  /// No description provided for @personChangeInfo.
  ///
  /// In en, this message translates to:
  /// **'{name} from our team will check this and let you know. Until then, your current details stay.'**
  String personChangeInfo(String name);

  /// No description provided for @personChangeInfoOffice.
  ///
  /// In en, this message translates to:
  /// **'Our office will check this and let you know. Until then, your current details stay.'**
  String get personChangeInfoOffice;

  /// No description provided for @untilDetailsStay.
  ///
  /// In en, this message translates to:
  /// **'Until then, your current details stay.'**
  String get untilDetailsStay;

  /// No description provided for @myRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everything you’ve asked for, and the replies'**
  String get myRequestsSubtitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get filterWaiting;

  /// No description provided for @filterApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get filterApproved;

  /// No description provided for @filterDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get filterDeclined;

  /// No description provided for @filterAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get filterAnswered;

  /// No description provided for @withPerson.
  ///
  /// In en, this message translates to:
  /// **'With {name} ({role})'**
  String withPerson(String name, String role);

  /// No description provided for @withOffice.
  ///
  /// In en, this message translates to:
  /// **'With our office'**
  String get withOffice;

  /// No description provided for @followUpsCount.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups: {count}'**
  String followUpsCount(int count);

  /// No description provided for @noAnswerSince.
  ///
  /// In en, this message translates to:
  /// **'no answer since {date}'**
  String noAnswerSince(String date);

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

  /// No description provided for @escalate.
  ///
  /// In en, this message translates to:
  /// **'Escalate'**
  String get escalate;

  /// No description provided for @noRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get noRequestsTitle;

  /// No description provided for @noRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'Extra pickups, changes and complaints you send us show up here, with our reply.'**
  String get noRequestsBody;

  /// No description provided for @followUpSent.
  ///
  /// In en, this message translates to:
  /// **'Follow-up sent'**
  String get followUpSent;

  /// No description provided for @followUpSentBody.
  ///
  /// In en, this message translates to:
  /// **'We’ve reminded {name} about your {subject} (follow-up {count}). If there’s still no answer after {limit}, you can take it to the Collection Head.'**
  String followUpSentBody(String name, String subject, int count, int limit);

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @escalateTitle.
  ///
  /// In en, this message translates to:
  /// **'Escalate complaint'**
  String get escalateTitle;

  /// No description provided for @escalateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'To the Collection Head · {subject}'**
  String escalateSubtitle(String subject);

  /// No description provided for @notAnswered.
  ///
  /// In en, this message translates to:
  /// **'{name} ({role}) has not answered after {count} follow-ups: {dates}.'**
  String notAnswered(String name, String role, int count, String dates);

  /// No description provided for @stillWrong.
  ///
  /// In en, this message translates to:
  /// **'What is still wrong (optional)'**
  String get stillWrong;

  /// No description provided for @stillWrongHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us what has not been put right'**
  String get stillWrongHint;

  /// No description provided for @goesToHead.
  ///
  /// In en, this message translates to:
  /// **'Goes to {name} (Collection Head), with your follow-ups. You see the reply in My requests.'**
  String goesToHead(String name);

  /// No description provided for @goesToHeadNoName.
  ///
  /// In en, this message translates to:
  /// **'Goes to our Collection Head, with your follow-ups. You see the reply in My requests.'**
  String get goesToHeadNoName;

  /// No description provided for @sendToHead.
  ///
  /// In en, this message translates to:
  /// **'Send to the Collection Head'**
  String get sendToHead;

  /// No description provided for @sentToHead.
  ///
  /// In en, this message translates to:
  /// **'Sent to the Collection Head'**
  String get sentToHead;

  /// No description provided for @sentToHeadBody.
  ///
  /// In en, this message translates to:
  /// **'{name}, our Collection Head, can see your complaint and your {count} follow-ups. The reply will show in My requests.'**
  String sentToHeadBody(String name, int count);

  /// No description provided for @sentToHeadBodyNoName.
  ///
  /// In en, this message translates to:
  /// **'Our Collection Head can see your complaint and your {count} follow-ups. The reply will show in My requests.'**
  String sentToHeadBodyNoName(int count);

  /// No description provided for @dragPinNote.
  ///
  /// In en, this message translates to:
  /// **'Drag the map so the pin sits on your gate. The vehicle uses this pin to find you.'**
  String get dragPinNote;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useMyLocation;

  /// No description provided for @locationUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Location not found'**
  String get locationUnavailableTitle;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Turn on location and allow the app to use it, then try again.'**
  String get locationUnavailable;

  /// No description provided for @buildingLabel.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get buildingLabel;

  /// No description provided for @buildingHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. U 9, 10, Siddhgiri Tower'**
  String get buildingHint;

  /// No description provided for @streetLabel.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get streetLabel;

  /// No description provided for @streetHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. B/H Navyug College Rd'**
  String get streetHint;

  /// No description provided for @newAreaNote.
  ///
  /// In en, this message translates to:
  /// **'A new area may change your Pickup Supervisor.'**
  String get newAreaNote;

  /// No description provided for @pinCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN code'**
  String get pinCodeLabel;

  /// No description provided for @pinCodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 395009'**
  String get pinCodeHint;

  /// No description provided for @addressChangeInfo.
  ///
  /// In en, this message translates to:
  /// **'{name} from our team will check the new address and pin before the vehicle uses them. Until then, your current address stays.'**
  String addressChangeInfo(String name);

  /// No description provided for @addressChangeInfoOffice.
  ///
  /// In en, this message translates to:
  /// **'Our office will check the new address and pin before the vehicle uses them. Until then, your current address stays.'**
  String get addressChangeInfoOffice;

  /// No description provided for @untilAddressStays.
  ///
  /// In en, this message translates to:
  /// **'Until then, your current address stays.'**
  String get untilAddressStays;

  /// No description provided for @requestSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule change'**
  String get requestSchedule;

  /// No description provided for @requestPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get requestPause;

  /// No description provided for @requestPoint.
  ///
  /// In en, this message translates to:
  /// **'Pickup point details'**
  String get requestPoint;

  /// No description provided for @requestCorrection.
  ///
  /// In en, this message translates to:
  /// **'Correction · pickup on {day}'**
  String requestCorrection(String day);

  /// No description provided for @requestCorrectionPlain.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get requestCorrectionPlain;

  /// No description provided for @requestComplaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint'**
  String get requestComplaint;

  /// No description provided for @requestComplaintAbout.
  ///
  /// In en, this message translates to:
  /// **'Complaint · {about}'**
  String requestComplaintAbout(String about);

  /// No description provided for @requestExtra.
  ///
  /// In en, this message translates to:
  /// **'Extra pickup'**
  String get requestExtra;

  /// No description provided for @requestOther.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get requestOther;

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

  /// No description provided for @replyBy.
  ///
  /// In en, this message translates to:
  /// **'{name}: “{reply}”'**
  String replyBy(String name, String reply);

  /// No description provided for @reasonWith.
  ///
  /// In en, this message translates to:
  /// **'{summary} · Reason: {reason}'**
  String reasonWith(String summary, String reason);

  /// No description provided for @skipSourceClosed.
  ///
  /// In en, this message translates to:
  /// **'The pickup point was closed'**
  String get skipSourceClosed;

  /// No description provided for @skipHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get skipHoliday;

  /// No description provided for @skipSourceAsked.
  ///
  /// In en, this message translates to:
  /// **'You asked us to skip it'**
  String get skipSourceAsked;

  /// No description provided for @skipVehicle.
  ///
  /// In en, this message translates to:
  /// **'No vehicle was available'**
  String get skipVehicle;

  /// No description provided for @skipCapacity.
  ///
  /// In en, this message translates to:
  /// **'The vehicle was full'**
  String get skipCapacity;

  /// No description provided for @skipTime.
  ///
  /// In en, this message translates to:
  /// **'Not enough time'**
  String get skipTime;

  /// No description provided for @skipOther.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get skipOther;

  /// No description provided for @cancelledPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get cancelledPaused;

  /// No description provided for @cancelledHoliday.
  ///
  /// In en, this message translates to:
  /// **'Warehouse holiday'**
  String get cancelledHoliday;

  /// No description provided for @modeSorted.
  ///
  /// In en, this message translates to:
  /// **'Sorted'**
  String get modeSorted;

  /// No description provided for @modeMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get modeMixed;

  /// No description provided for @materialSorted.
  ///
  /// In en, this message translates to:
  /// **'Sorted: {items}'**
  String materialSorted(String items);

  /// No description provided for @mixedWaste.
  ///
  /// In en, this message translates to:
  /// **'Mixed waste'**
  String get mixedWaste;

  /// No description provided for @couldNotSend.
  ///
  /// In en, this message translates to:
  /// **'Could not send'**
  String get couldNotSend;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get tryAgain;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'You’re offline'**
  String get offlineTitle;

  /// No description provided for @offlineRecommend.
  ///
  /// In en, this message translates to:
  /// **'Recommending a business needs the internet. Connect and try again.'**
  String get offlineRecommend;

  /// No description provided for @changePointDetails.
  ///
  /// In en, this message translates to:
  /// **'Change the pickup point details'**
  String get changePointDetails;

  /// No description provided for @callYourContact.
  ///
  /// In en, this message translates to:
  /// **'Please call your Ecovision contact.'**
  String get callYourContact;

  /// No description provided for @pointChangePerson.
  ///
  /// In en, this message translates to:
  /// **'Person: {value}'**
  String pointChangePerson(String value);

  /// No description provided for @pointChangeMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile: {value}'**
  String pointChangeMobile(String value);

  /// No description provided for @pointChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Email: {value}'**
  String pointChangeEmail(String value);

  /// No description provided for @pointChangeAddress.
  ///
  /// In en, this message translates to:
  /// **'Address: {value}'**
  String pointChangeAddress(String value);

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summaryTitle;

  /// No description provided for @summaryUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming pickups'**
  String get summaryUpcoming;

  /// No description provided for @summaryPast.
  ///
  /// In en, this message translates to:
  /// **'Past pickups'**
  String get summaryPast;

  /// No description provided for @summaryWaiting.
  ///
  /// In en, this message translates to:
  /// **'Requests waiting'**
  String get summaryWaiting;

  /// No description provided for @escalateTitleRequest.
  ///
  /// In en, this message translates to:
  /// **'Escalate request'**
  String get escalateTitleRequest;

  /// No description provided for @notAnsweredPlain.
  ///
  /// In en, this message translates to:
  /// **'{name} ({role}) has not answered after {count} follow-ups.'**
  String notAnsweredPlain(String name, String role, int count);

  /// No description provided for @sentToHeadBodyRequest.
  ///
  /// In en, this message translates to:
  /// **'{name}, our Collection Head, can see your request and your {count} follow-ups. The reply will show in My requests.'**
  String sentToHeadBodyRequest(String name, int count);

  /// No description provided for @sentToHeadBodyRequestNoName.
  ///
  /// In en, this message translates to:
  /// **'Our Collection Head can see your request and your {count} follow-ups. The reply will show in My requests.'**
  String sentToHeadBodyRequestNoName(int count);

  /// No description provided for @statusNotAnswered.
  ///
  /// In en, this message translates to:
  /// **'Not answered'**
  String get statusNotAnswered;

  /// No description provided for @scheduleFrom.
  ///
  /// In en, this message translates to:
  /// **'New schedule from {date}'**
  String scheduleFrom(String date);

  /// No description provided for @escalateHint.
  ///
  /// In en, this message translates to:
  /// **'Escalate opens after {limit} follow-ups with no answer. Done so far: {done} of {limit}. You can follow up once a day.'**
  String escalateHint(int limit, int done);

  /// No description provided for @extraCallSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Call your Pickup Supervisor for an extra pickup.'**
  String get extraCallSupervisor;

  /// No description provided for @escalateNotYet.
  ///
  /// In en, this message translates to:
  /// **'Escalate Not Open Yet'**
  String get escalateNotYet;

  /// No description provided for @decidedByName.
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String decidedByName(String name);

  /// No description provided for @iecWillContact.
  ///
  /// In en, this message translates to:
  /// **'{name} from our team will contact them.'**
  String iecWillContact(String name);
}

class _CustomerLocalizationsDelegate
    extends LocalizationsDelegate<CustomerLocalizations> {
  const _CustomerLocalizationsDelegate();

  @override
  Future<CustomerLocalizations> load(Locale locale) {
    return SynchronousFuture<CustomerLocalizations>(
      lookupCustomerLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'gu', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_CustomerLocalizationsDelegate old) => false;
}

CustomerLocalizations lookupCustomerLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return CustomerLocalizationsEn();
    case 'gu':
      return CustomerLocalizationsGu();
    case 'hi':
      return CustomerLocalizationsHi();
  }

  throw FlutterError(
    'CustomerLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
