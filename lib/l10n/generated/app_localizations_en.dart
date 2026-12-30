// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'EERL App';

  @override
  String get home => 'Home';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get details => 'Details';

  @override
  String get welcomeMessage => 'Welcome to EERL';

  @override
  String get welcomeSubtitle => 'Your production-ready Flutter application';

  @override
  String get exploreFeatures => 'Explore Features';

  @override
  String get localization => 'Localization';

  @override
  String get localizationDesc =>
      'Multi-language support with English and Hindi';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get darkModeDesc => 'Seamless light and dark theme switching';

  @override
  String get theming => 'Theming';

  @override
  String get themingDesc => 'Centralized color and style management';

  @override
  String get navigation => 'Navigation';

  @override
  String get navigationDesc => 'Declarative routing with GoRouter';

  @override
  String get viewDetails => 'View Details';

  @override
  String get featureDetail => 'Feature Detail';

  @override
  String get featureDetailBody =>
      'This screen demonstrates route navigation with arguments. The feature you selected is displayed below.';

  @override
  String featureName(String name) {
    return 'Feature: $name';
  }

  @override
  String get goBack => 'Go Back';

  @override
  String get profileTitle => 'My Profile';

  @override
  String get profileName => 'EERL User';

  @override
  String get profileEmail => 'user@eerl.app';

  @override
  String get profileBio => 'A Flutter developer building amazing applications.';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get accountInfo => 'Account Information';

  @override
  String get memberSince => 'Member Since';

  @override
  String get memberSinceDate => 'January 2025';

  @override
  String get appVersion => 'App Version';

  @override
  String get appVersionNumber => '1.0.0';

  @override
  String get status => 'Status';

  @override
  String get activeStatus => 'Active';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get systemTheme => 'System Default';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkThemeOption => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get hindi => 'हिन्दी';

  @override
  String get gujarati => 'ગુજરાતી';

  @override
  String get general => 'General';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsDesc => 'Receive push notifications';

  @override
  String get about => 'About';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get licenses => 'Open Source Licenses';

  @override
  String get showBottomSheet => 'Show Bottom Sheet';

  @override
  String get showDialog => 'Show Dialog';

  @override
  String get showSnackbar => 'Show Snackbar';

  @override
  String get sampleBottomSheetTitle => 'Bottom Sheet';

  @override
  String get sampleBottomSheetMessage =>
      'This is a themed bottom sheet that adapts to light and dark modes with localized text.';

  @override
  String get sampleDialogTitle => 'Confirmation';

  @override
  String get sampleDialogMessage =>
      'This dialog adapts to both light and dark themes. All text is localized.';

  @override
  String get sampleSnackbarMessage => 'This is a themed snackbar message! ✨';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get close => 'Close';

  @override
  String get ok => 'OK';

  @override
  String get error => 'Error';

  @override
  String get toastSuccessTitle => 'Success';

  @override
  String get toastInfoTitle => 'Information';

  @override
  String get pageNotFound => 'Page Not Found';

  @override
  String get pageNotFoundMessage =>
      'The page you\'re looking for doesn\'t exist.';

  @override
  String get returnHome => 'Return Home';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get selectTheme => 'Select Theme';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get loginWelcome => 'Welcome!';

  @override
  String get loginSubtitle => 'Login with your phone number';

  @override
  String get loginEmailSubtitle => 'Log in with your email';

  @override
  String get emailLabel => 'Enter your email';

  @override
  String get emailHint => 'Enter your email address';

  @override
  String get invalidEmail => 'Please enter a valid email address';

  @override
  String get useEmailInstead => 'Use email instead';

  @override
  String get usePhoneInstead => 'Use phone number instead';

  @override
  String get emailLoginUnavailable =>
      'Email login is not available yet. Please use your phone number.';

  @override
  String get mobileNumberLabel => 'Enter Your Mobile Number';

  @override
  String get mobileNumberHint => 'Enter your number';

  @override
  String get invalidMobileNumber => 'Please Enter Valid Mobile Number';

  @override
  String get continueBtn => 'Continue';

  @override
  String get otpTitle => 'Enter OTP Code';

  @override
  String otpDescription(String phone) {
    return 'We sent a security code to your Reporting Manager for approval ($phone)';
  }

  @override
  String get invalidOtp =>
      'This code is wrong or has expired. Check it, or request a new one.';

  @override
  String get otpVerified => 'OTP Verified Successfully!';

  @override
  String get didntGetOtp => 'Didn\'t get OTP?';

  @override
  String get resendOtp => 'Resend';

  @override
  String get otpResentSuccess => 'A new login code has been sent.';

  @override
  String get verifyBtn => 'Verify';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get homeInitialDataSyncing => 'Syncing data...';

  @override
  String get homeInitialDataSyncingSubtitle =>
      'Setting up the app for offline use. This only takes this long the first time';

  @override
  String get homeDateZone => 'Wed, 22 Jul · Surat Zone';

  @override
  String get zoneName => 'EERL - Surat Zone';

  @override
  String get onlineStatus => 'You’re Online';

  @override
  String pendingCollections(int count) {
    return '$count collection pending';
  }

  @override
  String get syncNow => 'Sync Now';

  @override
  String get todaysSummary => 'Today\'s Summary';

  @override
  String get hideTodaysSummary => 'Hide today\'s summary';

  @override
  String get showTodaysSummary => 'Show today\'s summary';

  @override
  String get collectedToday => 'Collected Today';

  @override
  String weightKg(int value) {
    return '$value KG';
  }

  @override
  String get verifiedEntries => 'Verified Entries';

  @override
  String get transferRequests => 'Transfer Requests';

  @override
  String get transferSearchHint => 'Search Here...';

  @override
  String get transferFilterAll => 'All';

  @override
  String get transferFilterPending => 'Pending';

  @override
  String get transferFilterDispatch => 'Dispatch';

  @override
  String get transferFilterClosed => 'Closed';

  @override
  String get transferDestination => 'To: City Processing Hub - Sector 4';

  @override
  String get transferFromCurrentLocation => '(From Current Location)';

  @override
  String get transferEmptyMessage => 'No Transfer Request Found';

  @override
  String get transferStatusPending => 'Pending';

  @override
  String get transferStatusApproved => 'Approved';

  @override
  String get transferStatusDispatch => 'Dispatch';

  @override
  String get transferStatusRejected => 'Rejected';

  @override
  String transferTotalWeight(String weight) {
    return 'Total : $weight';
  }

  @override
  String transferDateTime(String date, String time) {
    return '$date • $time';
  }

  @override
  String get transferSelectItemsTitle => 'Select Items to Transfer';

  @override
  String get transferSelectItemsSubtitle =>
      'Choose items and enter the quantity you want to transfer.';

  @override
  String get transferPlasticWaste => 'Plastic Waste';

  @override
  String get transferToyWaste => 'Toy Waste';

  @override
  String transferCapacity(String weight) {
    return 'Capacity $weight';
  }

  @override
  String transferAvailableStock(String weight) {
    return 'Stock in Hand $weight';
  }

  @override
  String get transferCardboard => 'Cardboard';

  @override
  String get transferPaperWaste => 'Paper Waste';

  @override
  String get transferEstimatedExpenseLabel => 'Estimated Expense *';

  @override
  String get transferEstimatedExpenseHint => 'Enter estimated expense';

  @override
  String get transferNoteLabel => 'Note';

  @override
  String get transferNoteHint => 'Add note (optional)';

  @override
  String get transferTotalKg => 'Total KG';

  @override
  String get transferTotalKgValue => '0.00 KG';

  @override
  String get transferContinuePlain => 'Continue';

  @override
  String transferTotalUnitLabel(String unit) {
    return 'Total $unit *';
  }

  @override
  String transferTotalUnitHint(String unit) {
    return 'Enter total $unit';
  }

  @override
  String get transferKgPrefix => 'KG  ';

  @override
  String get transferStockValidation =>
      'Cannot enter more than available stock';

  @override
  String get transferVehiclePlateLabel => 'Vehicle Number Plate *';

  @override
  String get transferVehiclePlateHint => 'Enter Vehicle Number Plate';

  @override
  String get transferVehicleTypeLabel => 'Vehicle type';

  @override
  String get transferVehicleTypeHint => 'Select vehicle type';

  @override
  String get transferVehicleCapacityLabel => 'Vehicle Capacity';

  @override
  String get transferVehicleCapacityHint => 'Enter Vehicle Capacity';

  @override
  String get transferManagerArrangeVehicle =>
      'I will let my Manager arrange the vehicle';

  @override
  String get transferVehicleTruck => 'Truck';

  @override
  String get transferVehicleMiniTruck => 'Mini Truck';

  @override
  String get transferVehiclePickupTruck => 'Pickup Truck';

  @override
  String get transferVehicleTempo => 'Tempo / Light Commercial Vehicle';

  @override
  String get transferVehicleTrailer => 'Trailer / Heavy Truck';

  @override
  String get transferVehicleOther => 'Other';

  @override
  String get transferSelectedSummary =>
      '✓  540.00 KG                                  ₹1960';

  @override
  String get transferSelectedWeight => '540.00 KG';

  @override
  String get transferSelectedPrice => '₹1960';

  @override
  String get transferContinue => 'Continue  →';

  @override
  String get transferSelectDestination => 'Select Destination';

  @override
  String get transferCurrentFacility => 'Central MRF Yard';

  @override
  String get transferDestinationQuestion =>
      'Where should this stock be transferred?';

  @override
  String get transferDestinationCityHub => 'City Processing Hub - Sector 4';

  @override
  String get transferDestinationCityAddress => 'Industrial Zone, 12 KM away';

  @override
  String get transferDestinationHighway => 'Highway Yard Warehouse';

  @override
  String get transferDestinationHighwayAddress =>
      'National Highway 8, 24 KM away';

  @override
  String get transferDestinationApex => 'Apex Recycling Hub';

  @override
  String get transferDestinationApexAddress =>
      'GIDC Industrial Estate, 35 KM away';

  @override
  String get transferDestinationSouthside => 'Southside Sorting Point';

  @override
  String get transferDestinationSouthsideAddress => 'Green Valley, 48 KM away';

  @override
  String get transferManagerApprovalNote =>
      'Note: This request will be sent to Manager for vehicle dispatch approval.';

  @override
  String get transferSubmitRequest => 'Submit Request';

  @override
  String get transferSuccessTitle => 'Your request submitted Successfully!';

  @override
  String get transferSuccessSubtitle =>
      'We will notify you once a vehicle is assigned by the Admin team.';

  @override
  String get transferBackToList => 'Back to Transfer List';

  @override
  String get walletBalance => 'Wallet Balance';

  @override
  String walletAmount(String amount) {
    return '₹$amount';
  }

  @override
  String get startCollection => 'Start Collection';

  @override
  String get recordWeightProof => 'Record weight & upload proof.';

  @override
  String get addCollection => 'Add Collection';

  @override
  String get walletLogExpense => 'Wallet & Log Expense';

  @override
  String get trackFieldSpending => 'Track field spending.';

  @override
  String get logExpense => 'Log Expense';

  @override
  String get collectionTypes => 'Collection types';

  @override
  String get collectionTypesAssignedHint =>
      'Only the types you collect at this centre';

  @override
  String get d2d => 'D2D';

  @override
  String get smcVehicle => 'SMC Vehicle';

  @override
  String get mrfStation => 'MRF Station';

  @override
  String get materialRecoveryFacility => 'Material Recovery Facility';

  @override
  String get ramp => 'Ramp';

  @override
  String get retailDealer => 'Retail Dealer';

  @override
  String get collectionDrafts => 'Collection Drafts';

  @override
  String get viewAll => 'View All';

  @override
  String get pendingSubmission => 'Pending Submission';

  @override
  String get draftStationName => 'MRF Station Aanjana';

  @override
  String get draftLocation => 'Udhna, Sardar Market, Surat';

  @override
  String get continueCollection => 'Continue Collection';

  @override
  String get dayClosure => 'Day Closure';

  @override
  String get endMyDay => 'End My Day';

  @override
  String get reviewCloseDay =>
      'Review today\'s work, sync data and close your day.';

  @override
  String get reports => 'Reports';

  @override
  String get collections => 'Collections';

  @override
  String otpExpiresIn(String time) {
    return 'Code will expire in $time';
  }

  @override
  String resendOtpCountdown(String label, int seconds) {
    return '$label (${seconds}s)';
  }

  @override
  String get plasticWasteManagement => 'PLASTIC WASTE MANAGEMENT';

  @override
  String get walletTab => 'Wallet';

  @override
  String get records => 'Records';

  @override
  String get dashboardEmptyMessage => 'No dashboard pages are available.';

  @override
  String get walletFieldExpenses => 'Wallet & Field Expenses';

  @override
  String get availableCashBalance => 'Available Cash Balance';

  @override
  String get availableCashBalanceValue => '₹50,000';

  @override
  String get todaysSpent => 'Today\'s Spent';

  @override
  String get todaysSpentValue => '₹4,500';

  @override
  String get fieldSpendingPrompt => 'Need to log field spending?';

  @override
  String get fieldSpendingDescription =>
      'Upload receipt and request approval for fuel or operational costs.';

  @override
  String get recentExpenseClaims => 'Recent Expense Claims';

  @override
  String get walletEmptyRequest => 'No Request Logged Yet';

  @override
  String get expenseSearchHint => 'Search By Receipt Number, Name, Date...';

  @override
  String get filterAll => 'All';

  @override
  String get filterToday => 'Today';

  @override
  String get filterYesterday => 'Yesterday';

  @override
  String get filterLastWeek => 'Last Week';

  @override
  String get expenseTypeExpense => 'Expense';

  @override
  String get expenseTypeCashRequest => 'Cash Request';

  @override
  String get walletRequestCash => 'Request Cash';

  @override
  String get cashRequestTitle => 'Request Cash';

  @override
  String get cashRequestedAmount => 'Requested Amount (₹)';

  @override
  String get cashAmountHint => 'Enter Amount';

  @override
  String get cashReasonPurpose => 'Reason / Purpose';

  @override
  String get cashReasonHint => 'Select Request Category';

  @override
  String get cashReasonEmergencyFuel => 'Emergency Fuel';

  @override
  String get cashReasonDailyAdvance => 'Daily Operational Advance';

  @override
  String get cashReasonBulkPurchase => 'Bulk Material / Local Purchase';

  @override
  String get cashCreditsAfterApproval => 'Credits once supervisor approves.';

  @override
  String get cashSubmitRequest => 'Submit Cash Request';

  @override
  String get cashPendingPrefix => 'This entry will be marked as ';

  @override
  String get cashPendingStatus => 'PENDING';

  @override
  String get cashPendingSuffix => ' until reviewed by a supervisor.';

  @override
  String get cashRequestSubmittedTitle => 'Request Submitted!';

  @override
  String cashRequestSubmittedMessage(String amount) {
    return 'Your cash request of ₹ $amount has been submitted successfully.';
  }

  @override
  String get cashRequestBackToWallet => 'Back to Wallet';

  @override
  String get filterPending => 'Pending';

  @override
  String get filterClosed => 'Closed';

  @override
  String get expenseFuelDiesel => 'Fuel / Diesel';

  @override
  String get expenseFuelDate => 'Today • 08:15 AM';

  @override
  String get expenseFuelAmount => '-₹350';

  @override
  String get expensePendingSupervisor => 'Pending by Supervisor';

  @override
  String get expenseScaleFee => 'Scale Fee / Weighbridge Fee';

  @override
  String get expenseScaleDate => 'Yesterday • 10:15 AM';

  @override
  String get expenseScaleAmount => '-₹720';

  @override
  String get expenseVerified => 'Verified';

  @override
  String get expenseVehicleMaintenance => 'Vehicle Maintenance';

  @override
  String get expenseVehicleDate => '20 July 2026 • 01:15 PM';

  @override
  String get expenseVehicleAmount => '-₹1500';

  @override
  String get expenseFlagged => 'Flagged';

  @override
  String get expenseRejectedSupervisor => 'Rejected by Supervisor';

  @override
  String get cashRequestEmergencyFuel => 'Emergency Fuel';

  @override
  String get cashRequestEmergencyFuelDate => '12 May 2026 • 02:30 PM';

  @override
  String get cashRequestEmergencyFuelAmount => '+₹4,000';

  @override
  String get cashRequestDailyAdvance => 'Daily Operational Advance';

  @override
  String get cashRequestCreditedDate => '08 May 2026 • 04:30 PM';

  @override
  String get cashRequestRejectedDate => '02 May 2026 • 11:30 AM';

  @override
  String get cashRequestAdvanceAmount => '+₹5,000';

  @override
  String get cashRequestCreditedWallet => 'Credited to Wallet';

  @override
  String get drawerUserName => 'Rahul Patel';

  @override
  String get drawerUserRole => 'Collection Agent';

  @override
  String get drawerSupervisorUserName => 'Bhavesh Shah';

  @override
  String get drawerSupervisorStock => 'Stock';

  @override
  String get drawerSupervisorVerification => 'Verification';

  @override
  String get drawerSupervisorExpense => 'Expense';

  @override
  String get drawerSupervisorMrfPersonList => 'MRF Person List';

  @override
  String get drawerSupervisorD2dVehicleList => 'D2D Vehicle List';

  @override
  String get d2dVehicleManagementTitle => 'D2D Vehicle Management';

  @override
  String get d2dSelectTargetCenter => 'Assign Target Agent / Center';

  @override
  String get d2dSelectCenter => 'Select Center';

  @override
  String d2dVehicleActiveCount(int count) {
    return 'Active ($count)';
  }

  @override
  String d2dVehicleDeactivatedCount(int count) {
    return 'Deactivated ($count)';
  }

  @override
  String get d2dAddVehicle => 'Add Vehicle';

  @override
  String get d2dNoVehicleAdded => 'No Vehicle Added Yet';

  @override
  String get d2dActivatedVehicleTitle => 'Vehicle Details';

  @override
  String get d2dDeactivatedVehicleTitle => 'Vehicle Details';

  @override
  String get d2dCollectionCenter => 'Collection center';

  @override
  String get d2dVehicleNumber => 'Vehicle Number';

  @override
  String get d2dAddNewVehicleTitle => 'Add New D2D Vehicle';

  @override
  String get d2dEditVehicleTitle => 'Edit Vehicle!';

  @override
  String get d2dSelectCollectionCenter => 'Select Collection center';

  @override
  String get d2dVehicleNumberHint => 'Enter Vehicle Number';

  @override
  String get d2dVehicleNumberExample => 'e.g. GJ-05-BX-1234';

  @override
  String get d2dInvalidVehicleNumberTitle => 'Invalid Vehicle Number';

  @override
  String get d2dInvalidVehicleNumberMessage =>
      'Enter the vehicle number in the format GJ-05-BX-1234.';

  @override
  String get d2dDuplicateVehicleNumberTitle => 'Vehicle Number Already Used';

  @override
  String get d2dDuplicateVehicleNumberMessage =>
      'A D2D vehicle with this number already exists.';

  @override
  String get d2dVehicleType => 'Vehicle Type';

  @override
  String get d2dSelectVehicleType => 'Select Vehicle Type';

  @override
  String get d2dDriverName => 'Driver Name';

  @override
  String get d2dDriverNameHint => 'Enter Driver Name';

  @override
  String get d2dSave => 'Save';

  @override
  String get d2dReactivateConfirmation =>
      'Are you sure you want to reactive this D2D SMC Vehicle';

  @override
  String get d2dDeactivateConfirmation =>
      'Are you sure you want to deactivated this D2D SMC Vehicle';

  @override
  String get d2dVehicleSaved => 'Vehicle Saved!';

  @override
  String get d2dVehicleSavedSubtitle => 'SMC vehicle added successfully.';

  @override
  String get d2dVehicleDeactivatedSuccess => 'Vehicle Deactivated!';

  @override
  String get d2dVehicleDeactivatedSubtitle =>
      'SMC vehicle removed from active list.';

  @override
  String get drawerSupervisorAgentStatus => 'Agent Status';

  @override
  String get agentStatusOffline => 'Offline';

  @override
  String get drawerCollection => 'Collection';

  @override
  String get drawerReceipts => 'Receipts';

  @override
  String get drawerConfigureMaterials => 'Configure Material List';

  @override
  String get drawerRagpickerDirectory => 'Ragpicker Directory';

  @override
  String get drawerTasksRequests => 'Tasks & Requests';

  @override
  String get drawerTasks => 'Tasks';

  @override
  String get drawerRequests => 'Requests';

  @override
  String get myTasks => 'My Tasks';

  @override
  String taskOpenCount(int count) {
    return 'Open ($count)';
  }

  @override
  String taskClosedCount(int count) {
    return 'Closed ($count)';
  }

  @override
  String get taskSupervisorName => 'Bhavesh Shah (Supervisor)';

  @override
  String get taskDescription =>
      'Review and verify the latest collection entry submitted by the field agent...';

  @override
  String taskPhotoAttached(int count) {
    return '$count Photo attached';
  }

  @override
  String get taskCompletedTime => 'Completed: Today, 11:30 AM';

  @override
  String taskDueTodayAt(String time) {
    return 'Due Today, $time';
  }

  @override
  String taskDueTomorrowAt(String time) {
    return 'Due Tomorrow, $time';
  }

  @override
  String taskDueAt(String dateTime) {
    return 'Due $dateTime';
  }

  @override
  String get taskCompletedLabel => 'Completed';

  @override
  String taskCompletedTodayAt(String time) {
    return 'Completed: Today, $time';
  }

  @override
  String taskCompletedAt(String dateTime) {
    return 'Completed: $dateTime';
  }

  @override
  String get taskListTime0900 => 'Today, 09:00 AM';

  @override
  String get taskListTime1000 => 'Today, 10:00 AM';

  @override
  String get taskListTime1145 => 'Today, 11:45 AM';

  @override
  String get taskListTime1210 => 'Today, 12:10 PM';

  @override
  String get taskListTime0600 => 'Today, 06:00 PM';

  @override
  String get taskPriorityHigh => 'High';

  @override
  String get taskPriorityNormal => 'Normal';

  @override
  String get taskPriorityLow => 'Low';

  @override
  String get taskEmptyMessage => 'No Tasks for now';

  @override
  String get configureMaterialsTitle => 'Materials';

  @override
  String get configureMaterialsSubtitle => 'Drag handle to reorder materials.';

  @override
  String configurePlasticCount(int count) {
    return 'Plastic ($count)';
  }

  @override
  String configureNonPlasticCount(int count) {
    return 'Non-Plastic ($count)';
  }

  @override
  String get configureSaveOrder => 'Save Order';

  @override
  String get configureNoMaterials => 'No materials found';

  @override
  String get configureSequenceSaved => 'Sequence saved successfully';

  @override
  String get configurePetBottles => 'PET Bottles';

  @override
  String get configureHdpeRigid => 'HDPE Rigid';

  @override
  String get configureMilkPouch => 'Milk Pouch / Soft Plastic';

  @override
  String get configurePpHardPlastics => 'PP Hard Plastics';

  @override
  String get configureMultiLayerPackaging => 'Multi-Layer Packaging';

  @override
  String get configurePvcPlastic => 'PVC Plastic';

  @override
  String get configureMixedGarbage => 'Mixed Garbage';

  @override
  String get configureMetals => 'Metals';

  @override
  String get configureGlass => 'Glass';

  @override
  String get configurePaperCardboard => 'Paper & Cardboard';

  @override
  String get configureOrganicWood => 'Organic & Wood';

  @override
  String get configureConcreteMasonry => 'Concrete, Brick & Masonry';

  @override
  String get configureCeramicsPorcelain => 'Ceramics & Porcelain';

  @override
  String get drawerSyncStatus => 'Sync Status';

  @override
  String get drawerHelpSupport => 'Help & Support';

  @override
  String get drawerLogout => 'Logout';

  @override
  String get drawerPoweredBy => 'Powered by Eco Vision';

  @override
  String get expenseCategoryLabel => 'Expense Category';

  @override
  String get expenseReasonLabel => 'Expense Reason';

  @override
  String get requestNewExpenseCategory => 'Request New Category';

  @override
  String get expenseCategoryRequestSavedForSync =>
      'Category request saved. It will sync automatically.';

  @override
  String get expenseCategoryRequestSaveFailed =>
      'Category request could not be saved. Please try again.';

  @override
  String get expenseCategoryName => 'Category Name';

  @override
  String get expenseCategoryNameHint => 'e.g. Tyre Replacement';

  @override
  String get expenseReasonDescription => 'Reason/Description';

  @override
  String get uiRetry => 'Retry';

  @override
  String get uiTryAgain => 'Try again';

  @override
  String get uiAppLocked => 'App is Locked';

  @override
  String get uiAppLockedHint =>
      'Authenticate with your device lock or biometrics to continue';

  @override
  String get uiUnlockApp => 'Unlock App';

  @override
  String get uiExit => 'Exit';

  @override
  String get uiAppLock => 'App Lock';

  @override
  String get uiCaptureTaskPhoto => 'Capture Task Photo';

  @override
  String get uiCaptureTaskProof => 'Capture Task Proof';

  @override
  String get uiCaptureRagpickerPhoto => 'Capture Ragpicker Photo';

  @override
  String get uiCaptureRequestPhoto => 'Capture Request Photo';

  @override
  String get uiCaptureAnswerProof => 'Capture Answer Proof';

  @override
  String get uiBluetoothScale => 'Bluetooth scale';

  @override
  String get uiNearbyBluetooth => 'Nearby Bluetooth Classic devices';

  @override
  String get uiOpenAppSettings => 'Open app settings';

  @override
  String uiExampleHint(String value) {
    return 'ex $value';
  }

  @override
  String uiDraftSummary(String quantity, String count) {
    return '$quantity • $count items';
  }

  @override
  String get uiRequestRejected => 'Transfer Rejected!';

  @override
  String uiNumberRejected(String number) {
    return '$number rejected.';
  }

  @override
  String get uiStockInHand => 'Stock in hand at the centre';

  @override
  String get uiArrangedTruck => 'Arranged truck';

  @override
  String get uiTruckArrives => 'Truck arrives';

  @override
  String get uiApprovedBy => 'Approved by';

  @override
  String get uiAgentDispatch => 'Agent dispatch';

  @override
  String get uiDriver => 'Driver';

  @override
  String get uiDriverDetail => 'Driver Detail';

  @override
  String get uiLoadedWeight => 'Loaded weight';

  @override
  String get uiBales => 'Bales / boris';

  @override
  String get uiDispatchedAt => 'Dispatched at';

  @override
  String get uiVehicleNumber => 'Vehicle number';

  @override
  String get uiLoadedAt => 'Loaded at';

  @override
  String get uiVehiclePhoto => 'Vehicle Photo';

  @override
  String get uiTransferNotSaved =>
      'Transfer request could not be saved. Please try again.';

  @override
  String get uiRejectTransfer => 'Reject transfer';

  @override
  String get uiConfirmRejection => 'Confirm Rejection';

  @override
  String get uiRemarks => 'Remarks';

  @override
  String get uiDispatched => 'Dispatched';

  @override
  String uiNumberDispatched(String number) {
    return '$number has been dispatched.';
  }

  @override
  String get uiSelectCenter => 'Select a center.';

  @override
  String get uiExpenseLoadFailed => 'Unable to load expense data.';

  @override
  String get uiNoExpenses => 'No expenses found.';

  @override
  String uiReviewNotSaved(String error) {
    return 'Collection review was not saved: $error';
  }

  @override
  String uiBin(String bin) {
    return 'Bin: $bin';
  }

  @override
  String get uiVerifyCollection => 'Verify Collection Details';

  @override
  String uiCaptureFailed(String error) {
    return 'Failed to capture photo: $error';
  }

  @override
  String get uiOpeningCamera => 'Opening camera...';

  @override
  String get uiRetake => 'Retake';

  @override
  String get uiUseSystemCamera => 'Use System Camera';

  @override
  String get printerSettingsTitle => 'Printer settings';

  @override
  String get printerSettingsHint =>
      'Set once for your printer. It is saved on this phone.';

  @override
  String get printerPaperSize => 'Paper size';

  @override
  String get printerPaper58 => '58 mm';

  @override
  String get printerPaper80 => '80 mm';

  @override
  String get printerCutMode => 'Auto cut';

  @override
  String get printerCutNone => 'No cutter';

  @override
  String get printerCutPartial => 'Partial cut';

  @override
  String get printerCutFull => 'Full cut';

  @override
  String get printerSpeed => 'Bluetooth speed';

  @override
  String get printerSpeedSafe => 'Safe';

  @override
  String get printerSpeedNormal => 'Normal';

  @override
  String get printerSpeedFast => 'Fast';

  @override
  String get printerSpeedHint =>
      'If the print is garbled, choose Safe. If it is slow, choose Fast.';

  @override
  String get printerFeedBeforeCut => 'Blank lines before the cut';

  @override
  String get printerStyle => 'Slip style';

  @override
  String get printerStyleText => 'Text';

  @override
  String get printerStylePicture => 'Picture';

  @override
  String get printerStyleTable => 'Table';

  @override
  String get printerStyleHint =>
      'Text is clear and quick. Table prints boxes in an Arial-like font, like a printed bill, and is a little slower. A slip with Gujarati or Hindi names always prints as a picture.';

  @override
  String get printerShowTitle => 'Print the name at the top';

  @override
  String get printerTitleName => 'Name at the top';

  @override
  String get printerCompact => 'Compact print';

  @override
  String get printerCompactHint =>
      'Smaller letters and tighter lines, so the slip is shorter.';

  @override
  String get printerSideMargin => 'Side margin';

  @override
  String get printerMarginNone => 'None';

  @override
  String get printerMarginSmall => 'Small';

  @override
  String get printerMarginMedium => 'Medium';

  @override
  String get printerMarginLarge => 'Large';

  @override
  String get printerSideMarginHint =>
      'If the print is cut off at the side, choose a bigger margin.';

  @override
  String get printerTopGapHint =>
      'The blank strip at the top of a slip is the paper between the print head and the cutter. Most printers leave it.';

  @override
  String get printerBoldText => 'Bold text';

  @override
  String get printerBoldTextHint =>
      'Thermal print is thin and fades; bold stays easy to read.';

  @override
  String get printerTestSwitch => 'Print 5 test strips';

  @override
  String get printerTestSwitchHint =>
      'Instead of the slip. Shows what leaves the blank space above the first line.';

  @override
  String get printerCenterPrint => 'Center the print on the slip';

  @override
  String get printerSettingsSave => 'Save';

  @override
  String get expenseSubcategoryLabel => 'Subcategory (optional)';

  @override
  String get selectExpenseSubcategory => 'Select subcategory';

  @override
  String get selectExpenseCategory => 'Select Expense Category';

  @override
  String get expenseAmountLabel => 'Expense Amount (₹)';

  @override
  String get expenseAmountHint => '₹ Enter Expense Amount';

  @override
  String expenseAmountExceedsWalletBalance(String balance) {
    return 'Amount cannot exceed the available wallet balance of ₹$balance.';
  }

  @override
  String get uploadReceiptLabel => 'Upload Receipt';

  @override
  String get capturePhoto => 'Capture Photo';

  @override
  String get receiptSupportMessage =>
      'Supported: JPG, PNG (Max 5MB). Receipt must be clearly visible for supervisor review.';

  @override
  String get expenseDescriptionLabel => 'Description';

  @override
  String get expenseDescriptionHint => 'Add Description';

  @override
  String get expenseDescriptionCounter => 'Max 150 Characters';

  @override
  String get submitExpenseClaim => 'Submit Expense Claim';

  @override
  String get expenseSubmittedTitle => 'Expense Submitted!';

  @override
  String expenseSubmittedDeduction(String amount) {
    return '₹$amount deducted from your wallet balance.';
  }

  @override
  String expenseSubmittedBalance(String balance) {
    return 'Remaining Balance: ₹$balance';
  }

  @override
  String get expenseBackToWallet => 'Back to Wallet';

  @override
  String get expensePendingPrefix => 'This entry will be marked as ';

  @override
  String get expensePendingStatus => 'PENDING';

  @override
  String get expensePendingSuffix => ' until reviewed by a supervisor.';

  @override
  String get expenseCategoryLabour => 'Labour';

  @override
  String get expenseCategoryFuel => 'Fuel / Diesel';

  @override
  String get expenseCategoryVehicle => 'Vehicle Maintenance';

  @override
  String get expenseCategoryFood => 'Food / Refreshment';

  @override
  String get expenseCategorySupplies => 'Supplies / Loading Material';

  @override
  String get expenseCategoryOther => 'Other expense types';

  @override
  String get expenseClaimReference => '#EXP-2026-089';

  @override
  String get expenseDetailCategory => 'Expense Category';

  @override
  String get expenseDetailAmount => 'Amount';

  @override
  String get expenseDetailAmountValue => '₹350';

  @override
  String get expenseRequestedBy => 'Requested By';

  @override
  String get expenseRequestedByValue => 'Rahul Patel';

  @override
  String get expenseDateTime => 'Date & Time';

  @override
  String get expenseRequestStatus => 'Request Status';

  @override
  String get expenseWaitingSupervisor => 'Waiting for Supervisor';

  @override
  String get expenseVerifiedSupervisor => 'Verified by Supervisor';

  @override
  String get expenseUploadedPhoto => 'Uploaded Photo';

  @override
  String get expenseDetailDescription =>
      'Please state the purpose of this expense and any relevant details needed for supervisor approval.';

  @override
  String get expenseRejectReasonTitle => 'Reason for Reject';

  @override
  String get expenseRejectReasonLabel => 'Reason';

  @override
  String get expenseRejectReasonValue =>
      'Invalid / Clear Bill Missing\nPolicy Violation / Personal Expense';

  @override
  String get expenseRejectRemarksLabel => 'Remarks';

  @override
  String get expenseRejectRemarksValue =>
      'This request violates company policy as a duplicate receipt was submitted. Expense rejected.';

  @override
  String get cashDetailPendingReference => '#REQ-2026-088';

  @override
  String get cashDetailApprovedReference => '#REQ-2026-087';

  @override
  String get cashDetailRejectedReference => '#REQ-2026-086';

  @override
  String get cashDetailRequestReason => 'Request Reason';

  @override
  String get cashDetailAmountValue => '₹1000';

  @override
  String get cashDetailDateTimeValue => 'Today • 08:15 AM';

  @override
  String get cashDetailWaitingApproval => 'Waiting for Supervisor Approval';

  @override
  String get cashDetailApprovedSupervisor => 'Approved by Supervisor';

  @override
  String cashDetailApprovedNote(String amount) {
    return 'Note: $amount credited to your active cash wallet balance.';
  }

  @override
  String get cashDetailRejectReason => 'Invalid / Incomplete Request';

  @override
  String get cashDetailRejectRemarks =>
      'Your existing wallet balance is sufficient for today\'s route. Please log pending expenses first.';

  @override
  String get startYourCollections => 'Start your collections';

  @override
  String get recentCollections => 'Recent Collections';

  @override
  String get collectionReceipt248 => 'RC-000248';

  @override
  String get collectionReceipt247 => 'RC-000247';

  @override
  String get collectionReceipt246 => 'RC-000246';

  @override
  String get collectionWeight245 => '245 kg';

  @override
  String get collectionWeight115 => '115 kg';

  @override
  String get collectionWeight320 => '320 kg';

  @override
  String get collectionRejectedSupervisor => 'Rejected by Supervisor';

  @override
  String get recordsCollectionsTitle => 'Collections Records';

  @override
  String get recordsCollectionsSubtitle => 'Manage all your collections';

  @override
  String get recordsHistory => 'History';

  @override
  String get recordsDrafts => 'Drafts';

  @override
  String get recordsSearchHint => 'Search Here...';

  @override
  String get recordsAll => 'All';

  @override
  String get recordsAllCollections => 'All Collections';

  @override
  String get recordsFilterByDate => 'Filter By Date';

  @override
  String get recordsFilterTitle => 'Filter';

  @override
  String get recordsSelectTypes => 'Select Types';

  @override
  String get recordsApplyFilter => 'Apply Filter';

  @override
  String get recordsFilterToday => 'Today';

  @override
  String get recordsFilterYesterday => 'Yesterday';

  @override
  String get recordsFilterLastSevenDays => 'Last 7 days';

  @override
  String get recordsTodayCollections => 'Today\'s Collections';

  @override
  String get recordsYesterdayCollections => 'Yesterday’s Collections';

  @override
  String get recordsOctoberCollections => '22 October Collections';

  @override
  String recordsDatedCollections(String date) {
    return '$date Collections';
  }

  @override
  String get recordsCollectionDrafts => 'Collection Drafts';

  @override
  String get recordsTodayTime => 'Today • 08:15 AM';

  @override
  String get recordsOctober22Time => '22 October • 11:15 AM';

  @override
  String get recordsOctober21Time => '21 October • 03:15 PM';

  @override
  String get recordsFiveItemsSelected => '5 Items Selected';

  @override
  String get recordsDiscard => 'Discard';

  @override
  String get recordsContinue => 'Continue';

  @override
  String get recordsAreYouSure => 'Are you sure?';

  @override
  String get recordsDiscardConfirmation =>
      'Are you sure you want to discard this collection draft';

  @override
  String get recordsCancel => 'Cancel';

  @override
  String get recordsNoDrafts => 'No drafts for now';

  @override
  String get recordsNoCollectionHistory => 'No Collection History for now';

  @override
  String get profileUserProfile => 'User Profile';

  @override
  String get profileSubtitle => 'Account details & info';

  @override
  String get profileAccountInformation => 'Account Information';

  @override
  String get profileAssignedFacility => 'Assigned Facility';

  @override
  String get profileFacilityValue => 'EERL – Surat South';

  @override
  String get profileSupervisorFacilityValue => '4 - facilities assigned';

  @override
  String get profileSupervisorSessionExpiryValue => 'Expires in 6h 24m';

  @override
  String get profileAssignedCentersTitle => 'Assigned Centers';

  @override
  String get profileCenterSouth => 'EERL – Surat South';

  @override
  String get profileCenterNorth => 'EERL – Surat North';

  @override
  String get profileCenterWest => 'EERL – Surat West';

  @override
  String get profileCenterEast => 'EERL – Surat East';

  @override
  String get profileMobileNumber => 'Mobile Number';

  @override
  String get profileMobileValue => '+91 98765 43210';

  @override
  String get profileRole => 'Role';

  @override
  String get profileSessionExpires => 'Session Expires';

  @override
  String get profileSessionExpiryValue => '29 July';

  @override
  String get profileActions => 'Actions';

  @override
  String get profileSyncData => 'Sync Data';

  @override
  String get profileSyncSubtitle => 'Sync your offline data';

  @override
  String get profileExportOutbox => 'Export Outbox';

  @override
  String get profileExportOutboxSubtitle =>
      'Export only pending outbox table rows as a TXT file';

  @override
  String get profileExportOutboxFailed =>
      'Outbox data could not be exported. Please try again.';

  @override
  String get profileAccount => 'Account';

  @override
  String get profileLogoutSubtitle => 'Sign out from your account';

  @override
  String get profileDeleteAccount => 'Delete Account';

  @override
  String get profileDeleteAccountSubtitle => 'Permanently delete your account';

  @override
  String get profileLanguageEnglishShort => 'ENG';

  @override
  String get profileLanguageGujaratiShort => 'GUJ';

  @override
  String get profileLanguageHindiShort => 'HIN';

  @override
  String get collectionDetailPending => 'Pending Supervisor Verification';

  @override
  String get collectionDetailApproved => 'Verified & Approved';

  @override
  String get collectionApprovalSuccess => 'Collection approved successfully.';

  @override
  String get collectionDetailReasonForReject => 'Reason for Reject';

  @override
  String get collectionDetailReasonLabel => 'Reason';

  @override
  String get collectionDetailReasonValue => 'No Vehicle Available';

  @override
  String get collectionDetailRemarksLabel => 'Remarks';

  @override
  String get collectionDetailRemarksValue =>
      'All yard trucks are currently out. Try after 2PM.';

  @override
  String get collectionDetailId => 'Collection ID:';

  @override
  String get collectionDetailSlipNumber => 'Slip number';

  @override
  String get collectionDetailDocumentNumber => 'Document number';

  @override
  String get collectionDetailDocumentPending => 'Given after sync';

  @override
  String get collectionDetailDateTime => 'Date & Time';

  @override
  String get collectionDetailDateValue => '24 Oct 2026, 03:45 PM';

  @override
  String get collectionDetailType => 'Collection type';

  @override
  String get collectionDetailAgent => 'Collection Agent';

  @override
  String get collectionDetailReceivedItems => 'Received Items';

  @override
  String get collectionDetailPetBottles => 'PET Bottles';

  @override
  String get collectionDetailHdpeRigid => 'HDPE Rigid';

  @override
  String get collectionDetailPpHardPlastics => 'PP Hard Plastics';

  @override
  String get collectionDetailCollectionWeight => 'Collection Weight *';

  @override
  String get collectionDetailVerifiedWeight => 'Verified Weight';

  @override
  String get collectionDetailRate => 'Rate:';

  @override
  String get collectionDetailMaterialTotal => 'Total:';

  @override
  String get collectionDetailRampPersonPhoto => 'Ramp Person Photo';

  @override
  String get collectionDetailTotalCollectionWeight => 'Total Collection Weight';

  @override
  String get collectionDetailTotalVerifiedWeight => 'Total Verified Weight';

  @override
  String get collectionDetailWeightComparison => 'Weight Comparison';

  @override
  String get collectionDetailComparisonHint =>
      '(0.00 KG Difference if exact match)';

  @override
  String get collectionDetailTotalPrice => 'Total Price';

  @override
  String get collectionDetailPreviewSlip => 'Preview Slip';

  @override
  String get syncOfflineDataTitle => 'Sync Offline Data';

  @override
  String get syncPendingCollections => '3 collection Pending';

  @override
  String syncPendingItems(int count) {
    return '$count item(s) pending sync';
  }

  @override
  String get syncInternetRequired =>
      'No internet connection. Pending data was not changed.';

  @override
  String get syncAlreadySyncedTitle => 'Data Already Synced';

  @override
  String get syncCheckingTitle => 'Checking for New Data';

  @override
  String get syncDownloadFailedTitle => 'Could Not Get the Latest Data';

  @override
  String get syncDownloadFailedMessage =>
      'Something went wrong while getting the latest data. Try again in a little while.';

  @override
  String get accountSetupTitle => 'You cannot use the app right now';

  @override
  String get syncSuccessfulTitle => 'Data Synced Successfully';

  @override
  String get syncBack => 'Back';

  @override
  String get logoutConfirmationTitle => 'Are you sure you want to log out?';

  @override
  String get logoutConfirmationMessage =>
      'Any pending offline data will be synced before logout.';

  @override
  String get logoutUnsyncedTripsPending => '3 Unsynced Trips Pending';

  @override
  String get logoutSyncRequired =>
      'Pending data could not be synced. Please try again before logging out.';

  @override
  String get logoutNo => 'No';

  @override
  String get logoutYes => 'Yes';

  @override
  String get helpCallSupport => 'Call Support';

  @override
  String get helpCallSupportSubtitle => 'Available 24/7 for field issues';

  @override
  String get helpInstantHelp => 'Instant Help';

  @override
  String get helpInstantHelpSubtitle => 'Chat with a support agent';

  @override
  String get helpFrequentlyAskedQuestions => 'Frequently Asked Questions';

  @override
  String get helpPrinterQuestion => 'Printer is not printing receipts?';

  @override
  String get helpPrinterAnswer =>
      '1. Turn Bluetooth OFF and ON.\n2. Restart thermal printer.\n3. Go to App Settings > Printer and run \'Test Print\'.';

  @override
  String get helpAddExpenseQuestion => 'How to Add Expense?';

  @override
  String get helpAddExpenseAnswer =>
      '1. Open Wallet & Log Expense.\n2. Tap Log Expense.\n3. Enter the details and add a receipt.';

  @override
  String get helpTransferQuestion => 'How to Transfer Requests';

  @override
  String get helpTransferAnswer =>
      'Open Transfer Requests from the menu and follow the on-screen instructions.';

  @override
  String get helpSyncQuestion => 'How to do Sync Backup?';

  @override
  String get helpSyncAnswer =>
      'Open Sync Status from the menu and tap Sync Now.';

  @override
  String get helpBluetoothQuestion =>
      'What should I do if my Bluetooth printer won\'t connect?';

  @override
  String get helpBluetoothAnswer =>
      'Make sure Bluetooth is enabled, restart the printer, then reconnect it from App Settings > Printer.';

  @override
  String get collectionItemsReceived => 'Items Received';

  @override
  String get collectionItemsReceivedSubtitle =>
      'Select the items received from this Collection types and enter the quantity.';

  @override
  String get collectionSelectWasteItemsTitle => 'Select Waste Items';

  @override
  String get collectionSelectWasteItemsSubtitle =>
      'Choose materials collected from the location to proceed.';

  @override
  String get collectionTypeLabel => 'Collection types';

  @override
  String get collectionSelectType => 'Select Collection type';

  @override
  String get collectionAddItemLabel => 'Add Item';

  @override
  String get collectionSelectWasteItem => 'Select Waste Item';

  @override
  String collectionItemsSelected(int count) {
    return '$count Items Selected';
  }

  @override
  String get collectionVehicleNumber => 'Vehicle Number Plate';

  @override
  String get collectionD2dVehicleNumber => 'Vehicle Number';

  @override
  String get collectionGivenBy => 'Given By';

  @override
  String get collectionDriverNameHint => 'Enter Driver Name';

  @override
  String get collectionCaptureVehiclePhoto => 'Capture Vehicle Photo';

  @override
  String get collectionVehiclePhotoHint =>
      'Upload a photo to record and verify details.';

  @override
  String get collectionNoVehicleFound => 'No Vehicle Found';

  @override
  String get collectionContactSupervisorUpdateFleet =>
      'Contact Supervisor to update fleet list.';

  @override
  String get collectionContactSupervisor => 'Contact Supervisor';

  @override
  String get collectionContactSupervisorIfNotFound =>
      'Contact Supervisor If not Found';

  @override
  String get collectionMrfAgentName => 'MRF Agent Name';

  @override
  String get collectionMrfShort => 'MRF';

  @override
  String get collectionMrfDetails => 'MRF Details';

  @override
  String get collectionFullName => 'Full Name';

  @override
  String get collectionMobileNumber => 'Mobile Number';

  @override
  String get collectionTeamVerifiedBy => 'Team details verified by ';

  @override
  String get collectionSupervisor => 'Supervisor';

  @override
  String get collectionMrfLabor => 'MRF labor';

  @override
  String get collectionLaborOne => 'Labor 1';

  @override
  String get collectionPersonName => 'Select Person Name';

  @override
  String get collectionRagpickerPerson => 'Ragpicker Person';

  @override
  String get collectionPlasticCount => 'Plastic (12)';

  @override
  String get collectionNonPlasticCount => 'Non-Plastic (10)';

  @override
  String get collectionMilkPouch => 'Milk Pouch / Soft Plastic';

  @override
  String get collectionMultiLayer => 'Multi-Layer Packaging';

  @override
  String get collectionMixedGarbage => 'Mixed Garbage';

  @override
  String get collectionCaptureInstruction =>
      'Capture all collection photos for review (JPG/PNG, under 5MB).';

  @override
  String get collectionCaptureInstructionShort =>
      'Capture all collection photos for review';

  @override
  String get collectionUnitKg => 'KG';

  @override
  String get collectionUnitPcs => 'PCS';

  @override
  String collectionRatePerUnit(String unit) {
    return 'Rate/$unit';
  }

  @override
  String get collectionPaymentCash => 'Cash';

  @override
  String get collectionPaymentUpi => 'UPI';

  @override
  String get collectionPaymentType => 'Payment Type';

  @override
  String get collectionCollected => 'Collected';

  @override
  String get collectionWeight => 'Collection Weight';

  @override
  String get collectionVerifiedWeight => 'Verified Weight';

  @override
  String get collectionPieces => 'Collection Pieces';

  @override
  String get collectionVerifiedPieces => 'Verified Pieces';

  @override
  String get collectionCapturePhoto => 'Capture Photo';

  @override
  String get collectionRampPersonPhoto => 'Upload Ramp Person Photo';

  @override
  String get collectionRampHandoverPhoto => 'Handover Photo';

  @override
  String get collectionRampHandoverPhotoHint =>
      'Capture a photo as proof of handover.';

  @override
  String get collectionTotalWeight => 'Total Collection Weight';

  @override
  String get collectionWeightDifference => 'Weight Comparison';

  @override
  String get collectionTotalPrice => 'Total Price';

  @override
  String get collectionSaveDraft => 'Save as Draft';

  @override
  String get collectionSubmit => 'Submit';

  @override
  String get collectionSubmitted => 'Collection Submitted';

  @override
  String get collectionSuccessfully => 'Successfully!';

  @override
  String get collectionPreviewSlip => 'Preview Slip';

  @override
  String get collectionAddNew => 'Add New Collection';

  @override
  String get collectionCollectedItems => 'Collected Items';

  @override
  String get collectionThankYou => 'Thank You';

  @override
  String get collectionShareSlip => 'Share Slip';

  @override
  String get collectionPrintSlip => 'Print Slip';

  @override
  String get collectionBackToHome => 'Back to Home';

  @override
  String get collectionSelectVehicle => 'Select Vehicle Number Plate';

  @override
  String get collectionSelectPerson => 'Select Person Name';

  @override
  String get collectionSelectMrfAgent => 'Select MRF Agent Name';

  @override
  String get collectionChoosePhotoSource => 'Choose Photo Source';

  @override
  String get collectionCamera => 'Camera';

  @override
  String get collectionGallery => 'Gallery';

  @override
  String get collectionRampPhotoHint =>
      'Upload a photo to record and verify person details.';

  @override
  String get collectionReceiptId => 'Receipt ID:';

  @override
  String get collectionReceiptCenter => 'collection center:';

  @override
  String get collectionReceiptSupervisor => 'MRF Supervisor:';

  @override
  String get collectionReceiptLabor => 'Labor:';

  @override
  String get collectionReceiptHdpePieces => '80 PCS × ₹8.50/Piece';

  @override
  String get collectionReceiptKgBlock => 'KG Block';

  @override
  String get collectionReceiptPcsBlock => 'PCS Block';

  @override
  String get collectionReceiptCollectedTotal => 'Total Collected';

  @override
  String get collectionReceiptVerifiedTotal => 'Total Verified';

  @override
  String get collectionReceiptDifference => 'Difference';

  @override
  String get collectionReceiptDate => 'Date:';

  @override
  String get collectionReceiptTime => 'Time:';

  @override
  String get collectionReceiptTotal => 'TOTAL';

  @override
  String get collectionReceiptAgent => 'Collection Agent';

  @override
  String get collectionSystemGeneratedSlip => 'System Generated Slip';

  @override
  String get collectionPrinterHint =>
      'Print using a Bluetooth, Wi-Fi or USB ESC/POS thermal printer.';

  @override
  String get collectionPrinterReady => 'Last printer';

  @override
  String get collectionPrinterConnected => 'Thermal printer configured.';

  @override
  String get collectionPrinterDisconnected =>
      'Tap Print Slip and choose Bluetooth, Wi-Fi or USB.';

  @override
  String get collectionChoosePrinter => 'Choose printer connection';

  @override
  String get collectionChoosePrinterHint =>
      'Select how this phone connects to the thermal printer.';

  @override
  String get collectionBluetoothPrinter => 'Bluetooth printer';

  @override
  String get collectionBluetoothPrinterHint =>
      'Connect to a printer paired in phone settings.';

  @override
  String get collectionWifiPrinter => 'Wi-Fi printer';

  @override
  String get collectionWifiPrinterHint =>
      'Print to an ESC/POS printer on the same Wi-Fi network.';

  @override
  String get collectionUsbPrinter => 'USB printer';

  @override
  String get collectionUsbPrinterHint =>
      'Connect a USB printer using an OTG cable.';

  @override
  String get collectionSelectWifiPrinter => 'Select Wi-Fi printer';

  @override
  String get collectionWifiDiscoveryHint =>
      'Printers found on the current Wi-Fi network are shown below.';

  @override
  String get collectionNoWifiPrinterTitle => 'Wi-Fi printer not found';

  @override
  String get collectionNoWifiPrinter =>
      'Connect the phone and printer to the same Wi-Fi network, switch the printer on and try again.';

  @override
  String get collectionSelectUsbPrinter => 'Select USB printer';

  @override
  String get collectionUsbPermissionHint =>
      'Choose the attached printer and allow USB access when asked.';

  @override
  String get collectionNoUsbPrinterTitle => 'USB printer not found';

  @override
  String get collectionNoUsbPrinter =>
      'Connect the printer with a USB OTG cable, switch it on and try again.';

  @override
  String get collectionBluetoothPermissionTitle =>
      'Bluetooth permission needed';

  @override
  String get collectionSelectBluetoothPrinter => 'Select Bluetooth printer';

  @override
  String get collectionPairedPrintersHint =>
      'Select a nearby Bluetooth/BLE thermal printer.';

  @override
  String get collectionBluetoothPermissionRequired =>
      'Bluetooth permission is required to print the slip.';

  @override
  String get collectionBluetoothDisabled => 'Turn on Bluetooth and try again.';

  @override
  String get collectionBluetoothDisabledTitle => 'Bluetooth is turned off';

  @override
  String get collectionNoPairedPrinters =>
      'No nearby Bluetooth/BLE thermal printer was found. Switch the printer on and try again.';

  @override
  String get collectionNoPairedPrintersTitle => 'Bluetooth printer not found';

  @override
  String get collectionPrinterConnectionFailed =>
      'Could not connect to the selected Bluetooth printer.';

  @override
  String get collectionPrinterConnectionFailedTitle =>
      'Printer connection failed';

  @override
  String get collectionPrinterPrintFailed =>
      'The printer did not accept the slip. Check its Bluetooth, Wi-Fi or USB connection and try again.';

  @override
  String get collectionPrinterPrintFailedTitle => 'Slip printing failed';

  @override
  String get collectionPrinterPrintSuccessTitle => 'Slip sent to printer';

  @override
  String get collectionPrinterPrintSuccess =>
      'The complete slip was sent successfully. Printing may take a few seconds.';

  @override
  String get collectionReceiptDateTime => 'Date & Time';

  @override
  String get collectionReceiptBreakdown => 'Collected Items Breakdown';

  @override
  String collectionItemsCount(int count) {
    return '$count Items';
  }

  @override
  String get collectionReceiptAggregateSummary => 'Aggregate Summary';

  @override
  String get collectionReceiptAggregateHint => 'Weight & Count Summary';

  @override
  String get collectionReceiptLaborInvolved => 'Labor Involved';

  @override
  String get collectionReceiptWeight => 'Weight';

  @override
  String get collectionReceiptPieces => 'Pieces';

  @override
  String get collectionReceiptPaymentBy => 'Payment By';

  @override
  String get collectionReceiptTotalSettlement => 'Total Settlement';

  @override
  String get collectionReceiptCollectedAgent => 'Collected Agent';

  @override
  String get collectionSlipActionError =>
      'Could not prepare the slip. Please try again.';

  @override
  String get collectionSlipActionErrorTitle => 'Slip action failed';

  @override
  String get collectionPetReceiptDetail => '120 KG × ₹12.00/KG';

  @override
  String get collectionHdpeReceiptDetail => '85.5 KG × ₹8.50/KG';

  @override
  String get collectionPpReceiptDetail => '12 KG × ₹45.00/KG';

  @override
  String get taskResolveTitle => 'Resolve Task';

  @override
  String get taskOverviewTitle => 'Verify Collection Details';

  @override
  String get taskOverviewDescription =>
      'Review and verify the latest collection entry submitted by the field agent. Cross-check the reported collection weight against the verified weight.';

  @override
  String get taskAttachmentTitle => 'Attachment from Supervisor';

  @override
  String get taskCompletionProof => 'Task Completion Proof *';

  @override
  String get taskProofSupported => 'Supported: JPG, PNG (Max 5MB).';

  @override
  String get taskDescriptionLabel => 'Description *';

  @override
  String get taskDescriptionHint => 'Add Description';

  @override
  String get taskDescriptionMinimum => 'Max 150 Characters';

  @override
  String get taskFilledDescription =>
      'Weight scale calibrated using 10kg standard test weight. Zero-error verified.';

  @override
  String get taskMarkCompleted => 'Mark as Completed';

  @override
  String get taskDetailsTitle => 'Task Details';

  @override
  String get taskCompletedTitle => 'Task Completed!';

  @override
  String get taskCompletedMessage =>
      'The task assigned by supervisor has been completed.';

  @override
  String get taskBackToList => 'Back to List';

  @override
  String get taskSupervisorDetails => 'Supervisor Details';

  @override
  String get taskCompletionProofPlain => 'Task Completion Proof';

  @override
  String get taskDescriptionPlain => 'Description';

  @override
  String get notificationTitle => 'Notifications';

  @override
  String notificationForRole(String roleName) {
    return 'For your $roleName role';
  }

  @override
  String get notificationSwitchRoleTitle => 'Switch role?';

  @override
  String notificationSwitchRoleMessage(String roleName) {
    return 'This notification is for your $roleName role. Switch roles to open it?';
  }

  @override
  String get notificationToday => 'Today';

  @override
  String get notificationEarlier => 'Earlier,';

  @override
  String get notificationEmptyTitle => 'All Caught Up!';

  @override
  String get notificationEmptyMessage =>
      'You\'re all caught up! Check back later for updates, task status, and system alerts.';

  @override
  String get notificationOfflineTitle => 'Offline Mode';

  @override
  String get notificationOfflineMessage =>
      'No internet connection. Data will sync automatically when Connection Restored.';

  @override
  String get notificationTransferRejectedTitle => 'Transfer Reject';

  @override
  String get notificationTransferRejectedMessage =>
      'Your Transfer entry requires your attention.';

  @override
  String get notificationReceiptTitle => 'Receipt Print';

  @override
  String get notificationReceiptMessage =>
      'The receipt printing process completed successfully.';

  @override
  String get notificationCollectionTitle => 'Collection Submitted';

  @override
  String get notificationCollectionMessage =>
      'Your collection entry has been verified by the Collection Supervisor.';

  @override
  String get notificationExpenseTitle => 'Expense added';

  @override
  String get notificationExpenseMessage =>
      'Your expense bill has been rejected by supervisor';

  @override
  String get notificationSyncTitle => 'Sync Complete';

  @override
  String get notificationSyncMessage =>
      'All pending data has been synced successfully.';

  @override
  String get notificationJustNow => 'Just now';

  @override
  String get notificationTenMinutes => '10 Mins ago';

  @override
  String get notificationFiveHours => '5 Hours ago';

  @override
  String get notificationSevenHours => '7 Hours ago';

  @override
  String get notificationYesterday => 'Yesterday, 11:30 AM';

  @override
  String get notificationPreviousDate => '24 Oct, 08:00 AM';

  @override
  String get homePendingTask => 'View Pending Tasks';

  @override
  String get homePendingTaskSubtitle => 'View tasks assigned to you.';

  @override
  String get homeSuratEastZone => 'EERL - Surat East Zone';

  @override
  String get homeSuratNorthZone => 'EERL - Surat North Zone';

  @override
  String get homeSuratSouthZone => 'EERL - Surat South Zone';

  @override
  String get roleSwitchTitle => 'EERL Role Switch';

  @override
  String get roleSwitchSubtitle => 'Select to anchor provided role';

  @override
  String get roleSwitchAction => 'Switch Role';

  @override
  String get roleSelectTitle => 'Select Role';

  @override
  String get roleCollectionSupervisor => 'Collection Supervisor';

  @override
  String get supervisorLastSynced => 'Last synced 2 min ago';

  @override
  String get supervisorActiveAgents => 'Active Agents';

  @override
  String get supervisorTransportsDone => 'Transports Done';

  @override
  String get supervisorTotalStocks => 'Total Stocks';

  @override
  String get supervisorPendingExpenses => 'Pending Expenses';

  @override
  String get supervisorAssignedTasks => 'Assigned Tasks';

  @override
  String get supervisorPending => 'Pending';

  @override
  String get supervisorCompleted => 'Completed';

  @override
  String get supervisorAssignNewTask => 'Assign New Task';

  @override
  String get supervisorAgentsStatus => 'Agents Status';

  @override
  String get supervisorAgentsStatusSubtitle =>
      'Check Stock and inventory status';

  @override
  String get supervisorViewStatus => 'View Status';

  @override
  String get supervisorCheckStock => 'Check Stock';

  @override
  String get supervisorCheckStockSubtitle =>
      'Track live stock across facilities';

  @override
  String get supervisorViewStock => 'View Stock';

  @override
  String get supervisorApprovalsClaims => 'Approvals & Claims';

  @override
  String get supervisorApprovalsSubtitle =>
      'Review and approve agent requests claims';

  @override
  String get supervisorManageApprovals => 'Manage Approvals';

  @override
  String get supervisorTasksNav => 'Tasks';

  @override
  String get supervisorStockNav => 'Stock';

  @override
  String get viewTask => 'View Task';

  @override
  String get endDayOpeningBalance => 'Opening Balance';

  @override
  String get endDayOpeningBalanceValue => '₹ 5,000.00';

  @override
  String get endDayExpensesLogged => 'Total Expenses Logged';

  @override
  String get endDayExpensesValue => '₹ 720.00';

  @override
  String get endDayTotalPurchase =>
      'Total Purchase (Money given at collection)';

  @override
  String get endDayPurchaseValue => '₹ 6000.00';

  @override
  String get endDayClosingBalance => 'Closing Balance';

  @override
  String get endDayClosingBalanceValue => '₹ 11,720.00';

  @override
  String get endDayBalanceHint =>
      'Calculated from recorded transactions.\nCollections waiting for verification are included.';

  @override
  String get endDayActivitySummary => 'Today’s Activity Summary';

  @override
  String get endDayCompletedCollections => 'Completed Collections';

  @override
  String get endDayPendingCollections => 'Open Drafts at This Centre';

  @override
  String get endDayWasteCollected => 'Total Waste Collected';

  @override
  String get endDayWasteValue => '876 KG';

  @override
  String get endDayVerificationPending => 'Verification Pending';

  @override
  String get endDayOfflineSync => 'Offline Pending Sync';

  @override
  String get endDayPendingStatus => 'Pending';

  @override
  String get supervisorEndDayOfflineAgents => 'Offline Agents';

  @override
  String get supervisorEndDayPendingVerification => 'Pending Verification';

  @override
  String get supervisorEndDayApprovedCollections => 'Approved Collections';

  @override
  String get supervisorEndDayRejectedCollections => 'Rejected Collections';

  @override
  String get supervisorEndDayActiveAgentsValue => '03';

  @override
  String get supervisorEndDayOfflineAgentsValue => '01';

  @override
  String get supervisorEndDayPendingVerificationValue => '03';

  @override
  String get supervisorEndDayApprovedCollectionsValue => '20';

  @override
  String get supervisorEndDayRejectedCollectionsValue => '01';

  @override
  String get supervisorEndDayShareTitle => 'Submit & Share to Whatsapp';

  @override
  String get supervisorEndDayShareMessage =>
      'This will lock the day for editing and pre-fill a WhatsApp message to your group.';

  @override
  String get supervisorEndDayShare => 'Share';

  @override
  String get endDayCompletedValue => '07';

  @override
  String get endDayPendingValue => '01';

  @override
  String get endDayExpensesCount => '02';

  @override
  String get endDayWarning =>
      'After you close the day, new entries count\nfor the next day.';

  @override
  String get endDayConfirmTitle => 'End Your Day?';

  @override
  String get endDayConfirmMessage =>
      'After closing, new entries count for the next day. Make sure all collections and expenses are logged before closing.';

  @override
  String get endDayConfirmYes => 'Yes, End My Day';

  @override
  String get endDayConfirmNo => 'Go Back';

  @override
  String get endDaySuccessTitle => 'Day Closed!';

  @override
  String get endDaySuccessMessage =>
      'Your day has been closed successfully. All data has been synced.';

  @override
  String get endDayLoadError => 'Unable to load day-close data.';

  @override
  String get endDayRetry => 'Retry';

  @override
  String endDayCloseAfterTime(String time) {
    return 'Day closing is available after $time.';
  }

  @override
  String get endDayCloseBlocked => 'The day cannot be closed yet.';

  @override
  String get endDayCloseFailed =>
      'The day could not be closed. Please try again.';

  @override
  String get endDayInternetTitle => 'No Internet Connection';

  @override
  String get endDayInternetMessage =>
      'Connect to the internet to load and close your day.';

  @override
  String get endDayInternetOk => 'OK';

  @override
  String get requestTitle => 'Requests';

  @override
  String requestOpenCount(int count) {
    return 'Open ($count)';
  }

  @override
  String requestClosedCount(int count) {
    return 'Closed ($count)';
  }

  @override
  String get requestSearchHint => 'Search Here...';

  @override
  String get requestSupervisorName => 'Bhavesh Shah (Supervisor)';

  @override
  String get requestOpenDescriptionOne =>
      'Ramp B weighing scale is showing zero error and flickering constantly during calibration...';

  @override
  String get requestOpenDescriptionTwo =>
      'Calibrate bin weighing scale at main Surat collection center.';

  @override
  String get requestOpenDescriptionThree =>
      'Review and verify the latest collection entry submitted by the agent.';

  @override
  String get requestClosedDescriptionOne => 'Technician sent, scale repaired.';

  @override
  String get requestClosedDescriptionTwo =>
      'Review and verify the latest collection entry submitted by the agent.';

  @override
  String get requestAwaitingResponse => 'Awaiting Response';

  @override
  String get requestClosedBySupervisor => 'Closed by Supervisor';

  @override
  String requestTodayTime(String time) {
    return 'Today, $time';
  }

  @override
  String get requestEmptyMessage => 'No Requests for now';

  @override
  String get requestRaiseButton => 'Raise Request';

  @override
  String get requestRaiseTitle => 'Raise Request';

  @override
  String get noSupervisorSet => 'No supervisor set: ask your admin to set one.';

  @override
  String get requestToSupervisor => 'TO : Bhavesh Shah (Supervisor)';

  @override
  String get requestPriorityLevel => 'Priority Level *';

  @override
  String get requestPriorityLow => 'Low';

  @override
  String get requestPriorityNormal => 'Normal';

  @override
  String get requestPriorityHigh => 'High';

  @override
  String get requestFollowupDateTime => 'Next Follow-up Date & Time *';

  @override
  String get requestFollowupFutureError =>
      'Choose a follow-up date and time in the future.';

  @override
  String requestFollowupBy(String dateTime) {
    return 'Follow up by $dateTime';
  }

  @override
  String get requestOverdue => 'Overdue';

  @override
  String get requestSubmitFailed =>
      'Request could not be saved. Please try again.';

  @override
  String get requestSelectDateTime => 'Select Date & Time';

  @override
  String get requestFilledFollowupDate => '16 Aug 2026, 05:00 PM';

  @override
  String get requestAddPhoto => 'Add Photo *';

  @override
  String get requestCapturePhoto => 'Capture Photo';

  @override
  String get requestPhotoSupport => 'Supported: JPG, PNG (Max 5MB).';

  @override
  String get requestDescriptionLabel => 'Description *';

  @override
  String get requestDescriptionHint => 'Add Description';

  @override
  String get requestDescriptionCounter => 'Max 150 Characters';

  @override
  String get requestSubmitButton => 'Submit Request';

  @override
  String get requestFilledDescription =>
      'Weight scale calibrated using 10kg standard test weight. Zero-error verified.';

  @override
  String get requestSentTitle => 'Request Sent!';

  @override
  String get requestSentMessage =>
      'Your request has been forwarded to your supervisor.';

  @override
  String get requestBackToList => 'Back to List';

  @override
  String get requestDetailsTitle => 'Request Details';

  @override
  String get requestCompletedDetailsTitle => 'Task Detail';

  @override
  String get requestAssignTo => 'Assign To';

  @override
  String get requestVerifyCollectionDetails => 'Verify Collection Details';

  @override
  String get requestAttachmentByYou => 'Attachment By you';

  @override
  String get requestResolveDetails => 'Resolve Request Details';

  @override
  String get requestCompletionProof => 'Task Completion Proof';

  @override
  String get requestCollectionAgentDetails => 'Collection agent Details';

  @override
  String get requestAttachmentFromSupervisor => 'Attachment from Supervisor';

  @override
  String get requestDescriptionPlain => 'Description';

  @override
  String get requestAgentName => 'Rahul Patel';

  @override
  String get requestCompletedStatus => 'Completed: Today, 11:30 AM';

  @override
  String get requestCompletedLabel => 'Completed';

  @override
  String requestCompletedValue(String dateTime) {
    return 'Completed: $dateTime';
  }

  @override
  String get requestDetailDescription =>
      'Review and verify the latest collection entry submitted by the field agent. Cross-check the reported collection weight against the verified weight, inspect all uploaded item photos (before and after verification), and ensure customer details and material categories match the system records before final approval.';

  @override
  String get transferDetailTitle => 'Transfer Request Details';

  @override
  String get transferDetailRequestId => '#TRF-2026-089';

  @override
  String get transferRejectReasonTitle => 'Reason for Reject';

  @override
  String get transferRejectReason => 'Reason : No Vehicle Available';

  @override
  String get transferRejectRemarks =>
      'Remarks : All yard trucks are currently out. Try after 2 PM.';

  @override
  String get transferRequestInformation => 'Request Information';

  @override
  String get transferDetailVehicle => 'Vehicle';

  @override
  String get transferVehicleInformation => 'Vehicle Information';

  @override
  String get supervisorTransferDispatchStatus => 'Dispatch';

  @override
  String transferEstimateHours(int count) {
    return '$count Hours';
  }

  @override
  String get transferDetailVehicleNumber => 'GJ-05-AB-1234';

  @override
  String get transferDetailVehicleUnavailable =>
      'Vehicle Not Available (Agent)';

  @override
  String get transferDetailVehicleCapacity => 'Truck (Capacity 3000 KG)';

  @override
  String get transferDetailFromLocation => 'From Location';

  @override
  String get transferDetailFromLocationValue => 'EERL - Sector 4';

  @override
  String get transferDetailToLocation => 'To Location';

  @override
  String get transferDetailToLocationValue => 'City Processing Hub - Sector 6';

  @override
  String get transferDetailAvailableStock => 'Requested Quantity';

  @override
  String get transferDetailAvailableStockValue => '1200.60 KG';

  @override
  String get transferDetailDateTime => 'Request Date & Time';

  @override
  String get transferDetailDateTimeValue => '22 October • 11:15 AM';

  @override
  String get transferDetailRequestedBy => 'Requested By';

  @override
  String get transferDetailRequestedByValue => 'Rahul Patel';

  @override
  String get transferDetailEstimatedExpense => 'Estimated Expense';

  @override
  String get transferDetailEstimatedExpenseValue => '₹ 900';

  @override
  String get transferDetailRequestStatus => 'Request Status';

  @override
  String get transferDetailWaitingManager => 'Waiting for Collection Manager';

  @override
  String get transferDetailVehicleDispatched =>
      'Vehicle Dispatched by Collection Manager';

  @override
  String get transferFromCollectionManager => 'From Collection Manager';

  @override
  String get transferEstimateTimeToReach => 'Estimate Time to Reach';

  @override
  String get transferEstimateTimeValue => '4 Hours';

  @override
  String get transferVehicleArrived => 'Vehicle Arrived Start Dispatch';

  @override
  String get transferVehicleDetailsTitle => 'Vehicle Details';

  @override
  String get transferVehicleNumberRequired => 'Vehicle number *';

  @override
  String get transferVehicleNumberPlateHint => 'Vehicle number plate';

  @override
  String get transferVehiclePlateInputHint => 'Enter Vehicle number plate';

  @override
  String get transferVehicleNumberExample => 'e.g. GJ-05-BX-1234';

  @override
  String get transferDriverDetailRequired => 'Driver Detail *';

  @override
  String get transferSelectDriverName => 'Select Driver Name';

  @override
  String get transferDriverMockName => 'Pankaj Tripathi';

  @override
  String get transferVehiclePhotoRequired => 'Vehicle Photo *';

  @override
  String get transferStartLoading => 'Start Loading';

  @override
  String get transferWeighbridgeTitle => 'Weighbridge';

  @override
  String get transferDetails => 'Transfer Details';

  @override
  String get transferId => 'Transfer ID';

  @override
  String get transferItem => 'Item';

  @override
  String get transferLoadedWeight => 'Loaded Weight';

  @override
  String get transferLoadedWeightRequired => 'Loaded Weight *';

  @override
  String get transferLoadedWeightHint => 'e.g. 1250';

  @override
  String transferDispatchStockExceeded(
    String quantity,
    String unit,
    String item,
  ) {
    return 'This center holds $quantity $unit of $item.';
  }

  @override
  String get transferNumberOfBales => 'Number of Bales / Boris';

  @override
  String get transferNumberOfBalesHint => 'e.g. 10';

  @override
  String get transferBalesRequired => 'Bales / boris *';

  @override
  String get transferBalesCountHint => 'Count, e.g. 12';

  @override
  String get transferSelectDateTime => 'Select Date & Time';

  @override
  String get transferVehicleWeighbridgePhotoRequired =>
      'Vehicle & Weighbridge Photo *';

  @override
  String get transferWeighbridgeSlip => 'Weighbridge Slip';

  @override
  String get transferSubmitTransfer => 'Submit Transfer';

  @override
  String get transferCompletedTitle => 'Transfer Completed!';

  @override
  String get transferCompletedMessage => '#TRF-2026-089 has been completed.';

  @override
  String get transferDetailWaitingLoading => 'Waiting for loading';

  @override
  String get transferDetailRejected => 'Rejected By Collection Manager';

  @override
  String get transferDetailCompleted => 'Transfer Completed';

  @override
  String get transferItemsTitle => 'Items to Transfer';

  @override
  String get transferItemName => 'Item Name';

  @override
  String get transferItemQuantity => 'Quantity';

  @override
  String get transferDetailPetBottles => 'PET Bottles';

  @override
  String get transferDetailQuantityValue => '270.00 KG';

  @override
  String get transferStatusTimeline => 'Status Timeline';

  @override
  String get transferTimelineCreated => 'Request Created';

  @override
  String get transferTimelineCreatedDate => '06 Aug 2026, 10:45 AM';

  @override
  String get transferTimelinePendingVerification => 'Pending Verification';

  @override
  String get transferTimelineWaitingVerification =>
      'Waiting for Supervisor verification';

  @override
  String get transferTimelineVerificationCompleted =>
      'Supervisor verification completed';

  @override
  String get transferTimelineRejected => 'Pending Verification';

  @override
  String get transferTimelineRejectedSubtitle =>
      'Vehicle unavailable or rejected';

  @override
  String get transferTimelinePendingLoading => 'Pending loading';

  @override
  String get transferTimelineWaitingLoading => 'Waiting for loading';

  @override
  String get transferTimelineLoadingCompleted => 'Vehicle loaded successfully';

  @override
  String get transferTimelineVerified => 'Verified';

  @override
  String get transferTimelineVerifiedSubtitle =>
      'Will be updated after verification';

  @override
  String get transferTimelineCompletedSubtitle =>
      'Transfer completed successfully';

  @override
  String get noVehicleFound => 'No Vehicle Found';

  @override
  String get contactAdminToUpdateFleet => 'Contact Admin to update fleet list.';

  @override
  String get contactAdmin => 'Contact Admin';

  @override
  String get personNotFound => 'Person Not Found';

  @override
  String get contactAdminToAssignStaff =>
      'Contact Admin to assign vehicle staff.';

  @override
  String get add => '+ Add';

  @override
  String get addNewRagpicker => 'Add New Ragpicker';

  @override
  String get deactivate => 'Deactivate';

  @override
  String get fullNameRequired => 'Full Name *';

  @override
  String get enterFullName => 'Enter Full Name';

  @override
  String get mobileNumberRequired => 'Mobile Number *';

  @override
  String get enterMobileNumber => 'Enter Mobile number';

  @override
  String get aadharCardNumber => 'Aadhar card Number';

  @override
  String get aadhaarVoterIdPlaceholder => 'Aadhaar / Voter ID';

  @override
  String get profilePhotoIdProof => 'Profile Photo / ID Proof';

  @override
  String get captureVehiclePhoto => 'Capture Vehicle Photo *';

  @override
  String get capturePersonPhoto => 'Capture Person Photo';

  @override
  String get saveAndSelect => 'Save & Select';

  @override
  String get ragpickerDirectoryTitle => 'Ragpicker Directory';

  @override
  String ragpickerActiveCount(int count) {
    return 'Active ($count)';
  }

  @override
  String ragpickerDeactivatedCount(int count) {
    return 'Deactivated ($count)';
  }

  @override
  String get ragpickerSearchHint => 'Search Here...';

  @override
  String get ragpickerAddButton => 'Add Ragpicker';

  @override
  String get ragpickerNoDetailsFound => 'No Ragpicker Details Found';

  @override
  String get ragpickerDetailsTitle => 'Ragpicker Details';

  @override
  String get ragpickerStatusLabel => 'Status';

  @override
  String get ragpickerActive => 'Active';

  @override
  String get ragpickerDeactivated => 'Deactivated';

  @override
  String get ragpickerDeactivateButton => 'Deactivate Ragpicker';

  @override
  String get ragpickerActivateButton => 'Activate Ragpicker';

  @override
  String get ragpickerAddTitle => 'Add Ragpicker';

  @override
  String get ragpickerNameLabel => 'Full Name *';

  @override
  String get ragpickerNameHint => 'Enter Full Name';

  @override
  String get ragpickerNameRequired => 'Please enter the full name.';

  @override
  String ragpickerNameAlreadyExists(String name) {
    return '$name already exists in the ragpicker list.';
  }

  @override
  String get ragpickerInvalidMobile =>
      'Enter a valid 10-digit mobile number or leave it blank.';

  @override
  String get ragpickerPhoneLabel => 'Mobile Number *';

  @override
  String get ragpickerPhoneHint => 'Enter Mobile Number';

  @override
  String get ragpickerAddressLabel => 'Address';

  @override
  String get ragpickerAddressHint => 'Enter Address';

  @override
  String get ragpickerSaveButton => 'Save Ragpicker';

  @override
  String get ragpickerAddNewTitle => 'Add New Ragpicker';

  @override
  String get ragpickerEditTitle => 'Edit Ragpicker';

  @override
  String get ragpickerFullNameLabel => 'Full Name';

  @override
  String get ragpickerMobileLabel => 'Mobile Number';

  @override
  String get ragpickerIdentityLabel => 'ID / Card Number';

  @override
  String get ragpickerDateTimeLabel => 'Date & Time';

  @override
  String get ragpickerProofLabel => 'Profile Photo / ID Proof';

  @override
  String get ragpickerCapturePhoto => 'Capture Photo';

  @override
  String get ragpickerPhotoHelper =>
      'Upload a photo to record and verify details.';

  @override
  String get ragpickerAadhaarLabel => 'Aadhar card Number';

  @override
  String get ragpickerAadhaarHint => 'Aadhaar / Voter ID';

  @override
  String get ragpickerReactiveButton => 'Reactivate';

  @override
  String get ragpickerDeactivatedSuccess => 'Ragpicker Deactivated!';

  @override
  String get ragpickerDeactivatedSubtitle => 'Ragpicker profile deactivated.';

  @override
  String get ragpickerDeactivateBlockedTitle => 'Deactivation blocked';

  @override
  String get ragpickerDeactivateBlockedSubtitle =>
      'This ragpicker has an open collection. Complete or discard it before deactivating the ragpicker.';

  @override
  String get ragpickerStatusChangeFailed =>
      'Ragpicker status could not be updated. Please try again.';

  @override
  String get ragpickerAssignTargetAgentCenter => 'Assign Target Agent / Center';

  @override
  String get ragpickerAssignTargetCenter => 'Assign Target Center';

  @override
  String get ragpickerAllCenters => 'All Centers';

  @override
  String get ragpickerSelectCenter => 'Select Center';

  @override
  String get ragpickerCenterSurat => 'EERL - Surat Zone';

  @override
  String get ragpickerCenterSuratEast => 'EERL - Surat East Zone';

  @override
  String get ragpickerCenterSuratWest => 'EERL - Surat West Zone';

  @override
  String get ragpickerCenterSuratSouth => 'EERL - Surat South Zone';

  @override
  String get ragpickerZoneLocationLabel => 'Zone/Location';

  @override
  String get ragpickerPersonChunilal => 'Chunilal Yadav';

  @override
  String get ragpickerPersonUmesh => 'Umesh Yadav';

  @override
  String get ragpickerPersonManohar => 'Manohar Tiwari';

  @override
  String get ragpickerPersonRamchand => 'Ramchand Tripathi';

  @override
  String get ragpickerPersonKarshan => 'Karshan Yadav';

  @override
  String get ragpickerPersonVikas => 'Vikas Prajapati';

  @override
  String get ragpickerPersonSuresh => 'Suresh Makwana';

  @override
  String get ragpickerPersonMunna => 'Munna Tripathi';

  @override
  String get ragpickerSelectZone => 'Select zone';

  @override
  String get ragpickerConfirmationTitle => 'Are you sure?';

  @override
  String get ragpickerDeactivateConfirmation =>
      'Are you sure you want to deactivate this ragpicker person';

  @override
  String get ragpickerReactivateConfirmation =>
      'Are you sure you want to reactivate this ragpicker person';

  @override
  String get ragpickerYes => 'Yes';

  @override
  String get ragpickerReactivatedSuccess => 'Ragpicker Reactivated!';

  @override
  String get ragpickerReactivatedSubtitle => 'Ragpicker profile reactivated.';

  @override
  String get edit => 'Edit';

  @override
  String get verificationNav => 'Verify';

  @override
  String get verificationCollectionHistory => 'Collection History';

  @override
  String get verificationSubtitle => 'Weigh, verify & approve stock';

  @override
  String get verificationSearchHint => 'Search Here...';

  @override
  String get verificationPending => 'Pending';

  @override
  String get verificationProcessed => 'Verified / Processed';

  @override
  String get verificationFilterAll => 'All';

  @override
  String get verificationFilterD2d => 'D2D';

  @override
  String get verificationFilterMrf => 'MRF';

  @override
  String get verificationFilterRamp => 'Ramp';

  @override
  String get verificationMrfStation => 'MRF Station';

  @override
  String get verificationPendingApproval => 'Pending Your Approval';

  @override
  String get verificationVerified => 'Verified';

  @override
  String get verificationRejected => 'Rejected';

  @override
  String get verificationEmpty => 'No Collection History for now';

  @override
  String get verificationRahulPatel => 'Rahul Patel';

  @override
  String get verificationAmitShah => 'Amit Shah';

  @override
  String get verificationNareshModi => 'Naresh Modi';

  @override
  String get verificationWeightAmount => '213.50 KG • ₹2,706.75';

  @override
  String get verificationIdTime0925 => 'ID : #COL-2026-089 • 09:25 AM';

  @override
  String get verificationIdTime1125 => 'ID : #COL-2026-089 • 11:25 AM';

  @override
  String get verificationIdTime1225 => 'ID : #COL-2026-089 • 12:25 PM';

  @override
  String get verificationIdTime0225 => 'ID : #COL-2026-089 • 02:25 PM';

  @override
  String get verificationSuratSouth => 'EERL – Surat South';

  @override
  String get verificationSuratNorth => 'EERL – Surat North';

  @override
  String get verificationSuratWest => 'EERL – Surat West';

  @override
  String get verificationDetailCollectionIdValue => '#COL-2026-089';

  @override
  String get verificationDetailCollectionCenter => 'Collection Center:';

  @override
  String get verificationDetailGivenBy => 'Given By';

  @override
  String get verificationDetailGivenByValue => 'Vikram Singh (••• 4321)';

  @override
  String get verificationDetailVehicleNumber => 'Vehicle Number';

  @override
  String get verificationDetailVehicleValue => 'GJ-05-ZZ-0000';

  @override
  String get verificationDetailPaymentType => 'Payment Type';

  @override
  String get verificationDetailCash => 'Cash';

  @override
  String get verificationDetailVehiclePhoto => 'Capture Vehicle Photo';

  @override
  String get verificationDetailCollected => 'Collected *';

  @override
  String get verificationDetailVerified => 'Verified';

  @override
  String get verificationDetailCollectedWeight => 'Collected Weight *';

  @override
  String get verificationDetailVerifiedWeight => 'Verified Weight';

  @override
  String get verificationDetailTotalCollected => 'Total Collected';

  @override
  String get verificationDetailTotalVerified => 'Total Verified';

  @override
  String get verificationDetailDifference => 'Difference';

  @override
  String get verificationDetailReject => 'Reject';

  @override
  String get verificationDetailApprove => 'Approve';

  @override
  String get verificationDetailWeightValue => 'KG   270.00';

  @override
  String get verificationDetailCollectedTotalValue => '810.00 KG';

  @override
  String get verificationDetailVerifiedTotalValue => '790.00 KG';

  @override
  String get verificationDetailDifferenceValue => '-20.00 KG';

  @override
  String get verificationDetailTotalPriceValue => '₹35,550.00';

  @override
  String get stockTitle => 'Stock';

  @override
  String get stockLastUpdated => 'Last Updated:';

  @override
  String get stockLastUpdatedValue => 'Today, 11:20 AM';

  @override
  String get stockStageOverview => 'Stock by Stage Overview';

  @override
  String get stockRmCode => 'RM';

  @override
  String get stockSrmCode => 'SRM';

  @override
  String get stockWipCode => 'WIP';

  @override
  String get stockFgCode => 'FG';

  @override
  String get stockRawMaterial => '(Raw Material)';

  @override
  String get stockSortedRawMaterial => '(Sorted Raw Material)';

  @override
  String get stockWorkInProgress => '(Work In Progress)';

  @override
  String get stockFinishedGoods => '(Finished Goods)';

  @override
  String get stockStageWeight => '12,450 KG';

  @override
  String get stockRmItems => '(18 Items)';

  @override
  String get stockSrmItems => '(14 Items)';

  @override
  String get stockWipItems => '(11 Items)';

  @override
  String get stockFgItems => '(16 Items)';

  @override
  String get stockRmDetail => 'RM Detail';

  @override
  String get stockEmptyMessage => 'No Stock for now';

  @override
  String get stockSrmDetail => 'SRM Detail';

  @override
  String get stockWipDetail => 'WIP Detail';

  @override
  String get stockFgDetail => 'FG Detail';

  @override
  String get stockCenterValue => 'Stock Center : EERL – Surat South';

  @override
  String stockCenterName(String name) {
    return 'Stock Center : $name';
  }

  @override
  String get stockUpdatedAgo => '10m ago';

  @override
  String get stockRawBinPrefix => 'RM';

  @override
  String get stockSortedBinPrefix => 'A';

  @override
  String get stockSortedBinA => 'A';

  @override
  String get stockSortedBinB => 'B';

  @override
  String get stockSortedBinC => 'C';

  @override
  String get stockSortedBinD => 'D';

  @override
  String get stockSortedBinE => 'E';

  @override
  String stockBinValue(String prefix, String number) {
    return 'Bin: $prefix-$number';
  }

  @override
  String get stockWeight980 => '980.00 KG';

  @override
  String get stockWeight720 => '720.00 KG';

  @override
  String get stockWeight2100 => '2,100.00 KG';

  @override
  String get stockWeight450 => '450.00 KG';

  @override
  String get stockWeight98050 => '980.50 KG';

  @override
  String get stockWeight72050 => '720.50 KG';

  @override
  String get stockWeight210050 => '2,100.50 KG';

  @override
  String get stockWeight45050 => '450.50 KG';

  @override
  String get verificationRejectTitle => 'Reject Collection';

  @override
  String get verificationRejectReason => 'Reason for Rejection ';

  @override
  String get verificationRequiredIndicator => '*';

  @override
  String get verificationRejectWeightMismatch => 'Weight Mismatch';

  @override
  String get verificationRejectInvalidPhoto => 'Invalid Photo Evidence';

  @override
  String get verificationRejectIncorrectCategory =>
      'Incorrect Material Category';

  @override
  String get verificationRejectOther => 'Other';

  @override
  String get verificationRejectRemarksLabel => 'Additional Remarks (Optional)';

  @override
  String get verificationRejectRemarksValue =>
      'Scale display shows 200kg but entered weight is 410.00kg & Truck Photo is not clear uploaded';

  @override
  String get verificationRejectMinimum => 'Max 150 Characters';

  @override
  String get verificationRejectConfirm => 'Confirm Rejection';

  @override
  String get verificationRejectCancel => 'Cancel';

  @override
  String get supervisorExpenseRahul => 'Rahul Patel';

  @override
  String get supervisorExpenseDarshan => 'Darshan Chauhan';

  @override
  String get supervisorExpenseAgentRole => 'Collection Agent';

  @override
  String get supervisorExpenseLaborCost => 'Labor cost';

  @override
  String get supervisorExpenseYesterdayMorning => 'Yesterday • 08:15 AM';

  @override
  String get supervisorExpenseYesterdayLate => 'Yesterday • 10:15 AM';

  @override
  String get supervisorExpenseMayDate => '08 May 2026 • 08:15 AM';

  @override
  String get supervisorExpenseAmount4000 => '-₹4,000';

  @override
  String get supervisorExpenseAmount1500 => '-₹1,500';

  @override
  String get supervisorExpenseAmount720 => '-₹720';

  @override
  String get supervisorExpenseDetailAmount4000 => '-₹4000';

  @override
  String get supervisorExpensePendingReview => 'Pending Review';

  @override
  String get supervisorExpenseNewCategories => 'New Category Requests';

  @override
  String get supervisorExpenseReviewCategories =>
      'Review submitted expense categories';

  @override
  String get supervisorExpenseViewRequests => 'View Requests';

  @override
  String get supervisorExpenseNoCashRequests => 'No cash requests available';

  @override
  String get supervisorExpenseApprovedTitle => 'Expense Approved!';

  @override
  String get supervisorExpenseApprovedMessage =>
      'Request Approved Successfully';

  @override
  String get supervisorExpenseRejectedTitle => 'Expense Rejected!';

  @override
  String get supervisorExpenseRejectedMessage =>
      'Request Rejected Successfully';

  @override
  String get supervisorCashApprovedTitle => 'Cash Request Approved!';

  @override
  String get supervisorCashApprovedMessage =>
      'Cash Request Approved Successfully';

  @override
  String get supervisorCashRejectedTitle => 'Cash Request Rejected!';

  @override
  String get supervisorCashRejectedMessage =>
      'Cash Request Rejected Successfully';

  @override
  String get supervisorExpenseRejectScreenTitle => 'Reject Expenses';

  @override
  String get supervisorExpenseReasonForRejection => 'Reason for Reject';

  @override
  String get supervisorExpenseSearchHint => 'Search Here...';

  @override
  String get supervisorExpenseReasonFor => 'Reason for ';

  @override
  String get supervisorExpenseRejectWord => 'Reject';

  @override
  String get supervisorExpenseRejectedRemarksValue =>
      'All yard trucks are currently out. Try after 2 PM.';

  @override
  String get supervisorExpenseInvalidBill => 'Invalid / Clear Bill Missing';

  @override
  String get supervisorExpenseDuplicateClaim => 'Duplicate Expense Claim';

  @override
  String get supervisorExpensePolicyViolation =>
      'Policy Violation / Personal Expense';

  @override
  String get supervisorExpenseRejectReasonValue => 'No Vehicle Available';

  @override
  String get supervisorCashTodayMorning => 'Today • 08:15 AM';

  @override
  String get supervisorCashDarshan => 'Darshan Chaudhary';

  @override
  String get supervisorCashDarshanFull => 'Darshan Chaudhary';

  @override
  String get supervisorCashAmount350 => '+₹350';

  @override
  String get supervisorCashAmount2400 => '+₹2400';

  @override
  String get supervisorCashAmount3250 => '+₹3250';

  @override
  String get supervisorCashApprovedCredited => 'Approved & Credited';

  @override
  String get supervisorCashPendingReference => '#REQ-2026-089';

  @override
  String get supervisorCashApprovedReference => '#REQ-2026-086';

  @override
  String get supervisorCashRejectedReference => '#REQ-2026-085';

  @override
  String get supervisorCashDetailAmount350 => '₹350';

  @override
  String get supervisorCashDetailAmount2400 => '₹2400';

  @override
  String get supervisorCashRejectScreenTitle => 'Reject Cash Request';

  @override
  String get supervisorCashSufficientBalance => 'Sufficient Existing Balance';

  @override
  String get supervisorCashInvalidPurpose =>
      'Invalid / Unclear Request Purpose';

  @override
  String get supervisorCashExceedsLimit => 'Exceeds Advance Limit';

  @override
  String get supervisorCashRemarksHint =>
      'Type additional remarks for agent...';

  @override
  String get supervisorCategoryTitle => 'Add Category Request';

  @override
  String get supervisorCategoryEmpty => 'No Category Request to Review';

  @override
  String supervisorCategoryPendingTab(int count) {
    return 'Pending ($count)';
  }

  @override
  String supervisorCategoryClosedTab(int count) {
    return 'Closed ($count)';
  }

  @override
  String get supervisorCategoryAgent => 'Rahul Patel';

  @override
  String get supervisorCategoryFacility => 'EERL South';

  @override
  String get supervisorCategoryTyreReplacement => 'Tyre Replacement';

  @override
  String get supervisorCategoryDescription =>
      'Tyre damaged and needs Some time replacement for safe transport.';

  @override
  String get supervisorCategoryTodayTime => 'Today, 08:00 AM';

  @override
  String get supervisorCategoryRequestPending => 'Request Pending';

  @override
  String get supervisorCategoryRequestResolved => 'Request Resolved';

  @override
  String get supervisorCategoryRequestRejected => 'Request Reject';

  @override
  String get supervisorCategoryCollectionAgent => 'Collection Agent';

  @override
  String get supervisorCategoryRejectedBannerTitle =>
      'Expense Request Rejected';

  @override
  String get supervisorCategoryRejectedBannerMessage =>
      'Expense request rejected successfully';

  @override
  String get supervisorCategoryRejectScreenTitle => 'Reject Category Request';

  @override
  String get supervisorCategoryRejectReason =>
      'Invalid / Unclear Request Purpose';

  @override
  String get supervisorCategoryRejectRemarks =>
      'Your request is wrong there is wrong purpose of cash request';

  @override
  String get supervisorCategoryApprovedTitle => 'Expense Request\nApproved!';

  @override
  String get supervisorCategoryBackToList => 'Back to List';

  @override
  String get supervisorCategoryAreYouSure => 'Are You Sure';

  @override
  String get supervisorCategoryRejectConfirmation =>
      'Are you sure you want to reject this expense This action cannot be undone';

  @override
  String get supervisorCategoryYes => 'Yes';

  @override
  String get supervisorTaskTitle => 'Assigned Tasks';

  @override
  String get supervisorTaskAgentRahul => 'Rahul Patel (EERL South)';

  @override
  String get supervisorTaskAgentAmit => 'Amit Verma (EERL North)';

  @override
  String get supervisorTaskAgentSuresh => 'Suresh Kumar (EERL Central)';

  @override
  String get supervisorTaskAgentMayur => 'Mayur Patel (EERL East)';

  @override
  String get supervisorTaskPending => 'Task Pending';

  @override
  String get supervisorTaskResolved => 'Task Resolved';

  @override
  String get supervisorTaskCancelled => 'Task Cancelled';

  @override
  String get supervisorTaskTodayTime => 'Today, 08:00 AM';

  @override
  String get supervisorTaskYesterdayTime => 'Yesterday, 08:00 AM';

  @override
  String get supervisorTaskOctoberTime => '24 Oct, 08:00 AM';

  @override
  String get supervisorTaskAssignTo => 'Assign To Agent / Zone';

  @override
  String get supervisorTaskSelectAgent => 'Select agent';

  @override
  String get supervisorTaskLoading => 'Loading...';

  @override
  String get supervisorTaskNoCenters => 'No assigned centers found';

  @override
  String get supervisorTaskNoAgents => 'No agents found at this center';

  @override
  String get supervisorTaskPeopleLoadError =>
      'Centers and agents could not be loaded. Please try again.';

  @override
  String get supervisorTaskCenterRequired => 'Please select a zone/center.';

  @override
  String get supervisorTaskAgentRequired => 'Please select an agent.';

  @override
  String get supervisorTaskTextRequired =>
      'Task title and description are required.';

  @override
  String get supervisorTaskDateRequired => 'Please select a due date and time.';

  @override
  String get supervisorTaskFutureDateRequired =>
      'Due date and time must be in the future.';

  @override
  String get supervisorTaskPhotoRequired => 'Please attach a reference photo.';

  @override
  String get supervisorTaskPhotoError =>
      'The photo could not be captured. Please try again.';

  @override
  String get supervisorTaskSaveError =>
      'The task could not be saved. Please try again.';

  @override
  String get supervisorTaskPriorityLevel => 'Priority Level';

  @override
  String get supervisorTaskTaskTitle => 'Task Title';

  @override
  String get supervisorTaskTitleHint => 'e.g., Calibrate Bin Weighing Scale';

  @override
  String get supervisorTaskDescriptionLabel => 'Description';

  @override
  String get supervisorTaskDescriptionHint =>
      'Provide details for the field agent...';

  @override
  String get supervisorTaskMaxCharacters => 'Max 150 Characters';

  @override
  String get supervisorTaskFollowupDateTime => 'Next Follow-up Date & Time';

  @override
  String get supervisorTaskSelectDateTime => 'Select Date & Time';

  @override
  String get supervisorTaskFilledTitle => 'Calibrate Bin Weighing Scale';

  @override
  String get supervisorTaskFilledDescription =>
      'Review and verify the latest collection entry submitted by the field agent. Cross-check the reported collection weight against the verified weight.';

  @override
  String get supervisorTaskFilledDate => '16 Aug 2026, 03:00 PM';

  @override
  String get supervisorTaskAttachPhoto => 'Attach Reference Photo';

  @override
  String get supervisorTaskCapturePhoto => 'Capture Photo';

  @override
  String get supervisorTaskPhotoSupport => 'Supported: JPG, PNG (Max 5MB).';

  @override
  String get supervisorTaskPhotoSupportDetailed =>
      'Supported: JPG, PNG (Max 5MB). The photo should show the task clearly.';

  @override
  String get supervisorTaskSend => 'Send Task';

  @override
  String get supervisorTaskSentTitle => 'Task Sent!';

  @override
  String get supervisorTaskSentMessage =>
      'The task has been assigned successfully.';

  @override
  String get supervisorTaskCalendarMonth => 'August 2026';

  @override
  String get supervisorTaskSunday => 'SUN';

  @override
  String get supervisorTaskMonday => 'MON';

  @override
  String get supervisorTaskTuesday => 'TUE';

  @override
  String get supervisorTaskWednesday => 'WED';

  @override
  String get supervisorTaskThursday => 'THU';

  @override
  String get supervisorTaskFriday => 'FRI';

  @override
  String get supervisorTaskSaturday => 'SAT';

  @override
  String get supervisorTaskTime => 'Time';

  @override
  String get supervisorTaskTimeValue => '09 : 32';

  @override
  String get supervisorTaskAm => 'AM';

  @override
  String get supervisorTaskPm => 'PM';

  @override
  String get supervisorTaskCancel => 'Cancel';

  @override
  String get supervisorTaskConfirm => 'Confirm';

  @override
  String get supervisorTaskDetailsTitle => 'Task Details';

  @override
  String get supervisorTaskInProgress => 'Task in Progress';

  @override
  String get supervisorTaskCompletedAt => 'Completed: Today, 11:30 AM';

  @override
  String supervisorTaskCompletedValue(String dateTime) {
    return 'Completed: $dateTime';
  }

  @override
  String get supervisorTaskCompletionProof => 'Task Completion Proof';

  @override
  String get supervisorTaskCompletionDescription =>
      'Weight scale calibrated using 10kg standard test weight. Zero-error verified.';

  @override
  String get supervisorTaskAgentName => 'Rahul Patel';

  @override
  String get supervisorTaskSentDetails => 'Your sent task details';

  @override
  String get supervisorTaskAssignToLabel => 'Assign To';

  @override
  String get supervisorTaskDetailDescription =>
      'Review and verify the latest collection entry submitted by the field agent. Cross-check the reported collection weight against the verified weight, inspect all uploaded item photos (before and after verification), and ensure customer details and material categories match the system records before final approval';

  @override
  String get supervisorTaskPriority => 'Priority';

  @override
  String get supervisorTaskPriorityLow => 'Low';

  @override
  String get supervisorTaskAttachmentByYou => 'Attachment By you';

  @override
  String get supervisorTaskAttachmentOwner => 'Bhavesh Shah';

  @override
  String get supervisorTaskCancelButton => 'Cancel Task';

  @override
  String get supervisorTaskCancelDialogTitle => 'Are you sure?';

  @override
  String get supervisorTaskCancelDialogMessage =>
      'Are you sure you want to cancel this task right now?';

  @override
  String get supervisorTaskNo => 'No';

  @override
  String get supervisorTaskYes => 'Yes';

  @override
  String get supervisorTaskCancelledSuccess =>
      'Task has been cancelled successfully';

  @override
  String get supervisorTaskCancelError =>
      'The task could not be cancelled. Please try again.';

  @override
  String get supervisorAgentRequestsTitle => 'Agent Requests';

  @override
  String get supervisorAgentRequestPerson => 'Rahul Patel (EERL South)';

  @override
  String get supervisorAgentRequestCardTitle => 'Verify Collection Details';

  @override
  String get supervisorAgentRequestCardDescription =>
      'Review and verify the latest collection entry submitted by the field agent...';

  @override
  String get supervisorAgentRequestPending => 'Pending Request';

  @override
  String get supervisorAgentRequestResolved => 'Resolved Request';

  @override
  String get supervisorAgentRequestTime => 'Today, 08:00 AM';

  @override
  String get supervisorAgentRequestResolveTitle => 'Resolve Request';

  @override
  String get supervisorAgentRequestAttachment =>
      'Attachment from Collection Agent';

  @override
  String get supervisorAgentRequestProof => 'Resolve Request Proof';

  @override
  String get supervisorAgentRequestResolveButton => 'Resolve Request';

  @override
  String get supervisorAgentRequestSuccessTitle => 'Resolved Successfully!';

  @override
  String get supervisorAgentRequestSuccessMessage =>
      'Issue closed. Notification sent to the agent.';

  @override
  String get supervisorRequestSaveError =>
      'The request answer could not be saved. Please try again.';

  @override
  String get supervisorAgentRequestResolveDetails => 'Resolve Request Details';

  @override
  String get supervisorAgentRequestCollectionAgentDetails =>
      'Collection agent Details';

  @override
  String get supervisorAgentRequestAttachmentFromSupervisor =>
      'Attachment from Supervisor';

  @override
  String get supervisorAgentRequestLongDescription =>
      'Review and verify the latest collection entry submitted by the field agent. Cross-check the reported collection weight against the verified weight, inspect all uploaded item photos (before and after verification), and ensure customer details and material categories match the system records before final approval';

  @override
  String get supervisorMrfTitle => 'MRF Person List';

  @override
  String get supervisorMrfSearch => 'Search Here...';

  @override
  String get supervisorMrfEmptyTeam => 'No Team Members Registered';

  @override
  String get supervisorMrfAddNewPerson => 'Add New Person';

  @override
  String get supervisorMrfFullName => 'Full Name';

  @override
  String get supervisorMrfEnterFullName => 'Enter Full Name';

  @override
  String get supervisorMrfMobileNumber => 'Mobile Number';

  @override
  String get supervisorMrfEnterMobile => 'Enter Mobile number';

  @override
  String get supervisorMrfAssignCenter => 'Assign Target Center';

  @override
  String get supervisorMrfSelectCenter => 'Select Center';

  @override
  String get supervisorMrfCenterHelper =>
      'Only the selected Agent will be able to view and verify this MRF entry.';

  @override
  String get supervisorMrfAddLabor => '+ Add Labor';

  @override
  String get supervisorMrfSave => 'Save';

  @override
  String supervisorMrfLaborNumber(int number) {
    return 'Labor $number';
  }

  @override
  String supervisorMrfLaborAssigned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Labours assigned',
      one: '1 Labour assigned',
    );
    return '$_temp0';
  }

  @override
  String get supervisorMrfFullNamePlain => 'Full Name';

  @override
  String get supervisorMrfMobileNumberPlain => 'Mobile Number';

  @override
  String get supervisorMrfAssignedCenter => 'Assign Target Agent / Center';

  @override
  String get supervisorMrfRegistrationId => '#MRF-2026-089';

  @override
  String get supervisorMrfRemovePerson => 'Remove Person';

  @override
  String get supervisorMrfRemoveDialogTitle => 'Are You Sure';

  @override
  String get supervisorMrfRemoveDialogMessage =>
      'Are you sure you want to remove this person This action cannot be undone';

  @override
  String get supervisorMrfYes => 'Yes';

  @override
  String get supervisorMrfRemovedTitle => 'MRF Person Removed!';

  @override
  String supervisorMrfRemovedSubtitle(String name) {
    return '$name no longer has access.';
  }

  @override
  String get supervisorMrfAddedTitle => 'MRF Person Added!';

  @override
  String supervisorMrfAddedSubtitle(String name, String center) {
    return '$name is assigned to $center.';
  }

  @override
  String get supervisorMrfPersonChunilal => 'Chunilal Yadav';

  @override
  String get supervisorMrfPersonRamesh => 'Ramesh Kumar';

  @override
  String get supervisorMrfPersonSuresh => 'Suresh Kumar';

  @override
  String get supervisorMrfPersonManohar => 'Manohar Lal';

  @override
  String get supervisorMrfPersonSureshSharma => 'Suresh Sharma';

  @override
  String get supervisorMrfLaborHaresh => 'Haresh Matiya';

  @override
  String get supervisorMrfCenterSurat => 'EERL - Surat Zone';

  @override
  String get supervisorMrfCenterSuratEast => 'EERL - Surat East Zone';

  @override
  String get supervisorMrfCenterSuratWest => 'EERL - Surat West Zone';

  @override
  String get supervisorMrfCenterSuratSouth => 'EERL - Surat South Zone';

  @override
  String get supervisorMrfLocationKargil => 'Kargil Chowk, Varacha';

  @override
  String get supervisorMrfLocationMagdalla => 'Magdalla, Vesu';

  @override
  String get supervisorMrfLocationSilver => 'Silver Chowk, Punagam';

  @override
  String get supervisorMrfLocationSardar => 'Sardar Market, Udhana';

  @override
  String get locationServiceTitle => 'Turn on location';

  @override
  String get locationPermissionTitle => 'Location permission required';

  @override
  String get locationUnavailable =>
      'A location fix is temporarily unavailable. The last saved location will be used when available.';

  @override
  String get collectionLocationRequired =>
      'Location is required to submit a collection. Turn on location and allow access, then try again.';

  @override
  String get collectionDetailsNotReady =>
      'Collection details are not ready yet. Please try again.';

  @override
  String get collectionSupervisorRequired =>
      'An active MRF supervisor is required before submitting.';

  @override
  String get collectionSaveFailed =>
      'Collection could not be saved. Please try again.';

  @override
  String get collectionDraftSaved => 'Draft Saved!';

  @override
  String get collectionDraftSavedSubtitle =>
      'Collection draft saved successfully. It will sync automatically.';

  @override
  String get collectionAlreadySubmitted =>
      'This collection has already been submitted. A duplicate entry was not created.';

  @override
  String get locationOpenSettings => 'Open settings';

  @override
  String get supervisorTransferReject => 'Reject';

  @override
  String get supervisorTransferApprove => 'Approve';

  @override
  String get supervisorTransferRejectHint => 'Enter reason for rejection';

  @override
  String get supervisorTransferFreeToSend => 'Free to Send';

  @override
  String get supervisorTransferVehicleDetails => 'Vehicle Details';

  @override
  String get supervisorTransferSelectVehicle => 'Select Vehicle *';

  @override
  String get supervisorTransferVehicleHint => 'Select Vehicle for dispatch';

  @override
  String supervisorTransferCapacity(String capacity) {
    return 'Capacity $capacity KG';
  }

  @override
  String get supervisorTransferVehicleNumber => 'Vehicle Number *';

  @override
  String get supervisorTransferTransporter => 'Transporter *';

  @override
  String get supervisorTransferTransporterHint => 'Enter transporter name';

  @override
  String get supervisorTransferTruckFee => 'Truck Fee (₹) *';

  @override
  String get supervisorTransferOtherHired => 'Other Hired Truck';

  @override
  String get supervisorTransferHiredTruck => 'Hired truck';

  @override
  String get supervisorTransferCompanyTruck => 'Company truck';

  @override
  String supervisorTransferHiredFrom(String name) {
    return 'Hired from $name';
  }

  @override
  String get supervisorTransferSelectDestination => 'Select Destination';

  @override
  String get supervisorTransferSelectDestinationRequired =>
      'Select Destination *';

  @override
  String get supervisorTransferDestinationHint => 'Select the destination';

  @override
  String get supervisorTransferExpectedDateTime => 'Truck Expected Date & Time';

  @override
  String get supervisorTransferDateOptional =>
      'Leave it empty if the trip is not booked yet';

  @override
  String get supervisorTransferDescription => 'Description';

  @override
  String get supervisorTransferDescriptionHint => 'Add Description';

  @override
  String get supervisorTransferMaxCharacters => 'Max 150 Characters';

  @override
  String get supervisorTransferConfirm => 'Confirm Transfer';

  @override
  String supervisorTransferApprovedTitle(String id) {
    return '$id approved!';
  }

  @override
  String supervisorTransferApprovedMessageNoTime(
    String requester,
    String destination,
    String vehicle,
  ) {
    return '$requester will send it to $destination. Truck $vehicle.';
  }

  @override
  String supervisorTransferApprovedMessage(
    String requester,
    String destination,
    String vehicle,
    String expected,
  ) {
    return '$requester will send it to $destination. Truck $vehicle, expected $expected.';
  }

  @override
  String get supervisorTransferBackToRequests => 'Back to Requests';

  @override
  String get offlineStatus => 'Offline';

  @override
  String get offlineStatusSubtitle => 'No internet connection';

  @override
  String get pricesTitle => 'Prices';

  @override
  String get pricesSubtitle => 'Today\'s price at your centre';

  @override
  String get pricesCentreSuratSouth => 'EERL – Surat South';

  @override
  String get pricesYourRequests => 'Your price requests:';

  @override
  String pricesWaitingCount(int count) {
    return '$count waiting  ›';
  }

  @override
  String get pricesMaterials => 'Materials';

  @override
  String get pricesPetBottles => 'PET Bottles';

  @override
  String get pricesHdpeRigid => 'HDPE Rigid';

  @override
  String get pricesPpHardPlastics => 'PP Hard Plastics';

  @override
  String get pricesCardboard => 'Cardboard';

  @override
  String get pricesPlasticType => '(Plastic)';

  @override
  String get pricesPaperType => '(Paper)';

  @override
  String pricesAmountPerKg(String amount) {
    return '₹$amount/KG';
  }

  @override
  String get pricesFromSmc => 'From SMC (Channel)';

  @override
  String get pricesOwnPrice => 'Its own price';

  @override
  String get pricesFromEvsk => 'From EVSK (Partner cluster)';

  @override
  String pricesAskedWaiting(String amount) {
    return 'You asked for ₹$amount · waiting';
  }

  @override
  String get pricesNoPrice => 'No price';

  @override
  String get pricesAskForOne => 'Ask for one';

  @override
  String get priceRequestsTitle => 'Your price requests';

  @override
  String priceRequestsWaitingTab(int count) {
    return 'Waiting ($count)';
  }

  @override
  String priceRequestsDecidedTab(int count) {
    return 'Decided ($count)';
  }

  @override
  String priceRequestItemCentre(String item, String centre) {
    return '$item · $centre';
  }

  @override
  String priceRequestChange(String oldRate, String newRate, String percent) {
    return '₹$oldRate → ₹$newRate /KG  ($percent)';
  }

  @override
  String get priceRequestPetReason =>
      'Buyers near Surat pay ₹48 for PET this month; agents are losing givers to other dealers.';

  @override
  String get priceRequestPpReason =>
      'PP prices went up at the Sachin buyers this week.';

  @override
  String get priceRequestHdpeReason => 'Other dealers in Pandesara pay ₹35.';

  @override
  String get priceRequestWaiting => 'Waiting';

  @override
  String get priceRequestApproved => 'Approved · from today';

  @override
  String get priceRequestRejected => 'Rejected';

  @override
  String get priceRequestApprovedBy => 'Approved by Neha Joshi.';

  @override
  String get priceRequestRejectionReasonShort =>
      'Reason: the SMC rate holds until April.';

  @override
  String get priceRequestToday1030 => 'Today, 10:30 AM';

  @override
  String get priceRequestToday0905 => 'Today, 9:05 AM';

  @override
  String get priceRequestYesterday1640 => 'Yesterday, 4:40 PM';

  @override
  String get priceRequestTitle => 'Price request';

  @override
  String get priceRequestPriceNow => 'Price now';

  @override
  String get priceRequestCurrentValue => '₹45.00/KG, from SMC (Channel)';

  @override
  String get priceRequestYouAskedFor => 'You asked for';

  @override
  String get priceRequestAskedValue => '₹48.00/KG  (+6.7%)';

  @override
  String get priceRequestWhy => 'Why';

  @override
  String get priceRequestAsked => 'Asked';

  @override
  String get priceRequestAskedBy => 'Bhavesh Shah · Today, 10:30 AM';

  @override
  String get priceRequestWaitingForHead => 'Waiting for the Collection Head';

  @override
  String get priceRequestWaitingMessage =>
      'You get a notification when they decide. Until then the price stays ₹45.00, and you cannot ask again for PET Bottles at this centre.';

  @override
  String get priceRequestRejectedBy => 'By Neha Joshi · Today, 5:10 PM';

  @override
  String get priceRequestRejectedReason =>
      'Reason: the SMC rate holds until April.';

  @override
  String get priceRequestAskAgain => 'Ask again';

  @override
  String get priceAskTitle => 'Ask for a price change';

  @override
  String get priceAskNewPrice => 'New price per KG *';

  @override
  String get priceAskMockValue => '₹ 48.00';

  @override
  String get priceAskReason => 'Reason *';

  @override
  String get priceAskMaxCharacters => 'Max 150 Characters';

  @override
  String get priceAskSendRequest => 'Send request';

  @override
  String get drawerSupervisorPrices => 'Prices';

  @override
  String pricesFromSource(String name, String level) {
    return 'From $name ($level)';
  }

  @override
  String get pricesNoMaterials => 'No prices are available for this centre.';

  @override
  String get priceRequestsEmpty => 'No price requests here.';

  @override
  String priceRequestApprovedByPerson(String name) {
    return 'Approved by $name.';
  }

  @override
  String priceRequestRejectedByPerson(String name, String time) {
    return 'By $name · $time';
  }

  @override
  String priceRequestReasonValue(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get priceRequestAlreadyWaiting =>
      'A change of this price is already waiting for a decision.';

  @override
  String get priceRequestSaved => 'Price change request saved locally.';

  @override
  String get priceRequestLoadFailed => 'Price data could not be loaded.';

  @override
  String get priceAskInvalidRate =>
      'Enter a price from 0 to 99,999,999.99 with up to 2 decimals.';

  @override
  String get priceAskInvalidReason =>
      'Enter a reason from 1 to 1000 characters.';

  @override
  String get priceAskSubmitFailed => 'The price request could not be saved.';

  @override
  String get priceAskMaxCharacters1000 => 'Max 1000 Characters';

  @override
  String priceRequestCurrentValueDynamic(
    String rate,
    String unit,
    String source,
  ) {
    return '₹$rate/$unit, $source';
  }

  @override
  String priceRequestAskedValueDynamic(
    String rate,
    String unit,
    String percent,
  ) {
    return '₹$rate/$unit  ($percent)';
  }

  @override
  String priceRequestAskedByDynamic(String name, String time) {
    return '$name · $time';
  }

  @override
  String priceRequestWaitingMessageDynamic(
    String rate,
    String unit,
    String item,
  ) {
    return 'You get a notification when they decide. Until then the price stays ₹$rate/$unit, and you cannot ask again for $item at this centre.';
  }

  @override
  String get validationRequired => 'This field is required.';

  @override
  String validationMinLength(int min) {
    return 'Enter at least $min characters.';
  }

  @override
  String validationMaxLength(int max) {
    return 'Enter no more than $max characters.';
  }

  @override
  String get validationInvalidNumber => 'Enter a valid number.';

  @override
  String validationMaxDecimals(int places) {
    return 'Enter up to $places decimal places.';
  }

  @override
  String get validationGreaterThanZero => 'Enter a value greater than 0.';

  @override
  String validationMaxValue(String max) {
    return 'Enter a value up to $max.';
  }

  @override
  String get validationWholeNumber => 'Enter a whole number.';

  @override
  String get requestAddPhotoPlain => 'Add Photo';

  @override
  String get transferBalesLabel => 'Bales / boris';

  @override
  String get supervisorTransferTransporterPlain => 'Transporter';

  @override
  String get supervisorTaskTitleRequired => 'Please enter a task title.';

  @override
  String get validationVehiclePlate =>
      'Enter a valid vehicle number, e.g. GJ-05-BX-1234.';

  @override
  String get validationVehicleNumberLength =>
      'Enter a vehicle number of 4 to 20 characters.';

  @override
  String get locationGateAllow => 'Allow location';

  @override
  String get locationGateTurnOn => 'Turn on location';

  @override
  String get locationGatePermissionMessage =>
      'EERL records where each collection happens, so it needs your location. Allow location access to continue.';

  @override
  String get locationGateServiceMessage =>
      'Your phone’s location (GPS) is off. Turn it on to continue; it works offline too.';

  @override
  String get locationGateSettingsMessage =>
      'Location access is turned off for EERL. Open Settings, allow location, then come back.';

  @override
  String get dialerNoPhone => 'No phone number';

  @override
  String dialerCannotOpen(String number) {
    return 'Could not open the dialer for $number';
  }

  @override
  String get collectionDetailTitle => 'Collection Details';

  @override
  String get collectionDetailInfo => 'Collection info';

  @override
  String get collectionDetailWeightSummary => 'Weight summary';

  @override
  String get collectionDetailCollected => 'Collected';

  @override
  String get collectionDetailNotVerified => 'Not verified yet';

  @override
  String get collectionDetailUnit => 'Unit';

  @override
  String collectionDetailItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get uiLoadErrorTitle => 'Could not load data';

  @override
  String get uiLoadErrorMessage => 'Something went wrong. Please try again.';

  @override
  String get walletCashRequestDetailTitle => 'Cash Request Details';

  @override
  String get walletExpenseDetailTitle => 'Expense Claim Details';

  @override
  String get stockSubtitle => 'Material at your centre by stage';

  @override
  String get roleDriver => 'Driver';

  @override
  String get rolePickupSupervisor => 'Pickup Supervisor';

  @override
  String get roleIecExecutive => 'IEC Executive';

  @override
  String get uiPhotoTooLarge =>
      'This photo could not be made smaller than 5 MB. Please take it again.';

  @override
  String appBuildNumber(String number) {
    return 'Build $number';
  }

  @override
  String get toastCheckDetails => 'Check the Details';

  @override
  String get toastOtpSent => 'Code Sent!';

  @override
  String get toastOtpNotSent => 'Code Not Sent';

  @override
  String get toastLoginFailed => 'Login Failed';

  @override
  String get toastAppLockOn => 'App Lock On!';

  @override
  String get toastAppLockOnMessage =>
      'The app now opens with your phone’s lock.';

  @override
  String get toastAppLockOff => 'App Lock Off!';

  @override
  String get toastAppLockOffMessage => 'The app now opens without a lock.';

  @override
  String get toastAppLockNotOn => 'App Lock Not On';

  @override
  String get toastCollectionApproved => 'Collection Approved!';

  @override
  String get toastCollectionRejected => 'Collection Rejected!';

  @override
  String get toastCollectionRejectedMessage =>
      'Collection rejected successfully.';

  @override
  String get toastCollectionNotSaved => 'Collection Not Saved';

  @override
  String get toastReviewNotSaved => 'Review Not Saved';

  @override
  String get toastSequenceSaved => 'Sequence Saved!';

  @override
  String get toastSequenceNotSaved => 'Sequence Not Saved';

  @override
  String get toastTaskNotSaved => 'Task Not Saved';

  @override
  String get toastExpenseNotSaved => 'Expense Not Saved';

  @override
  String get toastCategoryRequested => 'Category Requested!';

  @override
  String get toastCategoryNotRequested => 'Category Not Requested';

  @override
  String get toastCashRequestNotSaved => 'Cash Request Not Saved';

  @override
  String get toastRequestNotSaved => 'Request Not Saved';

  @override
  String get toastAnswerNotSaved => 'Answer Not Saved';

  @override
  String get toastDecisionNotSaved => 'Decision Not Saved';

  @override
  String get toastTransferNotSaved => 'Transfer Not Saved';

  @override
  String get toastRagpickerSaved => 'Ragpicker Saved!';

  @override
  String toastRagpickerSavedMessage(String name) {
    return '$name is in the active list.';
  }

  @override
  String get toastRagpickerNotSaved => 'Ragpicker Not Saved';

  @override
  String get toastRagpickerNotUpdated => 'Ragpicker Not Updated';

  @override
  String get toastVehicleNotSaved => 'Vehicle Not Saved';

  @override
  String get toastPriceRequestSaved => 'Price Request Saved!';

  @override
  String get toastPriceRequestNotSaved => 'Price Request Not Saved';

  @override
  String get toastLocationNotFound => 'Location Not Found';

  @override
  String get toastExportFailed => 'Export Failed';

  @override
  String get toastCannotCall => 'Cannot Call';

  @override
  String get toastPhotoNotTaken => 'Photo Not Taken';

  @override
  String get d2dVehicleUpdatedSubtitle => 'SMC vehicle details updated.';

  @override
  String get d2dVehicleReactivated => 'Vehicle Reactivated!';

  @override
  String get d2dVehicleReactivatedSubtitle =>
      'SMC vehicle is back in the active list.';

  @override
  String get supervisorMrfUpdatedTitle => 'MRF Person Updated!';

  @override
  String supervisorMrfUpdatedSubtitle(String name) {
    return '$name’s team details are saved.';
  }

  @override
  String get profileAppLockOn => 'Opens with your phone’s lock';

  @override
  String get profileAppLockOff => 'Opens without a lock';

  @override
  String get profileAppLockNotConfirmed =>
      'Your phone’s lock was not confirmed.';

  @override
  String get deleteAccountQuestion => 'Delete your account?';

  @override
  String get deleteAccountPermanent => 'This is permanent.';

  @override
  String get deleteAccountLoseAccess => 'You can no longer use this app.';

  @override
  String get deleteAccountDataRemoved =>
      'Your name and number are removed from the app.';

  @override
  String get deleteAccountCannotUndo => 'It cannot be undone.';

  @override
  String get deleteAccountSyncFirst => 'Sync them first, or they are lost.';

  @override
  String get deleteAccountHowTitle => 'How to delete it';

  @override
  String get deleteAccountHowMessage =>
      'The EERL office made your account, so the office deletes it. Call and ask them.';

  @override
  String get deleteAccountOffice => 'EERL office';

  @override
  String get deleteAccountNoPhone =>
      'No number on this phone yet. Sync once, then try again.';

  @override
  String get deleteAccountKeep => 'Keep account';

  @override
  String get deleteAccountCall => 'Call to delete';

  @override
  String get collectionAddCollectionItem => 'Add collection item';

  @override
  String get collectionItemsEmpty =>
      'Add each material you collected, then type its weight and take its photos.';

  @override
  String get endDayCashReceived => 'Cash Received';

  @override
  String syncFailedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes were refused by the server',
      one: '1 change was refused by the server',
    );
    return '$_temp0';
  }

  @override
  String get syncFailedHint =>
      'Read the reason. Retry after the cause is put right, or discard the change.';

  @override
  String syncFailedNoReason(String code) {
    return 'The server gave no reason ($code).';
  }

  @override
  String get syncFailedRetry => 'Retry';

  @override
  String get syncFailedDiscard => 'Discard';

  @override
  String get syncDiscardTitle => 'Discard this change?';

  @override
  String get syncDiscardMessage =>
      'What you entered for this record on this phone is removed and cannot be sent again. The office\'s version comes back at the next sync.';

  @override
  String get syncDiscardedTitle => 'Change Discarded';

  @override
  String syncDiscardedSubtitle(String name) {
    return '$name: your change was removed from this phone.';
  }

  @override
  String syncRefusedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes were refused by the server',
      one: '1 change was refused by the server',
    );
    return '$_temp0. Open Profile › Sync Data to retry or discard, then try again.';
  }

  @override
  String get syncEntityCollection => 'Collection';

  @override
  String get syncEntityExpense => 'Expense';

  @override
  String get syncEntityCashRequest => 'Cash request';

  @override
  String get syncEntityTransfer => 'Transfer';

  @override
  String get syncEntityTask => 'Task';

  @override
  String get syncEntityRequest => 'Request';

  @override
  String get syncEntityVehicle => 'Vehicle';

  @override
  String get syncEntityRagpicker => 'Ragpicker';

  @override
  String get syncEntityMrfPerson => 'MRF person';

  @override
  String get syncEntityCategoryRequest => 'Category request';

  @override
  String get syncEntityPriceRequest => 'Price request';

  @override
  String get syncEntityMaterialList => 'Material list';

  @override
  String get syncEntityOther => 'Change';

  @override
  String get toastSignedOut => 'Signed Out';

  @override
  String get sessionEndedMessage =>
      'Your session has ended. Please sign in again.';

  @override
  String get supervisorTransferOverFree =>
      'More is asked than is free to send: other open transfers already claim this stock, or the stock went down. Approving will be refused; reject this request or one of the others first.';

  @override
  String get cashDetailCentreBalance => 'Centre balance now';

  @override
  String collectionWeightGapError(
    String declared,
    String weighed,
    String unit,
    String gap,
    String limit,
  ) {
    return '$declared $unit declared, $weighed $unit weighed: $gap % apart. Up to $limit % is allowed here. Correct the declared or the weighed weight.';
  }

  @override
  String get collectionDetailCorrectResend => 'Correct & Send Again';

  @override
  String get collectionResubmitUnchanged =>
      'Change something before sending it again: sent unchanged, it stays rejected.';

  @override
  String get notificationMarkAllRead => 'Mark all as read';

  @override
  String get endDayAlreadyClosed =>
      'Today is already closed for this centre. New entries count for the next day.';

  @override
  String get collectionDayClosedTitle => 'Today Is Closed';

  @override
  String get collectionDayClosedSubtitle =>
      'This collection will count for the next open day.';

  @override
  String get collectionDetailRagpicker => 'Ragpicker';

  @override
  String get collectionDetailMrfLabour => 'MRF Labour';

  @override
  String collectionSubmissionSlip(String number) {
    return 'Slip No. $number';
  }

  @override
  String priceAskDescriptionFor(
    String item,
    String rate,
    String unit,
    String source,
  ) {
    return '$item · today ₹$rate/$unit, $source. The Collection Head decides; you get a notification.';
  }

  @override
  String priceAskDescriptionNoPrice(String item) {
    return '$item has no price today. The Collection Head decides; you get a notification.';
  }

  @override
  String otpDescriptionManager(String manager) {
    return 'We sent a security code to $manager for approval.';
  }

  @override
  String get otpDescriptionNoNumber =>
      'We sent a security code to your Reporting Manager for approval.';

  @override
  String get locationGateRefusedMessage =>
      'You did not allow location. If the phone no longer asks, open the app\'s settings and allow Location, then come back.';

  @override
  String get cameraPermissionRefused =>
      'Camera access is off for EERL. Allow Camera in the app\'s settings, then try again.';

  @override
  String get verificationWeightGap => 'Weight gap';

  @override
  String get verificationSelect => 'Select';

  @override
  String get verificationSelectAll => 'Select all';

  @override
  String get verificationSelectHint =>
      'Tick the collections below, then approve or reject them together.';

  @override
  String verificationSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String verificationSelectAllLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count with a weight gap or photo mark are left out: open and check them.',
      one: '1 with a weight gap or photo mark is left out: open and check it.',
    );
    return '$_temp0';
  }

  @override
  String verificationApproveCount(int count) {
    return 'Approve ($count)';
  }

  @override
  String verificationRejectCount(int count) {
    return 'Reject ($count)';
  }

  @override
  String verificationApproveManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Approve $count collections?',
      one: 'Approve 1 collection?',
    );
    return '$_temp0';
  }

  @override
  String get verificationApproveManyMessage =>
      'Each one is approved as the agent sent it. This cannot be undone.';

  @override
  String get toastCollectionsApproved => 'Collections Approved!';

  @override
  String toastCollectionsApprovedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count collections approved.',
      one: '1 collection approved.',
    );
    return '$_temp0';
  }

  @override
  String get toastCollectionsRejected => 'Collections Rejected!';

  @override
  String toastCollectionsRejectedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count collections rejected.',
      one: '1 collection rejected.',
    );
    return '$_temp0';
  }

  @override
  String get collectionRemoveItemTitle => 'Remove this item?';

  @override
  String collectionRemoveItemMessage(String name) {
    return 'The weights and photos of $name will be removed from this collection.';
  }

  @override
  String get collectionRemoveItemConfirm => 'Remove item';

  @override
  String get collectionSearchMaterial => 'Search material';

  @override
  String get collectionNoMaterialFound =>
      'No material matches. Try another name or the other tab.';

  @override
  String get collectionItemAdded => 'Added';

  @override
  String get collectionPaymentPending => 'Pending';

  @override
  String collectionItemsFilled(int done, int total) {
    return '$done of $total items filled';
  }

  @override
  String get collectionItemsStepHint =>
      'Add the weights and a photo for each item you collected. Empty items are left out.';

  @override
  String get collectionScaleShort => 'Scale';

  @override
  String get collectionScaleDisconnect => 'Disconnect';

  @override
  String get collectionOptional => '(optional)';

  @override
  String get collectionScaleIosMessage =>
      'Scales connect on Android only. On iPhone and iPad, type the weight.';

  @override
  String get noRoleAccessTitle => 'No access on the mobile app';

  @override
  String noRoleAccessMessageFor(String number) {
    return '$number has no role that can use the mobile app. Please contact your manager or the office.';
  }

  @override
  String get noRoleAccessMessage =>
      'This account has no role that can use the mobile app. Please contact your manager or the office.';
}
