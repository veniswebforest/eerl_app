import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'EERL App'**
  String get appTitle;

  /// Home tab label
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// Profile tab label
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// Settings tab label
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Details screen title
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// Welcome greeting on home screen
  ///
  /// In en, this message translates to:
  /// **'Welcome to EERL'**
  String get welcomeMessage;

  /// Subtitle on home screen
  ///
  /// In en, this message translates to:
  /// **'Your production-ready Flutter application'**
  String get welcomeSubtitle;

  /// Section title for feature cards
  ///
  /// In en, this message translates to:
  /// **'Explore Features'**
  String get exploreFeatures;

  /// Localization feature name
  ///
  /// In en, this message translates to:
  /// **'Localization'**
  String get localization;

  /// Description of localization feature
  ///
  /// In en, this message translates to:
  /// **'Multi-language support with English and Hindi'**
  String get localizationDesc;

  /// Dark mode feature name
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// Description of dark mode feature
  ///
  /// In en, this message translates to:
  /// **'Seamless light and dark theme switching'**
  String get darkModeDesc;

  /// Theming feature name
  ///
  /// In en, this message translates to:
  /// **'Theming'**
  String get theming;

  /// Description of theming feature
  ///
  /// In en, this message translates to:
  /// **'Centralized color and style management'**
  String get themingDesc;

  /// Navigation feature name
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get navigation;

  /// Description of navigation feature
  ///
  /// In en, this message translates to:
  /// **'Declarative routing with GoRouter'**
  String get navigationDesc;

  /// Button text to view details
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// Title for feature detail screen
  ///
  /// In en, this message translates to:
  /// **'Feature Detail'**
  String get featureDetail;

  /// Body text for feature detail screen
  ///
  /// In en, this message translates to:
  /// **'This screen demonstrates route navigation with arguments. The feature you selected is displayed below.'**
  String get featureDetailBody;

  /// Displays feature name with label
  ///
  /// In en, this message translates to:
  /// **'Feature: {name}'**
  String featureName(String name);

  /// Button text to navigate back
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get goBack;

  /// Profile screen title
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get profileTitle;

  /// Default profile name
  ///
  /// In en, this message translates to:
  /// **'EERL User'**
  String get profileName;

  /// Default profile email
  ///
  /// In en, this message translates to:
  /// **'user@eerl.app'**
  String get profileEmail;

  /// Default profile bio
  ///
  /// In en, this message translates to:
  /// **'A Flutter developer building amazing applications.'**
  String get profileBio;

  /// Button text to edit profile
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// Section title for account info
  ///
  /// In en, this message translates to:
  /// **'Account Information'**
  String get accountInfo;

  /// Label for member since date
  ///
  /// In en, this message translates to:
  /// **'Member Since'**
  String get memberSince;

  /// Default member since date
  ///
  /// In en, this message translates to:
  /// **'January 2025'**
  String get memberSinceDate;

  /// Label for app version
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// Current app version number
  ///
  /// In en, this message translates to:
  /// **'1.0.0'**
  String get appVersionNumber;

  /// Label for account status
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// Active status text
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeStatus;

  /// Settings screen title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Appearance section title
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// Theme setting label
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// System theme option
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemTheme;

  /// Light theme option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// Dark theme option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkThemeOption;

  /// Language setting label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// English language name
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Hindi language name
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get hindi;

  /// Gujarati language name
  ///
  /// In en, this message translates to:
  /// **'ગુજરાતી'**
  String get gujarati;

  /// General section title
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// Notifications setting label
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// Notifications setting description
  ///
  /// In en, this message translates to:
  /// **'Receive push notifications'**
  String get notificationsDesc;

  /// About section title
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// Privacy policy label
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// Terms of service label
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// Licenses label
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get licenses;

  /// Button text to show bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Show Bottom Sheet'**
  String get showBottomSheet;

  /// Button text to show dialog
  ///
  /// In en, this message translates to:
  /// **'Show Dialog'**
  String get showDialog;

  /// Button text to show snackbar
  ///
  /// In en, this message translates to:
  /// **'Show Snackbar'**
  String get showSnackbar;

  /// Title for sample bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Bottom Sheet'**
  String get sampleBottomSheetTitle;

  /// Message in sample bottom sheet
  ///
  /// In en, this message translates to:
  /// **'This is a themed bottom sheet that adapts to light and dark modes with localized text.'**
  String get sampleBottomSheetMessage;

  /// Title for sample dialog
  ///
  /// In en, this message translates to:
  /// **'Confirmation'**
  String get sampleDialogTitle;

  /// Message in sample dialog
  ///
  /// In en, this message translates to:
  /// **'This dialog adapts to both light and dark themes. All text is localized.'**
  String get sampleDialogMessage;

  /// Message in sample snackbar
  ///
  /// In en, this message translates to:
  /// **'This is a themed snackbar message! ✨'**
  String get sampleSnackbarMessage;

  /// Cancel button text
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Confirm button text
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// Close button text
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// OK button text
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// Error title
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @toastSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get toastSuccessTitle;

  /// No description provided for @toastInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get toastInfoTitle;

  /// 404 error title
  ///
  /// In en, this message translates to:
  /// **'Page Not Found'**
  String get pageNotFound;

  /// 404 error message
  ///
  /// In en, this message translates to:
  /// **'The page you\'re looking for doesn\'t exist.'**
  String get pageNotFoundMessage;

  /// Button text to return to home
  ///
  /// In en, this message translates to:
  /// **'Return Home'**
  String get returnHome;

  /// Section title for quick actions
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// Title for theme selection dialog
  ///
  /// In en, this message translates to:
  /// **'Select Theme'**
  String get selectTheme;

  /// Title for language selection dialog
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// Welcome title on login screen
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get loginWelcome;

  /// Subtitle on login screen
  ///
  /// In en, this message translates to:
  /// **'Login with your phone number'**
  String get loginSubtitle;

  /// Subtitle on the email login screen
  ///
  /// In en, this message translates to:
  /// **'Log in with your email'**
  String get loginEmailSubtitle;

  /// Label of the login email field
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get emailLabel;

  /// Hint of the login email field
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get emailHint;

  /// Login email validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get invalidEmail;

  /// Link that switches login to email
  ///
  /// In en, this message translates to:
  /// **'Use email instead'**
  String get useEmailInstead;

  /// Link that switches login to phone
  ///
  /// In en, this message translates to:
  /// **'Use phone number instead'**
  String get usePhoneInstead;

  /// Shown when email login is attempted
  ///
  /// In en, this message translates to:
  /// **'Email login is not available yet. Please use your phone number.'**
  String get emailLoginUnavailable;

  /// Label for mobile input
  ///
  /// In en, this message translates to:
  /// **'Enter Your Mobile Number'**
  String get mobileNumberLabel;

  /// Hint for mobile input
  ///
  /// In en, this message translates to:
  /// **'Enter your number'**
  String get mobileNumberHint;

  /// Error message for invalid mobile number
  ///
  /// In en, this message translates to:
  /// **'Please Enter Valid Mobile Number'**
  String get invalidMobileNumber;

  /// Continue button text
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// Title on OTP screen
  ///
  /// In en, this message translates to:
  /// **'Enter OTP Code'**
  String get otpTitle;

  /// Description on OTP screen
  ///
  /// In en, this message translates to:
  /// **'We sent a security code to your Reporting Manager for approval ({phone})'**
  String otpDescription(String phone);

  /// Error message for invalid OTP
  ///
  /// In en, this message translates to:
  /// **'This code is wrong or has expired. Check it, or request a new one.'**
  String get invalidOtp;

  /// Success message for OTP verification
  ///
  /// In en, this message translates to:
  /// **'OTP Verified Successfully!'**
  String get otpVerified;

  /// Prompt for resending OTP
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get OTP?'**
  String get didntGetOtp;

  /// Resend OTP button text
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get resendOtp;

  /// No description provided for @otpResentSuccess.
  ///
  /// In en, this message translates to:
  /// **'A new login code has been sent.'**
  String get otpResentSuccess;

  /// Verify button text
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyBtn;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @homeInitialDataSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing data...'**
  String get homeInitialDataSyncing;

  /// No description provided for @homeInitialDataSyncingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Setting up the app for offline use. This only takes this long the first time'**
  String get homeInitialDataSyncingSubtitle;

  /// No description provided for @homeDateZone.
  ///
  /// In en, this message translates to:
  /// **'Wed, 22 Jul · Surat Zone'**
  String get homeDateZone;

  /// No description provided for @zoneName.
  ///
  /// In en, this message translates to:
  /// **'EERL - Surat Zone'**
  String get zoneName;

  /// No description provided for @onlineStatus.
  ///
  /// In en, this message translates to:
  /// **'You’re Online'**
  String get onlineStatus;

  /// No description provided for @pendingCollections.
  ///
  /// In en, this message translates to:
  /// **'{count} collection pending'**
  String pendingCollections(int count);

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get syncNow;

  /// No description provided for @todaysSummary.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Summary'**
  String get todaysSummary;

  /// No description provided for @hideTodaysSummary.
  ///
  /// In en, this message translates to:
  /// **'Hide today\'s summary'**
  String get hideTodaysSummary;

  /// No description provided for @showTodaysSummary.
  ///
  /// In en, this message translates to:
  /// **'Show today\'s summary'**
  String get showTodaysSummary;

  /// No description provided for @collectedToday.
  ///
  /// In en, this message translates to:
  /// **'Collected Today'**
  String get collectedToday;

  /// No description provided for @weightKg.
  ///
  /// In en, this message translates to:
  /// **'{value} KG'**
  String weightKg(int value);

  /// No description provided for @verifiedEntries.
  ///
  /// In en, this message translates to:
  /// **'Verified Entries'**
  String get verifiedEntries;

  /// No description provided for @transferRequests.
  ///
  /// In en, this message translates to:
  /// **'Transfer Requests'**
  String get transferRequests;

  /// No description provided for @transferSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Here...'**
  String get transferSearchHint;

  /// No description provided for @transferFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get transferFilterAll;

  /// No description provided for @transferFilterPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get transferFilterPending;

  /// No description provided for @transferFilterDispatch.
  ///
  /// In en, this message translates to:
  /// **'Dispatch'**
  String get transferFilterDispatch;

  /// No description provided for @transferFilterClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get transferFilterClosed;

  /// No description provided for @transferDestination.
  ///
  /// In en, this message translates to:
  /// **'To: City Processing Hub - Sector 4'**
  String get transferDestination;

  /// No description provided for @transferFromCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'(From Current Location)'**
  String get transferFromCurrentLocation;

  /// No description provided for @transferEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No Transfer Request Found'**
  String get transferEmptyMessage;

  /// No description provided for @transferStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get transferStatusPending;

  /// No description provided for @transferStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get transferStatusApproved;

  /// No description provided for @transferStatusDispatch.
  ///
  /// In en, this message translates to:
  /// **'Dispatch'**
  String get transferStatusDispatch;

  /// No description provided for @transferStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get transferStatusRejected;

  /// No description provided for @transferTotalWeight.
  ///
  /// In en, this message translates to:
  /// **'Total : {weight}'**
  String transferTotalWeight(String weight);

  /// No description provided for @transferDateTime.
  ///
  /// In en, this message translates to:
  /// **'{date} • {time}'**
  String transferDateTime(String date, String time);

  /// No description provided for @transferSelectItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Items to Transfer'**
  String get transferSelectItemsTitle;

  /// No description provided for @transferSelectItemsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose items and enter the quantity you want to transfer.'**
  String get transferSelectItemsSubtitle;

  /// No description provided for @transferPlasticWaste.
  ///
  /// In en, this message translates to:
  /// **'Plastic Waste'**
  String get transferPlasticWaste;

  /// No description provided for @transferToyWaste.
  ///
  /// In en, this message translates to:
  /// **'Toy Waste'**
  String get transferToyWaste;

  /// No description provided for @transferCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity {weight}'**
  String transferCapacity(String weight);

  /// No description provided for @transferAvailableStock.
  ///
  /// In en, this message translates to:
  /// **'Stock in Hand {weight}'**
  String transferAvailableStock(String weight);

  /// No description provided for @transferCardboard.
  ///
  /// In en, this message translates to:
  /// **'Cardboard'**
  String get transferCardboard;

  /// No description provided for @transferPaperWaste.
  ///
  /// In en, this message translates to:
  /// **'Paper Waste'**
  String get transferPaperWaste;

  /// No description provided for @transferEstimatedExpenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated Expense *'**
  String get transferEstimatedExpenseLabel;

  /// No description provided for @transferEstimatedExpenseHint.
  ///
  /// In en, this message translates to:
  /// **'Enter estimated expense'**
  String get transferEstimatedExpenseHint;

  /// No description provided for @transferNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get transferNoteLabel;

  /// No description provided for @transferNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add note (optional)'**
  String get transferNoteHint;

  /// No description provided for @transferTotalKg.
  ///
  /// In en, this message translates to:
  /// **'Total KG'**
  String get transferTotalKg;

  /// No description provided for @transferTotalKgValue.
  ///
  /// In en, this message translates to:
  /// **'0.00 KG'**
  String get transferTotalKgValue;

  /// No description provided for @transferContinuePlain.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get transferContinuePlain;

  /// No description provided for @transferTotalUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Total {unit} *'**
  String transferTotalUnitLabel(String unit);

  /// No description provided for @transferTotalUnitHint.
  ///
  /// In en, this message translates to:
  /// **'Enter total {unit}'**
  String transferTotalUnitHint(String unit);

  /// No description provided for @transferKgPrefix.
  ///
  /// In en, this message translates to:
  /// **'KG  '**
  String get transferKgPrefix;

  /// No description provided for @transferStockValidation.
  ///
  /// In en, this message translates to:
  /// **'Cannot enter more than available stock'**
  String get transferStockValidation;

  /// No description provided for @transferVehiclePlateLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Number Plate *'**
  String get transferVehiclePlateLabel;

  /// No description provided for @transferVehiclePlateHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Vehicle Number Plate'**
  String get transferVehiclePlateHint;

  /// No description provided for @transferVehicleTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle type'**
  String get transferVehicleTypeLabel;

  /// No description provided for @transferVehicleTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Select vehicle type'**
  String get transferVehicleTypeHint;

  /// No description provided for @transferVehicleCapacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Capacity'**
  String get transferVehicleCapacityLabel;

  /// No description provided for @transferVehicleCapacityHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Vehicle Capacity'**
  String get transferVehicleCapacityHint;

  /// No description provided for @transferManagerArrangeVehicle.
  ///
  /// In en, this message translates to:
  /// **'I will let my Manager arrange the vehicle'**
  String get transferManagerArrangeVehicle;

  /// No description provided for @transferVehicleTruck.
  ///
  /// In en, this message translates to:
  /// **'Truck'**
  String get transferVehicleTruck;

  /// No description provided for @transferVehicleMiniTruck.
  ///
  /// In en, this message translates to:
  /// **'Mini Truck'**
  String get transferVehicleMiniTruck;

  /// No description provided for @transferVehiclePickupTruck.
  ///
  /// In en, this message translates to:
  /// **'Pickup Truck'**
  String get transferVehiclePickupTruck;

  /// No description provided for @transferVehicleTempo.
  ///
  /// In en, this message translates to:
  /// **'Tempo / Light Commercial Vehicle'**
  String get transferVehicleTempo;

  /// No description provided for @transferVehicleTrailer.
  ///
  /// In en, this message translates to:
  /// **'Trailer / Heavy Truck'**
  String get transferVehicleTrailer;

  /// No description provided for @transferVehicleOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get transferVehicleOther;

  /// No description provided for @transferSelectedSummary.
  ///
  /// In en, this message translates to:
  /// **'✓  540.00 KG                                  ₹1960'**
  String get transferSelectedSummary;

  /// No description provided for @transferSelectedWeight.
  ///
  /// In en, this message translates to:
  /// **'540.00 KG'**
  String get transferSelectedWeight;

  /// No description provided for @transferSelectedPrice.
  ///
  /// In en, this message translates to:
  /// **'₹1960'**
  String get transferSelectedPrice;

  /// No description provided for @transferContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue  →'**
  String get transferContinue;

  /// No description provided for @transferSelectDestination.
  ///
  /// In en, this message translates to:
  /// **'Select Destination'**
  String get transferSelectDestination;

  /// No description provided for @transferCurrentFacility.
  ///
  /// In en, this message translates to:
  /// **'Central MRF Yard'**
  String get transferCurrentFacility;

  /// No description provided for @transferDestinationQuestion.
  ///
  /// In en, this message translates to:
  /// **'Where should this stock be transferred?'**
  String get transferDestinationQuestion;

  /// No description provided for @transferDestinationCityHub.
  ///
  /// In en, this message translates to:
  /// **'City Processing Hub - Sector 4'**
  String get transferDestinationCityHub;

  /// No description provided for @transferDestinationCityAddress.
  ///
  /// In en, this message translates to:
  /// **'Industrial Zone, 12 KM away'**
  String get transferDestinationCityAddress;

  /// No description provided for @transferDestinationHighway.
  ///
  /// In en, this message translates to:
  /// **'Highway Yard Warehouse'**
  String get transferDestinationHighway;

  /// No description provided for @transferDestinationHighwayAddress.
  ///
  /// In en, this message translates to:
  /// **'National Highway 8, 24 KM away'**
  String get transferDestinationHighwayAddress;

  /// No description provided for @transferDestinationApex.
  ///
  /// In en, this message translates to:
  /// **'Apex Recycling Hub'**
  String get transferDestinationApex;

  /// No description provided for @transferDestinationApexAddress.
  ///
  /// In en, this message translates to:
  /// **'GIDC Industrial Estate, 35 KM away'**
  String get transferDestinationApexAddress;

  /// No description provided for @transferDestinationSouthside.
  ///
  /// In en, this message translates to:
  /// **'Southside Sorting Point'**
  String get transferDestinationSouthside;

  /// No description provided for @transferDestinationSouthsideAddress.
  ///
  /// In en, this message translates to:
  /// **'Green Valley, 48 KM away'**
  String get transferDestinationSouthsideAddress;

  /// No description provided for @transferManagerApprovalNote.
  ///
  /// In en, this message translates to:
  /// **'Note: This request will be sent to Manager for vehicle dispatch approval.'**
  String get transferManagerApprovalNote;

  /// No description provided for @transferSubmitRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit Request'**
  String get transferSubmitRequest;

  /// No description provided for @transferSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Your request submitted Successfully!'**
  String get transferSuccessTitle;

  /// No description provided for @transferSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will notify you once a vehicle is assigned by the Admin team.'**
  String get transferSuccessSubtitle;

  /// No description provided for @transferBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to Transfer List'**
  String get transferBackToList;

  /// No description provided for @walletBalance.
  ///
  /// In en, this message translates to:
  /// **'Wallet Balance'**
  String get walletBalance;

  /// No description provided for @walletAmount.
  ///
  /// In en, this message translates to:
  /// **'₹{amount}'**
  String walletAmount(String amount);

  /// No description provided for @startCollection.
  ///
  /// In en, this message translates to:
  /// **'Start Collection'**
  String get startCollection;

  /// No description provided for @recordWeightProof.
  ///
  /// In en, this message translates to:
  /// **'Record weight & upload proof.'**
  String get recordWeightProof;

  /// No description provided for @addCollection.
  ///
  /// In en, this message translates to:
  /// **'Add Collection'**
  String get addCollection;

  /// No description provided for @walletLogExpense.
  ///
  /// In en, this message translates to:
  /// **'Wallet & Log Expense'**
  String get walletLogExpense;

  /// No description provided for @trackFieldSpending.
  ///
  /// In en, this message translates to:
  /// **'Track field spending.'**
  String get trackFieldSpending;

  /// No description provided for @logExpense.
  ///
  /// In en, this message translates to:
  /// **'Log Expense'**
  String get logExpense;

  /// No description provided for @collectionTypes.
  ///
  /// In en, this message translates to:
  /// **'Collection types'**
  String get collectionTypes;

  /// No description provided for @collectionTypesAssignedHint.
  ///
  /// In en, this message translates to:
  /// **'Only the types you collect at this centre'**
  String get collectionTypesAssignedHint;

  /// No description provided for @d2d.
  ///
  /// In en, this message translates to:
  /// **'D2D'**
  String get d2d;

  /// No description provided for @smcVehicle.
  ///
  /// In en, this message translates to:
  /// **'SMC Vehicle'**
  String get smcVehicle;

  /// No description provided for @mrfStation.
  ///
  /// In en, this message translates to:
  /// **'MRF Station'**
  String get mrfStation;

  /// No description provided for @materialRecoveryFacility.
  ///
  /// In en, this message translates to:
  /// **'Material Recovery Facility'**
  String get materialRecoveryFacility;

  /// No description provided for @ramp.
  ///
  /// In en, this message translates to:
  /// **'Ramp'**
  String get ramp;

  /// No description provided for @retailDealer.
  ///
  /// In en, this message translates to:
  /// **'Retail Dealer'**
  String get retailDealer;

  /// No description provided for @collectionDrafts.
  ///
  /// In en, this message translates to:
  /// **'Collection Drafts'**
  String get collectionDrafts;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @pendingSubmission.
  ///
  /// In en, this message translates to:
  /// **'Pending Submission'**
  String get pendingSubmission;

  /// No description provided for @draftStationName.
  ///
  /// In en, this message translates to:
  /// **'MRF Station Aanjana'**
  String get draftStationName;

  /// No description provided for @draftLocation.
  ///
  /// In en, this message translates to:
  /// **'Udhna, Sardar Market, Surat'**
  String get draftLocation;

  /// No description provided for @continueCollection.
  ///
  /// In en, this message translates to:
  /// **'Continue Collection'**
  String get continueCollection;

  /// No description provided for @dayClosure.
  ///
  /// In en, this message translates to:
  /// **'Day Closure'**
  String get dayClosure;

  /// No description provided for @endMyDay.
  ///
  /// In en, this message translates to:
  /// **'End My Day'**
  String get endMyDay;

  /// No description provided for @reviewCloseDay.
  ///
  /// In en, this message translates to:
  /// **'Review today\'s work, sync data and close your day.'**
  String get reviewCloseDay;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @collections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get collections;

  /// No description provided for @otpExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Code will expire in {time}'**
  String otpExpiresIn(String time);

  /// No description provided for @resendOtpCountdown.
  ///
  /// In en, this message translates to:
  /// **'{label} ({seconds}s)'**
  String resendOtpCountdown(String label, int seconds);

  /// No description provided for @plasticWasteManagement.
  ///
  /// In en, this message translates to:
  /// **'PLASTIC WASTE MANAGEMENT'**
  String get plasticWasteManagement;

  /// No description provided for @walletTab.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get walletTab;

  /// No description provided for @records.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get records;

  /// No description provided for @dashboardEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No dashboard pages are available.'**
  String get dashboardEmptyMessage;

  /// No description provided for @walletFieldExpenses.
  ///
  /// In en, this message translates to:
  /// **'Wallet & Field Expenses'**
  String get walletFieldExpenses;

  /// No description provided for @availableCashBalance.
  ///
  /// In en, this message translates to:
  /// **'Available Cash Balance'**
  String get availableCashBalance;

  /// No description provided for @availableCashBalanceValue.
  ///
  /// In en, this message translates to:
  /// **'₹50,000'**
  String get availableCashBalanceValue;

  /// No description provided for @todaysSpent.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Spent'**
  String get todaysSpent;

  /// No description provided for @todaysSpentValue.
  ///
  /// In en, this message translates to:
  /// **'₹4,500'**
  String get todaysSpentValue;

  /// No description provided for @fieldSpendingPrompt.
  ///
  /// In en, this message translates to:
  /// **'Need to log field spending?'**
  String get fieldSpendingPrompt;

  /// No description provided for @fieldSpendingDescription.
  ///
  /// In en, this message translates to:
  /// **'Upload receipt and request approval for fuel or operational costs.'**
  String get fieldSpendingDescription;

  /// No description provided for @recentExpenseClaims.
  ///
  /// In en, this message translates to:
  /// **'Recent Expense Claims'**
  String get recentExpenseClaims;

  /// No description provided for @walletEmptyRequest.
  ///
  /// In en, this message translates to:
  /// **'No Request Logged Yet'**
  String get walletEmptyRequest;

  /// No description provided for @expenseSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search By Receipt Number, Name, Date...'**
  String get expenseSearchHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get filterToday;

  /// No description provided for @filterYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get filterYesterday;

  /// No description provided for @filterLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last Week'**
  String get filterLastWeek;

  /// No description provided for @expenseTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expenseTypeExpense;

  /// No description provided for @expenseTypeCashRequest.
  ///
  /// In en, this message translates to:
  /// **'Cash Request'**
  String get expenseTypeCashRequest;

  /// No description provided for @walletRequestCash.
  ///
  /// In en, this message translates to:
  /// **'Request Cash'**
  String get walletRequestCash;

  /// No description provided for @cashRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Cash'**
  String get cashRequestTitle;

  /// No description provided for @cashRequestedAmount.
  ///
  /// In en, this message translates to:
  /// **'Requested Amount (₹)'**
  String get cashRequestedAmount;

  /// No description provided for @cashAmountHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Amount'**
  String get cashAmountHint;

  /// No description provided for @cashReasonPurpose.
  ///
  /// In en, this message translates to:
  /// **'Reason / Purpose'**
  String get cashReasonPurpose;

  /// No description provided for @cashReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Select Request Category'**
  String get cashReasonHint;

  /// No description provided for @cashReasonEmergencyFuel.
  ///
  /// In en, this message translates to:
  /// **'Emergency Fuel'**
  String get cashReasonEmergencyFuel;

  /// No description provided for @cashReasonDailyAdvance.
  ///
  /// In en, this message translates to:
  /// **'Daily Operational Advance'**
  String get cashReasonDailyAdvance;

  /// No description provided for @cashReasonBulkPurchase.
  ///
  /// In en, this message translates to:
  /// **'Bulk Material / Local Purchase'**
  String get cashReasonBulkPurchase;

  /// No description provided for @cashCreditsAfterApproval.
  ///
  /// In en, this message translates to:
  /// **'Credits once supervisor approves.'**
  String get cashCreditsAfterApproval;

  /// No description provided for @cashSubmitRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit Cash Request'**
  String get cashSubmitRequest;

  /// No description provided for @cashPendingPrefix.
  ///
  /// In en, this message translates to:
  /// **'This entry will be marked as '**
  String get cashPendingPrefix;

  /// No description provided for @cashPendingStatus.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get cashPendingStatus;

  /// No description provided for @cashPendingSuffix.
  ///
  /// In en, this message translates to:
  /// **' until reviewed by a supervisor.'**
  String get cashPendingSuffix;

  /// No description provided for @cashRequestSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Submitted!'**
  String get cashRequestSubmittedTitle;

  /// No description provided for @cashRequestSubmittedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your cash request of ₹ {amount} has been submitted successfully.'**
  String cashRequestSubmittedMessage(String amount);

  /// No description provided for @cashRequestBackToWallet.
  ///
  /// In en, this message translates to:
  /// **'Back to Wallet'**
  String get cashRequestBackToWallet;

  /// No description provided for @filterPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get filterPending;

  /// No description provided for @filterClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get filterClosed;

  /// No description provided for @expenseFuelDiesel.
  ///
  /// In en, this message translates to:
  /// **'Fuel / Diesel'**
  String get expenseFuelDiesel;

  /// No description provided for @expenseFuelDate.
  ///
  /// In en, this message translates to:
  /// **'Today • 08:15 AM'**
  String get expenseFuelDate;

  /// No description provided for @expenseFuelAmount.
  ///
  /// In en, this message translates to:
  /// **'-₹350'**
  String get expenseFuelAmount;

  /// No description provided for @expensePendingSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Pending by Supervisor'**
  String get expensePendingSupervisor;

  /// No description provided for @expenseScaleFee.
  ///
  /// In en, this message translates to:
  /// **'Scale Fee / Weighbridge Fee'**
  String get expenseScaleFee;

  /// No description provided for @expenseScaleDate.
  ///
  /// In en, this message translates to:
  /// **'Yesterday • 10:15 AM'**
  String get expenseScaleDate;

  /// No description provided for @expenseScaleAmount.
  ///
  /// In en, this message translates to:
  /// **'-₹720'**
  String get expenseScaleAmount;

  /// No description provided for @expenseVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get expenseVerified;

  /// No description provided for @expenseVehicleMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Maintenance'**
  String get expenseVehicleMaintenance;

  /// No description provided for @expenseVehicleDate.
  ///
  /// In en, this message translates to:
  /// **'20 July 2026 • 01:15 PM'**
  String get expenseVehicleDate;

  /// No description provided for @expenseVehicleAmount.
  ///
  /// In en, this message translates to:
  /// **'-₹1500'**
  String get expenseVehicleAmount;

  /// No description provided for @expenseFlagged.
  ///
  /// In en, this message translates to:
  /// **'Flagged'**
  String get expenseFlagged;

  /// No description provided for @expenseRejectedSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Rejected by Supervisor'**
  String get expenseRejectedSupervisor;

  /// No description provided for @cashRequestEmergencyFuel.
  ///
  /// In en, this message translates to:
  /// **'Emergency Fuel'**
  String get cashRequestEmergencyFuel;

  /// No description provided for @cashRequestEmergencyFuelDate.
  ///
  /// In en, this message translates to:
  /// **'12 May 2026 • 02:30 PM'**
  String get cashRequestEmergencyFuelDate;

  /// No description provided for @cashRequestEmergencyFuelAmount.
  ///
  /// In en, this message translates to:
  /// **'+₹4,000'**
  String get cashRequestEmergencyFuelAmount;

  /// No description provided for @cashRequestDailyAdvance.
  ///
  /// In en, this message translates to:
  /// **'Daily Operational Advance'**
  String get cashRequestDailyAdvance;

  /// No description provided for @cashRequestCreditedDate.
  ///
  /// In en, this message translates to:
  /// **'08 May 2026 • 04:30 PM'**
  String get cashRequestCreditedDate;

  /// No description provided for @cashRequestRejectedDate.
  ///
  /// In en, this message translates to:
  /// **'02 May 2026 • 11:30 AM'**
  String get cashRequestRejectedDate;

  /// No description provided for @cashRequestAdvanceAmount.
  ///
  /// In en, this message translates to:
  /// **'+₹5,000'**
  String get cashRequestAdvanceAmount;

  /// No description provided for @cashRequestCreditedWallet.
  ///
  /// In en, this message translates to:
  /// **'Credited to Wallet'**
  String get cashRequestCreditedWallet;

  /// No description provided for @drawerUserName.
  ///
  /// In en, this message translates to:
  /// **'Rahul Patel'**
  String get drawerUserName;

  /// No description provided for @drawerUserRole.
  ///
  /// In en, this message translates to:
  /// **'Collection Agent'**
  String get drawerUserRole;

  /// No description provided for @drawerSupervisorUserName.
  ///
  /// In en, this message translates to:
  /// **'Bhavesh Shah'**
  String get drawerSupervisorUserName;

  /// No description provided for @drawerSupervisorStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get drawerSupervisorStock;

  /// No description provided for @drawerSupervisorVerification.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get drawerSupervisorVerification;

  /// No description provided for @drawerSupervisorExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get drawerSupervisorExpense;

  /// No description provided for @drawerSupervisorMrfPersonList.
  ///
  /// In en, this message translates to:
  /// **'MRF Person List'**
  String get drawerSupervisorMrfPersonList;

  /// No description provided for @drawerSupervisorD2dVehicleList.
  ///
  /// In en, this message translates to:
  /// **'D2D Vehicle List'**
  String get drawerSupervisorD2dVehicleList;

  /// No description provided for @d2dVehicleManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'D2D Vehicle Management'**
  String get d2dVehicleManagementTitle;

  /// No description provided for @d2dSelectTargetCenter.
  ///
  /// In en, this message translates to:
  /// **'Assign Target Agent / Center'**
  String get d2dSelectTargetCenter;

  /// No description provided for @d2dSelectCenter.
  ///
  /// In en, this message translates to:
  /// **'Select Center'**
  String get d2dSelectCenter;

  /// No description provided for @d2dVehicleActiveCount.
  ///
  /// In en, this message translates to:
  /// **'Active ({count})'**
  String d2dVehicleActiveCount(int count);

  /// No description provided for @d2dVehicleDeactivatedCount.
  ///
  /// In en, this message translates to:
  /// **'Deactivated ({count})'**
  String d2dVehicleDeactivatedCount(int count);

  /// No description provided for @d2dAddVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add Vehicle'**
  String get d2dAddVehicle;

  /// No description provided for @d2dNoVehicleAdded.
  ///
  /// In en, this message translates to:
  /// **'No Vehicle Added Yet'**
  String get d2dNoVehicleAdded;

  /// No description provided for @d2dActivatedVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Details'**
  String get d2dActivatedVehicleTitle;

  /// No description provided for @d2dDeactivatedVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Details'**
  String get d2dDeactivatedVehicleTitle;

  /// No description provided for @d2dCollectionCenter.
  ///
  /// In en, this message translates to:
  /// **'Collection center'**
  String get d2dCollectionCenter;

  /// No description provided for @d2dVehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Number'**
  String get d2dVehicleNumber;

  /// No description provided for @d2dAddNewVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New D2D Vehicle'**
  String get d2dAddNewVehicleTitle;

  /// No description provided for @d2dEditVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Vehicle!'**
  String get d2dEditVehicleTitle;

  /// No description provided for @d2dSelectCollectionCenter.
  ///
  /// In en, this message translates to:
  /// **'Select Collection center'**
  String get d2dSelectCollectionCenter;

  /// No description provided for @d2dVehicleNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Vehicle Number'**
  String get d2dVehicleNumberHint;

  /// No description provided for @d2dVehicleNumberExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. GJ-05-BX-1234'**
  String get d2dVehicleNumberExample;

  /// No description provided for @d2dInvalidVehicleNumberTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid Vehicle Number'**
  String get d2dInvalidVehicleNumberTitle;

  /// No description provided for @d2dInvalidVehicleNumberMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the vehicle number in the format GJ-05-BX-1234.'**
  String get d2dInvalidVehicleNumberMessage;

  /// No description provided for @d2dDuplicateVehicleNumberTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Number Already Used'**
  String get d2dDuplicateVehicleNumberTitle;

  /// No description provided for @d2dDuplicateVehicleNumberMessage.
  ///
  /// In en, this message translates to:
  /// **'A D2D vehicle with this number already exists.'**
  String get d2dDuplicateVehicleNumberMessage;

  /// No description provided for @d2dVehicleType.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Type'**
  String get d2dVehicleType;

  /// No description provided for @d2dSelectVehicleType.
  ///
  /// In en, this message translates to:
  /// **'Select Vehicle Type'**
  String get d2dSelectVehicleType;

  /// No description provided for @d2dDriverName.
  ///
  /// In en, this message translates to:
  /// **'Driver Name'**
  String get d2dDriverName;

  /// No description provided for @d2dDriverNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Driver Name'**
  String get d2dDriverNameHint;

  /// No description provided for @d2dSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get d2dSave;

  /// No description provided for @d2dReactivateConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reactive this D2D SMC Vehicle'**
  String get d2dReactivateConfirmation;

  /// No description provided for @d2dDeactivateConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to deactivated this D2D SMC Vehicle'**
  String get d2dDeactivateConfirmation;

  /// No description provided for @d2dVehicleSaved.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Saved!'**
  String get d2dVehicleSaved;

  /// No description provided for @d2dVehicleSavedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SMC vehicle added successfully.'**
  String get d2dVehicleSavedSubtitle;

  /// No description provided for @d2dVehicleDeactivatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Deactivated!'**
  String get d2dVehicleDeactivatedSuccess;

  /// No description provided for @d2dVehicleDeactivatedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SMC vehicle removed from active list.'**
  String get d2dVehicleDeactivatedSubtitle;

  /// No description provided for @drawerSupervisorAgentStatus.
  ///
  /// In en, this message translates to:
  /// **'Agent Status'**
  String get drawerSupervisorAgentStatus;

  /// No description provided for @agentStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get agentStatusOffline;

  /// No description provided for @drawerCollection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get drawerCollection;

  /// No description provided for @drawerReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get drawerReceipts;

  /// No description provided for @drawerConfigureMaterials.
  ///
  /// In en, this message translates to:
  /// **'Configure Material List'**
  String get drawerConfigureMaterials;

  /// No description provided for @drawerRagpickerDirectory.
  ///
  /// In en, this message translates to:
  /// **'Ragpicker Directory'**
  String get drawerRagpickerDirectory;

  /// No description provided for @drawerTasksRequests.
  ///
  /// In en, this message translates to:
  /// **'Tasks & Requests'**
  String get drawerTasksRequests;

  /// No description provided for @drawerTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get drawerTasks;

  /// No description provided for @drawerRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get drawerRequests;

  /// No description provided for @myTasks.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get myTasks;

  /// No description provided for @taskOpenCount.
  ///
  /// In en, this message translates to:
  /// **'Open ({count})'**
  String taskOpenCount(int count);

  /// No description provided for @taskClosedCount.
  ///
  /// In en, this message translates to:
  /// **'Closed ({count})'**
  String taskClosedCount(int count);

  /// No description provided for @taskSupervisorName.
  ///
  /// In en, this message translates to:
  /// **'Bhavesh Shah (Supervisor)'**
  String get taskSupervisorName;

  /// No description provided for @taskDescription.
  ///
  /// In en, this message translates to:
  /// **'Review and verify the latest collection entry submitted by the field agent...'**
  String get taskDescription;

  /// No description provided for @taskPhotoAttached.
  ///
  /// In en, this message translates to:
  /// **'{count} Photo attached'**
  String taskPhotoAttached(int count);

  /// No description provided for @taskCompletedTime.
  ///
  /// In en, this message translates to:
  /// **'Completed: Today, 11:30 AM'**
  String get taskCompletedTime;

  /// No description provided for @taskDueTodayAt.
  ///
  /// In en, this message translates to:
  /// **'Due Today, {time}'**
  String taskDueTodayAt(String time);

  /// No description provided for @taskDueTomorrowAt.
  ///
  /// In en, this message translates to:
  /// **'Due Tomorrow, {time}'**
  String taskDueTomorrowAt(String time);

  /// No description provided for @taskDueAt.
  ///
  /// In en, this message translates to:
  /// **'Due {dateTime}'**
  String taskDueAt(String dateTime);

  /// No description provided for @taskCompletedLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get taskCompletedLabel;

  /// No description provided for @taskCompletedTodayAt.
  ///
  /// In en, this message translates to:
  /// **'Completed: Today, {time}'**
  String taskCompletedTodayAt(String time);

  /// No description provided for @taskCompletedAt.
  ///
  /// In en, this message translates to:
  /// **'Completed: {dateTime}'**
  String taskCompletedAt(String dateTime);

  /// No description provided for @taskListTime0900.
  ///
  /// In en, this message translates to:
  /// **'Today, 09:00 AM'**
  String get taskListTime0900;

  /// No description provided for @taskListTime1000.
  ///
  /// In en, this message translates to:
  /// **'Today, 10:00 AM'**
  String get taskListTime1000;

  /// No description provided for @taskListTime1145.
  ///
  /// In en, this message translates to:
  /// **'Today, 11:45 AM'**
  String get taskListTime1145;

  /// No description provided for @taskListTime1210.
  ///
  /// In en, this message translates to:
  /// **'Today, 12:10 PM'**
  String get taskListTime1210;

  /// No description provided for @taskListTime0600.
  ///
  /// In en, this message translates to:
  /// **'Today, 06:00 PM'**
  String get taskListTime0600;

  /// No description provided for @taskPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get taskPriorityHigh;

  /// No description provided for @taskPriorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get taskPriorityNormal;

  /// No description provided for @taskPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get taskPriorityLow;

  /// No description provided for @taskEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No Tasks for now'**
  String get taskEmptyMessage;

  /// No description provided for @configureMaterialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get configureMaterialsTitle;

  /// No description provided for @configureMaterialsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Drag handle to reorder materials.'**
  String get configureMaterialsSubtitle;

  /// No description provided for @configurePlasticCount.
  ///
  /// In en, this message translates to:
  /// **'Plastic ({count})'**
  String configurePlasticCount(int count);

  /// No description provided for @configureNonPlasticCount.
  ///
  /// In en, this message translates to:
  /// **'Non-Plastic ({count})'**
  String configureNonPlasticCount(int count);

  /// No description provided for @configureSaveOrder.
  ///
  /// In en, this message translates to:
  /// **'Save Order'**
  String get configureSaveOrder;

  /// No description provided for @configureNoMaterials.
  ///
  /// In en, this message translates to:
  /// **'No materials found'**
  String get configureNoMaterials;

  /// No description provided for @configureSequenceSaved.
  ///
  /// In en, this message translates to:
  /// **'Sequence saved successfully'**
  String get configureSequenceSaved;

  /// No description provided for @configurePetBottles.
  ///
  /// In en, this message translates to:
  /// **'PET Bottles'**
  String get configurePetBottles;

  /// No description provided for @configureHdpeRigid.
  ///
  /// In en, this message translates to:
  /// **'HDPE Rigid'**
  String get configureHdpeRigid;

  /// No description provided for @configureMilkPouch.
  ///
  /// In en, this message translates to:
  /// **'Milk Pouch / Soft Plastic'**
  String get configureMilkPouch;

  /// No description provided for @configurePpHardPlastics.
  ///
  /// In en, this message translates to:
  /// **'PP Hard Plastics'**
  String get configurePpHardPlastics;

  /// No description provided for @configureMultiLayerPackaging.
  ///
  /// In en, this message translates to:
  /// **'Multi-Layer Packaging'**
  String get configureMultiLayerPackaging;

  /// No description provided for @configurePvcPlastic.
  ///
  /// In en, this message translates to:
  /// **'PVC Plastic'**
  String get configurePvcPlastic;

  /// No description provided for @configureMixedGarbage.
  ///
  /// In en, this message translates to:
  /// **'Mixed Garbage'**
  String get configureMixedGarbage;

  /// No description provided for @configureMetals.
  ///
  /// In en, this message translates to:
  /// **'Metals'**
  String get configureMetals;

  /// No description provided for @configureGlass.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get configureGlass;

  /// No description provided for @configurePaperCardboard.
  ///
  /// In en, this message translates to:
  /// **'Paper & Cardboard'**
  String get configurePaperCardboard;

  /// No description provided for @configureOrganicWood.
  ///
  /// In en, this message translates to:
  /// **'Organic & Wood'**
  String get configureOrganicWood;

  /// No description provided for @configureConcreteMasonry.
  ///
  /// In en, this message translates to:
  /// **'Concrete, Brick & Masonry'**
  String get configureConcreteMasonry;

  /// No description provided for @configureCeramicsPorcelain.
  ///
  /// In en, this message translates to:
  /// **'Ceramics & Porcelain'**
  String get configureCeramicsPorcelain;

  /// No description provided for @drawerSyncStatus.
  ///
  /// In en, this message translates to:
  /// **'Sync Status'**
  String get drawerSyncStatus;

  /// No description provided for @drawerHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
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

  /// No description provided for @expenseCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense Category'**
  String get expenseCategoryLabel;

  /// No description provided for @expenseReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense Reason'**
  String get expenseReasonLabel;

  /// No description provided for @requestNewExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Request New Category'**
  String get requestNewExpenseCategory;

  /// No description provided for @expenseCategoryRequestSavedForSync.
  ///
  /// In en, this message translates to:
  /// **'Category request saved. It will sync automatically.'**
  String get expenseCategoryRequestSavedForSync;

  /// No description provided for @expenseCategoryRequestSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Category request could not be saved. Please try again.'**
  String get expenseCategoryRequestSaveFailed;

  /// No description provided for @expenseCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get expenseCategoryName;

  /// No description provided for @expenseCategoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Tyre Replacement'**
  String get expenseCategoryNameHint;

  /// No description provided for @expenseReasonDescription.
  ///
  /// In en, this message translates to:
  /// **'Reason/Description'**
  String get expenseReasonDescription;

  /// No description provided for @uiRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get uiRetry;

  /// No description provided for @uiTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get uiTryAgain;

  /// No description provided for @uiAppLocked.
  ///
  /// In en, this message translates to:
  /// **'App is Locked'**
  String get uiAppLocked;

  /// No description provided for @uiAppLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Authenticate with your device lock or biometrics to continue'**
  String get uiAppLockedHint;

  /// No description provided for @uiUnlockApp.
  ///
  /// In en, this message translates to:
  /// **'Unlock App'**
  String get uiUnlockApp;

  /// No description provided for @uiExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get uiExit;

  /// No description provided for @uiAppLock.
  ///
  /// In en, this message translates to:
  /// **'App Lock'**
  String get uiAppLock;

  /// No description provided for @uiCaptureTaskPhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Task Photo'**
  String get uiCaptureTaskPhoto;

  /// No description provided for @uiCaptureTaskProof.
  ///
  /// In en, this message translates to:
  /// **'Capture Task Proof'**
  String get uiCaptureTaskProof;

  /// No description provided for @uiCaptureRagpickerPhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Ragpicker Photo'**
  String get uiCaptureRagpickerPhoto;

  /// No description provided for @uiCaptureRequestPhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Request Photo'**
  String get uiCaptureRequestPhoto;

  /// No description provided for @uiCaptureAnswerProof.
  ///
  /// In en, this message translates to:
  /// **'Capture Answer Proof'**
  String get uiCaptureAnswerProof;

  /// No description provided for @uiBluetoothScale.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth scale'**
  String get uiBluetoothScale;

  /// No description provided for @uiNearbyBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Nearby Bluetooth Classic devices'**
  String get uiNearbyBluetooth;

  /// No description provided for @uiOpenAppSettings.
  ///
  /// In en, this message translates to:
  /// **'Open app settings'**
  String get uiOpenAppSettings;

  /// No description provided for @uiExampleHint.
  ///
  /// In en, this message translates to:
  /// **'ex {value}'**
  String uiExampleHint(String value);

  /// No description provided for @uiDraftSummary.
  ///
  /// In en, this message translates to:
  /// **'{quantity} • {count} items'**
  String uiDraftSummary(String quantity, String count);

  /// No description provided for @uiRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Transfer Rejected!'**
  String get uiRequestRejected;

  /// No description provided for @uiNumberRejected.
  ///
  /// In en, this message translates to:
  /// **'{number} rejected.'**
  String uiNumberRejected(String number);

  /// No description provided for @uiStockInHand.
  ///
  /// In en, this message translates to:
  /// **'Stock in hand at the centre'**
  String get uiStockInHand;

  /// No description provided for @uiArrangedTruck.
  ///
  /// In en, this message translates to:
  /// **'Arranged truck'**
  String get uiArrangedTruck;

  /// No description provided for @uiTruckArrives.
  ///
  /// In en, this message translates to:
  /// **'Truck arrives'**
  String get uiTruckArrives;

  /// No description provided for @uiApprovedBy.
  ///
  /// In en, this message translates to:
  /// **'Approved by'**
  String get uiApprovedBy;

  /// No description provided for @uiAgentDispatch.
  ///
  /// In en, this message translates to:
  /// **'Agent dispatch'**
  String get uiAgentDispatch;

  /// No description provided for @uiDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get uiDriver;

  /// No description provided for @uiDriverDetail.
  ///
  /// In en, this message translates to:
  /// **'Driver Detail'**
  String get uiDriverDetail;

  /// No description provided for @uiLoadedWeight.
  ///
  /// In en, this message translates to:
  /// **'Loaded weight'**
  String get uiLoadedWeight;

  /// No description provided for @uiBales.
  ///
  /// In en, this message translates to:
  /// **'Bales / boris'**
  String get uiBales;

  /// No description provided for @uiDispatchedAt.
  ///
  /// In en, this message translates to:
  /// **'Dispatched at'**
  String get uiDispatchedAt;

  /// No description provided for @uiVehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number'**
  String get uiVehicleNumber;

  /// No description provided for @uiLoadedAt.
  ///
  /// In en, this message translates to:
  /// **'Loaded at'**
  String get uiLoadedAt;

  /// No description provided for @uiVehiclePhoto.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Photo'**
  String get uiVehiclePhoto;

  /// No description provided for @uiTransferNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Transfer request could not be saved. Please try again.'**
  String get uiTransferNotSaved;

  /// No description provided for @uiRejectTransfer.
  ///
  /// In en, this message translates to:
  /// **'Reject transfer'**
  String get uiRejectTransfer;

  /// No description provided for @uiConfirmRejection.
  ///
  /// In en, this message translates to:
  /// **'Confirm Rejection'**
  String get uiConfirmRejection;

  /// No description provided for @uiRemarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get uiRemarks;

  /// No description provided for @uiDispatched.
  ///
  /// In en, this message translates to:
  /// **'Dispatched'**
  String get uiDispatched;

  /// No description provided for @uiNumberDispatched.
  ///
  /// In en, this message translates to:
  /// **'{number} has been dispatched.'**
  String uiNumberDispatched(String number);

  /// No description provided for @uiSelectCenter.
  ///
  /// In en, this message translates to:
  /// **'Select a center.'**
  String get uiSelectCenter;

  /// No description provided for @uiExpenseLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load expense data.'**
  String get uiExpenseLoadFailed;

  /// No description provided for @uiNoExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses found.'**
  String get uiNoExpenses;

  /// No description provided for @uiReviewNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Collection review was not saved: {error}'**
  String uiReviewNotSaved(String error);

  /// No description provided for @uiBin.
  ///
  /// In en, this message translates to:
  /// **'Bin: {bin}'**
  String uiBin(String bin);

  /// No description provided for @uiVerifyCollection.
  ///
  /// In en, this message translates to:
  /// **'Verify Collection Details'**
  String get uiVerifyCollection;

  /// No description provided for @uiCaptureFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to capture photo: {error}'**
  String uiCaptureFailed(String error);

  /// No description provided for @uiOpeningCamera.
  ///
  /// In en, this message translates to:
  /// **'Opening camera...'**
  String get uiOpeningCamera;

  /// No description provided for @uiRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get uiRetake;

  /// No description provided for @uiUseSystemCamera.
  ///
  /// In en, this message translates to:
  /// **'Use System Camera'**
  String get uiUseSystemCamera;

  /// No description provided for @printerSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Printer settings'**
  String get printerSettingsTitle;

  /// No description provided for @printerSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Set once for your printer. It is saved on this phone.'**
  String get printerSettingsHint;

  /// No description provided for @printerPaperSize.
  ///
  /// In en, this message translates to:
  /// **'Paper size'**
  String get printerPaperSize;

  /// No description provided for @printerPaper58.
  ///
  /// In en, this message translates to:
  /// **'58 mm'**
  String get printerPaper58;

  /// No description provided for @printerPaper80.
  ///
  /// In en, this message translates to:
  /// **'80 mm'**
  String get printerPaper80;

  /// No description provided for @printerCutMode.
  ///
  /// In en, this message translates to:
  /// **'Auto cut'**
  String get printerCutMode;

  /// No description provided for @printerCutNone.
  ///
  /// In en, this message translates to:
  /// **'No cutter'**
  String get printerCutNone;

  /// No description provided for @printerCutPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial cut'**
  String get printerCutPartial;

  /// No description provided for @printerCutFull.
  ///
  /// In en, this message translates to:
  /// **'Full cut'**
  String get printerCutFull;

  /// No description provided for @printerSpeed.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth speed'**
  String get printerSpeed;

  /// No description provided for @printerSpeedSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get printerSpeedSafe;

  /// No description provided for @printerSpeedNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get printerSpeedNormal;

  /// No description provided for @printerSpeedFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get printerSpeedFast;

  /// No description provided for @printerSpeedHint.
  ///
  /// In en, this message translates to:
  /// **'If the print is garbled, choose Safe. If it is slow, choose Fast.'**
  String get printerSpeedHint;

  /// No description provided for @printerFeedBeforeCut.
  ///
  /// In en, this message translates to:
  /// **'Blank lines before the cut'**
  String get printerFeedBeforeCut;

  /// No description provided for @printerStyle.
  ///
  /// In en, this message translates to:
  /// **'Slip style'**
  String get printerStyle;

  /// No description provided for @printerStyleText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get printerStyleText;

  /// No description provided for @printerStylePicture.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get printerStylePicture;

  /// No description provided for @printerStyleTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get printerStyleTable;

  /// No description provided for @printerStyleHint.
  ///
  /// In en, this message translates to:
  /// **'Text is clear and quick. Table prints boxes in an Arial-like font, like a printed bill, and is a little slower. A slip with Gujarati or Hindi names always prints as a picture.'**
  String get printerStyleHint;

  /// No description provided for @printerShowTitle.
  ///
  /// In en, this message translates to:
  /// **'Print the name at the top'**
  String get printerShowTitle;

  /// No description provided for @printerTitleName.
  ///
  /// In en, this message translates to:
  /// **'Name at the top'**
  String get printerTitleName;

  /// No description provided for @printerCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact print'**
  String get printerCompact;

  /// No description provided for @printerCompactHint.
  ///
  /// In en, this message translates to:
  /// **'Smaller letters and tighter lines, so the slip is shorter.'**
  String get printerCompactHint;

  /// No description provided for @printerSideMargin.
  ///
  /// In en, this message translates to:
  /// **'Side margin'**
  String get printerSideMargin;

  /// No description provided for @printerMarginNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get printerMarginNone;

  /// No description provided for @printerMarginSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get printerMarginSmall;

  /// No description provided for @printerMarginMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get printerMarginMedium;

  /// No description provided for @printerMarginLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get printerMarginLarge;

  /// No description provided for @printerSideMarginHint.
  ///
  /// In en, this message translates to:
  /// **'If the print is cut off at the side, choose a bigger margin.'**
  String get printerSideMarginHint;

  /// No description provided for @printerTopGapHint.
  ///
  /// In en, this message translates to:
  /// **'The blank strip at the top of a slip is the paper between the print head and the cutter. Most printers leave it.'**
  String get printerTopGapHint;

  /// No description provided for @printerBoldText.
  ///
  /// In en, this message translates to:
  /// **'Bold text'**
  String get printerBoldText;

  /// No description provided for @printerBoldTextHint.
  ///
  /// In en, this message translates to:
  /// **'Thermal print is thin and fades; bold stays easy to read.'**
  String get printerBoldTextHint;

  /// No description provided for @printerTestSwitch.
  ///
  /// In en, this message translates to:
  /// **'Print 5 test strips'**
  String get printerTestSwitch;

  /// No description provided for @printerTestSwitchHint.
  ///
  /// In en, this message translates to:
  /// **'Instead of the slip. Shows what leaves the blank space above the first line.'**
  String get printerTestSwitchHint;

  /// No description provided for @printerCenterPrint.
  ///
  /// In en, this message translates to:
  /// **'Center the print on the slip'**
  String get printerCenterPrint;

  /// No description provided for @printerSettingsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get printerSettingsSave;

  /// No description provided for @expenseSubcategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Subcategory (optional)'**
  String get expenseSubcategoryLabel;

  /// No description provided for @selectExpenseSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Select subcategory'**
  String get selectExpenseSubcategory;

  /// No description provided for @selectExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Expense Category'**
  String get selectExpenseCategory;

  /// No description provided for @expenseAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense Amount (₹)'**
  String get expenseAmountLabel;

  /// No description provided for @expenseAmountHint.
  ///
  /// In en, this message translates to:
  /// **'₹ Enter Expense Amount'**
  String get expenseAmountHint;

  /// No description provided for @expenseAmountExceedsWalletBalance.
  ///
  /// In en, this message translates to:
  /// **'Amount cannot exceed the available wallet balance of ₹{balance}.'**
  String expenseAmountExceedsWalletBalance(String balance);

  /// No description provided for @uploadReceiptLabel.
  ///
  /// In en, this message translates to:
  /// **'Upload Receipt'**
  String get uploadReceiptLabel;

  /// No description provided for @capturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Photo'**
  String get capturePhoto;

  /// No description provided for @receiptSupportMessage.
  ///
  /// In en, this message translates to:
  /// **'Supported: JPG, PNG (Max 5MB). Receipt must be clearly visible for supervisor review.'**
  String get receiptSupportMessage;

  /// No description provided for @expenseDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get expenseDescriptionLabel;

  /// No description provided for @expenseDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add Description'**
  String get expenseDescriptionHint;

  /// No description provided for @expenseDescriptionCounter.
  ///
  /// In en, this message translates to:
  /// **'Max 150 Characters'**
  String get expenseDescriptionCounter;

  /// No description provided for @submitExpenseClaim.
  ///
  /// In en, this message translates to:
  /// **'Submit Expense Claim'**
  String get submitExpenseClaim;

  /// No description provided for @expenseSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Submitted!'**
  String get expenseSubmittedTitle;

  /// No description provided for @expenseSubmittedDeduction.
  ///
  /// In en, this message translates to:
  /// **'₹{amount} deducted from your wallet balance.'**
  String expenseSubmittedDeduction(String amount);

  /// No description provided for @expenseSubmittedBalance.
  ///
  /// In en, this message translates to:
  /// **'Remaining Balance: ₹{balance}'**
  String expenseSubmittedBalance(String balance);

  /// No description provided for @expenseBackToWallet.
  ///
  /// In en, this message translates to:
  /// **'Back to Wallet'**
  String get expenseBackToWallet;

  /// No description provided for @expensePendingPrefix.
  ///
  /// In en, this message translates to:
  /// **'This entry will be marked as '**
  String get expensePendingPrefix;

  /// No description provided for @expensePendingStatus.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get expensePendingStatus;

  /// No description provided for @expensePendingSuffix.
  ///
  /// In en, this message translates to:
  /// **' until reviewed by a supervisor.'**
  String get expensePendingSuffix;

  /// No description provided for @expenseCategoryLabour.
  ///
  /// In en, this message translates to:
  /// **'Labour'**
  String get expenseCategoryLabour;

  /// No description provided for @expenseCategoryFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel / Diesel'**
  String get expenseCategoryFuel;

  /// No description provided for @expenseCategoryVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Maintenance'**
  String get expenseCategoryVehicle;

  /// No description provided for @expenseCategoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food / Refreshment'**
  String get expenseCategoryFood;

  /// No description provided for @expenseCategorySupplies.
  ///
  /// In en, this message translates to:
  /// **'Supplies / Loading Material'**
  String get expenseCategorySupplies;

  /// No description provided for @expenseCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other expense types'**
  String get expenseCategoryOther;

  /// No description provided for @expenseClaimReference.
  ///
  /// In en, this message translates to:
  /// **'#EXP-2026-089'**
  String get expenseClaimReference;

  /// No description provided for @expenseDetailCategory.
  ///
  /// In en, this message translates to:
  /// **'Expense Category'**
  String get expenseDetailCategory;

  /// No description provided for @expenseDetailAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get expenseDetailAmount;

  /// No description provided for @expenseDetailAmountValue.
  ///
  /// In en, this message translates to:
  /// **'₹350'**
  String get expenseDetailAmountValue;

  /// No description provided for @expenseRequestedBy.
  ///
  /// In en, this message translates to:
  /// **'Requested By'**
  String get expenseRequestedBy;

  /// No description provided for @expenseRequestedByValue.
  ///
  /// In en, this message translates to:
  /// **'Rahul Patel'**
  String get expenseRequestedByValue;

  /// No description provided for @expenseDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get expenseDateTime;

  /// No description provided for @expenseRequestStatus.
  ///
  /// In en, this message translates to:
  /// **'Request Status'**
  String get expenseRequestStatus;

  /// No description provided for @expenseWaitingSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Supervisor'**
  String get expenseWaitingSupervisor;

  /// No description provided for @expenseVerifiedSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Verified by Supervisor'**
  String get expenseVerifiedSupervisor;

  /// No description provided for @expenseUploadedPhoto.
  ///
  /// In en, this message translates to:
  /// **'Uploaded Photo'**
  String get expenseUploadedPhoto;

  /// No description provided for @expenseDetailDescription.
  ///
  /// In en, this message translates to:
  /// **'Please state the purpose of this expense and any relevant details needed for supervisor approval.'**
  String get expenseDetailDescription;

  /// No description provided for @expenseRejectReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Reason for Reject'**
  String get expenseRejectReasonTitle;

  /// No description provided for @expenseRejectReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get expenseRejectReasonLabel;

  /// No description provided for @expenseRejectReasonValue.
  ///
  /// In en, this message translates to:
  /// **'Invalid / Clear Bill Missing\nPolicy Violation / Personal Expense'**
  String get expenseRejectReasonValue;

  /// No description provided for @expenseRejectRemarksLabel.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get expenseRejectRemarksLabel;

  /// No description provided for @expenseRejectRemarksValue.
  ///
  /// In en, this message translates to:
  /// **'This request violates company policy as a duplicate receipt was submitted. Expense rejected.'**
  String get expenseRejectRemarksValue;

  /// No description provided for @cashDetailPendingReference.
  ///
  /// In en, this message translates to:
  /// **'#REQ-2026-088'**
  String get cashDetailPendingReference;

  /// No description provided for @cashDetailApprovedReference.
  ///
  /// In en, this message translates to:
  /// **'#REQ-2026-087'**
  String get cashDetailApprovedReference;

  /// No description provided for @cashDetailRejectedReference.
  ///
  /// In en, this message translates to:
  /// **'#REQ-2026-086'**
  String get cashDetailRejectedReference;

  /// No description provided for @cashDetailRequestReason.
  ///
  /// In en, this message translates to:
  /// **'Request Reason'**
  String get cashDetailRequestReason;

  /// No description provided for @cashDetailAmountValue.
  ///
  /// In en, this message translates to:
  /// **'₹1000'**
  String get cashDetailAmountValue;

  /// No description provided for @cashDetailDateTimeValue.
  ///
  /// In en, this message translates to:
  /// **'Today • 08:15 AM'**
  String get cashDetailDateTimeValue;

  /// No description provided for @cashDetailWaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Supervisor Approval'**
  String get cashDetailWaitingApproval;

  /// No description provided for @cashDetailApprovedSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Approved by Supervisor'**
  String get cashDetailApprovedSupervisor;

  /// No description provided for @cashDetailApprovedNote.
  ///
  /// In en, this message translates to:
  /// **'Note: {amount} credited to your active cash wallet balance.'**
  String cashDetailApprovedNote(String amount);

  /// No description provided for @cashDetailRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Invalid / Incomplete Request'**
  String get cashDetailRejectReason;

  /// No description provided for @cashDetailRejectRemarks.
  ///
  /// In en, this message translates to:
  /// **'Your existing wallet balance is sufficient for today\'s route. Please log pending expenses first.'**
  String get cashDetailRejectRemarks;

  /// No description provided for @startYourCollections.
  ///
  /// In en, this message translates to:
  /// **'Start your collections'**
  String get startYourCollections;

  /// No description provided for @recentCollections.
  ///
  /// In en, this message translates to:
  /// **'Recent Collections'**
  String get recentCollections;

  /// No description provided for @collectionReceipt248.
  ///
  /// In en, this message translates to:
  /// **'RC-000248'**
  String get collectionReceipt248;

  /// No description provided for @collectionReceipt247.
  ///
  /// In en, this message translates to:
  /// **'RC-000247'**
  String get collectionReceipt247;

  /// No description provided for @collectionReceipt246.
  ///
  /// In en, this message translates to:
  /// **'RC-000246'**
  String get collectionReceipt246;

  /// No description provided for @collectionWeight245.
  ///
  /// In en, this message translates to:
  /// **'245 kg'**
  String get collectionWeight245;

  /// No description provided for @collectionWeight115.
  ///
  /// In en, this message translates to:
  /// **'115 kg'**
  String get collectionWeight115;

  /// No description provided for @collectionWeight320.
  ///
  /// In en, this message translates to:
  /// **'320 kg'**
  String get collectionWeight320;

  /// No description provided for @collectionRejectedSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Rejected by Supervisor'**
  String get collectionRejectedSupervisor;

  /// No description provided for @recordsCollectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Collections Records'**
  String get recordsCollectionsTitle;

  /// No description provided for @recordsCollectionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage all your collections'**
  String get recordsCollectionsSubtitle;

  /// No description provided for @recordsHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get recordsHistory;

  /// No description provided for @recordsDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get recordsDrafts;

  /// No description provided for @recordsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Here...'**
  String get recordsSearchHint;

  /// No description provided for @recordsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get recordsAll;

  /// No description provided for @recordsAllCollections.
  ///
  /// In en, this message translates to:
  /// **'All Collections'**
  String get recordsAllCollections;

  /// No description provided for @recordsFilterByDate.
  ///
  /// In en, this message translates to:
  /// **'Filter By Date'**
  String get recordsFilterByDate;

  /// No description provided for @recordsFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get recordsFilterTitle;

  /// No description provided for @recordsSelectTypes.
  ///
  /// In en, this message translates to:
  /// **'Select Types'**
  String get recordsSelectTypes;

  /// No description provided for @recordsApplyFilter.
  ///
  /// In en, this message translates to:
  /// **'Apply Filter'**
  String get recordsApplyFilter;

  /// No description provided for @recordsFilterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get recordsFilterToday;

  /// No description provided for @recordsFilterYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get recordsFilterYesterday;

  /// No description provided for @recordsFilterLastSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get recordsFilterLastSevenDays;

  /// No description provided for @recordsTodayCollections.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Collections'**
  String get recordsTodayCollections;

  /// No description provided for @recordsYesterdayCollections.
  ///
  /// In en, this message translates to:
  /// **'Yesterday’s Collections'**
  String get recordsYesterdayCollections;

  /// No description provided for @recordsOctoberCollections.
  ///
  /// In en, this message translates to:
  /// **'22 October Collections'**
  String get recordsOctoberCollections;

  /// No description provided for @recordsDatedCollections.
  ///
  /// In en, this message translates to:
  /// **'{date} Collections'**
  String recordsDatedCollections(String date);

  /// No description provided for @recordsCollectionDrafts.
  ///
  /// In en, this message translates to:
  /// **'Collection Drafts'**
  String get recordsCollectionDrafts;

  /// No description provided for @recordsTodayTime.
  ///
  /// In en, this message translates to:
  /// **'Today • 08:15 AM'**
  String get recordsTodayTime;

  /// No description provided for @recordsOctober22Time.
  ///
  /// In en, this message translates to:
  /// **'22 October • 11:15 AM'**
  String get recordsOctober22Time;

  /// No description provided for @recordsOctober21Time.
  ///
  /// In en, this message translates to:
  /// **'21 October • 03:15 PM'**
  String get recordsOctober21Time;

  /// No description provided for @recordsFiveItemsSelected.
  ///
  /// In en, this message translates to:
  /// **'5 Items Selected'**
  String get recordsFiveItemsSelected;

  /// No description provided for @recordsDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get recordsDiscard;

  /// No description provided for @recordsContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get recordsContinue;

  /// No description provided for @recordsAreYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get recordsAreYouSure;

  /// No description provided for @recordsDiscardConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to discard this collection draft'**
  String get recordsDiscardConfirmation;

  /// No description provided for @recordsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get recordsCancel;

  /// No description provided for @recordsNoDrafts.
  ///
  /// In en, this message translates to:
  /// **'No drafts for now'**
  String get recordsNoDrafts;

  /// No description provided for @recordsNoCollectionHistory.
  ///
  /// In en, this message translates to:
  /// **'No Collection History for now'**
  String get recordsNoCollectionHistory;

  /// No description provided for @profileUserProfile.
  ///
  /// In en, this message translates to:
  /// **'User Profile'**
  String get profileUserProfile;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Account details & info'**
  String get profileSubtitle;

  /// No description provided for @profileAccountInformation.
  ///
  /// In en, this message translates to:
  /// **'Account Information'**
  String get profileAccountInformation;

  /// No description provided for @profileAssignedFacility.
  ///
  /// In en, this message translates to:
  /// **'Assigned Facility'**
  String get profileAssignedFacility;

  /// No description provided for @profileFacilityValue.
  ///
  /// In en, this message translates to:
  /// **'EERL – Surat South'**
  String get profileFacilityValue;

  /// No description provided for @profileSupervisorFacilityValue.
  ///
  /// In en, this message translates to:
  /// **'4 - facilities assigned'**
  String get profileSupervisorFacilityValue;

  /// No description provided for @profileSupervisorSessionExpiryValue.
  ///
  /// In en, this message translates to:
  /// **'Expires in 6h 24m'**
  String get profileSupervisorSessionExpiryValue;

  /// No description provided for @profileAssignedCentersTitle.
  ///
  /// In en, this message translates to:
  /// **'Assigned Centers'**
  String get profileAssignedCentersTitle;

  /// No description provided for @profileCenterSouth.
  ///
  /// In en, this message translates to:
  /// **'EERL – Surat South'**
  String get profileCenterSouth;

  /// No description provided for @profileCenterNorth.
  ///
  /// In en, this message translates to:
  /// **'EERL – Surat North'**
  String get profileCenterNorth;

  /// No description provided for @profileCenterWest.
  ///
  /// In en, this message translates to:
  /// **'EERL – Surat West'**
  String get profileCenterWest;

  /// No description provided for @profileCenterEast.
  ///
  /// In en, this message translates to:
  /// **'EERL – Surat East'**
  String get profileCenterEast;

  /// No description provided for @profileMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get profileMobileNumber;

  /// No description provided for @profileMobileValue.
  ///
  /// In en, this message translates to:
  /// **'+91 98765 43210'**
  String get profileMobileValue;

  /// No description provided for @profileRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get profileRole;

  /// No description provided for @profileSessionExpires.
  ///
  /// In en, this message translates to:
  /// **'Session Expires'**
  String get profileSessionExpires;

  /// No description provided for @profileSessionExpiryValue.
  ///
  /// In en, this message translates to:
  /// **'29 July'**
  String get profileSessionExpiryValue;

  /// No description provided for @profileActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get profileActions;

  /// No description provided for @profileSyncData.
  ///
  /// In en, this message translates to:
  /// **'Sync Data'**
  String get profileSyncData;

  /// No description provided for @profileSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sync your offline data'**
  String get profileSyncSubtitle;

  /// No description provided for @profileExportOutbox.
  ///
  /// In en, this message translates to:
  /// **'Export Outbox'**
  String get profileExportOutbox;

  /// No description provided for @profileExportOutboxSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export only pending outbox table rows as a TXT file'**
  String get profileExportOutboxSubtitle;

  /// No description provided for @profileExportOutboxFailed.
  ///
  /// In en, this message translates to:
  /// **'Outbox data could not be exported. Please try again.'**
  String get profileExportOutboxFailed;

  /// No description provided for @profileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccount;

  /// No description provided for @profileLogoutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out from your account'**
  String get profileLogoutSubtitle;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account'**
  String get profileDeleteAccountSubtitle;

  /// No description provided for @profileLanguageEnglishShort.
  ///
  /// In en, this message translates to:
  /// **'ENG'**
  String get profileLanguageEnglishShort;

  /// No description provided for @profileLanguageGujaratiShort.
  ///
  /// In en, this message translates to:
  /// **'GUJ'**
  String get profileLanguageGujaratiShort;

  /// No description provided for @profileLanguageHindiShort.
  ///
  /// In en, this message translates to:
  /// **'HIN'**
  String get profileLanguageHindiShort;

  /// No description provided for @collectionDetailPending.
  ///
  /// In en, this message translates to:
  /// **'Pending Supervisor Verification'**
  String get collectionDetailPending;

  /// No description provided for @collectionDetailApproved.
  ///
  /// In en, this message translates to:
  /// **'Verified & Approved'**
  String get collectionDetailApproved;

  /// No description provided for @collectionApprovalSuccess.
  ///
  /// In en, this message translates to:
  /// **'Collection approved successfully.'**
  String get collectionApprovalSuccess;

  /// No description provided for @collectionDetailReasonForReject.
  ///
  /// In en, this message translates to:
  /// **'Reason for Reject'**
  String get collectionDetailReasonForReject;

  /// No description provided for @collectionDetailReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get collectionDetailReasonLabel;

  /// No description provided for @collectionDetailReasonValue.
  ///
  /// In en, this message translates to:
  /// **'No Vehicle Available'**
  String get collectionDetailReasonValue;

  /// No description provided for @collectionDetailRemarksLabel.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get collectionDetailRemarksLabel;

  /// No description provided for @collectionDetailRemarksValue.
  ///
  /// In en, this message translates to:
  /// **'All yard trucks are currently out. Try after 2PM.'**
  String get collectionDetailRemarksValue;

  /// No description provided for @collectionDetailId.
  ///
  /// In en, this message translates to:
  /// **'Collection ID:'**
  String get collectionDetailId;

  /// No description provided for @collectionDetailSlipNumber.
  ///
  /// In en, this message translates to:
  /// **'Slip number'**
  String get collectionDetailSlipNumber;

  /// No description provided for @collectionDetailDocumentNumber.
  ///
  /// In en, this message translates to:
  /// **'Document number'**
  String get collectionDetailDocumentNumber;

  /// No description provided for @collectionDetailDocumentPending.
  ///
  /// In en, this message translates to:
  /// **'Given after sync'**
  String get collectionDetailDocumentPending;

  /// No description provided for @collectionDetailDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get collectionDetailDateTime;

  /// No description provided for @collectionDetailDateValue.
  ///
  /// In en, this message translates to:
  /// **'24 Oct 2026, 03:45 PM'**
  String get collectionDetailDateValue;

  /// No description provided for @collectionDetailType.
  ///
  /// In en, this message translates to:
  /// **'Collection type'**
  String get collectionDetailType;

  /// No description provided for @collectionDetailAgent.
  ///
  /// In en, this message translates to:
  /// **'Collection Agent'**
  String get collectionDetailAgent;

  /// No description provided for @collectionDetailReceivedItems.
  ///
  /// In en, this message translates to:
  /// **'Received Items'**
  String get collectionDetailReceivedItems;

  /// No description provided for @collectionDetailPetBottles.
  ///
  /// In en, this message translates to:
  /// **'PET Bottles'**
  String get collectionDetailPetBottles;

  /// No description provided for @collectionDetailHdpeRigid.
  ///
  /// In en, this message translates to:
  /// **'HDPE Rigid'**
  String get collectionDetailHdpeRigid;

  /// No description provided for @collectionDetailPpHardPlastics.
  ///
  /// In en, this message translates to:
  /// **'PP Hard Plastics'**
  String get collectionDetailPpHardPlastics;

  /// No description provided for @collectionDetailCollectionWeight.
  ///
  /// In en, this message translates to:
  /// **'Collection Weight *'**
  String get collectionDetailCollectionWeight;

  /// No description provided for @collectionDetailVerifiedWeight.
  ///
  /// In en, this message translates to:
  /// **'Verified Weight'**
  String get collectionDetailVerifiedWeight;

  /// No description provided for @collectionDetailRate.
  ///
  /// In en, this message translates to:
  /// **'Rate:'**
  String get collectionDetailRate;

  /// No description provided for @collectionDetailMaterialTotal.
  ///
  /// In en, this message translates to:
  /// **'Total:'**
  String get collectionDetailMaterialTotal;

  /// No description provided for @collectionDetailRampPersonPhoto.
  ///
  /// In en, this message translates to:
  /// **'Ramp Person Photo'**
  String get collectionDetailRampPersonPhoto;

  /// No description provided for @collectionDetailTotalCollectionWeight.
  ///
  /// In en, this message translates to:
  /// **'Total Collection Weight'**
  String get collectionDetailTotalCollectionWeight;

  /// No description provided for @collectionDetailTotalVerifiedWeight.
  ///
  /// In en, this message translates to:
  /// **'Total Verified Weight'**
  String get collectionDetailTotalVerifiedWeight;

  /// No description provided for @collectionDetailWeightComparison.
  ///
  /// In en, this message translates to:
  /// **'Weight Comparison'**
  String get collectionDetailWeightComparison;

  /// No description provided for @collectionDetailComparisonHint.
  ///
  /// In en, this message translates to:
  /// **'(0.00 KG Difference if exact match)'**
  String get collectionDetailComparisonHint;

  /// No description provided for @collectionDetailTotalPrice.
  ///
  /// In en, this message translates to:
  /// **'Total Price'**
  String get collectionDetailTotalPrice;

  /// No description provided for @collectionDetailPreviewSlip.
  ///
  /// In en, this message translates to:
  /// **'Preview Slip'**
  String get collectionDetailPreviewSlip;

  /// No description provided for @syncOfflineDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Offline Data'**
  String get syncOfflineDataTitle;

  /// No description provided for @syncPendingCollections.
  ///
  /// In en, this message translates to:
  /// **'3 collection Pending'**
  String get syncPendingCollections;

  /// No description provided for @syncPendingItems.
  ///
  /// In en, this message translates to:
  /// **'{count} item(s) pending sync'**
  String syncPendingItems(int count);

  /// No description provided for @syncInternetRequired.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Pending data was not changed.'**
  String get syncInternetRequired;

  /// No description provided for @syncAlreadySyncedTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Already Synced'**
  String get syncAlreadySyncedTitle;

  /// No description provided for @syncCheckingTitle.
  ///
  /// In en, this message translates to:
  /// **'Checking for New Data'**
  String get syncCheckingTitle;

  /// No description provided for @syncDownloadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could Not Get the Latest Data'**
  String get syncDownloadFailedTitle;

  /// No description provided for @syncDownloadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while getting the latest data. Try again in a little while.'**
  String get syncDownloadFailedMessage;

  /// No description provided for @accountSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'You cannot use the app right now'**
  String get accountSetupTitle;

  /// No description provided for @syncSuccessfulTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Synced Successfully'**
  String get syncSuccessfulTitle;

  /// No description provided for @syncBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get syncBack;

  /// No description provided for @logoutConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutConfirmationTitle;

  /// No description provided for @logoutConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Any pending offline data will be synced before logout.'**
  String get logoutConfirmationMessage;

  /// No description provided for @logoutUnsyncedTripsPending.
  ///
  /// In en, this message translates to:
  /// **'3 Unsynced Trips Pending'**
  String get logoutUnsyncedTripsPending;

  /// No description provided for @logoutSyncRequired.
  ///
  /// In en, this message translates to:
  /// **'Pending data could not be synced. Please try again before logging out.'**
  String get logoutSyncRequired;

  /// No description provided for @logoutNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get logoutNo;

  /// No description provided for @logoutYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get logoutYes;

  /// No description provided for @helpCallSupport.
  ///
  /// In en, this message translates to:
  /// **'Call Support'**
  String get helpCallSupport;

  /// No description provided for @helpCallSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Available 24/7 for field issues'**
  String get helpCallSupportSubtitle;

  /// No description provided for @helpInstantHelp.
  ///
  /// In en, this message translates to:
  /// **'Instant Help'**
  String get helpInstantHelp;

  /// No description provided for @helpInstantHelpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Chat with a support agent'**
  String get helpInstantHelpSubtitle;

  /// No description provided for @helpFrequentlyAskedQuestions.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get helpFrequentlyAskedQuestions;

  /// No description provided for @helpPrinterQuestion.
  ///
  /// In en, this message translates to:
  /// **'Printer is not printing receipts?'**
  String get helpPrinterQuestion;

  /// No description provided for @helpPrinterAnswer.
  ///
  /// In en, this message translates to:
  /// **'1. Turn Bluetooth OFF and ON.\n2. Restart thermal printer.\n3. Go to App Settings > Printer and run \'Test Print\'.'**
  String get helpPrinterAnswer;

  /// No description provided for @helpAddExpenseQuestion.
  ///
  /// In en, this message translates to:
  /// **'How to Add Expense?'**
  String get helpAddExpenseQuestion;

  /// No description provided for @helpAddExpenseAnswer.
  ///
  /// In en, this message translates to:
  /// **'1. Open Wallet & Log Expense.\n2. Tap Log Expense.\n3. Enter the details and add a receipt.'**
  String get helpAddExpenseAnswer;

  /// No description provided for @helpTransferQuestion.
  ///
  /// In en, this message translates to:
  /// **'How to Transfer Requests'**
  String get helpTransferQuestion;

  /// No description provided for @helpTransferAnswer.
  ///
  /// In en, this message translates to:
  /// **'Open Transfer Requests from the menu and follow the on-screen instructions.'**
  String get helpTransferAnswer;

  /// No description provided for @helpSyncQuestion.
  ///
  /// In en, this message translates to:
  /// **'How to do Sync Backup?'**
  String get helpSyncQuestion;

  /// No description provided for @helpSyncAnswer.
  ///
  /// In en, this message translates to:
  /// **'Open Sync Status from the menu and tap Sync Now.'**
  String get helpSyncAnswer;

  /// No description provided for @helpBluetoothQuestion.
  ///
  /// In en, this message translates to:
  /// **'What should I do if my Bluetooth printer won\'t connect?'**
  String get helpBluetoothQuestion;

  /// No description provided for @helpBluetoothAnswer.
  ///
  /// In en, this message translates to:
  /// **'Make sure Bluetooth is enabled, restart the printer, then reconnect it from App Settings > Printer.'**
  String get helpBluetoothAnswer;

  /// No description provided for @collectionItemsReceived.
  ///
  /// In en, this message translates to:
  /// **'Items Received'**
  String get collectionItemsReceived;

  /// No description provided for @collectionItemsReceivedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select the items received from this Collection types and enter the quantity.'**
  String get collectionItemsReceivedSubtitle;

  /// No description provided for @collectionSelectWasteItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Waste Items'**
  String get collectionSelectWasteItemsTitle;

  /// No description provided for @collectionSelectWasteItemsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose materials collected from the location to proceed.'**
  String get collectionSelectWasteItemsSubtitle;

  /// No description provided for @collectionTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Collection types'**
  String get collectionTypeLabel;

  /// No description provided for @collectionSelectType.
  ///
  /// In en, this message translates to:
  /// **'Select Collection type'**
  String get collectionSelectType;

  /// No description provided for @collectionAddItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get collectionAddItemLabel;

  /// No description provided for @collectionSelectWasteItem.
  ///
  /// In en, this message translates to:
  /// **'Select Waste Item'**
  String get collectionSelectWasteItem;

  /// No description provided for @collectionItemsSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} Items Selected'**
  String collectionItemsSelected(int count);

  /// No description provided for @collectionVehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Number Plate'**
  String get collectionVehicleNumber;

  /// No description provided for @collectionD2dVehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Number'**
  String get collectionD2dVehicleNumber;

  /// No description provided for @collectionGivenBy.
  ///
  /// In en, this message translates to:
  /// **'Given By'**
  String get collectionGivenBy;

  /// No description provided for @collectionDriverNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Driver Name'**
  String get collectionDriverNameHint;

  /// No description provided for @collectionCaptureVehiclePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Vehicle Photo'**
  String get collectionCaptureVehiclePhoto;

  /// No description provided for @collectionVehiclePhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Upload a photo to record and verify details.'**
  String get collectionVehiclePhotoHint;

  /// No description provided for @collectionNoVehicleFound.
  ///
  /// In en, this message translates to:
  /// **'No Vehicle Found'**
  String get collectionNoVehicleFound;

  /// No description provided for @collectionContactSupervisorUpdateFleet.
  ///
  /// In en, this message translates to:
  /// **'Contact Supervisor to update fleet list.'**
  String get collectionContactSupervisorUpdateFleet;

  /// No description provided for @collectionContactSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Contact Supervisor'**
  String get collectionContactSupervisor;

  /// No description provided for @collectionContactSupervisorIfNotFound.
  ///
  /// In en, this message translates to:
  /// **'Contact Supervisor If not Found'**
  String get collectionContactSupervisorIfNotFound;

  /// No description provided for @collectionMrfAgentName.
  ///
  /// In en, this message translates to:
  /// **'MRF Agent Name'**
  String get collectionMrfAgentName;

  /// No description provided for @collectionMrfShort.
  ///
  /// In en, this message translates to:
  /// **'MRF'**
  String get collectionMrfShort;

  /// No description provided for @collectionMrfDetails.
  ///
  /// In en, this message translates to:
  /// **'MRF Details'**
  String get collectionMrfDetails;

  /// No description provided for @collectionFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get collectionFullName;

  /// No description provided for @collectionMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get collectionMobileNumber;

  /// No description provided for @collectionTeamVerifiedBy.
  ///
  /// In en, this message translates to:
  /// **'Team details verified by '**
  String get collectionTeamVerifiedBy;

  /// No description provided for @collectionSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Supervisor'**
  String get collectionSupervisor;

  /// No description provided for @collectionMrfLabor.
  ///
  /// In en, this message translates to:
  /// **'MRF labor'**
  String get collectionMrfLabor;

  /// No description provided for @collectionLaborOne.
  ///
  /// In en, this message translates to:
  /// **'Labor 1'**
  String get collectionLaborOne;

  /// No description provided for @collectionPersonName.
  ///
  /// In en, this message translates to:
  /// **'Select Person Name'**
  String get collectionPersonName;

  /// No description provided for @collectionRagpickerPerson.
  ///
  /// In en, this message translates to:
  /// **'Ragpicker Person'**
  String get collectionRagpickerPerson;

  /// No description provided for @collectionPlasticCount.
  ///
  /// In en, this message translates to:
  /// **'Plastic (12)'**
  String get collectionPlasticCount;

  /// No description provided for @collectionNonPlasticCount.
  ///
  /// In en, this message translates to:
  /// **'Non-Plastic (10)'**
  String get collectionNonPlasticCount;

  /// No description provided for @collectionMilkPouch.
  ///
  /// In en, this message translates to:
  /// **'Milk Pouch / Soft Plastic'**
  String get collectionMilkPouch;

  /// No description provided for @collectionMultiLayer.
  ///
  /// In en, this message translates to:
  /// **'Multi-Layer Packaging'**
  String get collectionMultiLayer;

  /// No description provided for @collectionMixedGarbage.
  ///
  /// In en, this message translates to:
  /// **'Mixed Garbage'**
  String get collectionMixedGarbage;

  /// No description provided for @collectionCaptureInstruction.
  ///
  /// In en, this message translates to:
  /// **'Capture all collection photos for review (JPG/PNG, under 5MB).'**
  String get collectionCaptureInstruction;

  /// No description provided for @collectionCaptureInstructionShort.
  ///
  /// In en, this message translates to:
  /// **'Capture all collection photos for review'**
  String get collectionCaptureInstructionShort;

  /// No description provided for @collectionUnitKg.
  ///
  /// In en, this message translates to:
  /// **'KG'**
  String get collectionUnitKg;

  /// No description provided for @collectionUnitPcs.
  ///
  /// In en, this message translates to:
  /// **'PCS'**
  String get collectionUnitPcs;

  /// No description provided for @collectionRatePerUnit.
  ///
  /// In en, this message translates to:
  /// **'Rate/{unit}'**
  String collectionRatePerUnit(String unit);

  /// No description provided for @collectionPaymentCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get collectionPaymentCash;

  /// No description provided for @collectionPaymentUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get collectionPaymentUpi;

  /// No description provided for @collectionPaymentType.
  ///
  /// In en, this message translates to:
  /// **'Payment Type'**
  String get collectionPaymentType;

  /// No description provided for @collectionCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collectionCollected;

  /// No description provided for @collectionWeight.
  ///
  /// In en, this message translates to:
  /// **'Collection Weight'**
  String get collectionWeight;

  /// No description provided for @collectionVerifiedWeight.
  ///
  /// In en, this message translates to:
  /// **'Verified Weight'**
  String get collectionVerifiedWeight;

  /// No description provided for @collectionPieces.
  ///
  /// In en, this message translates to:
  /// **'Collection Pieces'**
  String get collectionPieces;

  /// No description provided for @collectionVerifiedPieces.
  ///
  /// In en, this message translates to:
  /// **'Verified Pieces'**
  String get collectionVerifiedPieces;

  /// No description provided for @collectionCapturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Photo'**
  String get collectionCapturePhoto;

  /// No description provided for @collectionRampPersonPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload Ramp Person Photo'**
  String get collectionRampPersonPhoto;

  /// No description provided for @collectionRampHandoverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Handover Photo'**
  String get collectionRampHandoverPhoto;

  /// No description provided for @collectionRampHandoverPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Capture a photo as proof of handover.'**
  String get collectionRampHandoverPhotoHint;

  /// No description provided for @collectionTotalWeight.
  ///
  /// In en, this message translates to:
  /// **'Total Collection Weight'**
  String get collectionTotalWeight;

  /// No description provided for @collectionWeightDifference.
  ///
  /// In en, this message translates to:
  /// **'Weight Comparison'**
  String get collectionWeightDifference;

  /// No description provided for @collectionTotalPrice.
  ///
  /// In en, this message translates to:
  /// **'Total Price'**
  String get collectionTotalPrice;

  /// No description provided for @collectionSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as Draft'**
  String get collectionSaveDraft;

  /// No description provided for @collectionSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get collectionSubmit;

  /// No description provided for @collectionSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Collection Submitted'**
  String get collectionSubmitted;

  /// No description provided for @collectionSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Successfully!'**
  String get collectionSuccessfully;

  /// No description provided for @collectionPreviewSlip.
  ///
  /// In en, this message translates to:
  /// **'Preview Slip'**
  String get collectionPreviewSlip;

  /// No description provided for @collectionAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add New Collection'**
  String get collectionAddNew;

  /// No description provided for @collectionCollectedItems.
  ///
  /// In en, this message translates to:
  /// **'Collected Items'**
  String get collectionCollectedItems;

  /// No description provided for @collectionThankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank You'**
  String get collectionThankYou;

  /// No description provided for @collectionShareSlip.
  ///
  /// In en, this message translates to:
  /// **'Share Slip'**
  String get collectionShareSlip;

  /// No description provided for @collectionPrintSlip.
  ///
  /// In en, this message translates to:
  /// **'Print Slip'**
  String get collectionPrintSlip;

  /// No description provided for @collectionBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get collectionBackToHome;

  /// No description provided for @collectionSelectVehicle.
  ///
  /// In en, this message translates to:
  /// **'Select Vehicle Number Plate'**
  String get collectionSelectVehicle;

  /// No description provided for @collectionSelectPerson.
  ///
  /// In en, this message translates to:
  /// **'Select Person Name'**
  String get collectionSelectPerson;

  /// No description provided for @collectionSelectMrfAgent.
  ///
  /// In en, this message translates to:
  /// **'Select MRF Agent Name'**
  String get collectionSelectMrfAgent;

  /// No description provided for @collectionChoosePhotoSource.
  ///
  /// In en, this message translates to:
  /// **'Choose Photo Source'**
  String get collectionChoosePhotoSource;

  /// No description provided for @collectionCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get collectionCamera;

  /// No description provided for @collectionGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get collectionGallery;

  /// No description provided for @collectionRampPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Upload a photo to record and verify person details.'**
  String get collectionRampPhotoHint;

  /// No description provided for @collectionReceiptId.
  ///
  /// In en, this message translates to:
  /// **'Receipt ID:'**
  String get collectionReceiptId;

  /// No description provided for @collectionReceiptCenter.
  ///
  /// In en, this message translates to:
  /// **'collection center:'**
  String get collectionReceiptCenter;

  /// No description provided for @collectionReceiptSupervisor.
  ///
  /// In en, this message translates to:
  /// **'MRF Supervisor:'**
  String get collectionReceiptSupervisor;

  /// No description provided for @collectionReceiptLabor.
  ///
  /// In en, this message translates to:
  /// **'Labor:'**
  String get collectionReceiptLabor;

  /// No description provided for @collectionReceiptHdpePieces.
  ///
  /// In en, this message translates to:
  /// **'80 PCS × ₹8.50/Piece'**
  String get collectionReceiptHdpePieces;

  /// No description provided for @collectionReceiptKgBlock.
  ///
  /// In en, this message translates to:
  /// **'KG Block'**
  String get collectionReceiptKgBlock;

  /// No description provided for @collectionReceiptPcsBlock.
  ///
  /// In en, this message translates to:
  /// **'PCS Block'**
  String get collectionReceiptPcsBlock;

  /// No description provided for @collectionReceiptCollectedTotal.
  ///
  /// In en, this message translates to:
  /// **'Total Collected'**
  String get collectionReceiptCollectedTotal;

  /// No description provided for @collectionReceiptVerifiedTotal.
  ///
  /// In en, this message translates to:
  /// **'Total Verified'**
  String get collectionReceiptVerifiedTotal;

  /// No description provided for @collectionReceiptDifference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get collectionReceiptDifference;

  /// No description provided for @collectionReceiptDate.
  ///
  /// In en, this message translates to:
  /// **'Date:'**
  String get collectionReceiptDate;

  /// No description provided for @collectionReceiptTime.
  ///
  /// In en, this message translates to:
  /// **'Time:'**
  String get collectionReceiptTime;

  /// No description provided for @collectionReceiptTotal.
  ///
  /// In en, this message translates to:
  /// **'TOTAL'**
  String get collectionReceiptTotal;

  /// No description provided for @collectionReceiptAgent.
  ///
  /// In en, this message translates to:
  /// **'Collection Agent'**
  String get collectionReceiptAgent;

  /// No description provided for @collectionSystemGeneratedSlip.
  ///
  /// In en, this message translates to:
  /// **'System Generated Slip'**
  String get collectionSystemGeneratedSlip;

  /// No description provided for @collectionPrinterHint.
  ///
  /// In en, this message translates to:
  /// **'Print using a Bluetooth, Wi-Fi or USB ESC/POS thermal printer.'**
  String get collectionPrinterHint;

  /// No description provided for @collectionPrinterReady.
  ///
  /// In en, this message translates to:
  /// **'Last printer'**
  String get collectionPrinterReady;

  /// No description provided for @collectionPrinterConnected.
  ///
  /// In en, this message translates to:
  /// **'Thermal printer configured.'**
  String get collectionPrinterConnected;

  /// No description provided for @collectionPrinterDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Tap Print Slip and choose Bluetooth, Wi-Fi or USB.'**
  String get collectionPrinterDisconnected;

  /// No description provided for @collectionChoosePrinter.
  ///
  /// In en, this message translates to:
  /// **'Choose printer connection'**
  String get collectionChoosePrinter;

  /// No description provided for @collectionChoosePrinterHint.
  ///
  /// In en, this message translates to:
  /// **'Select how this phone connects to the thermal printer.'**
  String get collectionChoosePrinterHint;

  /// No description provided for @collectionBluetoothPrinter.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth printer'**
  String get collectionBluetoothPrinter;

  /// No description provided for @collectionBluetoothPrinterHint.
  ///
  /// In en, this message translates to:
  /// **'Connect to a printer paired in phone settings.'**
  String get collectionBluetoothPrinterHint;

  /// No description provided for @collectionWifiPrinter.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi printer'**
  String get collectionWifiPrinter;

  /// No description provided for @collectionWifiPrinterHint.
  ///
  /// In en, this message translates to:
  /// **'Print to an ESC/POS printer on the same Wi-Fi network.'**
  String get collectionWifiPrinterHint;

  /// No description provided for @collectionUsbPrinter.
  ///
  /// In en, this message translates to:
  /// **'USB printer'**
  String get collectionUsbPrinter;

  /// No description provided for @collectionUsbPrinterHint.
  ///
  /// In en, this message translates to:
  /// **'Connect a USB printer using an OTG cable.'**
  String get collectionUsbPrinterHint;

  /// No description provided for @collectionSelectWifiPrinter.
  ///
  /// In en, this message translates to:
  /// **'Select Wi-Fi printer'**
  String get collectionSelectWifiPrinter;

  /// No description provided for @collectionWifiDiscoveryHint.
  ///
  /// In en, this message translates to:
  /// **'Printers found on the current Wi-Fi network are shown below.'**
  String get collectionWifiDiscoveryHint;

  /// No description provided for @collectionNoWifiPrinterTitle.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi printer not found'**
  String get collectionNoWifiPrinterTitle;

  /// No description provided for @collectionNoWifiPrinter.
  ///
  /// In en, this message translates to:
  /// **'Connect the phone and printer to the same Wi-Fi network, switch the printer on and try again.'**
  String get collectionNoWifiPrinter;

  /// No description provided for @collectionSelectUsbPrinter.
  ///
  /// In en, this message translates to:
  /// **'Select USB printer'**
  String get collectionSelectUsbPrinter;

  /// No description provided for @collectionUsbPermissionHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the attached printer and allow USB access when asked.'**
  String get collectionUsbPermissionHint;

  /// No description provided for @collectionNoUsbPrinterTitle.
  ///
  /// In en, this message translates to:
  /// **'USB printer not found'**
  String get collectionNoUsbPrinterTitle;

  /// No description provided for @collectionNoUsbPrinter.
  ///
  /// In en, this message translates to:
  /// **'Connect the printer with a USB OTG cable, switch it on and try again.'**
  String get collectionNoUsbPrinter;

  /// No description provided for @collectionBluetoothPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permission needed'**
  String get collectionBluetoothPermissionTitle;

  /// No description provided for @collectionSelectBluetoothPrinter.
  ///
  /// In en, this message translates to:
  /// **'Select Bluetooth printer'**
  String get collectionSelectBluetoothPrinter;

  /// No description provided for @collectionPairedPrintersHint.
  ///
  /// In en, this message translates to:
  /// **'Select a nearby Bluetooth/BLE thermal printer.'**
  String get collectionPairedPrintersHint;

  /// No description provided for @collectionBluetoothPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permission is required to print the slip.'**
  String get collectionBluetoothPermissionRequired;

  /// No description provided for @collectionBluetoothDisabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on Bluetooth and try again.'**
  String get collectionBluetoothDisabled;

  /// No description provided for @collectionBluetoothDisabledTitle.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is turned off'**
  String get collectionBluetoothDisabledTitle;

  /// No description provided for @collectionNoPairedPrinters.
  ///
  /// In en, this message translates to:
  /// **'No nearby Bluetooth/BLE thermal printer was found. Switch the printer on and try again.'**
  String get collectionNoPairedPrinters;

  /// No description provided for @collectionNoPairedPrintersTitle.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth printer not found'**
  String get collectionNoPairedPrintersTitle;

  /// No description provided for @collectionPrinterConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the selected Bluetooth printer.'**
  String get collectionPrinterConnectionFailed;

  /// No description provided for @collectionPrinterConnectionFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Printer connection failed'**
  String get collectionPrinterConnectionFailedTitle;

  /// No description provided for @collectionPrinterPrintFailed.
  ///
  /// In en, this message translates to:
  /// **'The printer did not accept the slip. Check its Bluetooth, Wi-Fi or USB connection and try again.'**
  String get collectionPrinterPrintFailed;

  /// No description provided for @collectionPrinterPrintFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Slip printing failed'**
  String get collectionPrinterPrintFailedTitle;

  /// No description provided for @collectionPrinterPrintSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Slip sent to printer'**
  String get collectionPrinterPrintSuccessTitle;

  /// No description provided for @collectionPrinterPrintSuccess.
  ///
  /// In en, this message translates to:
  /// **'The complete slip was sent successfully. Printing may take a few seconds.'**
  String get collectionPrinterPrintSuccess;

  /// No description provided for @collectionReceiptDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get collectionReceiptDateTime;

  /// No description provided for @collectionReceiptBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Collected Items Breakdown'**
  String get collectionReceiptBreakdown;

  /// No description provided for @collectionItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Items'**
  String collectionItemsCount(int count);

  /// No description provided for @collectionReceiptAggregateSummary.
  ///
  /// In en, this message translates to:
  /// **'Aggregate Summary'**
  String get collectionReceiptAggregateSummary;

  /// No description provided for @collectionReceiptAggregateHint.
  ///
  /// In en, this message translates to:
  /// **'Weight & Count Summary'**
  String get collectionReceiptAggregateHint;

  /// No description provided for @collectionReceiptLaborInvolved.
  ///
  /// In en, this message translates to:
  /// **'Labor Involved'**
  String get collectionReceiptLaborInvolved;

  /// No description provided for @collectionReceiptWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get collectionReceiptWeight;

  /// No description provided for @collectionReceiptPieces.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get collectionReceiptPieces;

  /// No description provided for @collectionReceiptPaymentBy.
  ///
  /// In en, this message translates to:
  /// **'Payment By'**
  String get collectionReceiptPaymentBy;

  /// No description provided for @collectionReceiptTotalSettlement.
  ///
  /// In en, this message translates to:
  /// **'Total Settlement'**
  String get collectionReceiptTotalSettlement;

  /// No description provided for @collectionReceiptCollectedAgent.
  ///
  /// In en, this message translates to:
  /// **'Collected Agent'**
  String get collectionReceiptCollectedAgent;

  /// No description provided for @collectionSlipActionError.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare the slip. Please try again.'**
  String get collectionSlipActionError;

  /// No description provided for @collectionSlipActionErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Slip action failed'**
  String get collectionSlipActionErrorTitle;

  /// No description provided for @collectionPetReceiptDetail.
  ///
  /// In en, this message translates to:
  /// **'120 KG × ₹12.00/KG'**
  String get collectionPetReceiptDetail;

  /// No description provided for @collectionHdpeReceiptDetail.
  ///
  /// In en, this message translates to:
  /// **'85.5 KG × ₹8.50/KG'**
  String get collectionHdpeReceiptDetail;

  /// No description provided for @collectionPpReceiptDetail.
  ///
  /// In en, this message translates to:
  /// **'12 KG × ₹45.00/KG'**
  String get collectionPpReceiptDetail;

  /// No description provided for @taskResolveTitle.
  ///
  /// In en, this message translates to:
  /// **'Resolve Task'**
  String get taskResolveTitle;

  /// No description provided for @taskOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Collection Details'**
  String get taskOverviewTitle;

  /// No description provided for @taskOverviewDescription.
  ///
  /// In en, this message translates to:
  /// **'Review and verify the latest collection entry submitted by the field agent. Cross-check the reported collection weight against the verified weight.'**
  String get taskOverviewDescription;

  /// No description provided for @taskAttachmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Attachment from Supervisor'**
  String get taskAttachmentTitle;

  /// No description provided for @taskCompletionProof.
  ///
  /// In en, this message translates to:
  /// **'Task Completion Proof *'**
  String get taskCompletionProof;

  /// No description provided for @taskProofSupported.
  ///
  /// In en, this message translates to:
  /// **'Supported: JPG, PNG (Max 5MB).'**
  String get taskProofSupported;

  /// No description provided for @taskDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description *'**
  String get taskDescriptionLabel;

  /// No description provided for @taskDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add Description'**
  String get taskDescriptionHint;

  /// No description provided for @taskDescriptionMinimum.
  ///
  /// In en, this message translates to:
  /// **'Max 150 Characters'**
  String get taskDescriptionMinimum;

  /// No description provided for @taskFilledDescription.
  ///
  /// In en, this message translates to:
  /// **'Weight scale calibrated using 10kg standard test weight. Zero-error verified.'**
  String get taskFilledDescription;

  /// No description provided for @taskMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as Completed'**
  String get taskMarkCompleted;

  /// No description provided for @taskDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Details'**
  String get taskDetailsTitle;

  /// No description provided for @taskCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Completed!'**
  String get taskCompletedTitle;

  /// No description provided for @taskCompletedMessage.
  ///
  /// In en, this message translates to:
  /// **'The task assigned by supervisor has been completed.'**
  String get taskCompletedMessage;

  /// No description provided for @taskBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to List'**
  String get taskBackToList;

  /// No description provided for @taskSupervisorDetails.
  ///
  /// In en, this message translates to:
  /// **'Supervisor Details'**
  String get taskSupervisorDetails;

  /// No description provided for @taskCompletionProofPlain.
  ///
  /// In en, this message translates to:
  /// **'Task Completion Proof'**
  String get taskCompletionProofPlain;

  /// No description provided for @taskDescriptionPlain.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get taskDescriptionPlain;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationTitle;

  /// No description provided for @notificationForRole.
  ///
  /// In en, this message translates to:
  /// **'For your {roleName} role'**
  String notificationForRole(String roleName);

  /// No description provided for @notificationSwitchRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch role?'**
  String get notificationSwitchRoleTitle;

  /// No description provided for @notificationSwitchRoleMessage.
  ///
  /// In en, this message translates to:
  /// **'This notification is for your {roleName} role. Switch roles to open it?'**
  String notificationSwitchRoleMessage(String roleName);

  /// No description provided for @notificationToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationToday;

  /// No description provided for @notificationEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier,'**
  String get notificationEarlier;

  /// No description provided for @notificationEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'All Caught Up!'**
  String get notificationEmptyTitle;

  /// No description provided for @notificationEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up! Check back later for updates, task status, and system alerts.'**
  String get notificationEmptyMessage;

  /// No description provided for @notificationOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode'**
  String get notificationOfflineTitle;

  /// No description provided for @notificationOfflineMessage.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Data will sync automatically when Connection Restored.'**
  String get notificationOfflineMessage;

  /// No description provided for @notificationTransferRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer Reject'**
  String get notificationTransferRejectedTitle;

  /// No description provided for @notificationTransferRejectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your Transfer entry requires your attention.'**
  String get notificationTransferRejectedMessage;

  /// No description provided for @notificationReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt Print'**
  String get notificationReceiptTitle;

  /// No description provided for @notificationReceiptMessage.
  ///
  /// In en, this message translates to:
  /// **'The receipt printing process completed successfully.'**
  String get notificationReceiptMessage;

  /// No description provided for @notificationCollectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Collection Submitted'**
  String get notificationCollectionTitle;

  /// No description provided for @notificationCollectionMessage.
  ///
  /// In en, this message translates to:
  /// **'Your collection entry has been verified by the Collection Supervisor.'**
  String get notificationCollectionMessage;

  /// No description provided for @notificationExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense added'**
  String get notificationExpenseTitle;

  /// No description provided for @notificationExpenseMessage.
  ///
  /// In en, this message translates to:
  /// **'Your expense bill has been rejected by supervisor'**
  String get notificationExpenseMessage;

  /// No description provided for @notificationSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Complete'**
  String get notificationSyncTitle;

  /// No description provided for @notificationSyncMessage.
  ///
  /// In en, this message translates to:
  /// **'All pending data has been synced successfully.'**
  String get notificationSyncMessage;

  /// No description provided for @notificationJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get notificationJustNow;

  /// No description provided for @notificationTenMinutes.
  ///
  /// In en, this message translates to:
  /// **'10 Mins ago'**
  String get notificationTenMinutes;

  /// No description provided for @notificationFiveHours.
  ///
  /// In en, this message translates to:
  /// **'5 Hours ago'**
  String get notificationFiveHours;

  /// No description provided for @notificationSevenHours.
  ///
  /// In en, this message translates to:
  /// **'7 Hours ago'**
  String get notificationSevenHours;

  /// No description provided for @notificationYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday, 11:30 AM'**
  String get notificationYesterday;

  /// No description provided for @notificationPreviousDate.
  ///
  /// In en, this message translates to:
  /// **'24 Oct, 08:00 AM'**
  String get notificationPreviousDate;

  /// No description provided for @homePendingTask.
  ///
  /// In en, this message translates to:
  /// **'View Pending Tasks'**
  String get homePendingTask;

  /// No description provided for @homePendingTaskSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View tasks assigned to you.'**
  String get homePendingTaskSubtitle;

  /// No description provided for @homeSuratEastZone.
  ///
  /// In en, this message translates to:
  /// **'EERL - Surat East Zone'**
  String get homeSuratEastZone;

  /// No description provided for @homeSuratNorthZone.
  ///
  /// In en, this message translates to:
  /// **'EERL - Surat North Zone'**
  String get homeSuratNorthZone;

  /// No description provided for @homeSuratSouthZone.
  ///
  /// In en, this message translates to:
  /// **'EERL - Surat South Zone'**
  String get homeSuratSouthZone;

  /// No description provided for @roleSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'EERL Role Switch'**
  String get roleSwitchTitle;

  /// No description provided for @roleSwitchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select to anchor provided role'**
  String get roleSwitchSubtitle;

  /// No description provided for @roleSwitchAction.
  ///
  /// In en, this message translates to:
  /// **'Switch Role'**
  String get roleSwitchAction;

  /// No description provided for @roleSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Role'**
  String get roleSelectTitle;

  /// No description provided for @roleCollectionSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Collection Supervisor'**
  String get roleCollectionSupervisor;

  /// No description provided for @supervisorLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced 2 min ago'**
  String get supervisorLastSynced;

  /// No description provided for @supervisorActiveAgents.
  ///
  /// In en, this message translates to:
  /// **'Active Agents'**
  String get supervisorActiveAgents;

  /// No description provided for @supervisorTransportsDone.
  ///
  /// In en, this message translates to:
  /// **'Transports Done'**
  String get supervisorTransportsDone;

  /// No description provided for @supervisorTotalStocks.
  ///
  /// In en, this message translates to:
  /// **'Total Stocks'**
  String get supervisorTotalStocks;

  /// No description provided for @supervisorPendingExpenses.
  ///
  /// In en, this message translates to:
  /// **'Pending Expenses'**
  String get supervisorPendingExpenses;

  /// No description provided for @supervisorAssignedTasks.
  ///
  /// In en, this message translates to:
  /// **'Assigned Tasks'**
  String get supervisorAssignedTasks;

  /// No description provided for @supervisorPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get supervisorPending;

  /// No description provided for @supervisorCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get supervisorCompleted;

  /// No description provided for @supervisorAssignNewTask.
  ///
  /// In en, this message translates to:
  /// **'Assign New Task'**
  String get supervisorAssignNewTask;

  /// No description provided for @supervisorAgentsStatus.
  ///
  /// In en, this message translates to:
  /// **'Agents Status'**
  String get supervisorAgentsStatus;

  /// No description provided for @supervisorAgentsStatusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check Stock and inventory status'**
  String get supervisorAgentsStatusSubtitle;

  /// No description provided for @supervisorViewStatus.
  ///
  /// In en, this message translates to:
  /// **'View Status'**
  String get supervisorViewStatus;

  /// No description provided for @supervisorCheckStock.
  ///
  /// In en, this message translates to:
  /// **'Check Stock'**
  String get supervisorCheckStock;

  /// No description provided for @supervisorCheckStockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track live stock across facilities'**
  String get supervisorCheckStockSubtitle;

  /// No description provided for @supervisorViewStock.
  ///
  /// In en, this message translates to:
  /// **'View Stock'**
  String get supervisorViewStock;

  /// No description provided for @supervisorApprovalsClaims.
  ///
  /// In en, this message translates to:
  /// **'Approvals & Claims'**
  String get supervisorApprovalsClaims;

  /// No description provided for @supervisorApprovalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review and approve agent requests claims'**
  String get supervisorApprovalsSubtitle;

  /// No description provided for @supervisorManageApprovals.
  ///
  /// In en, this message translates to:
  /// **'Manage Approvals'**
  String get supervisorManageApprovals;

  /// No description provided for @supervisorTasksNav.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get supervisorTasksNav;

  /// No description provided for @supervisorStockNav.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get supervisorStockNav;

  /// Button label to view pending tasks
  ///
  /// In en, this message translates to:
  /// **'View Task'**
  String get viewTask;

  /// No description provided for @endDayOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening Balance'**
  String get endDayOpeningBalance;

  /// No description provided for @endDayOpeningBalanceValue.
  ///
  /// In en, this message translates to:
  /// **'₹ 5,000.00'**
  String get endDayOpeningBalanceValue;

  /// No description provided for @endDayExpensesLogged.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses Logged'**
  String get endDayExpensesLogged;

  /// No description provided for @endDayExpensesValue.
  ///
  /// In en, this message translates to:
  /// **'₹ 720.00'**
  String get endDayExpensesValue;

  /// No description provided for @endDayTotalPurchase.
  ///
  /// In en, this message translates to:
  /// **'Total Purchase (Money given at collection)'**
  String get endDayTotalPurchase;

  /// No description provided for @endDayPurchaseValue.
  ///
  /// In en, this message translates to:
  /// **'₹ 6000.00'**
  String get endDayPurchaseValue;

  /// No description provided for @endDayClosingBalance.
  ///
  /// In en, this message translates to:
  /// **'Closing Balance'**
  String get endDayClosingBalance;

  /// No description provided for @endDayClosingBalanceValue.
  ///
  /// In en, this message translates to:
  /// **'₹ 11,720.00'**
  String get endDayClosingBalanceValue;

  /// No description provided for @endDayBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Calculated from recorded transactions.\nCollections waiting for verification are included.'**
  String get endDayBalanceHint;

  /// No description provided for @endDayActivitySummary.
  ///
  /// In en, this message translates to:
  /// **'Today’s Activity Summary'**
  String get endDayActivitySummary;

  /// No description provided for @endDayCompletedCollections.
  ///
  /// In en, this message translates to:
  /// **'Completed Collections'**
  String get endDayCompletedCollections;

  /// No description provided for @endDayPendingCollections.
  ///
  /// In en, this message translates to:
  /// **'Open Drafts at This Centre'**
  String get endDayPendingCollections;

  /// No description provided for @endDayWasteCollected.
  ///
  /// In en, this message translates to:
  /// **'Total Waste Collected'**
  String get endDayWasteCollected;

  /// No description provided for @endDayWasteValue.
  ///
  /// In en, this message translates to:
  /// **'876 KG'**
  String get endDayWasteValue;

  /// No description provided for @endDayVerificationPending.
  ///
  /// In en, this message translates to:
  /// **'Verification Pending'**
  String get endDayVerificationPending;

  /// No description provided for @endDayOfflineSync.
  ///
  /// In en, this message translates to:
  /// **'Offline Pending Sync'**
  String get endDayOfflineSync;

  /// No description provided for @endDayPendingStatus.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get endDayPendingStatus;

  /// No description provided for @supervisorEndDayOfflineAgents.
  ///
  /// In en, this message translates to:
  /// **'Offline Agents'**
  String get supervisorEndDayOfflineAgents;

  /// No description provided for @supervisorEndDayPendingVerification.
  ///
  /// In en, this message translates to:
  /// **'Pending Verification'**
  String get supervisorEndDayPendingVerification;

  /// No description provided for @supervisorEndDayApprovedCollections.
  ///
  /// In en, this message translates to:
  /// **'Approved Collections'**
  String get supervisorEndDayApprovedCollections;

  /// No description provided for @supervisorEndDayRejectedCollections.
  ///
  /// In en, this message translates to:
  /// **'Rejected Collections'**
  String get supervisorEndDayRejectedCollections;

  /// No description provided for @supervisorEndDayActiveAgentsValue.
  ///
  /// In en, this message translates to:
  /// **'03'**
  String get supervisorEndDayActiveAgentsValue;

  /// No description provided for @supervisorEndDayOfflineAgentsValue.
  ///
  /// In en, this message translates to:
  /// **'01'**
  String get supervisorEndDayOfflineAgentsValue;

  /// No description provided for @supervisorEndDayPendingVerificationValue.
  ///
  /// In en, this message translates to:
  /// **'03'**
  String get supervisorEndDayPendingVerificationValue;

  /// No description provided for @supervisorEndDayApprovedCollectionsValue.
  ///
  /// In en, this message translates to:
  /// **'20'**
  String get supervisorEndDayApprovedCollectionsValue;

  /// No description provided for @supervisorEndDayRejectedCollectionsValue.
  ///
  /// In en, this message translates to:
  /// **'01'**
  String get supervisorEndDayRejectedCollectionsValue;

  /// No description provided for @supervisorEndDayShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit & Share to Whatsapp'**
  String get supervisorEndDayShareTitle;

  /// No description provided for @supervisorEndDayShareMessage.
  ///
  /// In en, this message translates to:
  /// **'This will lock the day for editing and pre-fill a WhatsApp message to your group.'**
  String get supervisorEndDayShareMessage;

  /// No description provided for @supervisorEndDayShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get supervisorEndDayShare;

  /// No description provided for @endDayCompletedValue.
  ///
  /// In en, this message translates to:
  /// **'07'**
  String get endDayCompletedValue;

  /// No description provided for @endDayPendingValue.
  ///
  /// In en, this message translates to:
  /// **'01'**
  String get endDayPendingValue;

  /// No description provided for @endDayExpensesCount.
  ///
  /// In en, this message translates to:
  /// **'02'**
  String get endDayExpensesCount;

  /// No description provided for @endDayWarning.
  ///
  /// In en, this message translates to:
  /// **'After you close the day, new entries count\nfor the next day.'**
  String get endDayWarning;

  /// Title of end-day confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'End Your Day?'**
  String get endDayConfirmTitle;

  /// Body message of end-day confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'After closing, new entries count for the next day. Make sure all collections and expenses are logged before closing.'**
  String get endDayConfirmMessage;

  /// Confirm button in end-day dialog
  ///
  /// In en, this message translates to:
  /// **'Yes, End My Day'**
  String get endDayConfirmYes;

  /// Cancel button in end-day dialog
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get endDayConfirmNo;

  /// Success title after day is closed
  ///
  /// In en, this message translates to:
  /// **'Day Closed!'**
  String get endDaySuccessTitle;

  /// Success message after day is closed
  ///
  /// In en, this message translates to:
  /// **'Your day has been closed successfully. All data has been synced.'**
  String get endDaySuccessMessage;

  /// No description provided for @endDayLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load day-close data.'**
  String get endDayLoadError;

  /// No description provided for @endDayRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get endDayRetry;

  /// No description provided for @endDayCloseAfterTime.
  ///
  /// In en, this message translates to:
  /// **'Day closing is available after {time}.'**
  String endDayCloseAfterTime(String time);

  /// No description provided for @endDayCloseBlocked.
  ///
  /// In en, this message translates to:
  /// **'The day cannot be closed yet.'**
  String get endDayCloseBlocked;

  /// No description provided for @endDayCloseFailed.
  ///
  /// In en, this message translates to:
  /// **'The day could not be closed. Please try again.'**
  String get endDayCloseFailed;

  /// No description provided for @endDayInternetTitle.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get endDayInternetTitle;

  /// No description provided for @endDayInternetMessage.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to load and close your day.'**
  String get endDayInternetMessage;

  /// No description provided for @endDayInternetOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get endDayInternetOk;

  /// No description provided for @requestTitle.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requestTitle;

  /// No description provided for @requestOpenCount.
  ///
  /// In en, this message translates to:
  /// **'Open ({count})'**
  String requestOpenCount(int count);

  /// No description provided for @requestClosedCount.
  ///
  /// In en, this message translates to:
  /// **'Closed ({count})'**
  String requestClosedCount(int count);

  /// No description provided for @requestSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Here...'**
  String get requestSearchHint;

  /// No description provided for @requestSupervisorName.
  ///
  /// In en, this message translates to:
  /// **'Bhavesh Shah (Supervisor)'**
  String get requestSupervisorName;

  /// No description provided for @requestOpenDescriptionOne.
  ///
  /// In en, this message translates to:
  /// **'Ramp B weighing scale is showing zero error and flickering constantly during calibration...'**
  String get requestOpenDescriptionOne;

  /// No description provided for @requestOpenDescriptionTwo.
  ///
  /// In en, this message translates to:
  /// **'Calibrate bin weighing scale at main Surat collection center.'**
  String get requestOpenDescriptionTwo;

  /// No description provided for @requestOpenDescriptionThree.
  ///
  /// In en, this message translates to:
  /// **'Review and verify the latest collection entry submitted by the agent.'**
  String get requestOpenDescriptionThree;

  /// No description provided for @requestClosedDescriptionOne.
  ///
  /// In en, this message translates to:
  /// **'Technician sent, scale repaired.'**
  String get requestClosedDescriptionOne;

  /// No description provided for @requestClosedDescriptionTwo.
  ///
  /// In en, this message translates to:
  /// **'Review and verify the latest collection entry submitted by the agent.'**
  String get requestClosedDescriptionTwo;

  /// No description provided for @requestAwaitingResponse.
  ///
  /// In en, this message translates to:
  /// **'Awaiting Response'**
  String get requestAwaitingResponse;

  /// No description provided for @requestClosedBySupervisor.
  ///
  /// In en, this message translates to:
  /// **'Closed by Supervisor'**
  String get requestClosedBySupervisor;

  /// No description provided for @requestTodayTime.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String requestTodayTime(String time);

  /// No description provided for @requestEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No Requests for now'**
  String get requestEmptyMessage;

  /// No description provided for @requestRaiseButton.
  ///
  /// In en, this message translates to:
  /// **'Raise Request'**
  String get requestRaiseButton;

  /// No description provided for @requestRaiseTitle.
  ///
  /// In en, this message translates to:
  /// **'Raise Request'**
  String get requestRaiseTitle;

  /// No description provided for @noSupervisorSet.
  ///
  /// In en, this message translates to:
  /// **'No supervisor set: ask your admin to set one.'**
  String get noSupervisorSet;

  /// No description provided for @requestToSupervisor.
  ///
  /// In en, this message translates to:
  /// **'TO : Bhavesh Shah (Supervisor)'**
  String get requestToSupervisor;

  /// No description provided for @requestPriorityLevel.
  ///
  /// In en, this message translates to:
  /// **'Priority Level *'**
  String get requestPriorityLevel;

  /// No description provided for @requestPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get requestPriorityLow;

  /// No description provided for @requestPriorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get requestPriorityNormal;

  /// No description provided for @requestPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get requestPriorityHigh;

  /// No description provided for @requestFollowupDateTime.
  ///
  /// In en, this message translates to:
  /// **'Next Follow-up Date & Time *'**
  String get requestFollowupDateTime;

  /// No description provided for @requestFollowupFutureError.
  ///
  /// In en, this message translates to:
  /// **'Choose a follow-up date and time in the future.'**
  String get requestFollowupFutureError;

  /// No description provided for @requestFollowupBy.
  ///
  /// In en, this message translates to:
  /// **'Follow up by {dateTime}'**
  String requestFollowupBy(String dateTime);

  /// No description provided for @requestOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get requestOverdue;

  /// No description provided for @requestSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Request could not be saved. Please try again.'**
  String get requestSubmitFailed;

  /// No description provided for @requestSelectDateTime.
  ///
  /// In en, this message translates to:
  /// **'Select Date & Time'**
  String get requestSelectDateTime;

  /// No description provided for @requestFilledFollowupDate.
  ///
  /// In en, this message translates to:
  /// **'16 Aug 2026, 05:00 PM'**
  String get requestFilledFollowupDate;

  /// No description provided for @requestAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Photo *'**
  String get requestAddPhoto;

  /// No description provided for @requestCapturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Photo'**
  String get requestCapturePhoto;

  /// No description provided for @requestPhotoSupport.
  ///
  /// In en, this message translates to:
  /// **'Supported: JPG, PNG (Max 5MB).'**
  String get requestPhotoSupport;

  /// No description provided for @requestDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description *'**
  String get requestDescriptionLabel;

  /// No description provided for @requestDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add Description'**
  String get requestDescriptionHint;

  /// No description provided for @requestDescriptionCounter.
  ///
  /// In en, this message translates to:
  /// **'Max 150 Characters'**
  String get requestDescriptionCounter;

  /// No description provided for @requestSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit Request'**
  String get requestSubmitButton;

  /// No description provided for @requestFilledDescription.
  ///
  /// In en, this message translates to:
  /// **'Weight scale calibrated using 10kg standard test weight. Zero-error verified.'**
  String get requestFilledDescription;

  /// No description provided for @requestSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Sent!'**
  String get requestSentTitle;

  /// No description provided for @requestSentMessage.
  ///
  /// In en, this message translates to:
  /// **'Your request has been forwarded to your supervisor.'**
  String get requestSentMessage;

  /// No description provided for @requestBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to List'**
  String get requestBackToList;

  /// No description provided for @requestDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Details'**
  String get requestDetailsTitle;

  /// No description provided for @requestCompletedDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Detail'**
  String get requestCompletedDetailsTitle;

  /// No description provided for @requestAssignTo.
  ///
  /// In en, this message translates to:
  /// **'Assign To'**
  String get requestAssignTo;

  /// No description provided for @requestVerifyCollectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Verify Collection Details'**
  String get requestVerifyCollectionDetails;

  /// No description provided for @requestAttachmentByYou.
  ///
  /// In en, this message translates to:
  /// **'Attachment By you'**
  String get requestAttachmentByYou;

  /// No description provided for @requestResolveDetails.
  ///
  /// In en, this message translates to:
  /// **'Resolve Request Details'**
  String get requestResolveDetails;

  /// No description provided for @requestCompletionProof.
  ///
  /// In en, this message translates to:
  /// **'Task Completion Proof'**
  String get requestCompletionProof;

  /// No description provided for @requestCollectionAgentDetails.
  ///
  /// In en, this message translates to:
  /// **'Collection agent Details'**
  String get requestCollectionAgentDetails;

  /// No description provided for @requestAttachmentFromSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Attachment from Supervisor'**
  String get requestAttachmentFromSupervisor;

  /// No description provided for @requestDescriptionPlain.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get requestDescriptionPlain;

  /// No description provided for @requestAgentName.
  ///
  /// In en, this message translates to:
  /// **'Rahul Patel'**
  String get requestAgentName;

  /// No description provided for @requestCompletedStatus.
  ///
  /// In en, this message translates to:
  /// **'Completed: Today, 11:30 AM'**
  String get requestCompletedStatus;

  /// No description provided for @requestCompletedLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get requestCompletedLabel;

  /// No description provided for @requestCompletedValue.
  ///
  /// In en, this message translates to:
  /// **'Completed: {dateTime}'**
  String requestCompletedValue(String dateTime);

  /// No description provided for @requestDetailDescription.
  ///
  /// In en, this message translates to:
  /// **'Review and verify the latest collection entry submitted by the field agent. Cross-check the reported collection weight against the verified weight, inspect all uploaded item photos (before and after verification), and ensure customer details and material categories match the system records before final approval.'**
  String get requestDetailDescription;

  /// No description provided for @transferDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer Request Details'**
  String get transferDetailTitle;

  /// No description provided for @transferDetailRequestId.
  ///
  /// In en, this message translates to:
  /// **'#TRF-2026-089'**
  String get transferDetailRequestId;

  /// No description provided for @transferRejectReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Reason for Reject'**
  String get transferRejectReasonTitle;

  /// No description provided for @transferRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Reason : No Vehicle Available'**
  String get transferRejectReason;

  /// No description provided for @transferRejectRemarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks : All yard trucks are currently out. Try after 2 PM.'**
  String get transferRejectRemarks;

  /// No description provided for @transferRequestInformation.
  ///
  /// In en, this message translates to:
  /// **'Request Information'**
  String get transferRequestInformation;

  /// No description provided for @transferDetailVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get transferDetailVehicle;

  /// No description provided for @transferVehicleInformation.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Information'**
  String get transferVehicleInformation;

  /// No description provided for @supervisorTransferDispatchStatus.
  ///
  /// In en, this message translates to:
  /// **'Dispatch'**
  String get supervisorTransferDispatchStatus;

  /// No description provided for @transferEstimateHours.
  ///
  /// In en, this message translates to:
  /// **'{count} Hours'**
  String transferEstimateHours(int count);

  /// No description provided for @transferDetailVehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'GJ-05-AB-1234'**
  String get transferDetailVehicleNumber;

  /// No description provided for @transferDetailVehicleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Not Available (Agent)'**
  String get transferDetailVehicleUnavailable;

  /// No description provided for @transferDetailVehicleCapacity.
  ///
  /// In en, this message translates to:
  /// **'Truck (Capacity 3000 KG)'**
  String get transferDetailVehicleCapacity;

  /// No description provided for @transferDetailFromLocation.
  ///
  /// In en, this message translates to:
  /// **'From Location'**
  String get transferDetailFromLocation;

  /// No description provided for @transferDetailFromLocationValue.
  ///
  /// In en, this message translates to:
  /// **'EERL - Sector 4'**
  String get transferDetailFromLocationValue;

  /// No description provided for @transferDetailToLocation.
  ///
  /// In en, this message translates to:
  /// **'To Location'**
  String get transferDetailToLocation;

  /// No description provided for @transferDetailToLocationValue.
  ///
  /// In en, this message translates to:
  /// **'City Processing Hub - Sector 6'**
  String get transferDetailToLocationValue;

  /// No description provided for @transferDetailAvailableStock.
  ///
  /// In en, this message translates to:
  /// **'Requested Quantity'**
  String get transferDetailAvailableStock;

  /// No description provided for @transferDetailAvailableStockValue.
  ///
  /// In en, this message translates to:
  /// **'1200.60 KG'**
  String get transferDetailAvailableStockValue;

  /// No description provided for @transferDetailDateTime.
  ///
  /// In en, this message translates to:
  /// **'Request Date & Time'**
  String get transferDetailDateTime;

  /// No description provided for @transferDetailDateTimeValue.
  ///
  /// In en, this message translates to:
  /// **'22 October • 11:15 AM'**
  String get transferDetailDateTimeValue;

  /// No description provided for @transferDetailRequestedBy.
  ///
  /// In en, this message translates to:
  /// **'Requested By'**
  String get transferDetailRequestedBy;

  /// No description provided for @transferDetailRequestedByValue.
  ///
  /// In en, this message translates to:
  /// **'Rahul Patel'**
  String get transferDetailRequestedByValue;

  /// No description provided for @transferDetailEstimatedExpense.
  ///
  /// In en, this message translates to:
  /// **'Estimated Expense'**
  String get transferDetailEstimatedExpense;

  /// No description provided for @transferDetailEstimatedExpenseValue.
  ///
  /// In en, this message translates to:
  /// **'₹ 900'**
  String get transferDetailEstimatedExpenseValue;

  /// No description provided for @transferDetailRequestStatus.
  ///
  /// In en, this message translates to:
  /// **'Request Status'**
  String get transferDetailRequestStatus;

  /// No description provided for @transferDetailWaitingManager.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Collection Manager'**
  String get transferDetailWaitingManager;

  /// No description provided for @transferDetailVehicleDispatched.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Dispatched by Collection Manager'**
  String get transferDetailVehicleDispatched;

  /// No description provided for @transferFromCollectionManager.
  ///
  /// In en, this message translates to:
  /// **'From Collection Manager'**
  String get transferFromCollectionManager;

  /// No description provided for @transferEstimateTimeToReach.
  ///
  /// In en, this message translates to:
  /// **'Estimate Time to Reach'**
  String get transferEstimateTimeToReach;

  /// No description provided for @transferEstimateTimeValue.
  ///
  /// In en, this message translates to:
  /// **'4 Hours'**
  String get transferEstimateTimeValue;

  /// No description provided for @transferVehicleArrived.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Arrived Start Dispatch'**
  String get transferVehicleArrived;

  /// No description provided for @transferVehicleDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Details'**
  String get transferVehicleDetailsTitle;

  /// No description provided for @transferVehicleNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number *'**
  String get transferVehicleNumberRequired;

  /// No description provided for @transferVehicleNumberPlateHint.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number plate'**
  String get transferVehicleNumberPlateHint;

  /// No description provided for @transferVehiclePlateInputHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Vehicle number plate'**
  String get transferVehiclePlateInputHint;

  /// No description provided for @transferVehicleNumberExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. GJ-05-BX-1234'**
  String get transferVehicleNumberExample;

  /// No description provided for @transferDriverDetailRequired.
  ///
  /// In en, this message translates to:
  /// **'Driver Detail *'**
  String get transferDriverDetailRequired;

  /// No description provided for @transferSelectDriverName.
  ///
  /// In en, this message translates to:
  /// **'Select Driver Name'**
  String get transferSelectDriverName;

  /// No description provided for @transferDriverMockName.
  ///
  /// In en, this message translates to:
  /// **'Pankaj Tripathi'**
  String get transferDriverMockName;

  /// No description provided for @transferVehiclePhotoRequired.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Photo *'**
  String get transferVehiclePhotoRequired;

  /// No description provided for @transferStartLoading.
  ///
  /// In en, this message translates to:
  /// **'Start Loading'**
  String get transferStartLoading;

  /// No description provided for @transferWeighbridgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Weighbridge'**
  String get transferWeighbridgeTitle;

  /// No description provided for @transferDetails.
  ///
  /// In en, this message translates to:
  /// **'Transfer Details'**
  String get transferDetails;

  /// No description provided for @transferId.
  ///
  /// In en, this message translates to:
  /// **'Transfer ID'**
  String get transferId;

  /// No description provided for @transferItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get transferItem;

  /// No description provided for @transferLoadedWeight.
  ///
  /// In en, this message translates to:
  /// **'Loaded Weight'**
  String get transferLoadedWeight;

  /// No description provided for @transferLoadedWeightRequired.
  ///
  /// In en, this message translates to:
  /// **'Loaded Weight *'**
  String get transferLoadedWeightRequired;

  /// No description provided for @transferLoadedWeightHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1250'**
  String get transferLoadedWeightHint;

  /// No description provided for @transferDispatchStockExceeded.
  ///
  /// In en, this message translates to:
  /// **'This center holds {quantity} {unit} of {item}.'**
  String transferDispatchStockExceeded(
    String quantity,
    String unit,
    String item,
  );

  /// No description provided for @transferNumberOfBales.
  ///
  /// In en, this message translates to:
  /// **'Number of Bales / Boris'**
  String get transferNumberOfBales;

  /// No description provided for @transferNumberOfBalesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 10'**
  String get transferNumberOfBalesHint;

  /// No description provided for @transferBalesRequired.
  ///
  /// In en, this message translates to:
  /// **'Bales / boris *'**
  String get transferBalesRequired;

  /// No description provided for @transferBalesCountHint.
  ///
  /// In en, this message translates to:
  /// **'Count, e.g. 12'**
  String get transferBalesCountHint;

  /// No description provided for @transferSelectDateTime.
  ///
  /// In en, this message translates to:
  /// **'Select Date & Time'**
  String get transferSelectDateTime;

  /// No description provided for @transferVehicleWeighbridgePhotoRequired.
  ///
  /// In en, this message translates to:
  /// **'Vehicle & Weighbridge Photo *'**
  String get transferVehicleWeighbridgePhotoRequired;

  /// No description provided for @transferWeighbridgeSlip.
  ///
  /// In en, this message translates to:
  /// **'Weighbridge Slip'**
  String get transferWeighbridgeSlip;

  /// No description provided for @transferSubmitTransfer.
  ///
  /// In en, this message translates to:
  /// **'Submit Transfer'**
  String get transferSubmitTransfer;

  /// No description provided for @transferCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer Completed!'**
  String get transferCompletedTitle;

  /// No description provided for @transferCompletedMessage.
  ///
  /// In en, this message translates to:
  /// **'#TRF-2026-089 has been completed.'**
  String get transferCompletedMessage;

  /// No description provided for @transferDetailWaitingLoading.
  ///
  /// In en, this message translates to:
  /// **'Waiting for loading'**
  String get transferDetailWaitingLoading;

  /// No description provided for @transferDetailRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected By Collection Manager'**
  String get transferDetailRejected;

  /// No description provided for @transferDetailCompleted.
  ///
  /// In en, this message translates to:
  /// **'Transfer Completed'**
  String get transferDetailCompleted;

  /// No description provided for @transferItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Items to Transfer'**
  String get transferItemsTitle;

  /// No description provided for @transferItemName.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get transferItemName;

  /// No description provided for @transferItemQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get transferItemQuantity;

  /// No description provided for @transferDetailPetBottles.
  ///
  /// In en, this message translates to:
  /// **'PET Bottles'**
  String get transferDetailPetBottles;

  /// No description provided for @transferDetailQuantityValue.
  ///
  /// In en, this message translates to:
  /// **'270.00 KG'**
  String get transferDetailQuantityValue;

  /// No description provided for @transferStatusTimeline.
  ///
  /// In en, this message translates to:
  /// **'Status Timeline'**
  String get transferStatusTimeline;

  /// No description provided for @transferTimelineCreated.
  ///
  /// In en, this message translates to:
  /// **'Request Created'**
  String get transferTimelineCreated;

  /// No description provided for @transferTimelineCreatedDate.
  ///
  /// In en, this message translates to:
  /// **'06 Aug 2026, 10:45 AM'**
  String get transferTimelineCreatedDate;

  /// No description provided for @transferTimelinePendingVerification.
  ///
  /// In en, this message translates to:
  /// **'Pending Verification'**
  String get transferTimelinePendingVerification;

  /// No description provided for @transferTimelineWaitingVerification.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Supervisor verification'**
  String get transferTimelineWaitingVerification;

  /// No description provided for @transferTimelineVerificationCompleted.
  ///
  /// In en, this message translates to:
  /// **'Supervisor verification completed'**
  String get transferTimelineVerificationCompleted;

  /// No description provided for @transferTimelineRejected.
  ///
  /// In en, this message translates to:
  /// **'Pending Verification'**
  String get transferTimelineRejected;

  /// No description provided for @transferTimelineRejectedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle unavailable or rejected'**
  String get transferTimelineRejectedSubtitle;

  /// No description provided for @transferTimelinePendingLoading.
  ///
  /// In en, this message translates to:
  /// **'Pending loading'**
  String get transferTimelinePendingLoading;

  /// No description provided for @transferTimelineWaitingLoading.
  ///
  /// In en, this message translates to:
  /// **'Waiting for loading'**
  String get transferTimelineWaitingLoading;

  /// No description provided for @transferTimelineLoadingCompleted.
  ///
  /// In en, this message translates to:
  /// **'Vehicle loaded successfully'**
  String get transferTimelineLoadingCompleted;

  /// No description provided for @transferTimelineVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get transferTimelineVerified;

  /// No description provided for @transferTimelineVerifiedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Will be updated after verification'**
  String get transferTimelineVerifiedSubtitle;

  /// No description provided for @transferTimelineCompletedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer completed successfully'**
  String get transferTimelineCompletedSubtitle;

  /// No description provided for @noVehicleFound.
  ///
  /// In en, this message translates to:
  /// **'No Vehicle Found'**
  String get noVehicleFound;

  /// No description provided for @contactAdminToUpdateFleet.
  ///
  /// In en, this message translates to:
  /// **'Contact Admin to update fleet list.'**
  String get contactAdminToUpdateFleet;

  /// No description provided for @contactAdmin.
  ///
  /// In en, this message translates to:
  /// **'Contact Admin'**
  String get contactAdmin;

  /// No description provided for @personNotFound.
  ///
  /// In en, this message translates to:
  /// **'Person Not Found'**
  String get personNotFound;

  /// No description provided for @contactAdminToAssignStaff.
  ///
  /// In en, this message translates to:
  /// **'Contact Admin to assign vehicle staff.'**
  String get contactAdminToAssignStaff;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get add;

  /// No description provided for @addNewRagpicker.
  ///
  /// In en, this message translates to:
  /// **'Add New Ragpicker'**
  String get addNewRagpicker;

  /// No description provided for @deactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivate;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full Name *'**
  String get fullNameRequired;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter Full Name'**
  String get enterFullName;

  /// No description provided for @mobileNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number *'**
  String get mobileNumberRequired;

  /// No description provided for @enterMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Mobile number'**
  String get enterMobileNumber;

  /// No description provided for @aadharCardNumber.
  ///
  /// In en, this message translates to:
  /// **'Aadhar card Number'**
  String get aadharCardNumber;

  /// No description provided for @aadhaarVoterIdPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar / Voter ID'**
  String get aadhaarVoterIdPlaceholder;

  /// No description provided for @profilePhotoIdProof.
  ///
  /// In en, this message translates to:
  /// **'Profile Photo / ID Proof'**
  String get profilePhotoIdProof;

  /// No description provided for @captureVehiclePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Vehicle Photo *'**
  String get captureVehiclePhoto;

  /// No description provided for @capturePersonPhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Person Photo'**
  String get capturePersonPhoto;

  /// No description provided for @saveAndSelect.
  ///
  /// In en, this message translates to:
  /// **'Save & Select'**
  String get saveAndSelect;

  /// No description provided for @ragpickerDirectoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Ragpicker Directory'**
  String get ragpickerDirectoryTitle;

  /// No description provided for @ragpickerActiveCount.
  ///
  /// In en, this message translates to:
  /// **'Active ({count})'**
  String ragpickerActiveCount(int count);

  /// No description provided for @ragpickerDeactivatedCount.
  ///
  /// In en, this message translates to:
  /// **'Deactivated ({count})'**
  String ragpickerDeactivatedCount(int count);

  /// No description provided for @ragpickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Here...'**
  String get ragpickerSearchHint;

  /// No description provided for @ragpickerAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add Ragpicker'**
  String get ragpickerAddButton;

  /// No description provided for @ragpickerNoDetailsFound.
  ///
  /// In en, this message translates to:
  /// **'No Ragpicker Details Found'**
  String get ragpickerNoDetailsFound;

  /// No description provided for @ragpickerDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ragpicker Details'**
  String get ragpickerDetailsTitle;

  /// No description provided for @ragpickerStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get ragpickerStatusLabel;

  /// No description provided for @ragpickerActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get ragpickerActive;

  /// No description provided for @ragpickerDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Deactivated'**
  String get ragpickerDeactivated;

  /// No description provided for @ragpickerDeactivateButton.
  ///
  /// In en, this message translates to:
  /// **'Deactivate Ragpicker'**
  String get ragpickerDeactivateButton;

  /// No description provided for @ragpickerActivateButton.
  ///
  /// In en, this message translates to:
  /// **'Activate Ragpicker'**
  String get ragpickerActivateButton;

  /// No description provided for @ragpickerAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Ragpicker'**
  String get ragpickerAddTitle;

  /// No description provided for @ragpickerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name *'**
  String get ragpickerNameLabel;

  /// No description provided for @ragpickerNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Full Name'**
  String get ragpickerNameHint;

  /// No description provided for @ragpickerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the full name.'**
  String get ragpickerNameRequired;

  /// No description provided for @ragpickerNameAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'{name} already exists in the ragpicker list.'**
  String ragpickerNameAlreadyExists(String name);

  /// No description provided for @ragpickerInvalidMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number or leave it blank.'**
  String get ragpickerInvalidMobile;

  /// No description provided for @ragpickerPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number *'**
  String get ragpickerPhoneLabel;

  /// No description provided for @ragpickerPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Mobile Number'**
  String get ragpickerPhoneHint;

  /// No description provided for @ragpickerAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get ragpickerAddressLabel;

  /// No description provided for @ragpickerAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Address'**
  String get ragpickerAddressHint;

  /// No description provided for @ragpickerSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save Ragpicker'**
  String get ragpickerSaveButton;

  /// No description provided for @ragpickerAddNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Ragpicker'**
  String get ragpickerAddNewTitle;

  /// No description provided for @ragpickerEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Ragpicker'**
  String get ragpickerEditTitle;

  /// No description provided for @ragpickerFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get ragpickerFullNameLabel;

  /// No description provided for @ragpickerMobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get ragpickerMobileLabel;

  /// No description provided for @ragpickerIdentityLabel.
  ///
  /// In en, this message translates to:
  /// **'ID / Card Number'**
  String get ragpickerIdentityLabel;

  /// No description provided for @ragpickerDateTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get ragpickerDateTimeLabel;

  /// No description provided for @ragpickerProofLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile Photo / ID Proof'**
  String get ragpickerProofLabel;

  /// No description provided for @ragpickerCapturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Photo'**
  String get ragpickerCapturePhoto;

  /// No description provided for @ragpickerPhotoHelper.
  ///
  /// In en, this message translates to:
  /// **'Upload a photo to record and verify details.'**
  String get ragpickerPhotoHelper;

  /// No description provided for @ragpickerAadhaarLabel.
  ///
  /// In en, this message translates to:
  /// **'Aadhar card Number'**
  String get ragpickerAadhaarLabel;

  /// No description provided for @ragpickerAadhaarHint.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar / Voter ID'**
  String get ragpickerAadhaarHint;

  /// No description provided for @ragpickerReactiveButton.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get ragpickerReactiveButton;

  /// No description provided for @ragpickerDeactivatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Ragpicker Deactivated!'**
  String get ragpickerDeactivatedSuccess;

  /// No description provided for @ragpickerDeactivatedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ragpicker profile deactivated.'**
  String get ragpickerDeactivatedSubtitle;

  /// No description provided for @ragpickerDeactivateBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivation blocked'**
  String get ragpickerDeactivateBlockedTitle;

  /// No description provided for @ragpickerDeactivateBlockedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This ragpicker has an open collection. Complete or discard it before deactivating the ragpicker.'**
  String get ragpickerDeactivateBlockedSubtitle;

  /// No description provided for @ragpickerStatusChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Ragpicker status could not be updated. Please try again.'**
  String get ragpickerStatusChangeFailed;

  /// No description provided for @ragpickerAssignTargetAgentCenter.
  ///
  /// In en, this message translates to:
  /// **'Assign Target Agent / Center'**
  String get ragpickerAssignTargetAgentCenter;

  /// No description provided for @ragpickerAssignTargetCenter.
  ///
  /// In en, this message translates to:
  /// **'Assign Target Center'**
  String get ragpickerAssignTargetCenter;

  /// No description provided for @ragpickerAllCenters.
  ///
  /// In en, this message translates to:
  /// **'All Centers'**
  String get ragpickerAllCenters;

  /// No description provided for @ragpickerSelectCenter.
  ///
  /// In en, this message translates to:
  /// **'Select Center'**
  String get ragpickerSelectCenter;

  /// No description provided for @ragpickerCenterSurat.
  ///
  /// In en, this message translates to:
  /// **'EERL - Surat Zone'**
  String get ragpickerCenterSurat;

  /// No description provided for @ragpickerCenterSuratEast.
  ///
  /// In en, this message translates to:
  /// **'EERL - Surat East Zone'**
  String get ragpickerCenterSuratEast;

  /// No description provided for @ragpickerCenterSuratWest.
  ///
  /// In en, this message translates to:
  /// **'EERL - Surat West Zone'**
  String get ragpickerCenterSuratWest;

  /// No description provided for @ragpickerCenterSuratSouth.
  ///
  /// In en, this message translates to:
  /// **'EERL - Surat South Zone'**
  String get ragpickerCenterSuratSouth;

  /// No description provided for @ragpickerZoneLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Zone/Location'**
  String get ragpickerZoneLocationLabel;

  /// No description provided for @ragpickerPersonChunilal.
  ///
  /// In en, this message translates to:
  /// **'Chunilal Yadav'**
  String get ragpickerPersonChunilal;

  /// No description provided for @ragpickerPersonUmesh.
  ///
  /// In en, this message translates to:
  /// **'Umesh Yadav'**
  String get ragpickerPersonUmesh;

  /// No description provided for @ragpickerPersonManohar.
  ///
  /// In en, this message translates to:
  /// **'Manohar Tiwari'**
  String get ragpickerPersonManohar;

  /// No description provided for @ragpickerPersonRamchand.
  ///
  /// In en, this message translates to:
  /// **'Ramchand Tripathi'**
  String get ragpickerPersonRamchand;

  /// No description provided for @ragpickerPersonKarshan.
  ///
  /// In en, this message translates to:
  /// **'Karshan Yadav'**
  String get ragpickerPersonKarshan;

  /// No description provided for @ragpickerPersonVikas.
  ///
  /// In en, this message translates to:
  /// **'Vikas Prajapati'**
  String get ragpickerPersonVikas;

  /// No description provided for @ragpickerPersonSuresh.
  ///
  /// In en, this message translates to:
  /// **'Suresh Makwana'**
  String get ragpickerPersonSuresh;

  /// No description provided for @ragpickerPersonMunna.
  ///
  /// In en, this message translates to:
  /// **'Munna Tripathi'**
  String get ragpickerPersonMunna;

  /// No description provided for @ragpickerSelectZone.
  ///
  /// In en, this message translates to:
  /// **'Select zone'**
  String get ragpickerSelectZone;

  /// No description provided for @ragpickerConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get ragpickerConfirmationTitle;

  /// No description provided for @ragpickerDeactivateConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to deactivate this ragpicker person'**
  String get ragpickerDeactivateConfirmation;

  /// No description provided for @ragpickerReactivateConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reactivate this ragpicker person'**
  String get ragpickerReactivateConfirmation;

  /// No description provided for @ragpickerYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get ragpickerYes;

  /// No description provided for @ragpickerReactivatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Ragpicker Reactivated!'**
  String get ragpickerReactivatedSuccess;

  /// No description provided for @ragpickerReactivatedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ragpicker profile reactivated.'**
  String get ragpickerReactivatedSubtitle;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @verificationNav.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verificationNav;

  /// No description provided for @verificationCollectionHistory.
  ///
  /// In en, this message translates to:
  /// **'Collection History'**
  String get verificationCollectionHistory;

  /// No description provided for @verificationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Weigh, verify & approve stock'**
  String get verificationSubtitle;

  /// No description provided for @verificationSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Here...'**
  String get verificationSearchHint;

  /// No description provided for @verificationPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get verificationPending;

  /// No description provided for @verificationProcessed.
  ///
  /// In en, this message translates to:
  /// **'Verified / Processed'**
  String get verificationProcessed;

  /// No description provided for @verificationFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get verificationFilterAll;

  /// No description provided for @verificationFilterD2d.
  ///
  /// In en, this message translates to:
  /// **'D2D'**
  String get verificationFilterD2d;

  /// No description provided for @verificationFilterMrf.
  ///
  /// In en, this message translates to:
  /// **'MRF'**
  String get verificationFilterMrf;

  /// No description provided for @verificationFilterRamp.
  ///
  /// In en, this message translates to:
  /// **'Ramp'**
  String get verificationFilterRamp;

  /// No description provided for @verificationMrfStation.
  ///
  /// In en, this message translates to:
  /// **'MRF Station'**
  String get verificationMrfStation;

  /// No description provided for @verificationPendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Pending Your Approval'**
  String get verificationPendingApproval;

  /// No description provided for @verificationVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verificationVerified;

  /// No description provided for @verificationRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get verificationRejected;

  /// No description provided for @verificationEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Collection History for now'**
  String get verificationEmpty;

  /// No description provided for @verificationRahulPatel.
  ///
  /// In en, this message translates to:
  /// **'Rahul Patel'**
  String get verificationRahulPatel;

  /// No description provided for @verificationAmitShah.
  ///
  /// In en, this message translates to:
  /// **'Amit Shah'**
  String get verificationAmitShah;

  /// No description provided for @verificationNareshModi.
  ///
  /// In en, this message translates to:
  /// **'Naresh Modi'**
  String get verificationNareshModi;

  /// No description provided for @verificationWeightAmount.
  ///
  /// In en, this message translates to:
  /// **'213.50 KG • ₹2,706.75'**
  String get verificationWeightAmount;

  /// No description provided for @verificationIdTime0925.
  ///
  /// In en, this message translates to:
  /// **'ID : #COL-2026-089 • 09:25 AM'**
  String get verificationIdTime0925;

  /// No description provided for @verificationIdTime1125.
  ///
  /// In en, this message translates to:
  /// **'ID : #COL-2026-089 • 11:25 AM'**
  String get verificationIdTime1125;

  /// No description provided for @verificationIdTime1225.
  ///
  /// In en, this message translates to:
  /// **'ID : #COL-2026-089 • 12:25 PM'**
  String get verificationIdTime1225;

  /// No description provided for @verificationIdTime0225.
  ///
  /// In en, this message translates to:
  /// **'ID : #COL-2026-089 • 02:25 PM'**
  String get verificationIdTime0225;

  /// No description provided for @verificationSuratSouth.
  ///
  /// In en, this message translates to:
  /// **'EERL – Surat South'**
  String get verificationSuratSouth;

  /// No description provided for @verificationSuratNorth.
  ///
  /// In en, this message translates to:
  /// **'EERL – Surat North'**
  String get verificationSuratNorth;

  /// No description provided for @verificationSuratWest.
  ///
  /// In en, this message translates to:
  /// **'EERL – Surat West'**
  String get verificationSuratWest;

  /// No description provided for @verificationDetailCollectionIdValue.
  ///
  /// In en, this message translates to:
  /// **'#COL-2026-089'**
  String get verificationDetailCollectionIdValue;

  /// No description provided for @verificationDetailCollectionCenter.
  ///
  /// In en, this message translates to:
  /// **'Collection Center:'**
  String get verificationDetailCollectionCenter;

  /// No description provided for @verificationDetailGivenBy.
  ///
  /// In en, this message translates to:
  /// **'Given By'**
  String get verificationDetailGivenBy;

  /// No description provided for @verificationDetailGivenByValue.
  ///
  /// In en, this message translates to:
  /// **'Vikram Singh (••• 4321)'**
  String get verificationDetailGivenByValue;

  /// No description provided for @verificationDetailVehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Number'**
  String get verificationDetailVehicleNumber;

  /// No description provided for @verificationDetailVehicleValue.
  ///
  /// In en, this message translates to:
  /// **'GJ-05-ZZ-0000'**
  String get verificationDetailVehicleValue;

  /// No description provided for @verificationDetailPaymentType.
  ///
  /// In en, this message translates to:
  /// **'Payment Type'**
  String get verificationDetailPaymentType;

  /// No description provided for @verificationDetailCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get verificationDetailCash;

  /// No description provided for @verificationDetailVehiclePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Vehicle Photo'**
  String get verificationDetailVehiclePhoto;

  /// No description provided for @verificationDetailCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected *'**
  String get verificationDetailCollected;

  /// No description provided for @verificationDetailVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verificationDetailVerified;

  /// No description provided for @verificationDetailCollectedWeight.
  ///
  /// In en, this message translates to:
  /// **'Collected Weight *'**
  String get verificationDetailCollectedWeight;

  /// No description provided for @verificationDetailVerifiedWeight.
  ///
  /// In en, this message translates to:
  /// **'Verified Weight'**
  String get verificationDetailVerifiedWeight;

  /// No description provided for @verificationDetailTotalCollected.
  ///
  /// In en, this message translates to:
  /// **'Total Collected'**
  String get verificationDetailTotalCollected;

  /// No description provided for @verificationDetailTotalVerified.
  ///
  /// In en, this message translates to:
  /// **'Total Verified'**
  String get verificationDetailTotalVerified;

  /// No description provided for @verificationDetailDifference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get verificationDetailDifference;

  /// No description provided for @verificationDetailReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get verificationDetailReject;

  /// No description provided for @verificationDetailApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get verificationDetailApprove;

  /// No description provided for @verificationDetailWeightValue.
  ///
  /// In en, this message translates to:
  /// **'KG   270.00'**
  String get verificationDetailWeightValue;

  /// No description provided for @verificationDetailCollectedTotalValue.
  ///
  /// In en, this message translates to:
  /// **'810.00 KG'**
  String get verificationDetailCollectedTotalValue;

  /// No description provided for @verificationDetailVerifiedTotalValue.
  ///
  /// In en, this message translates to:
  /// **'790.00 KG'**
  String get verificationDetailVerifiedTotalValue;

  /// No description provided for @verificationDetailDifferenceValue.
  ///
  /// In en, this message translates to:
  /// **'-20.00 KG'**
  String get verificationDetailDifferenceValue;

  /// No description provided for @verificationDetailTotalPriceValue.
  ///
  /// In en, this message translates to:
  /// **'₹35,550.00'**
  String get verificationDetailTotalPriceValue;

  /// No description provided for @stockTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stockTitle;

  /// No description provided for @stockLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last Updated:'**
  String get stockLastUpdated;

  /// No description provided for @stockLastUpdatedValue.
  ///
  /// In en, this message translates to:
  /// **'Today, 11:20 AM'**
  String get stockLastUpdatedValue;

  /// No description provided for @stockStageOverview.
  ///
  /// In en, this message translates to:
  /// **'Stock by Stage Overview'**
  String get stockStageOverview;

  /// No description provided for @stockRmCode.
  ///
  /// In en, this message translates to:
  /// **'RM'**
  String get stockRmCode;

  /// No description provided for @stockSrmCode.
  ///
  /// In en, this message translates to:
  /// **'SRM'**
  String get stockSrmCode;

  /// No description provided for @stockWipCode.
  ///
  /// In en, this message translates to:
  /// **'WIP'**
  String get stockWipCode;

  /// No description provided for @stockFgCode.
  ///
  /// In en, this message translates to:
  /// **'FG'**
  String get stockFgCode;

  /// No description provided for @stockRawMaterial.
  ///
  /// In en, this message translates to:
  /// **'(Raw Material)'**
  String get stockRawMaterial;

  /// No description provided for @stockSortedRawMaterial.
  ///
  /// In en, this message translates to:
  /// **'(Sorted Raw Material)'**
  String get stockSortedRawMaterial;

  /// No description provided for @stockWorkInProgress.
  ///
  /// In en, this message translates to:
  /// **'(Work In Progress)'**
  String get stockWorkInProgress;

  /// No description provided for @stockFinishedGoods.
  ///
  /// In en, this message translates to:
  /// **'(Finished Goods)'**
  String get stockFinishedGoods;

  /// No description provided for @stockStageWeight.
  ///
  /// In en, this message translates to:
  /// **'12,450 KG'**
  String get stockStageWeight;

  /// No description provided for @stockRmItems.
  ///
  /// In en, this message translates to:
  /// **'(18 Items)'**
  String get stockRmItems;

  /// No description provided for @stockSrmItems.
  ///
  /// In en, this message translates to:
  /// **'(14 Items)'**
  String get stockSrmItems;

  /// No description provided for @stockWipItems.
  ///
  /// In en, this message translates to:
  /// **'(11 Items)'**
  String get stockWipItems;

  /// No description provided for @stockFgItems.
  ///
  /// In en, this message translates to:
  /// **'(16 Items)'**
  String get stockFgItems;

  /// No description provided for @stockRmDetail.
  ///
  /// In en, this message translates to:
  /// **'RM Detail'**
  String get stockRmDetail;

  /// No description provided for @stockEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No Stock for now'**
  String get stockEmptyMessage;

  /// No description provided for @stockSrmDetail.
  ///
  /// In en, this message translates to:
  /// **'SRM Detail'**
  String get stockSrmDetail;

  /// No description provided for @stockWipDetail.
  ///
  /// In en, this message translates to:
  /// **'WIP Detail'**
  String get stockWipDetail;

  /// No description provided for @stockFgDetail.
  ///
  /// In en, this message translates to:
  /// **'FG Detail'**
  String get stockFgDetail;

  /// No description provided for @stockCenterValue.
  ///
  /// In en, this message translates to:
  /// **'Stock Center : EERL – Surat South'**
  String get stockCenterValue;

  /// No description provided for @stockCenterName.
  ///
  /// In en, this message translates to:
  /// **'Stock Center : {name}'**
  String stockCenterName(String name);

  /// No description provided for @stockUpdatedAgo.
  ///
  /// In en, this message translates to:
  /// **'10m ago'**
  String get stockUpdatedAgo;

  /// No description provided for @stockRawBinPrefix.
  ///
  /// In en, this message translates to:
  /// **'RM'**
  String get stockRawBinPrefix;

  /// No description provided for @stockSortedBinPrefix.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get stockSortedBinPrefix;

  /// No description provided for @stockSortedBinA.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get stockSortedBinA;

  /// No description provided for @stockSortedBinB.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get stockSortedBinB;

  /// No description provided for @stockSortedBinC.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get stockSortedBinC;

  /// No description provided for @stockSortedBinD.
  ///
  /// In en, this message translates to:
  /// **'D'**
  String get stockSortedBinD;

  /// No description provided for @stockSortedBinE.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get stockSortedBinE;

  /// No description provided for @stockBinValue.
  ///
  /// In en, this message translates to:
  /// **'Bin: {prefix}-{number}'**
  String stockBinValue(String prefix, String number);

  /// No description provided for @stockWeight980.
  ///
  /// In en, this message translates to:
  /// **'980.00 KG'**
  String get stockWeight980;

  /// No description provided for @stockWeight720.
  ///
  /// In en, this message translates to:
  /// **'720.00 KG'**
  String get stockWeight720;

  /// No description provided for @stockWeight2100.
  ///
  /// In en, this message translates to:
  /// **'2,100.00 KG'**
  String get stockWeight2100;

  /// No description provided for @stockWeight450.
  ///
  /// In en, this message translates to:
  /// **'450.00 KG'**
  String get stockWeight450;

  /// No description provided for @stockWeight98050.
  ///
  /// In en, this message translates to:
  /// **'980.50 KG'**
  String get stockWeight98050;

  /// No description provided for @stockWeight72050.
  ///
  /// In en, this message translates to:
  /// **'720.50 KG'**
  String get stockWeight72050;

  /// No description provided for @stockWeight210050.
  ///
  /// In en, this message translates to:
  /// **'2,100.50 KG'**
  String get stockWeight210050;

  /// No description provided for @stockWeight45050.
  ///
  /// In en, this message translates to:
  /// **'450.50 KG'**
  String get stockWeight45050;

  /// No description provided for @verificationRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject Collection'**
  String get verificationRejectTitle;

  /// No description provided for @verificationRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for Rejection '**
  String get verificationRejectReason;

  /// No description provided for @verificationRequiredIndicator.
  ///
  /// In en, this message translates to:
  /// **'*'**
  String get verificationRequiredIndicator;

  /// No description provided for @verificationRejectWeightMismatch.
  ///
  /// In en, this message translates to:
  /// **'Weight Mismatch'**
  String get verificationRejectWeightMismatch;

  /// No description provided for @verificationRejectInvalidPhoto.
  ///
  /// In en, this message translates to:
  /// **'Invalid Photo Evidence'**
  String get verificationRejectInvalidPhoto;

  /// No description provided for @verificationRejectIncorrectCategory.
  ///
  /// In en, this message translates to:
  /// **'Incorrect Material Category'**
  String get verificationRejectIncorrectCategory;

  /// No description provided for @verificationRejectOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get verificationRejectOther;

  /// No description provided for @verificationRejectRemarksLabel.
  ///
  /// In en, this message translates to:
  /// **'Additional Remarks (Optional)'**
  String get verificationRejectRemarksLabel;

  /// No description provided for @verificationRejectRemarksValue.
  ///
  /// In en, this message translates to:
  /// **'Scale display shows 200kg but entered weight is 410.00kg & Truck Photo is not clear uploaded'**
  String get verificationRejectRemarksValue;

  /// No description provided for @verificationRejectMinimum.
  ///
  /// In en, this message translates to:
  /// **'Max 150 Characters'**
  String get verificationRejectMinimum;

  /// No description provided for @verificationRejectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm Rejection'**
  String get verificationRejectConfirm;

  /// No description provided for @verificationRejectCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get verificationRejectCancel;

  /// No description provided for @supervisorExpenseRahul.
  ///
  /// In en, this message translates to:
  /// **'Rahul Patel'**
  String get supervisorExpenseRahul;

  /// No description provided for @supervisorExpenseDarshan.
  ///
  /// In en, this message translates to:
  /// **'Darshan Chauhan'**
  String get supervisorExpenseDarshan;

  /// No description provided for @supervisorExpenseAgentRole.
  ///
  /// In en, this message translates to:
  /// **'Collection Agent'**
  String get supervisorExpenseAgentRole;

  /// No description provided for @supervisorExpenseLaborCost.
  ///
  /// In en, this message translates to:
  /// **'Labor cost'**
  String get supervisorExpenseLaborCost;

  /// No description provided for @supervisorExpenseYesterdayMorning.
  ///
  /// In en, this message translates to:
  /// **'Yesterday • 08:15 AM'**
  String get supervisorExpenseYesterdayMorning;

  /// No description provided for @supervisorExpenseYesterdayLate.
  ///
  /// In en, this message translates to:
  /// **'Yesterday • 10:15 AM'**
  String get supervisorExpenseYesterdayLate;

  /// No description provided for @supervisorExpenseMayDate.
  ///
  /// In en, this message translates to:
  /// **'08 May 2026 • 08:15 AM'**
  String get supervisorExpenseMayDate;

  /// No description provided for @supervisorExpenseAmount4000.
  ///
  /// In en, this message translates to:
  /// **'-₹4,000'**
  String get supervisorExpenseAmount4000;

  /// No description provided for @supervisorExpenseAmount1500.
  ///
  /// In en, this message translates to:
  /// **'-₹1,500'**
  String get supervisorExpenseAmount1500;

  /// No description provided for @supervisorExpenseAmount720.
  ///
  /// In en, this message translates to:
  /// **'-₹720'**
  String get supervisorExpenseAmount720;

  /// No description provided for @supervisorExpenseDetailAmount4000.
  ///
  /// In en, this message translates to:
  /// **'-₹4000'**
  String get supervisorExpenseDetailAmount4000;

  /// No description provided for @supervisorExpensePendingReview.
  ///
  /// In en, this message translates to:
  /// **'Pending Review'**
  String get supervisorExpensePendingReview;

  /// No description provided for @supervisorExpenseNewCategories.
  ///
  /// In en, this message translates to:
  /// **'New Category Requests'**
  String get supervisorExpenseNewCategories;

  /// No description provided for @supervisorExpenseReviewCategories.
  ///
  /// In en, this message translates to:
  /// **'Review submitted expense categories'**
  String get supervisorExpenseReviewCategories;

  /// No description provided for @supervisorExpenseViewRequests.
  ///
  /// In en, this message translates to:
  /// **'View Requests'**
  String get supervisorExpenseViewRequests;

  /// No description provided for @supervisorExpenseNoCashRequests.
  ///
  /// In en, this message translates to:
  /// **'No cash requests available'**
  String get supervisorExpenseNoCashRequests;

  /// No description provided for @supervisorExpenseApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Approved!'**
  String get supervisorExpenseApprovedTitle;

  /// No description provided for @supervisorExpenseApprovedMessage.
  ///
  /// In en, this message translates to:
  /// **'Request Approved Successfully'**
  String get supervisorExpenseApprovedMessage;

  /// No description provided for @supervisorExpenseRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Rejected!'**
  String get supervisorExpenseRejectedTitle;

  /// No description provided for @supervisorExpenseRejectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Request Rejected Successfully'**
  String get supervisorExpenseRejectedMessage;

  /// No description provided for @supervisorCashApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash Request Approved!'**
  String get supervisorCashApprovedTitle;

  /// No description provided for @supervisorCashApprovedMessage.
  ///
  /// In en, this message translates to:
  /// **'Cash Request Approved Successfully'**
  String get supervisorCashApprovedMessage;

  /// No description provided for @supervisorCashRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash Request Rejected!'**
  String get supervisorCashRejectedTitle;

  /// No description provided for @supervisorCashRejectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Cash Request Rejected Successfully'**
  String get supervisorCashRejectedMessage;

  /// No description provided for @supervisorExpenseRejectScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject Expenses'**
  String get supervisorExpenseRejectScreenTitle;

  /// No description provided for @supervisorExpenseReasonForRejection.
  ///
  /// In en, this message translates to:
  /// **'Reason for Reject'**
  String get supervisorExpenseReasonForRejection;

  /// No description provided for @supervisorExpenseSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Here...'**
  String get supervisorExpenseSearchHint;

  /// No description provided for @supervisorExpenseReasonFor.
  ///
  /// In en, this message translates to:
  /// **'Reason for '**
  String get supervisorExpenseReasonFor;

  /// No description provided for @supervisorExpenseRejectWord.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get supervisorExpenseRejectWord;

  /// No description provided for @supervisorExpenseRejectedRemarksValue.
  ///
  /// In en, this message translates to:
  /// **'All yard trucks are currently out. Try after 2 PM.'**
  String get supervisorExpenseRejectedRemarksValue;

  /// No description provided for @supervisorExpenseInvalidBill.
  ///
  /// In en, this message translates to:
  /// **'Invalid / Clear Bill Missing'**
  String get supervisorExpenseInvalidBill;

  /// No description provided for @supervisorExpenseDuplicateClaim.
  ///
  /// In en, this message translates to:
  /// **'Duplicate Expense Claim'**
  String get supervisorExpenseDuplicateClaim;

  /// No description provided for @supervisorExpensePolicyViolation.
  ///
  /// In en, this message translates to:
  /// **'Policy Violation / Personal Expense'**
  String get supervisorExpensePolicyViolation;

  /// No description provided for @supervisorExpenseRejectReasonValue.
  ///
  /// In en, this message translates to:
  /// **'No Vehicle Available'**
  String get supervisorExpenseRejectReasonValue;

  /// No description provided for @supervisorCashTodayMorning.
  ///
  /// In en, this message translates to:
  /// **'Today • 08:15 AM'**
  String get supervisorCashTodayMorning;

  /// No description provided for @supervisorCashDarshan.
  ///
  /// In en, this message translates to:
  /// **'Darshan Chaudhary'**
  String get supervisorCashDarshan;

  /// No description provided for @supervisorCashDarshanFull.
  ///
  /// In en, this message translates to:
  /// **'Darshan Chaudhary'**
  String get supervisorCashDarshanFull;

  /// No description provided for @supervisorCashAmount350.
  ///
  /// In en, this message translates to:
  /// **'+₹350'**
  String get supervisorCashAmount350;

  /// No description provided for @supervisorCashAmount2400.
  ///
  /// In en, this message translates to:
  /// **'+₹2400'**
  String get supervisorCashAmount2400;

  /// No description provided for @supervisorCashAmount3250.
  ///
  /// In en, this message translates to:
  /// **'+₹3250'**
  String get supervisorCashAmount3250;

  /// No description provided for @supervisorCashApprovedCredited.
  ///
  /// In en, this message translates to:
  /// **'Approved & Credited'**
  String get supervisorCashApprovedCredited;

  /// No description provided for @supervisorCashPendingReference.
  ///
  /// In en, this message translates to:
  /// **'#REQ-2026-089'**
  String get supervisorCashPendingReference;

  /// No description provided for @supervisorCashApprovedReference.
  ///
  /// In en, this message translates to:
  /// **'#REQ-2026-086'**
  String get supervisorCashApprovedReference;

  /// No description provided for @supervisorCashRejectedReference.
  ///
  /// In en, this message translates to:
  /// **'#REQ-2026-085'**
  String get supervisorCashRejectedReference;

  /// No description provided for @supervisorCashDetailAmount350.
  ///
  /// In en, this message translates to:
  /// **'₹350'**
  String get supervisorCashDetailAmount350;

  /// No description provided for @supervisorCashDetailAmount2400.
  ///
  /// In en, this message translates to:
  /// **'₹2400'**
  String get supervisorCashDetailAmount2400;

  /// No description provided for @supervisorCashRejectScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject Cash Request'**
  String get supervisorCashRejectScreenTitle;

  /// No description provided for @supervisorCashSufficientBalance.
  ///
  /// In en, this message translates to:
  /// **'Sufficient Existing Balance'**
  String get supervisorCashSufficientBalance;

  /// No description provided for @supervisorCashInvalidPurpose.
  ///
  /// In en, this message translates to:
  /// **'Invalid / Unclear Request Purpose'**
  String get supervisorCashInvalidPurpose;

  /// No description provided for @supervisorCashExceedsLimit.
  ///
  /// In en, this message translates to:
  /// **'Exceeds Advance Limit'**
  String get supervisorCashExceedsLimit;

  /// No description provided for @supervisorCashRemarksHint.
  ///
  /// In en, this message translates to:
  /// **'Type additional remarks for agent...'**
  String get supervisorCashRemarksHint;

  /// No description provided for @supervisorCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Category Request'**
  String get supervisorCategoryTitle;

  /// No description provided for @supervisorCategoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Category Request to Review'**
  String get supervisorCategoryEmpty;

  /// No description provided for @supervisorCategoryPendingTab.
  ///
  /// In en, this message translates to:
  /// **'Pending ({count})'**
  String supervisorCategoryPendingTab(int count);

  /// No description provided for @supervisorCategoryClosedTab.
  ///
  /// In en, this message translates to:
  /// **'Closed ({count})'**
  String supervisorCategoryClosedTab(int count);

  /// No description provided for @supervisorCategoryAgent.
  ///
  /// In en, this message translates to:
  /// **'Rahul Patel'**
  String get supervisorCategoryAgent;

  /// No description provided for @supervisorCategoryFacility.
  ///
  /// In en, this message translates to:
  /// **'EERL South'**
  String get supervisorCategoryFacility;

  /// No description provided for @supervisorCategoryTyreReplacement.
  ///
  /// In en, this message translates to:
  /// **'Tyre Replacement'**
  String get supervisorCategoryTyreReplacement;

  /// No description provided for @supervisorCategoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Tyre damaged and needs Some time replacement for safe transport.'**
  String get supervisorCategoryDescription;

  /// No description provided for @supervisorCategoryTodayTime.
  ///
  /// In en, this message translates to:
  /// **'Today, 08:00 AM'**
  String get supervisorCategoryTodayTime;

  /// No description provided for @supervisorCategoryRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Request Pending'**
  String get supervisorCategoryRequestPending;

  /// No description provided for @supervisorCategoryRequestResolved.
  ///
  /// In en, this message translates to:
  /// **'Request Resolved'**
  String get supervisorCategoryRequestResolved;

  /// No description provided for @supervisorCategoryRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Request Reject'**
  String get supervisorCategoryRequestRejected;

  /// No description provided for @supervisorCategoryCollectionAgent.
  ///
  /// In en, this message translates to:
  /// **'Collection Agent'**
  String get supervisorCategoryCollectionAgent;

  /// No description provided for @supervisorCategoryRejectedBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Request Rejected'**
  String get supervisorCategoryRejectedBannerTitle;

  /// No description provided for @supervisorCategoryRejectedBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Expense request rejected successfully'**
  String get supervisorCategoryRejectedBannerMessage;

  /// No description provided for @supervisorCategoryRejectScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject Category Request'**
  String get supervisorCategoryRejectScreenTitle;

  /// No description provided for @supervisorCategoryRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Invalid / Unclear Request Purpose'**
  String get supervisorCategoryRejectReason;

  /// No description provided for @supervisorCategoryRejectRemarks.
  ///
  /// In en, this message translates to:
  /// **'Your request is wrong there is wrong purpose of cash request'**
  String get supervisorCategoryRejectRemarks;

  /// No description provided for @supervisorCategoryApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Request\nApproved!'**
  String get supervisorCategoryApprovedTitle;

  /// No description provided for @supervisorCategoryBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to List'**
  String get supervisorCategoryBackToList;

  /// No description provided for @supervisorCategoryAreYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are You Sure'**
  String get supervisorCategoryAreYouSure;

  /// No description provided for @supervisorCategoryRejectConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reject this expense This action cannot be undone'**
  String get supervisorCategoryRejectConfirmation;

  /// No description provided for @supervisorCategoryYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get supervisorCategoryYes;

  /// No description provided for @supervisorTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Assigned Tasks'**
  String get supervisorTaskTitle;

  /// No description provided for @supervisorTaskAgentRahul.
  ///
  /// In en, this message translates to:
  /// **'Rahul Patel (EERL South)'**
  String get supervisorTaskAgentRahul;

  /// No description provided for @supervisorTaskAgentAmit.
  ///
  /// In en, this message translates to:
  /// **'Amit Verma (EERL North)'**
  String get supervisorTaskAgentAmit;

  /// No description provided for @supervisorTaskAgentSuresh.
  ///
  /// In en, this message translates to:
  /// **'Suresh Kumar (EERL Central)'**
  String get supervisorTaskAgentSuresh;

  /// No description provided for @supervisorTaskAgentMayur.
  ///
  /// In en, this message translates to:
  /// **'Mayur Patel (EERL East)'**
  String get supervisorTaskAgentMayur;

  /// No description provided for @supervisorTaskPending.
  ///
  /// In en, this message translates to:
  /// **'Task Pending'**
  String get supervisorTaskPending;

  /// No description provided for @supervisorTaskResolved.
  ///
  /// In en, this message translates to:
  /// **'Task Resolved'**
  String get supervisorTaskResolved;

  /// No description provided for @supervisorTaskCancelled.
  ///
  /// In en, this message translates to:
  /// **'Task Cancelled'**
  String get supervisorTaskCancelled;

  /// No description provided for @supervisorTaskTodayTime.
  ///
  /// In en, this message translates to:
  /// **'Today, 08:00 AM'**
  String get supervisorTaskTodayTime;

  /// No description provided for @supervisorTaskYesterdayTime.
  ///
  /// In en, this message translates to:
  /// **'Yesterday, 08:00 AM'**
  String get supervisorTaskYesterdayTime;

  /// No description provided for @supervisorTaskOctoberTime.
  ///
  /// In en, this message translates to:
  /// **'24 Oct, 08:00 AM'**
  String get supervisorTaskOctoberTime;

  /// No description provided for @supervisorTaskAssignTo.
  ///
  /// In en, this message translates to:
  /// **'Assign To Agent / Zone'**
  String get supervisorTaskAssignTo;

  /// No description provided for @supervisorTaskSelectAgent.
  ///
  /// In en, this message translates to:
  /// **'Select agent'**
  String get supervisorTaskSelectAgent;

  /// No description provided for @supervisorTaskLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get supervisorTaskLoading;

  /// No description provided for @supervisorTaskNoCenters.
  ///
  /// In en, this message translates to:
  /// **'No assigned centers found'**
  String get supervisorTaskNoCenters;

  /// No description provided for @supervisorTaskNoAgents.
  ///
  /// In en, this message translates to:
  /// **'No agents found at this center'**
  String get supervisorTaskNoAgents;

  /// No description provided for @supervisorTaskPeopleLoadError.
  ///
  /// In en, this message translates to:
  /// **'Centers and agents could not be loaded. Please try again.'**
  String get supervisorTaskPeopleLoadError;

  /// No description provided for @supervisorTaskCenterRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a zone/center.'**
  String get supervisorTaskCenterRequired;

  /// No description provided for @supervisorTaskAgentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select an agent.'**
  String get supervisorTaskAgentRequired;

  /// No description provided for @supervisorTaskTextRequired.
  ///
  /// In en, this message translates to:
  /// **'Task title and description are required.'**
  String get supervisorTaskTextRequired;

  /// No description provided for @supervisorTaskDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a due date and time.'**
  String get supervisorTaskDateRequired;

  /// No description provided for @supervisorTaskFutureDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Due date and time must be in the future.'**
  String get supervisorTaskFutureDateRequired;

  /// No description provided for @supervisorTaskPhotoRequired.
  ///
  /// In en, this message translates to:
  /// **'Please attach a reference photo.'**
  String get supervisorTaskPhotoRequired;

  /// No description provided for @supervisorTaskPhotoError.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be captured. Please try again.'**
  String get supervisorTaskPhotoError;

  /// No description provided for @supervisorTaskSaveError.
  ///
  /// In en, this message translates to:
  /// **'The task could not be saved. Please try again.'**
  String get supervisorTaskSaveError;

  /// No description provided for @supervisorTaskPriorityLevel.
  ///
  /// In en, this message translates to:
  /// **'Priority Level'**
  String get supervisorTaskPriorityLevel;

  /// No description provided for @supervisorTaskTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Title'**
  String get supervisorTaskTaskTitle;

  /// No description provided for @supervisorTaskTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Calibrate Bin Weighing Scale'**
  String get supervisorTaskTitleHint;

  /// No description provided for @supervisorTaskDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get supervisorTaskDescriptionLabel;

  /// No description provided for @supervisorTaskDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Provide details for the field agent...'**
  String get supervisorTaskDescriptionHint;

  /// No description provided for @supervisorTaskMaxCharacters.
  ///
  /// In en, this message translates to:
  /// **'Max 150 Characters'**
  String get supervisorTaskMaxCharacters;

  /// No description provided for @supervisorTaskFollowupDateTime.
  ///
  /// In en, this message translates to:
  /// **'Next Follow-up Date & Time'**
  String get supervisorTaskFollowupDateTime;

  /// No description provided for @supervisorTaskSelectDateTime.
  ///
  /// In en, this message translates to:
  /// **'Select Date & Time'**
  String get supervisorTaskSelectDateTime;

  /// No description provided for @supervisorTaskFilledTitle.
  ///
  /// In en, this message translates to:
  /// **'Calibrate Bin Weighing Scale'**
  String get supervisorTaskFilledTitle;

  /// No description provided for @supervisorTaskFilledDescription.
  ///
  /// In en, this message translates to:
  /// **'Review and verify the latest collection entry submitted by the field agent. Cross-check the reported collection weight against the verified weight.'**
  String get supervisorTaskFilledDescription;

  /// No description provided for @supervisorTaskFilledDate.
  ///
  /// In en, this message translates to:
  /// **'16 Aug 2026, 03:00 PM'**
  String get supervisorTaskFilledDate;

  /// No description provided for @supervisorTaskAttachPhoto.
  ///
  /// In en, this message translates to:
  /// **'Attach Reference Photo'**
  String get supervisorTaskAttachPhoto;

  /// No description provided for @supervisorTaskCapturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Photo'**
  String get supervisorTaskCapturePhoto;

  /// No description provided for @supervisorTaskPhotoSupport.
  ///
  /// In en, this message translates to:
  /// **'Supported: JPG, PNG (Max 5MB).'**
  String get supervisorTaskPhotoSupport;

  /// No description provided for @supervisorTaskPhotoSupportDetailed.
  ///
  /// In en, this message translates to:
  /// **'Supported: JPG, PNG (Max 5MB). The photo should show the task clearly.'**
  String get supervisorTaskPhotoSupportDetailed;

  /// No description provided for @supervisorTaskSend.
  ///
  /// In en, this message translates to:
  /// **'Send Task'**
  String get supervisorTaskSend;

  /// No description provided for @supervisorTaskSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Sent!'**
  String get supervisorTaskSentTitle;

  /// No description provided for @supervisorTaskSentMessage.
  ///
  /// In en, this message translates to:
  /// **'The task has been assigned successfully.'**
  String get supervisorTaskSentMessage;

  /// No description provided for @supervisorTaskCalendarMonth.
  ///
  /// In en, this message translates to:
  /// **'August 2026'**
  String get supervisorTaskCalendarMonth;

  /// No description provided for @supervisorTaskSunday.
  ///
  /// In en, this message translates to:
  /// **'SUN'**
  String get supervisorTaskSunday;

  /// No description provided for @supervisorTaskMonday.
  ///
  /// In en, this message translates to:
  /// **'MON'**
  String get supervisorTaskMonday;

  /// No description provided for @supervisorTaskTuesday.
  ///
  /// In en, this message translates to:
  /// **'TUE'**
  String get supervisorTaskTuesday;

  /// No description provided for @supervisorTaskWednesday.
  ///
  /// In en, this message translates to:
  /// **'WED'**
  String get supervisorTaskWednesday;

  /// No description provided for @supervisorTaskThursday.
  ///
  /// In en, this message translates to:
  /// **'THU'**
  String get supervisorTaskThursday;

  /// No description provided for @supervisorTaskFriday.
  ///
  /// In en, this message translates to:
  /// **'FRI'**
  String get supervisorTaskFriday;

  /// No description provided for @supervisorTaskSaturday.
  ///
  /// In en, this message translates to:
  /// **'SAT'**
  String get supervisorTaskSaturday;

  /// No description provided for @supervisorTaskTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get supervisorTaskTime;

  /// No description provided for @supervisorTaskTimeValue.
  ///
  /// In en, this message translates to:
  /// **'09 : 32'**
  String get supervisorTaskTimeValue;

  /// No description provided for @supervisorTaskAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get supervisorTaskAm;

  /// No description provided for @supervisorTaskPm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get supervisorTaskPm;

  /// No description provided for @supervisorTaskCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get supervisorTaskCancel;

  /// No description provided for @supervisorTaskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get supervisorTaskConfirm;

  /// No description provided for @supervisorTaskDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Details'**
  String get supervisorTaskDetailsTitle;

  /// No description provided for @supervisorTaskInProgress.
  ///
  /// In en, this message translates to:
  /// **'Task in Progress'**
  String get supervisorTaskInProgress;

  /// No description provided for @supervisorTaskCompletedAt.
  ///
  /// In en, this message translates to:
  /// **'Completed: Today, 11:30 AM'**
  String get supervisorTaskCompletedAt;

  /// No description provided for @supervisorTaskCompletedValue.
  ///
  /// In en, this message translates to:
  /// **'Completed: {dateTime}'**
  String supervisorTaskCompletedValue(String dateTime);

  /// No description provided for @supervisorTaskCompletionProof.
  ///
  /// In en, this message translates to:
  /// **'Task Completion Proof'**
  String get supervisorTaskCompletionProof;

  /// No description provided for @supervisorTaskCompletionDescription.
  ///
  /// In en, this message translates to:
  /// **'Weight scale calibrated using 10kg standard test weight. Zero-error verified.'**
  String get supervisorTaskCompletionDescription;

  /// No description provided for @supervisorTaskAgentName.
  ///
  /// In en, this message translates to:
  /// **'Rahul Patel'**
  String get supervisorTaskAgentName;

  /// No description provided for @supervisorTaskSentDetails.
  ///
  /// In en, this message translates to:
  /// **'Your sent task details'**
  String get supervisorTaskSentDetails;

  /// No description provided for @supervisorTaskAssignToLabel.
  ///
  /// In en, this message translates to:
  /// **'Assign To'**
  String get supervisorTaskAssignToLabel;

  /// No description provided for @supervisorTaskDetailDescription.
  ///
  /// In en, this message translates to:
  /// **'Review and verify the latest collection entry submitted by the field agent. Cross-check the reported collection weight against the verified weight, inspect all uploaded item photos (before and after verification), and ensure customer details and material categories match the system records before final approval'**
  String get supervisorTaskDetailDescription;

  /// No description provided for @supervisorTaskPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get supervisorTaskPriority;

  /// No description provided for @supervisorTaskPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get supervisorTaskPriorityLow;

  /// No description provided for @supervisorTaskAttachmentByYou.
  ///
  /// In en, this message translates to:
  /// **'Attachment By you'**
  String get supervisorTaskAttachmentByYou;

  /// No description provided for @supervisorTaskAttachmentOwner.
  ///
  /// In en, this message translates to:
  /// **'Bhavesh Shah'**
  String get supervisorTaskAttachmentOwner;

  /// No description provided for @supervisorTaskCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel Task'**
  String get supervisorTaskCancelButton;

  /// No description provided for @supervisorTaskCancelDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get supervisorTaskCancelDialogTitle;

  /// No description provided for @supervisorTaskCancelDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this task right now?'**
  String get supervisorTaskCancelDialogMessage;

  /// No description provided for @supervisorTaskNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get supervisorTaskNo;

  /// No description provided for @supervisorTaskYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get supervisorTaskYes;

  /// No description provided for @supervisorTaskCancelledSuccess.
  ///
  /// In en, this message translates to:
  /// **'Task has been cancelled successfully'**
  String get supervisorTaskCancelledSuccess;

  /// No description provided for @supervisorTaskCancelError.
  ///
  /// In en, this message translates to:
  /// **'The task could not be cancelled. Please try again.'**
  String get supervisorTaskCancelError;

  /// No description provided for @supervisorAgentRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Agent Requests'**
  String get supervisorAgentRequestsTitle;

  /// No description provided for @supervisorAgentRequestPerson.
  ///
  /// In en, this message translates to:
  /// **'Rahul Patel (EERL South)'**
  String get supervisorAgentRequestPerson;

  /// No description provided for @supervisorAgentRequestCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Collection Details'**
  String get supervisorAgentRequestCardTitle;

  /// No description provided for @supervisorAgentRequestCardDescription.
  ///
  /// In en, this message translates to:
  /// **'Review and verify the latest collection entry submitted by the field agent...'**
  String get supervisorAgentRequestCardDescription;

  /// No description provided for @supervisorAgentRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Pending Request'**
  String get supervisorAgentRequestPending;

  /// No description provided for @supervisorAgentRequestResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved Request'**
  String get supervisorAgentRequestResolved;

  /// No description provided for @supervisorAgentRequestTime.
  ///
  /// In en, this message translates to:
  /// **'Today, 08:00 AM'**
  String get supervisorAgentRequestTime;

  /// No description provided for @supervisorAgentRequestResolveTitle.
  ///
  /// In en, this message translates to:
  /// **'Resolve Request'**
  String get supervisorAgentRequestResolveTitle;

  /// No description provided for @supervisorAgentRequestAttachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment from Collection Agent'**
  String get supervisorAgentRequestAttachment;

  /// No description provided for @supervisorAgentRequestProof.
  ///
  /// In en, this message translates to:
  /// **'Resolve Request Proof'**
  String get supervisorAgentRequestProof;

  /// No description provided for @supervisorAgentRequestResolveButton.
  ///
  /// In en, this message translates to:
  /// **'Resolve Request'**
  String get supervisorAgentRequestResolveButton;

  /// No description provided for @supervisorAgentRequestSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Resolved Successfully!'**
  String get supervisorAgentRequestSuccessTitle;

  /// No description provided for @supervisorAgentRequestSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Issue closed. Notification sent to the agent.'**
  String get supervisorAgentRequestSuccessMessage;

  /// No description provided for @supervisorRequestSaveError.
  ///
  /// In en, this message translates to:
  /// **'The request answer could not be saved. Please try again.'**
  String get supervisorRequestSaveError;

  /// No description provided for @supervisorAgentRequestResolveDetails.
  ///
  /// In en, this message translates to:
  /// **'Resolve Request Details'**
  String get supervisorAgentRequestResolveDetails;

  /// No description provided for @supervisorAgentRequestCollectionAgentDetails.
  ///
  /// In en, this message translates to:
  /// **'Collection agent Details'**
  String get supervisorAgentRequestCollectionAgentDetails;

  /// No description provided for @supervisorAgentRequestAttachmentFromSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Attachment from Supervisor'**
  String get supervisorAgentRequestAttachmentFromSupervisor;

  /// No description provided for @supervisorAgentRequestLongDescription.
  ///
  /// In en, this message translates to:
  /// **'Review and verify the latest collection entry submitted by the field agent. Cross-check the reported collection weight against the verified weight, inspect all uploaded item photos (before and after verification), and ensure customer details and material categories match the system records before final approval'**
  String get supervisorAgentRequestLongDescription;

  /// No description provided for @supervisorMrfTitle.
  ///
  /// In en, this message translates to:
  /// **'MRF Person List'**
  String get supervisorMrfTitle;

  /// No description provided for @supervisorMrfSearch.
  ///
  /// In en, this message translates to:
  /// **'Search Here...'**
  String get supervisorMrfSearch;

  /// No description provided for @supervisorMrfEmptyTeam.
  ///
  /// In en, this message translates to:
  /// **'No Team Members Registered'**
  String get supervisorMrfEmptyTeam;

  /// No description provided for @supervisorMrfAddNewPerson.
  ///
  /// In en, this message translates to:
  /// **'Add New Person'**
  String get supervisorMrfAddNewPerson;

  /// No description provided for @supervisorMrfFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get supervisorMrfFullName;

  /// No description provided for @supervisorMrfEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter Full Name'**
  String get supervisorMrfEnterFullName;

  /// No description provided for @supervisorMrfMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get supervisorMrfMobileNumber;

  /// No description provided for @supervisorMrfEnterMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter Mobile number'**
  String get supervisorMrfEnterMobile;

  /// No description provided for @supervisorMrfAssignCenter.
  ///
  /// In en, this message translates to:
  /// **'Assign Target Center'**
  String get supervisorMrfAssignCenter;

  /// No description provided for @supervisorMrfSelectCenter.
  ///
  /// In en, this message translates to:
  /// **'Select Center'**
  String get supervisorMrfSelectCenter;

  /// No description provided for @supervisorMrfCenterHelper.
  ///
  /// In en, this message translates to:
  /// **'Only the selected Agent will be able to view and verify this MRF entry.'**
  String get supervisorMrfCenterHelper;

  /// No description provided for @supervisorMrfAddLabor.
  ///
  /// In en, this message translates to:
  /// **'+ Add Labor'**
  String get supervisorMrfAddLabor;

  /// No description provided for @supervisorMrfSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get supervisorMrfSave;

  /// No description provided for @supervisorMrfLaborNumber.
  ///
  /// In en, this message translates to:
  /// **'Labor {number}'**
  String supervisorMrfLaborNumber(int number);

  /// No description provided for @supervisorMrfLaborAssigned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 Labour assigned} other {{count} Labours assigned}}'**
  String supervisorMrfLaborAssigned(int count);

  /// No description provided for @supervisorMrfFullNamePlain.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get supervisorMrfFullNamePlain;

  /// No description provided for @supervisorMrfMobileNumberPlain.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get supervisorMrfMobileNumberPlain;

  /// No description provided for @supervisorMrfAssignedCenter.
  ///
  /// In en, this message translates to:
  /// **'Assign Target Agent / Center'**
  String get supervisorMrfAssignedCenter;

  /// No description provided for @supervisorMrfRegistrationId.
  ///
  /// In en, this message translates to:
  /// **'#MRF-2026-089'**
  String get supervisorMrfRegistrationId;

  /// No description provided for @supervisorMrfRemovePerson.
  ///
  /// In en, this message translates to:
  /// **'Remove Person'**
  String get supervisorMrfRemovePerson;

  /// No description provided for @supervisorMrfRemoveDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Are You Sure'**
  String get supervisorMrfRemoveDialogTitle;

  /// No description provided for @supervisorMrfRemoveDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this person This action cannot be undone'**
  String get supervisorMrfRemoveDialogMessage;

  /// No description provided for @supervisorMrfYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get supervisorMrfYes;

  /// No description provided for @supervisorMrfRemovedTitle.
  ///
  /// In en, this message translates to:
  /// **'MRF Person Removed!'**
  String get supervisorMrfRemovedTitle;

  /// No description provided for @supervisorMrfRemovedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{name} no longer has access.'**
  String supervisorMrfRemovedSubtitle(String name);

  /// No description provided for @supervisorMrfAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'MRF Person Added!'**
  String get supervisorMrfAddedTitle;

  /// No description provided for @supervisorMrfAddedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is assigned to {center}.'**
  String supervisorMrfAddedSubtitle(String name, String center);

  /// No description provided for @supervisorMrfPersonChunilal.
  ///
  /// In en, this message translates to:
  /// **'Chunilal Yadav'**
  String get supervisorMrfPersonChunilal;

  /// No description provided for @supervisorMrfPersonRamesh.
  ///
  /// In en, this message translates to:
  /// **'Ramesh Kumar'**
  String get supervisorMrfPersonRamesh;

  /// No description provided for @supervisorMrfPersonSuresh.
  ///
  /// In en, this message translates to:
  /// **'Suresh Kumar'**
  String get supervisorMrfPersonSuresh;

  /// No description provided for @supervisorMrfPersonManohar.
  ///
  /// In en, this message translates to:
  /// **'Manohar Lal'**
  String get supervisorMrfPersonManohar;

  /// No description provided for @supervisorMrfPersonSureshSharma.
  ///
  /// In en, this message translates to:
  /// **'Suresh Sharma'**
  String get supervisorMrfPersonSureshSharma;

  /// No description provided for @supervisorMrfLaborHaresh.
  ///
  /// In en, this message translates to:
  /// **'Haresh Matiya'**
  String get supervisorMrfLaborHaresh;

  /// No description provided for @supervisorMrfCenterSurat.
  ///
  /// In en, this message translates to:
  /// **'EERL - Surat Zone'**
  String get supervisorMrfCenterSurat;

  /// No description provided for @supervisorMrfCenterSuratEast.
  ///
  /// In en, this message translates to:
  /// **'EERL - Surat East Zone'**
  String get supervisorMrfCenterSuratEast;

  /// No description provided for @supervisorMrfCenterSuratWest.
  ///
  /// In en, this message translates to:
  /// **'EERL - Surat West Zone'**
  String get supervisorMrfCenterSuratWest;

  /// No description provided for @supervisorMrfCenterSuratSouth.
  ///
  /// In en, this message translates to:
  /// **'EERL - Surat South Zone'**
  String get supervisorMrfCenterSuratSouth;

  /// No description provided for @supervisorMrfLocationKargil.
  ///
  /// In en, this message translates to:
  /// **'Kargil Chowk, Varacha'**
  String get supervisorMrfLocationKargil;

  /// No description provided for @supervisorMrfLocationMagdalla.
  ///
  /// In en, this message translates to:
  /// **'Magdalla, Vesu'**
  String get supervisorMrfLocationMagdalla;

  /// No description provided for @supervisorMrfLocationSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver Chowk, Punagam'**
  String get supervisorMrfLocationSilver;

  /// No description provided for @supervisorMrfLocationSardar.
  ///
  /// In en, this message translates to:
  /// **'Sardar Market, Udhana'**
  String get supervisorMrfLocationSardar;

  /// No description provided for @locationServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on location'**
  String get locationServiceTitle;

  /// No description provided for @locationPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Location permission required'**
  String get locationPermissionTitle;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A location fix is temporarily unavailable. The last saved location will be used when available.'**
  String get locationUnavailable;

  /// No description provided for @collectionLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Location is required to submit a collection. Turn on location and allow access, then try again.'**
  String get collectionLocationRequired;

  /// No description provided for @collectionDetailsNotReady.
  ///
  /// In en, this message translates to:
  /// **'Collection details are not ready yet. Please try again.'**
  String get collectionDetailsNotReady;

  /// No description provided for @collectionSupervisorRequired.
  ///
  /// In en, this message translates to:
  /// **'An active MRF supervisor is required before submitting.'**
  String get collectionSupervisorRequired;

  /// No description provided for @collectionSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Collection could not be saved. Please try again.'**
  String get collectionSaveFailed;

  /// No description provided for @collectionDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft Saved!'**
  String get collectionDraftSaved;

  /// No description provided for @collectionDraftSavedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Collection draft saved successfully. It will sync automatically.'**
  String get collectionDraftSavedSubtitle;

  /// No description provided for @collectionAlreadySubmitted.
  ///
  /// In en, this message translates to:
  /// **'This collection has already been submitted. A duplicate entry was not created.'**
  String get collectionAlreadySubmitted;

  /// No description provided for @locationOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get locationOpenSettings;

  /// No description provided for @supervisorTransferReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get supervisorTransferReject;

  /// No description provided for @supervisorTransferApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get supervisorTransferApprove;

  /// No description provided for @supervisorTransferRejectHint.
  ///
  /// In en, this message translates to:
  /// **'Enter reason for rejection'**
  String get supervisorTransferRejectHint;

  /// No description provided for @supervisorTransferFreeToSend.
  ///
  /// In en, this message translates to:
  /// **'Free to Send'**
  String get supervisorTransferFreeToSend;

  /// No description provided for @supervisorTransferVehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Details'**
  String get supervisorTransferVehicleDetails;

  /// No description provided for @supervisorTransferSelectVehicle.
  ///
  /// In en, this message translates to:
  /// **'Select Vehicle *'**
  String get supervisorTransferSelectVehicle;

  /// No description provided for @supervisorTransferVehicleHint.
  ///
  /// In en, this message translates to:
  /// **'Select Vehicle for dispatch'**
  String get supervisorTransferVehicleHint;

  /// No description provided for @supervisorTransferCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity {capacity} KG'**
  String supervisorTransferCapacity(String capacity);

  /// No description provided for @supervisorTransferVehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Number *'**
  String get supervisorTransferVehicleNumber;

  /// No description provided for @supervisorTransferTransporter.
  ///
  /// In en, this message translates to:
  /// **'Transporter *'**
  String get supervisorTransferTransporter;

  /// No description provided for @supervisorTransferTransporterHint.
  ///
  /// In en, this message translates to:
  /// **'Enter transporter name'**
  String get supervisorTransferTransporterHint;

  /// No description provided for @supervisorTransferTruckFee.
  ///
  /// In en, this message translates to:
  /// **'Truck Fee (₹) *'**
  String get supervisorTransferTruckFee;

  /// No description provided for @supervisorTransferOtherHired.
  ///
  /// In en, this message translates to:
  /// **'Other Hired Truck'**
  String get supervisorTransferOtherHired;

  /// No description provided for @supervisorTransferHiredTruck.
  ///
  /// In en, this message translates to:
  /// **'Hired truck'**
  String get supervisorTransferHiredTruck;

  /// No description provided for @supervisorTransferCompanyTruck.
  ///
  /// In en, this message translates to:
  /// **'Company truck'**
  String get supervisorTransferCompanyTruck;

  /// No description provided for @supervisorTransferHiredFrom.
  ///
  /// In en, this message translates to:
  /// **'Hired from {name}'**
  String supervisorTransferHiredFrom(String name);

  /// No description provided for @supervisorTransferSelectDestination.
  ///
  /// In en, this message translates to:
  /// **'Select Destination'**
  String get supervisorTransferSelectDestination;

  /// No description provided for @supervisorTransferSelectDestinationRequired.
  ///
  /// In en, this message translates to:
  /// **'Select Destination *'**
  String get supervisorTransferSelectDestinationRequired;

  /// No description provided for @supervisorTransferDestinationHint.
  ///
  /// In en, this message translates to:
  /// **'Select the destination'**
  String get supervisorTransferDestinationHint;

  /// No description provided for @supervisorTransferExpectedDateTime.
  ///
  /// In en, this message translates to:
  /// **'Truck Expected Date & Time'**
  String get supervisorTransferExpectedDateTime;

  /// No description provided for @supervisorTransferDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Leave it empty if the trip is not booked yet'**
  String get supervisorTransferDateOptional;

  /// No description provided for @supervisorTransferDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get supervisorTransferDescription;

  /// No description provided for @supervisorTransferDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add Description'**
  String get supervisorTransferDescriptionHint;

  /// No description provided for @supervisorTransferMaxCharacters.
  ///
  /// In en, this message translates to:
  /// **'Max 150 Characters'**
  String get supervisorTransferMaxCharacters;

  /// No description provided for @supervisorTransferConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm Transfer'**
  String get supervisorTransferConfirm;

  /// No description provided for @supervisorTransferApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'{id} approved!'**
  String supervisorTransferApprovedTitle(String id);

  /// No description provided for @supervisorTransferApprovedMessageNoTime.
  ///
  /// In en, this message translates to:
  /// **'{requester} will send it to {destination}. Truck {vehicle}.'**
  String supervisorTransferApprovedMessageNoTime(
    String requester,
    String destination,
    String vehicle,
  );

  /// No description provided for @supervisorTransferApprovedMessage.
  ///
  /// In en, this message translates to:
  /// **'{requester} will send it to {destination}. Truck {vehicle}, expected {expected}.'**
  String supervisorTransferApprovedMessage(
    String requester,
    String destination,
    String vehicle,
    String expected,
  );

  /// No description provided for @supervisorTransferBackToRequests.
  ///
  /// In en, this message translates to:
  /// **'Back to Requests'**
  String get supervisorTransferBackToRequests;

  /// No description provided for @offlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineStatus;

  /// No description provided for @offlineStatusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get offlineStatusSubtitle;

  /// No description provided for @pricesTitle.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get pricesTitle;

  /// No description provided for @pricesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s price at your centre'**
  String get pricesSubtitle;

  /// No description provided for @pricesCentreSuratSouth.
  ///
  /// In en, this message translates to:
  /// **'EERL – Surat South'**
  String get pricesCentreSuratSouth;

  /// No description provided for @pricesYourRequests.
  ///
  /// In en, this message translates to:
  /// **'Your price requests:'**
  String get pricesYourRequests;

  /// No description provided for @pricesWaitingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting  ›'**
  String pricesWaitingCount(int count);

  /// No description provided for @pricesMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get pricesMaterials;

  /// No description provided for @pricesPetBottles.
  ///
  /// In en, this message translates to:
  /// **'PET Bottles'**
  String get pricesPetBottles;

  /// No description provided for @pricesHdpeRigid.
  ///
  /// In en, this message translates to:
  /// **'HDPE Rigid'**
  String get pricesHdpeRigid;

  /// No description provided for @pricesPpHardPlastics.
  ///
  /// In en, this message translates to:
  /// **'PP Hard Plastics'**
  String get pricesPpHardPlastics;

  /// No description provided for @pricesCardboard.
  ///
  /// In en, this message translates to:
  /// **'Cardboard'**
  String get pricesCardboard;

  /// No description provided for @pricesPlasticType.
  ///
  /// In en, this message translates to:
  /// **'(Plastic)'**
  String get pricesPlasticType;

  /// No description provided for @pricesPaperType.
  ///
  /// In en, this message translates to:
  /// **'(Paper)'**
  String get pricesPaperType;

  /// No description provided for @pricesAmountPerKg.
  ///
  /// In en, this message translates to:
  /// **'₹{amount}/KG'**
  String pricesAmountPerKg(String amount);

  /// No description provided for @pricesFromSmc.
  ///
  /// In en, this message translates to:
  /// **'From SMC (Channel)'**
  String get pricesFromSmc;

  /// No description provided for @pricesOwnPrice.
  ///
  /// In en, this message translates to:
  /// **'Its own price'**
  String get pricesOwnPrice;

  /// No description provided for @pricesFromEvsk.
  ///
  /// In en, this message translates to:
  /// **'From EVSK (Partner cluster)'**
  String get pricesFromEvsk;

  /// No description provided for @pricesAskedWaiting.
  ///
  /// In en, this message translates to:
  /// **'You asked for ₹{amount} · waiting'**
  String pricesAskedWaiting(String amount);

  /// No description provided for @pricesNoPrice.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get pricesNoPrice;

  /// No description provided for @pricesAskForOne.
  ///
  /// In en, this message translates to:
  /// **'Ask for one'**
  String get pricesAskForOne;

  /// No description provided for @priceRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your price requests'**
  String get priceRequestsTitle;

  /// No description provided for @priceRequestsWaitingTab.
  ///
  /// In en, this message translates to:
  /// **'Waiting ({count})'**
  String priceRequestsWaitingTab(int count);

  /// No description provided for @priceRequestsDecidedTab.
  ///
  /// In en, this message translates to:
  /// **'Decided ({count})'**
  String priceRequestsDecidedTab(int count);

  /// No description provided for @priceRequestItemCentre.
  ///
  /// In en, this message translates to:
  /// **'{item} · {centre}'**
  String priceRequestItemCentre(String item, String centre);

  /// No description provided for @priceRequestChange.
  ///
  /// In en, this message translates to:
  /// **'₹{oldRate} → ₹{newRate} /KG  ({percent})'**
  String priceRequestChange(String oldRate, String newRate, String percent);

  /// No description provided for @priceRequestPetReason.
  ///
  /// In en, this message translates to:
  /// **'Buyers near Surat pay ₹48 for PET this month; agents are losing givers to other dealers.'**
  String get priceRequestPetReason;

  /// No description provided for @priceRequestPpReason.
  ///
  /// In en, this message translates to:
  /// **'PP prices went up at the Sachin buyers this week.'**
  String get priceRequestPpReason;

  /// No description provided for @priceRequestHdpeReason.
  ///
  /// In en, this message translates to:
  /// **'Other dealers in Pandesara pay ₹35.'**
  String get priceRequestHdpeReason;

  /// No description provided for @priceRequestWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get priceRequestWaiting;

  /// No description provided for @priceRequestApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved · from today'**
  String get priceRequestApproved;

  /// No description provided for @priceRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get priceRequestRejected;

  /// No description provided for @priceRequestApprovedBy.
  ///
  /// In en, this message translates to:
  /// **'Approved by Neha Joshi.'**
  String get priceRequestApprovedBy;

  /// No description provided for @priceRequestRejectionReasonShort.
  ///
  /// In en, this message translates to:
  /// **'Reason: the SMC rate holds until April.'**
  String get priceRequestRejectionReasonShort;

  /// No description provided for @priceRequestToday1030.
  ///
  /// In en, this message translates to:
  /// **'Today, 10:30 AM'**
  String get priceRequestToday1030;

  /// No description provided for @priceRequestToday0905.
  ///
  /// In en, this message translates to:
  /// **'Today, 9:05 AM'**
  String get priceRequestToday0905;

  /// No description provided for @priceRequestYesterday1640.
  ///
  /// In en, this message translates to:
  /// **'Yesterday, 4:40 PM'**
  String get priceRequestYesterday1640;

  /// No description provided for @priceRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Price request'**
  String get priceRequestTitle;

  /// No description provided for @priceRequestPriceNow.
  ///
  /// In en, this message translates to:
  /// **'Price now'**
  String get priceRequestPriceNow;

  /// No description provided for @priceRequestCurrentValue.
  ///
  /// In en, this message translates to:
  /// **'₹45.00/KG, from SMC (Channel)'**
  String get priceRequestCurrentValue;

  /// No description provided for @priceRequestYouAskedFor.
  ///
  /// In en, this message translates to:
  /// **'You asked for'**
  String get priceRequestYouAskedFor;

  /// No description provided for @priceRequestAskedValue.
  ///
  /// In en, this message translates to:
  /// **'₹48.00/KG  (+6.7%)'**
  String get priceRequestAskedValue;

  /// No description provided for @priceRequestWhy.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get priceRequestWhy;

  /// No description provided for @priceRequestAsked.
  ///
  /// In en, this message translates to:
  /// **'Asked'**
  String get priceRequestAsked;

  /// No description provided for @priceRequestAskedBy.
  ///
  /// In en, this message translates to:
  /// **'Bhavesh Shah · Today, 10:30 AM'**
  String get priceRequestAskedBy;

  /// No description provided for @priceRequestWaitingForHead.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the Collection Head'**
  String get priceRequestWaitingForHead;

  /// No description provided for @priceRequestWaitingMessage.
  ///
  /// In en, this message translates to:
  /// **'You get a notification when they decide. Until then the price stays ₹45.00, and you cannot ask again for PET Bottles at this centre.'**
  String get priceRequestWaitingMessage;

  /// No description provided for @priceRequestRejectedBy.
  ///
  /// In en, this message translates to:
  /// **'By Neha Joshi · Today, 5:10 PM'**
  String get priceRequestRejectedBy;

  /// No description provided for @priceRequestRejectedReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: the SMC rate holds until April.'**
  String get priceRequestRejectedReason;

  /// No description provided for @priceRequestAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get priceRequestAskAgain;

  /// No description provided for @priceAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for a price change'**
  String get priceAskTitle;

  /// No description provided for @priceAskNewPrice.
  ///
  /// In en, this message translates to:
  /// **'New price per KG *'**
  String get priceAskNewPrice;

  /// No description provided for @priceAskMockValue.
  ///
  /// In en, this message translates to:
  /// **'₹ 48.00'**
  String get priceAskMockValue;

  /// No description provided for @priceAskReason.
  ///
  /// In en, this message translates to:
  /// **'Reason *'**
  String get priceAskReason;

  /// No description provided for @priceAskMaxCharacters.
  ///
  /// In en, this message translates to:
  /// **'Max 150 Characters'**
  String get priceAskMaxCharacters;

  /// No description provided for @priceAskSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get priceAskSendRequest;

  /// No description provided for @drawerSupervisorPrices.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get drawerSupervisorPrices;

  /// No description provided for @pricesFromSource.
  ///
  /// In en, this message translates to:
  /// **'From {name} ({level})'**
  String pricesFromSource(String name, String level);

  /// No description provided for @pricesNoMaterials.
  ///
  /// In en, this message translates to:
  /// **'No prices are available for this centre.'**
  String get pricesNoMaterials;

  /// No description provided for @priceRequestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No price requests here.'**
  String get priceRequestsEmpty;

  /// No description provided for @priceRequestApprovedByPerson.
  ///
  /// In en, this message translates to:
  /// **'Approved by {name}.'**
  String priceRequestApprovedByPerson(String name);

  /// No description provided for @priceRequestRejectedByPerson.
  ///
  /// In en, this message translates to:
  /// **'By {name} · {time}'**
  String priceRequestRejectedByPerson(String name, String time);

  /// No description provided for @priceRequestReasonValue.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String priceRequestReasonValue(String reason);

  /// No description provided for @priceRequestAlreadyWaiting.
  ///
  /// In en, this message translates to:
  /// **'A change of this price is already waiting for a decision.'**
  String get priceRequestAlreadyWaiting;

  /// No description provided for @priceRequestSaved.
  ///
  /// In en, this message translates to:
  /// **'Price change request saved locally.'**
  String get priceRequestSaved;

  /// No description provided for @priceRequestLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Price data could not be loaded.'**
  String get priceRequestLoadFailed;

  /// No description provided for @priceAskInvalidRate.
  ///
  /// In en, this message translates to:
  /// **'Enter a price from 0 to 99,999,999.99 with up to 2 decimals.'**
  String get priceAskInvalidRate;

  /// No description provided for @priceAskInvalidReason.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason from 1 to 1000 characters.'**
  String get priceAskInvalidReason;

  /// No description provided for @priceAskSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'The price request could not be saved.'**
  String get priceAskSubmitFailed;

  /// No description provided for @priceAskMaxCharacters1000.
  ///
  /// In en, this message translates to:
  /// **'Max 1000 Characters'**
  String get priceAskMaxCharacters1000;

  /// No description provided for @priceRequestCurrentValueDynamic.
  ///
  /// In en, this message translates to:
  /// **'₹{rate}/{unit}, {source}'**
  String priceRequestCurrentValueDynamic(
    String rate,
    String unit,
    String source,
  );

  /// No description provided for @priceRequestAskedValueDynamic.
  ///
  /// In en, this message translates to:
  /// **'₹{rate}/{unit}  ({percent})'**
  String priceRequestAskedValueDynamic(
    String rate,
    String unit,
    String percent,
  );

  /// No description provided for @priceRequestAskedByDynamic.
  ///
  /// In en, this message translates to:
  /// **'{name} · {time}'**
  String priceRequestAskedByDynamic(String name, String time);

  /// No description provided for @priceRequestWaitingMessageDynamic.
  ///
  /// In en, this message translates to:
  /// **'You get a notification when they decide. Until then the price stays ₹{rate}/{unit}, and you cannot ask again for {item} at this centre.'**
  String priceRequestWaitingMessageDynamic(
    String rate,
    String unit,
    String item,
  );

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get validationRequired;

  /// No description provided for @validationMinLength.
  ///
  /// In en, this message translates to:
  /// **'Enter at least {min} characters.'**
  String validationMinLength(int min);

  /// No description provided for @validationMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Enter no more than {max} characters.'**
  String validationMaxLength(int max);

  /// No description provided for @validationInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number.'**
  String get validationInvalidNumber;

  /// No description provided for @validationMaxDecimals.
  ///
  /// In en, this message translates to:
  /// **'Enter up to {places} decimal places.'**
  String validationMaxDecimals(int places);

  /// No description provided for @validationGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Enter a value greater than 0.'**
  String get validationGreaterThanZero;

  /// No description provided for @validationMaxValue.
  ///
  /// In en, this message translates to:
  /// **'Enter a value up to {max}.'**
  String validationMaxValue(String max);

  /// No description provided for @validationWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number.'**
  String get validationWholeNumber;

  /// No description provided for @requestAddPhotoPlain.
  ///
  /// In en, this message translates to:
  /// **'Add Photo'**
  String get requestAddPhotoPlain;

  /// No description provided for @transferBalesLabel.
  ///
  /// In en, this message translates to:
  /// **'Bales / boris'**
  String get transferBalesLabel;

  /// No description provided for @supervisorTransferTransporterPlain.
  ///
  /// In en, this message translates to:
  /// **'Transporter'**
  String get supervisorTransferTransporterPlain;

  /// No description provided for @supervisorTaskTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a task title.'**
  String get supervisorTaskTitleRequired;

  /// No description provided for @validationVehiclePlate.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid vehicle number, e.g. GJ-05-BX-1234.'**
  String get validationVehiclePlate;

  /// No description provided for @validationVehicleNumberLength.
  ///
  /// In en, this message translates to:
  /// **'Enter a vehicle number of 4 to 20 characters.'**
  String get validationVehicleNumberLength;

  /// No description provided for @locationGateAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get locationGateAllow;

  /// No description provided for @locationGateTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on location'**
  String get locationGateTurnOn;

  /// No description provided for @locationGatePermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'EERL records where each collection happens, so it needs your location. Allow location access to continue.'**
  String get locationGatePermissionMessage;

  /// No description provided for @locationGateServiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Your phone’s location (GPS) is off. Turn it on to continue; it works offline too.'**
  String get locationGateServiceMessage;

  /// No description provided for @locationGateSettingsMessage.
  ///
  /// In en, this message translates to:
  /// **'Location access is turned off for EERL. Open Settings, allow location, then come back.'**
  String get locationGateSettingsMessage;

  /// No description provided for @dialerNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone number'**
  String get dialerNoPhone;

  /// No description provided for @dialerCannotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open the dialer for {number}'**
  String dialerCannotOpen(String number);

  /// No description provided for @collectionDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Collection Details'**
  String get collectionDetailTitle;

  /// No description provided for @collectionDetailInfo.
  ///
  /// In en, this message translates to:
  /// **'Collection info'**
  String get collectionDetailInfo;

  /// No description provided for @collectionDetailWeightSummary.
  ///
  /// In en, this message translates to:
  /// **'Weight summary'**
  String get collectionDetailWeightSummary;

  /// No description provided for @collectionDetailCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collectionDetailCollected;

  /// No description provided for @collectionDetailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet'**
  String get collectionDetailNotVerified;

  /// No description provided for @collectionDetailUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get collectionDetailUnit;

  /// No description provided for @collectionDetailItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String collectionDetailItemCount(int count);

  /// No description provided for @uiLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load data'**
  String get uiLoadErrorTitle;

  /// No description provided for @uiLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get uiLoadErrorMessage;

  /// No description provided for @walletCashRequestDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash Request Details'**
  String get walletCashRequestDetailTitle;

  /// No description provided for @walletExpenseDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Claim Details'**
  String get walletExpenseDetailTitle;

  /// No description provided for @stockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Material at your centre by stage'**
  String get stockSubtitle;

  /// No description provided for @roleDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get roleDriver;

  /// No description provided for @rolePickupSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Pickup Supervisor'**
  String get rolePickupSupervisor;

  /// No description provided for @roleIecExecutive.
  ///
  /// In en, this message translates to:
  /// **'IEC Executive'**
  String get roleIecExecutive;

  /// No description provided for @uiPhotoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This photo could not be made smaller than 5 MB. Please take it again.'**
  String get uiPhotoTooLarge;

  /// The installed app's build number, shown after the version on the profile screen.
  ///
  /// In en, this message translates to:
  /// **'Build {number}'**
  String appBuildNumber(String number);

  /// No description provided for @toastCheckDetails.
  ///
  /// In en, this message translates to:
  /// **'Check the Details'**
  String get toastCheckDetails;

  /// No description provided for @toastOtpSent.
  ///
  /// In en, this message translates to:
  /// **'Code Sent!'**
  String get toastOtpSent;

  /// No description provided for @toastOtpNotSent.
  ///
  /// In en, this message translates to:
  /// **'Code Not Sent'**
  String get toastOtpNotSent;

  /// No description provided for @toastLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login Failed'**
  String get toastLoginFailed;

  /// No description provided for @toastAppLockOn.
  ///
  /// In en, this message translates to:
  /// **'App Lock On!'**
  String get toastAppLockOn;

  /// No description provided for @toastAppLockOnMessage.
  ///
  /// In en, this message translates to:
  /// **'The app now opens with your phone’s lock.'**
  String get toastAppLockOnMessage;

  /// No description provided for @toastAppLockOff.
  ///
  /// In en, this message translates to:
  /// **'App Lock Off!'**
  String get toastAppLockOff;

  /// No description provided for @toastAppLockOffMessage.
  ///
  /// In en, this message translates to:
  /// **'The app now opens without a lock.'**
  String get toastAppLockOffMessage;

  /// No description provided for @toastAppLockNotOn.
  ///
  /// In en, this message translates to:
  /// **'App Lock Not On'**
  String get toastAppLockNotOn;

  /// No description provided for @toastCollectionApproved.
  ///
  /// In en, this message translates to:
  /// **'Collection Approved!'**
  String get toastCollectionApproved;

  /// No description provided for @toastCollectionRejected.
  ///
  /// In en, this message translates to:
  /// **'Collection Rejected!'**
  String get toastCollectionRejected;

  /// No description provided for @toastCollectionRejectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Collection rejected successfully.'**
  String get toastCollectionRejectedMessage;

  /// No description provided for @toastCollectionNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Collection Not Saved'**
  String get toastCollectionNotSaved;

  /// No description provided for @toastReviewNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Review Not Saved'**
  String get toastReviewNotSaved;

  /// No description provided for @toastSequenceSaved.
  ///
  /// In en, this message translates to:
  /// **'Sequence Saved!'**
  String get toastSequenceSaved;

  /// No description provided for @toastSequenceNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Sequence Not Saved'**
  String get toastSequenceNotSaved;

  /// No description provided for @toastTaskNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Task Not Saved'**
  String get toastTaskNotSaved;

  /// No description provided for @toastExpenseNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Expense Not Saved'**
  String get toastExpenseNotSaved;

  /// No description provided for @toastCategoryRequested.
  ///
  /// In en, this message translates to:
  /// **'Category Requested!'**
  String get toastCategoryRequested;

  /// No description provided for @toastCategoryNotRequested.
  ///
  /// In en, this message translates to:
  /// **'Category Not Requested'**
  String get toastCategoryNotRequested;

  /// No description provided for @toastCashRequestNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Cash Request Not Saved'**
  String get toastCashRequestNotSaved;

  /// No description provided for @toastRequestNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Request Not Saved'**
  String get toastRequestNotSaved;

  /// No description provided for @toastAnswerNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Answer Not Saved'**
  String get toastAnswerNotSaved;

  /// No description provided for @toastDecisionNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Decision Not Saved'**
  String get toastDecisionNotSaved;

  /// No description provided for @toastTransferNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Transfer Not Saved'**
  String get toastTransferNotSaved;

  /// No description provided for @toastRagpickerSaved.
  ///
  /// In en, this message translates to:
  /// **'Ragpicker Saved!'**
  String get toastRagpickerSaved;

  /// No description provided for @toastRagpickerSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} is in the active list.'**
  String toastRagpickerSavedMessage(String name);

  /// No description provided for @toastRagpickerNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Ragpicker Not Saved'**
  String get toastRagpickerNotSaved;

  /// No description provided for @toastRagpickerNotUpdated.
  ///
  /// In en, this message translates to:
  /// **'Ragpicker Not Updated'**
  String get toastRagpickerNotUpdated;

  /// No description provided for @toastVehicleNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Not Saved'**
  String get toastVehicleNotSaved;

  /// No description provided for @toastPriceRequestSaved.
  ///
  /// In en, this message translates to:
  /// **'Price Request Saved!'**
  String get toastPriceRequestSaved;

  /// No description provided for @toastPriceRequestNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Price Request Not Saved'**
  String get toastPriceRequestNotSaved;

  /// No description provided for @toastLocationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Location Not Found'**
  String get toastLocationNotFound;

  /// No description provided for @toastExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export Failed'**
  String get toastExportFailed;

  /// No description provided for @toastCannotCall.
  ///
  /// In en, this message translates to:
  /// **'Cannot Call'**
  String get toastCannotCall;

  /// No description provided for @toastPhotoNotTaken.
  ///
  /// In en, this message translates to:
  /// **'Photo Not Taken'**
  String get toastPhotoNotTaken;

  /// No description provided for @d2dVehicleUpdatedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SMC vehicle details updated.'**
  String get d2dVehicleUpdatedSubtitle;

  /// No description provided for @d2dVehicleReactivated.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Reactivated!'**
  String get d2dVehicleReactivated;

  /// No description provided for @d2dVehicleReactivatedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SMC vehicle is back in the active list.'**
  String get d2dVehicleReactivatedSubtitle;

  /// No description provided for @supervisorMrfUpdatedTitle.
  ///
  /// In en, this message translates to:
  /// **'MRF Person Updated!'**
  String get supervisorMrfUpdatedTitle;

  /// No description provided for @supervisorMrfUpdatedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{name}’s team details are saved.'**
  String supervisorMrfUpdatedSubtitle(String name);

  /// No description provided for @profileAppLockOn.
  ///
  /// In en, this message translates to:
  /// **'Opens with your phone’s lock'**
  String get profileAppLockOn;

  /// No description provided for @profileAppLockOff.
  ///
  /// In en, this message translates to:
  /// **'Opens without a lock'**
  String get profileAppLockOff;

  /// No description provided for @profileAppLockNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Your phone’s lock was not confirmed.'**
  String get profileAppLockNotConfirmed;

  /// No description provided for @deleteAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountQuestion;

  /// No description provided for @deleteAccountPermanent.
  ///
  /// In en, this message translates to:
  /// **'This is permanent.'**
  String get deleteAccountPermanent;

  /// No description provided for @deleteAccountLoseAccess.
  ///
  /// In en, this message translates to:
  /// **'You can no longer use this app.'**
  String get deleteAccountLoseAccess;

  /// No description provided for @deleteAccountDataRemoved.
  ///
  /// In en, this message translates to:
  /// **'Your name and number are removed from the app.'**
  String get deleteAccountDataRemoved;

  /// No description provided for @deleteAccountCannotUndo.
  ///
  /// In en, this message translates to:
  /// **'It cannot be undone.'**
  String get deleteAccountCannotUndo;

  /// No description provided for @deleteAccountSyncFirst.
  ///
  /// In en, this message translates to:
  /// **'Sync them first, or they are lost.'**
  String get deleteAccountSyncFirst;

  /// No description provided for @deleteAccountHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How to delete it'**
  String get deleteAccountHowTitle;

  /// No description provided for @deleteAccountHowMessage.
  ///
  /// In en, this message translates to:
  /// **'The EERL office made your account, so the office deletes it. Call and ask them.'**
  String get deleteAccountHowMessage;

  /// No description provided for @deleteAccountOffice.
  ///
  /// In en, this message translates to:
  /// **'EERL office'**
  String get deleteAccountOffice;

  /// No description provided for @deleteAccountNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No number on this phone yet. Sync once, then try again.'**
  String get deleteAccountNoPhone;

  /// No description provided for @deleteAccountKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep account'**
  String get deleteAccountKeep;

  /// No description provided for @deleteAccountCall.
  ///
  /// In en, this message translates to:
  /// **'Call to delete'**
  String get deleteAccountCall;

  /// No description provided for @collectionAddCollectionItem.
  ///
  /// In en, this message translates to:
  /// **'Add collection item'**
  String get collectionAddCollectionItem;

  /// No description provided for @collectionItemsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add each material you collected, then type its weight and take its photos.'**
  String get collectionItemsEmpty;

  /// No description provided for @endDayCashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash Received'**
  String get endDayCashReceived;

  /// No description provided for @syncFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 change was refused by the server} other {{count} changes were refused by the server}}'**
  String syncFailedTitle(int count);

  /// No description provided for @syncFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Read the reason. Retry after the cause is put right, or discard the change.'**
  String get syncFailedHint;

  /// No description provided for @syncFailedNoReason.
  ///
  /// In en, this message translates to:
  /// **'The server gave no reason ({code}).'**
  String syncFailedNoReason(String code);

  /// No description provided for @syncFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get syncFailedRetry;

  /// No description provided for @syncFailedDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get syncFailedDiscard;

  /// No description provided for @syncDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this change?'**
  String get syncDiscardTitle;

  /// No description provided for @syncDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'What you entered for this record on this phone is removed and cannot be sent again. The office\'s version comes back at the next sync.'**
  String get syncDiscardMessage;

  /// No description provided for @syncDiscardedTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Discarded'**
  String get syncDiscardedTitle;

  /// No description provided for @syncDiscardedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{name}: your change was removed from this phone.'**
  String syncDiscardedSubtitle(String name);

  /// No description provided for @syncRefusedBlocks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1 {1 change was refused by the server} other {{count} changes were refused by the server}}. Open Profile › Sync Data to retry or discard, then try again.'**
  String syncRefusedBlocks(int count);

  /// No description provided for @syncEntityCollection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get syncEntityCollection;

  /// No description provided for @syncEntityExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get syncEntityExpense;

  /// No description provided for @syncEntityCashRequest.
  ///
  /// In en, this message translates to:
  /// **'Cash request'**
  String get syncEntityCashRequest;

  /// No description provided for @syncEntityTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get syncEntityTransfer;

  /// No description provided for @syncEntityTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get syncEntityTask;

  /// No description provided for @syncEntityRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get syncEntityRequest;

  /// No description provided for @syncEntityVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get syncEntityVehicle;

  /// No description provided for @syncEntityRagpicker.
  ///
  /// In en, this message translates to:
  /// **'Ragpicker'**
  String get syncEntityRagpicker;

  /// No description provided for @syncEntityMrfPerson.
  ///
  /// In en, this message translates to:
  /// **'MRF person'**
  String get syncEntityMrfPerson;

  /// No description provided for @syncEntityCategoryRequest.
  ///
  /// In en, this message translates to:
  /// **'Category request'**
  String get syncEntityCategoryRequest;

  /// No description provided for @syncEntityPriceRequest.
  ///
  /// In en, this message translates to:
  /// **'Price request'**
  String get syncEntityPriceRequest;

  /// No description provided for @syncEntityMaterialList.
  ///
  /// In en, this message translates to:
  /// **'Material list'**
  String get syncEntityMaterialList;

  /// No description provided for @syncEntityOther.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get syncEntityOther;

  /// No description provided for @toastSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed Out'**
  String get toastSignedOut;

  /// No description provided for @sessionEndedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get sessionEndedMessage;

  /// No description provided for @supervisorTransferOverFree.
  ///
  /// In en, this message translates to:
  /// **'More is asked than is free to send: other open transfers already claim this stock, or the stock went down. Approving will be refused; reject this request or one of the others first.'**
  String get supervisorTransferOverFree;

  /// No description provided for @cashDetailCentreBalance.
  ///
  /// In en, this message translates to:
  /// **'Centre balance now'**
  String get cashDetailCentreBalance;

  /// No description provided for @collectionWeightGapError.
  ///
  /// In en, this message translates to:
  /// **'{declared} {unit} declared, {weighed} {unit} weighed: {gap} % apart. Up to {limit} % is allowed here. Correct the declared or the weighed weight.'**
  String collectionWeightGapError(
    String declared,
    String weighed,
    String unit,
    String gap,
    String limit,
  );

  /// No description provided for @collectionDetailCorrectResend.
  ///
  /// In en, this message translates to:
  /// **'Correct & Send Again'**
  String get collectionDetailCorrectResend;

  /// No description provided for @collectionResubmitUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Change something before sending it again: sent unchanged, it stays rejected.'**
  String get collectionResubmitUnchanged;

  /// No description provided for @notificationMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notificationMarkAllRead;

  /// No description provided for @endDayAlreadyClosed.
  ///
  /// In en, this message translates to:
  /// **'Today is already closed for this centre. New entries count for the next day.'**
  String get endDayAlreadyClosed;

  /// No description provided for @collectionDayClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'Today Is Closed'**
  String get collectionDayClosedTitle;

  /// No description provided for @collectionDayClosedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This collection will count for the next open day.'**
  String get collectionDayClosedSubtitle;

  /// No description provided for @collectionDetailRagpicker.
  ///
  /// In en, this message translates to:
  /// **'Ragpicker'**
  String get collectionDetailRagpicker;

  /// No description provided for @collectionDetailMrfLabour.
  ///
  /// In en, this message translates to:
  /// **'MRF Labour'**
  String get collectionDetailMrfLabour;

  /// No description provided for @collectionSubmissionSlip.
  ///
  /// In en, this message translates to:
  /// **'Slip No. {number}'**
  String collectionSubmissionSlip(String number);

  /// No description provided for @priceAskDescriptionFor.
  ///
  /// In en, this message translates to:
  /// **'{item} · today ₹{rate}/{unit}, {source}. The Collection Head decides; you get a notification.'**
  String priceAskDescriptionFor(
    String item,
    String rate,
    String unit,
    String source,
  );

  /// No description provided for @priceAskDescriptionNoPrice.
  ///
  /// In en, this message translates to:
  /// **'{item} has no price today. The Collection Head decides; you get a notification.'**
  String priceAskDescriptionNoPrice(String item);

  /// No description provided for @otpDescriptionManager.
  ///
  /// In en, this message translates to:
  /// **'We sent a security code to {manager} for approval.'**
  String otpDescriptionManager(String manager);

  /// No description provided for @otpDescriptionNoNumber.
  ///
  /// In en, this message translates to:
  /// **'We sent a security code to your Reporting Manager for approval.'**
  String get otpDescriptionNoNumber;

  /// No description provided for @locationGateRefusedMessage.
  ///
  /// In en, this message translates to:
  /// **'You did not allow location. If the phone no longer asks, open the app\'s settings and allow Location, then come back.'**
  String get locationGateRefusedMessage;

  /// No description provided for @cameraPermissionRefused.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off for EERL. Allow Camera in the app\'s settings, then try again.'**
  String get cameraPermissionRefused;

  /// No description provided for @verificationWeightGap.
  ///
  /// In en, this message translates to:
  /// **'Weight gap'**
  String get verificationWeightGap;

  /// No description provided for @verificationSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get verificationSelect;

  /// No description provided for @verificationSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get verificationSelectAll;

  /// No description provided for @verificationSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Tick the collections below, then approve or reject them together.'**
  String get verificationSelectHint;

  /// No description provided for @verificationSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String verificationSelectedCount(int count);

  /// No description provided for @verificationSelectAllLeftOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 with a weight gap or photo mark is left out: open and check it.} other{{count} with a weight gap or photo mark are left out: open and check them.}}'**
  String verificationSelectAllLeftOut(int count);

  /// No description provided for @verificationApproveCount.
  ///
  /// In en, this message translates to:
  /// **'Approve ({count})'**
  String verificationApproveCount(int count);

  /// No description provided for @verificationRejectCount.
  ///
  /// In en, this message translates to:
  /// **'Reject ({count})'**
  String verificationRejectCount(int count);

  /// No description provided for @verificationApproveManyTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Approve 1 collection?} other{Approve {count} collections?}}'**
  String verificationApproveManyTitle(int count);

  /// No description provided for @verificationApproveManyMessage.
  ///
  /// In en, this message translates to:
  /// **'Each one is approved as the agent sent it. This cannot be undone.'**
  String get verificationApproveManyMessage;

  /// No description provided for @toastCollectionsApproved.
  ///
  /// In en, this message translates to:
  /// **'Collections Approved!'**
  String get toastCollectionsApproved;

  /// No description provided for @toastCollectionsApprovedMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 collection approved.} other{{count} collections approved.}}'**
  String toastCollectionsApprovedMessage(int count);

  /// No description provided for @toastCollectionsRejected.
  ///
  /// In en, this message translates to:
  /// **'Collections Rejected!'**
  String get toastCollectionsRejected;

  /// No description provided for @toastCollectionsRejectedMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 collection rejected.} other{{count} collections rejected.}}'**
  String toastCollectionsRejectedMessage(int count);

  /// No description provided for @collectionRemoveItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this item?'**
  String get collectionRemoveItemTitle;

  /// No description provided for @collectionRemoveItemMessage.
  ///
  /// In en, this message translates to:
  /// **'The weights and photos of {name} will be removed from this collection.'**
  String collectionRemoveItemMessage(String name);

  /// No description provided for @collectionRemoveItemConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get collectionRemoveItemConfirm;

  /// No description provided for @collectionSearchMaterial.
  ///
  /// In en, this message translates to:
  /// **'Search material'**
  String get collectionSearchMaterial;

  /// No description provided for @collectionNoMaterialFound.
  ///
  /// In en, this message translates to:
  /// **'No material matches. Try another name or the other tab.'**
  String get collectionNoMaterialFound;

  /// No description provided for @collectionItemAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get collectionItemAdded;

  /// No description provided for @collectionPaymentPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get collectionPaymentPending;

  /// No description provided for @collectionItemsFilled.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} items filled'**
  String collectionItemsFilled(int done, int total);

  /// No description provided for @collectionItemsStepHint.
  ///
  /// In en, this message translates to:
  /// **'Add the weights and a photo for each item you collected. Empty items are left out.'**
  String get collectionItemsStepHint;

  /// No description provided for @collectionScaleShort.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get collectionScaleShort;

  /// No description provided for @collectionScaleDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get collectionScaleDisconnect;

  /// No description provided for @collectionOptional.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get collectionOptional;

  /// No description provided for @collectionScaleIosMessage.
  ///
  /// In en, this message translates to:
  /// **'Scales connect on Android only. On iPhone and iPad, type the weight.'**
  String get collectionScaleIosMessage;

  /// No description provided for @noRoleAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'No access on the mobile app'**
  String get noRoleAccessTitle;

  /// No description provided for @noRoleAccessMessageFor.
  ///
  /// In en, this message translates to:
  /// **'{number} has no role that can use the mobile app. Please contact your manager or the office.'**
  String noRoleAccessMessageFor(String number);

  /// No description provided for @noRoleAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'This account has no role that can use the mobile app. Please contact your manager or the office.'**
  String get noRoleAccessMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'gu', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
