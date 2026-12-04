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
