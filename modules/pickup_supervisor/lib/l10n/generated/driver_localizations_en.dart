// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'driver_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class DriverLocalizationsEn extends DriverLocalizations {
  DriverLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get homeDateAndZone => 'Wed, 22 Jul · Surat Zone';

  @override
  String get warehouseName => 'Magdalla Warehouse';

  @override
  String get onlineStatus => 'You’re Online';

  @override
  String pendingCollections(int count) {
    return '$count collection Pending';
  }

  @override
  String get syncNow => 'Sync Now';

  @override
  String get todaysSummary => 'Today\'s Summary';

  @override
  String get pendingStops => 'Pending Stops';

  @override
  String get pendingStopsCount => '05';

  @override
  String get collected => 'Collected';

  @override
  String collectedCount(int count) {
    return 'Collected ($count)';
  }

  @override
  String get todaysTrip => 'Today’s Trip';

  @override
  String get vehicleRegistration => 'GJ-XX-1234';

  @override
  String stopsCompleted(int completed, int total) {
    return '$completed of $total stops completed';
  }

  @override
  String get tripProgress => '37%';

  @override
  String get completedTripProgress => '100%';

  @override
  String get openMyStops => 'Open my stops';

  @override
  String get quickAction => 'Quick Action';

  @override
  String get raiseAnIssue => 'Raise an Issue';

  @override
  String get issueDescription => 'Report a vehicle, source, or team issue';

  @override
  String get reportIssue => 'Report Issue';

  @override
  String get homeTab => 'Home';

  @override
  String get stopsTab => 'My Stops';

  @override
  String get issuesTab => 'Issues';

  @override
  String get profileTab => 'Profile';

  @override
  String get driverPageUnavailable => 'This driver page is not available yet';

  @override
  String get pendingPickupStops => 'Pending Pickup Stops';

  @override
  String stopCardTitle(String name, String material) {
    return '$name · $material';
  }

  @override
  String get abcTextileMills => 'ABC Textile Mills';

  @override
  String get shreeSaiDairy => 'Shree Sai Dairy';

  @override
  String get xyzTextileMills => 'XYZ Textile Mills';

  @override
  String get sortedMaterial => 'Sorted';

  @override
  String get mixedMaterial => 'Mixed';

  @override
  String get industrialAreaSurat => 'Industrial Area, Surat';

  @override
  String get lpSavaniRoadSurat => 'L.P Savani Road, Surat';

  @override
  String get pickupSchedule => 'Thu · 8:00–10:00 am';

  @override
  String get noSchedule => '--';

  @override
  String get pendingStatus => 'Pending';

  @override
  String get stopDetail => 'Stop Detail';

  @override
  String get driverPhoneNumber => '+91 98765 432145';

  @override
  String get call => 'Call';

  @override
  String get requestInformation => 'Request Information';

  @override
  String get address => 'Address';

  @override
  String get pickupAddress =>
      'U 9, 10, Siddhgiri Tower, B/H Navyug College Rd, Navyug Society, Sangana Society, Adajan, Surat, Gujarat 395009';

  @override
  String get schedule => 'Schedule';

  @override
  String get material => 'Material';

  @override
  String get materialItems => 'Milk Pouch, Card Board';

  @override
  String get expectedWeight => 'Expected Weight';

  @override
  String get expectedWeightValue => '450 KG';

  @override
  String get requestStatus => 'Request Status';

  @override
  String get description => 'Description';

  @override
  String get pickupDescription =>
      'I’ve attached a Google Maps location link for easy navigation. Please ensure that any waste photos uploaded are clear and easy to read.';

  @override
  String get startPickup => 'Start Pickup';

  @override
  String get mixedDriverPhoneNumber => '+91 1234567890';

  @override
  String get mixedExpectedWeightValue => '200 KG';

  @override
  String get sortedWasteForm => 'Sorted Waste Form';

  @override
  String get captureMaterialScalePhoto => 'Capture Material & Scale Photo';

  @override
  String get petBottles => 'PET Bottles';

  @override
  String get hdpeRigid => 'HDPE Rigid';

  @override
  String get eWaste => 'E-Waste';

  @override
  String get kgUnit => 'KG';

  @override
  String get pcsUnit => 'PCS';

  @override
  String get collectedLabel => 'Collected';

  @override
  String get exampleWeight => 'ex 123.00';

  @override
  String get capturePhoto => 'Capture Photo';

  @override
  String get petCollectedWeight => '270.00';

  @override
  String get hdpeCollectedWeight => '270.00';

  @override
  String get eWasteCollectedCount => '25';

  @override
  String get savePickup => 'Save Pickup';

  @override
  String get mixedWasteForm => 'Mixed Waste Form';

  @override
  String get enterWeightKg => 'Enter Weight (KG)';

  @override
  String get mixedWeightValue => '300.00';

  @override
  String get materialAndScalePhoto => 'Material & Material & Scale Photo';

  @override
  String get supportedPhotoFormats => 'Supported: JPG, PNG (Max 5MB).';

  @override
  String get sortedPickupForm => 'Sorted Pickup Form';

  @override
  String get successWeightValue => '240.51';

  @override
  String get materialAndWeighbridgePhoto => 'Material & Weighbridge Photo';

  @override
  String get pickupRecorded => 'Pickup Recorded';

  @override
  String get successfully => 'Successfully!';

  @override
  String get pickupSuccessMessage =>
      'The pickup has been successfully saved. The status will be updated in your trip.';

  @override
  String get backToList => 'Back to List';

  @override
  String get selectProblemsStruggling => 'What is the problem?';

  @override
  String get vehicleBreakdown => 'Vehicle breakdown';

  @override
  String get accident => 'Accident';

  @override
  String get sourceProblem => 'Source problem';

  @override
  String get otherIssue => 'Other';

  @override
  String get remarks => 'Remarks';

  @override
  String get addYourRemarks => 'Add your remarks...';

  @override
  String get max150Characters => 'Max 150 Characters';

  @override
  String get submitIssue => 'Submit Issue';

  @override
  String get yourPickupSupervisor => 'Your Pickup Supervisor';

  @override
  String get supervisorName => 'Kiran Shah';

  @override
  String get message => 'Message';

  @override
  String get collectedToday => 'Collected today';

  @override
  String get collectedWeight420 => '420 kg so far';

  @override
  String get collectedWeightZero => '0 kg';

  @override
  String get zeroKg => '0 kg';

  @override
  String get cancelled => 'Cancelled';

  @override
  String todaysTripsCount(int count) {
    return 'Today’s Trips ($count)';
  }

  @override
  String get todaysTrips => 'Today’s Trips';

  @override
  String get tripMorning => 'Trip 1 · Morning';

  @override
  String get tripAfternoon => 'Trip 2 · Afternoon';

  @override
  String get morningTripTime => '7:00 – 11:00 am · 7 stops';

  @override
  String get afternoonTripTime => '2:00 – 5:00 pm · 6 stops';

  @override
  String get afternoonStartTime => '2:00 pm';

  @override
  String get onTheWay => 'On the way';

  @override
  String startsAt(String time) {
    return 'Starts $time';
  }

  @override
  String get delivered => 'Delivered';

  @override
  String get vehicleCrew => 'GJ-XX-1234 · Suresh, Mahesh';

  @override
  String get dropMagdalla => 'Drop at Magdalla Warehouse';

  @override
  String get dropSachin => 'Drop at Sachin Warehouse';

  @override
  String get collectedOnTrip => 'Collected on this trip';

  @override
  String get weight420Kg => '420 kg';

  @override
  String get weight180Kg => '180 kg';

  @override
  String seeAllStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See all $count stops',
      one: 'See the stop',
    );
    return '$_temp0';
  }

  @override
  String nextStopOnTrip(int trip) {
    return 'Next stop on Trip $trip';
  }

  @override
  String afterThat(int count) {
    return 'After that ($count)';
  }

  @override
  String get laterToday => 'Later today';

  @override
  String get earlierToday => 'Earlier today';

  @override
  String stopPosition(int current, int total) {
    return 'Stop $current of $total';
  }

  @override
  String get nextStop => 'Next stop';

  @override
  String get enterCollection => 'Enter collection';

  @override
  String opensAfterStop(int stop) {
    return 'Opens after stop $stop';
  }

  @override
  String unlockAfterStop(int stop) {
    return 'Unlocks when stop $stop is done, or when you reach this stop (GPS). Tap to check your location.';
  }

  @override
  String get handedOverWeight => 'Handed over · 1,240 kg net';

  @override
  String get royalResidency => 'Royal Residency';

  @override
  String get shantiNagar => 'Shanti Nagar';

  @override
  String get ghodDodRoadSurat => 'Ghod Dod Road, Surat';

  @override
  String get citylightRoadSurat => 'Citylight Road, Surat';

  @override
  String get rakeshStoreManager => 'Rakesh Shah · Store manager';

  @override
  String get maheshOwner => 'Mahesh Desai · Owner';

  @override
  String get priyaSecretary => 'Priya Patel · Secretary';

  @override
  String get meenaSecretary => 'Meena Desai · Secretary';

  @override
  String get pickupSchedule9to11 => 'Thu · 9:00–11:00 am';

  @override
  String get pickupSchedule3to330 => 'Thu · 3:00–3:30 pm';

  @override
  String get pickupSchedule330to4 => 'Thu · 3:30–4:00 pm';

  @override
  String get noTripToday => 'No trip today';

  @override
  String get noTripMessage =>
      'Kiran Shah hasn’t put you on a trip today. You’ll get a message when one is added.';

  @override
  String get tripOneStops => 'Trip 1 stops';

  @override
  String get morningTripWindow => 'Morning · 7:00 – 11:00 am';

  @override
  String get fiveOfSevenDone => '5 of 7 done';

  @override
  String stillToCollect(int count) {
    return 'Still to collect ($count)';
  }

  @override
  String doneStops(int count) {
    return 'Done ($count)';
  }

  @override
  String stopNumber(int number) {
    return 'Stop $number';
  }

  @override
  String get hotelRajdhani => 'Hotel Rajdhani';

  @override
  String get greenParkSociety => 'Green Park Society';

  @override
  String get navratriGroundEvent => 'Navratri Ground (event)';

  @override
  String get cityBakery => 'City Bakery';

  @override
  String get hotelRajdhaniWeight => '85 kg';

  @override
  String get greenParkWeight => '120 kg';

  @override
  String get navratriGroundWeight => '215 kg';

  @override
  String get noMaterialToday => 'No material today';

  @override
  String get cancelledBySource => 'Cancelled by source';

  @override
  String get stockTakingReason => 'Closed for stock-taking';

  @override
  String get unlockStopMessage =>
      'Unlocks when stop 6 is done, or when you reach this stop (GPS). Tap to check your location.';

  @override
  String get stopTwoCollection => 'Stop 2 · collection';

  @override
  String get savedAt => 'Saved at 7:52 am · Thu 22 Jul';

  @override
  String get whatYouSaved => 'What you saved';

  @override
  String get cardboard => 'Cardboard';

  @override
  String get petBottlesWeight => '50 kg';

  @override
  String get cardboardWeight => '35 kg';

  @override
  String get photosMaterialScale => 'Photos (material and scale)';

  @override
  String get askSupervisorToCorrect => 'Ask supervisor to correct';

  @override
  String get savedCollectionReadonlyMessage =>
      'You can only view a saved collection. If something is wrong, ask your supervisor: they check it against the photos and correct it.';

  @override
  String get askToCorrect => 'Ask to correct';

  @override
  String get whatIsWrongAtStop => 'What is wrong? Hotel Rajdhani · stop 2';

  @override
  String get correctionWeight => 'Weight';

  @override
  String get correctionItem => 'Item';

  @override
  String get correctionPhoto => 'Photo';

  @override
  String get correctionOther => 'Other';

  @override
  String get rightValueAndNote => 'Right value and note';

  @override
  String get correctionNoteExample =>
      'Example: PET Bottles was 60 kg, not 50 kg. The scale photo shows 60 kg.';

  @override
  String get sendToSupervisor => 'Send to supervisor';

  @override
  String get requestSent => 'Request sent';

  @override
  String get toYourSupervisor => 'to your supervisor';

  @override
  String get correctionRequestSummary =>
      'Hotel Rajdhani · weight · 50 kg → 60 kg';

  @override
  String get whatHappensNext => 'WHAT HAPPENS NEXT';

  @override
  String get supervisorChecksPhotos =>
      'Kiran Shah checks it against your photos';

  @override
  String get correctionRequestedUntil =>
      'The stop shows “Correction requested” until then';

  @override
  String get correctionNotification =>
      'You get a notification when it is corrected';

  @override
  String get backToMyStops => 'Back to my stops';

  @override
  String get backToHome => 'Back to home';

  @override
  String get stopTripPosition => 'Stop 6 of 7 · Trip 1';

  @override
  String get personAtPickupPoint => 'Person at the pickup point';

  @override
  String get rakeshShah => 'Rakesh Shah';

  @override
  String get storeManager => 'Store manager';

  @override
  String get pickupContactPhone => '+91 98765 43214';

  @override
  String get nothingToCollectWeight => 'Nothing to collect (0 kg)';

  @override
  String get nothingToCollect => 'Nothing to collect';

  @override
  String get abcStopSixOfSeven => 'ABC Textile Mills · Stop 6 of 7';

  @override
  String get savedAsZeroKgMessage => 'This stop will be saved as 0 kg.';

  @override
  String get whyNothingCollected => 'Why was nothing collected?';

  @override
  String get reasonClosed => 'Closed';

  @override
  String get reasonRefused => 'Refused to give';

  @override
  String get reasonNotReachable => 'Not reachable';

  @override
  String get reasonVehicleFull => 'Vehicle full';

  @override
  String get photoOptional => 'Photo (optional)';

  @override
  String get noteForSupervisorOptional => 'Note for supervisor (optional)';

  @override
  String get typeANote => 'Type a note…';

  @override
  String get holdToRecordVoiceNote => 'Hold to record a voice note';

  @override
  String get upToOneMinute => 'Up to 1 minute';

  @override
  String get voiceNoteZeroTime => '0:00';

  @override
  String get recordingVoiceNote => 'Recording voice note…';

  @override
  String get voiceNoteRecorded => 'Voice note recorded';

  @override
  String get playVoiceNote => 'Play voice note';

  @override
  String get pauseVoiceNote => 'Pause voice note';

  @override
  String get removeVoiceNote => 'Remove voice note';

  @override
  String get voiceNotePlaybackFailed =>
      'Could not play the voice note. Please try again.';

  @override
  String get microphonePermissionRequired =>
      'Microphone permission is required to record a voice note.';

  @override
  String get voiceNoteRecordingFailed =>
      'Could not record the voice note. Please try again.';

  @override
  String get locationMatched => 'Location matched';

  @override
  String get locationNotMatched => 'Location not matched';

  @override
  String get sortedStopSixOfSeven => 'Stop 6 of 7 · Sorted';

  @override
  String get mixedStopSevenOfSeven => 'Stop 7 of 7 · Mixed';

  @override
  String get recordedLaterWarning =>
      'Recorded later: you are not at this stop now. The supervisor and the gate see this note.';

  @override
  String get atLeastOnePhoto =>
      'At least one photo is needed. A photo of each item is optional.';

  @override
  String get saveAsZeroKg => 'Save as 0 kg';

  @override
  String get orderedPickupStops => 'Ordered Pickup Stops';

  @override
  String get startYourCollections => 'Start your collections';

  @override
  String get searchHere => 'Search Here...';

  @override
  String pendingCount(int count) {
    return 'Pending ($count)';
  }

  @override
  String get yashTextileHub => 'Yash Textile Hub';

  @override
  String get anjanaFarmAreaSurat => 'Anjana Farm Area, Surat';

  @override
  String get collectionWindowNineToTen => '09:00 AM - 10:00 AM';

  @override
  String get materialSortedLabel => 'Material : Sorted';

  @override
  String get findingYourLocationStatus => 'Finding your location…';

  @override
  String get findingYourLocation => 'Finding your location';

  @override
  String get findingLocationMessage =>
      'Stand near the pickup point. This takes a few seconds.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get locationDetected => 'Location detected';

  @override
  String get notHere => 'Not Here';

  @override
  String get startCollection => 'Start collection';

  @override
  String stopsNearby(int count) {
    return '$count stops nearby';
  }

  @override
  String get whichStopAreYouAt => 'Which stop are you at?';

  @override
  String get twoStopsCloseMessage => 'Two stops on your trip are close to you.';

  @override
  String get distanceStopSeven => '40 m away · Stop 7';

  @override
  String get distanceAlreadyCollected => '85 m away · already collected';

  @override
  String get continueAction => 'Continue';

  @override
  String get noStopFoundHere => 'No stop found here';

  @override
  String get notAtTripStop => 'You’re not at a stop on this trip';

  @override
  String get notAtStopMessage =>
      'Move closer and try again, choose the stop yourself, or leave it for the gate team.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get chooseStopMyself => 'Choose the stop myself';

  @override
  String get gateTeamWillEnter => 'Gate team will enter';

  @override
  String get locationIsOff => 'Location is off';

  @override
  String get turnOnLocation => 'Turn on location';

  @override
  String get locationOffMessage =>
      'The app finds your stop from your location. Turn it on to record pickups.';

  @override
  String get shreeSaiStopSeven => 'Shree Sai Dairy · Stop 7 of 7';

  @override
  String get gateTeamEntryMessage =>
      'The back office enters this pickup at the warehouse gate.';

  @override
  String get weightYouNotedOptional => 'Weight you noted (optional)';

  @override
  String get aboutThreeHundred => 'about 300';

  @override
  String get gateWeightHelp =>
      'A rough figure helps the gate team. They weigh it again at the gate.';

  @override
  String get markForGateTeam => 'Mark for the gate team';

  @override
  String get nextPickupSavedMessage =>
      'ABC Textile Mills · 540 kg + 25 pcs saved.';

  @override
  String get lastPickupSavedMessage => 'Shree Sai Dairy · 300 kg saved.';

  @override
  String get nextStopSevenOfSeven => 'NEXT STOP · 7 OF 7';

  @override
  String get nextStopDistance => 'L.P Savani Road, Surat · 1.2 km';

  @override
  String get goToNextStop => 'Go to next stop';

  @override
  String get allTripStopsDone => 'ALL 7 STOPS OF TRIP 1 DONE';

  @override
  String get takeLoadToWarehouse => 'Take the load to Magdalla Warehouse';

  @override
  String get vehicleLoadTotal => '1,260 kg + 25 pcs on the vehicle';

  @override
  String get warehouseDistance => 'Magdalla, Surat · 6.4 km';

  @override
  String get viewTripSummary => 'View trip summary';

  @override
  String get tripOneSummary => 'Trip 1 summary';

  @override
  String get allStopsDone => 'All stops done';

  @override
  String get tripCollectedTotal => '1,260 kg + 25 pcs';

  @override
  String get mixedWaste => 'Mixed waste';

  @override
  String get weight635Kg => '635 kg';

  @override
  String get weight270Kg => '270 kg';

  @override
  String get weight85Kg => '85 kg';

  @override
  String get count25Pcs => '25 pcs';

  @override
  String get dropAt => 'DROP AT';

  @override
  String get warehouseAddressDistance => 'Magdalla Port Road, Surat · 6.4 km';

  @override
  String get openInMaps => 'Open in Maps';

  @override
  String get callWarehouse => 'Call warehouse';

  @override
  String get notCollectedTwo => 'Not collected (2)';

  @override
  String get closedForStockTaking => 'Closed for stock-taking';

  @override
  String get handOverAtWarehouse => 'Hand over at the warehouse';

  @override
  String get warehouseGateInstruction =>
      'Tap at the warehouse gate. You enter the number of bags; the Warehouse Incharge weighs the vehicle.';

  @override
  String get handOverTripOne => 'Hand over · Trip 1';

  @override
  String get yourCountFromStops => 'Your count (from the stops)';

  @override
  String get numberOfBags => 'Number of bags';

  @override
  String get bagsUnit => 'BAGS';

  @override
  String get bagsCount => '42';

  @override
  String get bagsHelp =>
      'Count the bags you unload. Loose items such as e-waste are counted in pieces.';

  @override
  String get handOver => 'Hand over';

  @override
  String get warehouseWeighInstruction =>
      'The Warehouse Incharge checks the load and weighs the vehicle on the weighbridge. You see the weight here when they save it.';

  @override
  String get tripAtWarehouse => 'Trip 1 · at the warehouse';

  @override
  String get waitingStatus => 'Waiting';

  @override
  String get vehicleAtWarehouseSince =>
      'GJ-XX-1234 · at Magdalla since 11:20 am';

  @override
  String get youHandedOver => 'You handed over';

  @override
  String get handedOverTotal => '1,260 kg + 25 pcs · 42 bags';

  @override
  String get waitingWarehouseInstruction =>
      'Handed over at 11:20 am. The Warehouse Incharge is weighing the vehicle; the weighbridge weight shows here when they save it.';

  @override
  String get tripReceived => 'Trip 1 · received';

  @override
  String get receivedStatus => 'Received';

  @override
  String get vehicleAtWarehouse => 'GJ-XX-1234 · Magdalla Warehouse';

  @override
  String get weighbridgeEnteredByWarehouse =>
      'Weighbridge · entered by the warehouse';

  @override
  String get warehouseReceivedTotal => '1,240 kg net + 25 pcs';

  @override
  String get withLoadGross => 'With load (gross)';

  @override
  String get weight8940Kg => '8,940 kg';

  @override
  String get emptyVehicle => 'Empty vehicle';

  @override
  String get weight7700Kg => '7,700 kg';

  @override
  String get netWeight => 'Net weight';

  @override
  String get weight1240Kg => '1,240 kg';

  @override
  String get bagsReceived => 'Bags received';

  @override
  String get eWasteCounted => 'E-Waste (counted)';

  @override
  String get yourCountVsWeighbridge => 'Your count vs the weighbridge';

  @override
  String get yourCount => 'Your count';

  @override
  String get weight1260Kg => '1,260 kg';

  @override
  String get weighbridgeNet => 'Weighbridge net';

  @override
  String get difference => 'Difference';

  @override
  String get weightDifference => '−20 kg (1.6% less)';

  @override
  String get receivedWarehouseInstruction =>
      'Received at 11:42 am by Ramesh Patel, Warehouse Incharge. If the difference looks wrong, raise an issue.';

  @override
  String get supervisorWelcomeBack => 'Welcome back';

  @override
  String get supervisorHeaderSubtitle => 'Thu 22 Oct 2026 · Adajan, Vesu, Pal';

  @override
  String get supervisorOnline => 'You’re Online';

  @override
  String get supervisorLastSynced => 'Last synced 2 min ago';

  @override
  String get supervisorSyncNow => 'Sync Now';

  @override
  String get supervisorNeedsAttention => 'Needs your attention';

  @override
  String get supervisorAttentionSubtitle =>
      'Approve, sort out or check these first';

  @override
  String get supervisorApprovals => 'Approvals';

  @override
  String get supervisorIssues => 'Issues';

  @override
  String get supervisorMyRequests => 'My requests';

  @override
  String get supervisorFlags => 'Flags';

  @override
  String get supervisorCollectionSummary => 'Collection summary';

  @override
  String get supervisorToday => 'Today';

  @override
  String get supervisorYesterday => 'Yesterday';

  @override
  String get supervisorWeek => 'Week';

  @override
  String get supervisorMonth => 'Month';

  @override
  String get supervisorCollectedToday => 'Collected today · 12 of 16 stops';

  @override
  String get supervisorCollectedTotal => '320 kg + 125 pcs';

  @override
  String get supervisorCollected => 'Collected';

  @override
  String get supervisorKg => '0 kg';

  @override
  String get supervisorMissed => 'Missed';

  @override
  String get supervisorCancelled => 'Cancelled';

  @override
  String get supervisorTripsClosed => 'Trips closed';

  @override
  String get supervisorViewFullReport => 'View full report';

  @override
  String get supervisorTodaysTrips => 'Today’s trips';

  @override
  String get supervisorTripsSubtitle => '5 trips today · the next 2 are below';

  @override
  String get supervisorAdajanMorning => 'Adajan Morning';

  @override
  String get supervisorVikramProgress => 'Vikram Singh  •  3 of 8 collected';

  @override
  String get supervisorOwnVehicle => 'Own vehicle';

  @override
  String get supervisorDailyWeekly => 'Daily 5 · Weekly 3';

  @override
  String get supervisorCallDriver => 'Call driver';

  @override
  String get supervisorPalGamMorning => 'Pal Gam Morning';

  @override
  String get supervisorAmitProgress =>
      'Amit Patel  •  0 of 8 recorded in the app';

  @override
  String get supervisorDriverNotSetUp => 'Driver not using app';

  @override
  String get supervisorSeeTripsPlan => 'See trips plan';

  @override
  String get supervisorPickupPoints => 'My pickup points';

  @override
  String get supervisorPickupPointsSubtitle =>
      '79 in Adajan, Vesu, Pal · by category';

  @override
  String get supervisorDaily => 'Daily';

  @override
  String get supervisorWeekly => 'Weekly';

  @override
  String get supervisorBiWeekly => 'Bi-weekly';

  @override
  String get supervisorMonthly => 'Monthly';

  @override
  String get supervisorOnCall => 'On call';

  @override
  String get supervisorQuickActions => 'Quick Actions';

  @override
  String get supervisorUnassignedSources => 'Unassigned sources';

  @override
  String get supervisorManageUnassigned => 'Pickup points with no route yet';

  @override
  String get supervisorViewSource => 'View sources';

  @override
  String get supervisorExtraPickupRequests => 'Extra pickup requests';

  @override
  String get supervisorManageExtraPickup => 'Manage Extra Pickup Sources';

  @override
  String get supervisorViewPickups => 'View Pickups';

  @override
  String get supervisorAskCollectionHead => 'Ask the Collection Head';

  @override
  String get supervisorAskCollectionHeadSubtitle =>
      'Vehicle, labour or pickup point changes';

  @override
  String get supervisorNewRequest => 'New request';

  @override
  String get supervisorSuggestions => 'Suggestions';

  @override
  String get supervisorSuggestionsSubtitle =>
      'Ways to save distance and time (concept)';

  @override
  String get supervisorSeeSuggestions => 'See suggestions';

  @override
  String get supervisorHome => 'Home';

  @override
  String get attentionApprovalRequests => 'Approval requests';

  @override
  String get attentionApprovalSubtitle =>
      'From drivers, IEC Executives and customers';

  @override
  String get attentionToApproveCount => 'To approve 3';

  @override
  String get attentionDoneCount => 'Done 12';

  @override
  String get attentionCorrectionFromDriver => 'Correction · from driver';

  @override
  String get attentionWaiting => 'Waiting';

  @override
  String get attentionHotelRajdhaniStop =>
      'Hotel Rajdhani · Adajan Morning, stop 2';

  @override
  String get attentionDriverCorrectionDetail =>
      'PET Bottles 50 kg → 60 kg. Vikram Singh: “The scale photo shows 60 kg.”';

  @override
  String get attentionSentToday => 'Sent today, 10:05 am';

  @override
  String get attentionDecline => 'Decline';

  @override
  String get attentionApprove => 'Approve';

  @override
  String get attentionExtraPickup => 'Extra pickup';

  @override
  String get attentionAbcPlastic => 'ABC Plastic Manufacture';

  @override
  String get attentionExtraPickupDetail =>
      'Sat 25 Oct, 10 am – 12 pm · about 40 kg · fits Adajan Morning';

  @override
  String get attentionSent21Oct => 'Sent 21 Oct';

  @override
  String get attentionCorrectionFromPickupPoint =>
      'Correction · from pickup point';

  @override
  String get attentionGreenParkSociety => 'Green Park Society';

  @override
  String get attentionPickupPointCorrectionDetail =>
      'Cardboard 20 kg → 25 kg on the 19 Oct pickup';

  @override
  String get attentionSent20Oct => 'Sent 20 Oct';

  @override
  String get attentionCorrectionApproved => 'Correction approved';

  @override
  String get attentionCorrectionApprovedMessage =>
      'Hotel Rajdhani’s record now shows PET Bottles 60 kg. Vikram Singh is told.';

  @override
  String get attentionBackToApprovals => 'Back to approval requests';

  @override
  String get attentionBackToHome => 'Back to home';

  @override
  String get attentionMyRequests => 'My requests';

  @override
  String get attentionToCollectionHead => 'To the Collection Head';

  @override
  String get attentionAll4 => 'All 4';

  @override
  String get attentionWaiting1 => 'Waiting 1';

  @override
  String get attentionApproved2 => 'Approved 2';

  @override
  String get attentionDeclined1 => 'Declined 1';

  @override
  String get attentionVehicleAdajan => 'Vehicle · Adajan Morning';

  @override
  String get attentionVehicleRequestDescription =>
      'A second vehicle on Sat 25 and Sun 26 Oct: Navratri Ground expects about 2 tonnes';

  @override
  String get attentionVehicleRequestResponse =>
      'With Arvind Desai (Collection Head)';

  @override
  String get attentionSentTodayShort => 'Sent today';

  @override
  String get attentionLabourPalGam => 'Labour · Pal Gam Morning';

  @override
  String get attentionLabourRequestDescription =>
      'One more loader for 3 days (20–22 Oct)';

  @override
  String get attentionLabourRequestResponse =>
      'Arvind Desai: “Ramesh Yadav joins from tomorrow.”';

  @override
  String get attentionSent19Oct => 'Sent 19 Oct';

  @override
  String get attentionPauseHotelShivam => 'Pause pickup point · Hotel Shivam';

  @override
  String get attentionPauseRequestDescription =>
      '1 – 10 Nov · closed for renovation';

  @override
  String get attentionPauseRequestResponse =>
      'Arvind Desai: “Approved. The IEC Executive is told.”';

  @override
  String get attentionSent18Oct => 'Sent 18 Oct';

  @override
  String get attentionStartSunriseSchool =>
      'Start pickup point · Sunrise School';

  @override
  String get attentionStartRequestDescription =>
      'Daily from 1 Nov on Punagam FullDay';

  @override
  String get attentionStartRequestResponse =>
      'Arvind Desai: “No room on that trip. Try Rander Evening.”';

  @override
  String get attentionSent16Oct => 'Sent 16 Oct';

  @override
  String get attentionApproved => 'Approved';

  @override
  String get attentionDeclined => 'Declined';

  @override
  String get attentionSuggestions => 'Suggestions';

  @override
  String get attentionSuggestionsSubtitle =>
      'Concept · ideas from GPS, routes and areas';

  @override
  String get attentionAll3 => 'All 3';

  @override
  String get attentionMoveHotelRajdhani =>
      'Move Hotel Rajdhani to Pal Gam Morning';

  @override
  String get attentionMoveHotelDescription =>
      'It is 3.1 km off Adajan Morning; Pal Gam Morning passes its gate';

  @override
  String get attentionMoveHotelRoute => 'Adajan Morning → Pal Gam Morning';

  @override
  String get attentionSaving31Km => 'Less 3.1 km a day';

  @override
  String get attentionReorderAdajan => 'Reorder Adajan Morning';

  @override
  String get attentionReorderDescription =>
      'Visit Om Sweets before Green Park Society';

  @override
  String get attentionReorderSecondary => 'Same stops, shorter path';

  @override
  String get attentionSaving12Min => 'Less 12 min a day';

  @override
  String get attentionCombineFridayRoutes =>
      'Rander and Vesu Evening on Fridays: one vehicle';

  @override
  String get attentionCombineDescription =>
      'Both run under half full on Fridays (310 kg and 280 kg)';

  @override
  String get attentionCombineSecondary => 'Frees GJ-05-EE-1001 on Fridays';

  @override
  String get attentionSavingOneVehicle => 'One vehicle less on Fri';

  @override
  String get attentionLast30Days => 'Last 30 days of GPS';

  @override
  String get attentionDismiss => 'Dismiss';

  @override
  String get attentionApply => 'Apply';

  @override
  String get attentionIssues => 'Issues';

  @override
  String get attentionVehicleBreakdown => 'Vehicle breakdown';

  @override
  String get attentionSourceClosed => 'Source closed';

  @override
  String get attentionRameshDriver => 'Ramesh Ahir (Driver)';

  @override
  String get attentionMohanDriver => 'Mohan laal (Driver)';

  @override
  String get attentionPrakashDriver => 'Prakash Jadav (Driver)';

  @override
  String get attentionVehicleNumber => 'GJ-05-BX-1234';

  @override
  String get attentionDriver => 'Driver';

  @override
  String get attentionRameshAhir => 'Ramesh Ahir';

  @override
  String get attentionContactNumber => 'Contact Number';

  @override
  String get attentionPhoneNumber => '9876543210';

  @override
  String get attentionRoute => 'Route';

  @override
  String get attentionAdajanMorning => 'Adajan Morning';

  @override
  String get attentionReasonFor => 'Reason for ';

  @override
  String get attentionIssueWord => 'Issue';

  @override
  String get attentionIssueReason => 'Reason : No Vehicle Available';

  @override
  String get attentionIssueRemarks =>
      'Remarks : All yard trucks are currently out. Try after 2 PM.';

  @override
  String get flagNothingToCheck => 'Nothing to check';

  @override
  String get flagOctober => 'october';

  @override
  String get flagNothingToCheckSubtitle =>
      'No flags right now. Schedule changes, pauses and pickup points without a route show up here.';

  @override
  String get flagMarkDone => 'Mark done';

  @override
  String get sourcesNavLabel => 'Sources';

  @override
  String get sourcesRoutesNavLabel => 'Route';

  @override
  String get sourcesProfileNavLabel => 'Profile';

  @override
  String get routesTitle => 'Routes';

  @override
  String get routesSubtitle => 'Trips are made from them every day';

  @override
  String get routesSearchHint => 'Search Here...';

  @override
  String get routesEmptyMessage =>
      'No routes yet. Tap + to make your first route';

  @override
  String get routesFilterAll => 'All 4';

  @override
  String get routesFilterOwn => 'Own vehicle 2';

  @override
  String get routesFilterContract => 'Contract vehicle 2';

  @override
  String get routesPalGamMorning => 'Pal Gam Morning';

  @override
  String get routesOwnVehicle => 'Own vehicle';

  @override
  String get routesDriverNotUsingApp => 'Driver not using app';

  @override
  String get routesVehicle5678 => 'GJ-05-BX-5678';

  @override
  String get routesPalGamTime => 'Morning (12:00 PM – 05:00 PM)';

  @override
  String get routesOnRoute => 'On route';

  @override
  String get routesRecordedZero => '0 of 8 recorded in the app';

  @override
  String get routesAdajanMorning => 'Adajan Morning';

  @override
  String get routesDailyWeekly => 'Daily 5 · Weekly 3';

  @override
  String get routesVehicle1234 => 'GJ-05-BX-1234';

  @override
  String get routesAdajanTime => 'Morning (08:00 AM – 02:00 PM)';

  @override
  String get routesPlanned => 'Planned';

  @override
  String get routesCollectedZero => '0 of 8 collected';

  @override
  String get routesPunagamFullDay => 'Punagam FullDay';

  @override
  String get routesContractVehicle => 'Contract vehicle';

  @override
  String get routesDailyMonthly => 'Daily 6 · Monthly 2';

  @override
  String get routesFullDayTime => 'Full Day (08:00 AM – 12:00 PM)';

  @override
  String get routesApproved => 'Approved';

  @override
  String get routesCollectedEight => '8 of 8 collected';

  @override
  String get routesRanderEvening => 'Rander Evening';

  @override
  String get routesWeeklyBiWeekly => 'Weekly 6 · Bi-weekly 2';

  @override
  String get routesVehicle9012 => 'GJ-05-BX-9012';

  @override
  String get routesEveningTime => 'Evening (8 am–8 pm)';

  @override
  String get routesSwitchOff => 'Switch Off';

  @override
  String get supervisorDrawerUserName => 'Kiran Shah';

  @override
  String get supervisorDrawerRole => 'Pickup Supervisor';

  @override
  String get supervisorDrawerUnassignedSources => 'Unassigned sources';

  @override
  String get supervisorDrawerRoutes => 'Routes';

  @override
  String get supervisorDrawerDriversLabour => 'Drivers and labour';

  @override
  String get supervisorDrawerIssues => 'Issues';

  @override
  String get supervisorDrawerExtraPickupRequests => 'Extra pickup requests';

  @override
  String get supervisorDrawerSyncStatus => 'Sync Status';

  @override
  String get supervisorDrawerNotifications => 'Notifications';

  @override
  String get supervisorDrawerHelpSupport => 'Help & Support';

  @override
  String get supervisorDrawerLogout => 'Logout';

  @override
  String get supervisorDrawerPoweredBy => 'Powered by Eco Vision';

  @override
  String get addRouteStep1 => 'Step 1 of 2';

  @override
  String get addRouteStep2 => 'Step 2 of 2';

  @override
  String get addRouteRouteName => 'Route name';

  @override
  String get addRouteRouteNameHint => 'For example, Adajan Morning';

  @override
  String get addRouteWarehouse => 'Warehouse';

  @override
  String get addRouteSelectWarehouse => 'Select warehouse';

  @override
  String get addRouteShift => 'Shift';

  @override
  String get addRouteSelectShift => 'Select Shift';

  @override
  String get addRouteContinue => 'Continue';

  @override
  String get addRouteWarehouseAdajan => 'Adajan Central Warehouse';

  @override
  String get addRouteWarehouseVesu => 'Vesu Storage Hub';

  @override
  String get addRouteWarehouseKatargam => 'Katargam Depot';

  @override
  String get addRouteWarehousePal => 'Pal Sorting Facility';

  @override
  String get addRouteWarehouseUdhna => 'Udhna Industrial Warehouse';

  @override
  String get addRouteShiftMorningEarly => 'Morning · 7 am–3 pm';

  @override
  String get addRouteShiftMorningLate => 'Morning · 2 pm–8 pm';

  @override
  String get addRouteShiftFullDay => 'Full Day (8 am–8 pm)';

  @override
  String get addRouteSelectVehicle => 'Select Vehicle';

  @override
  String get addRouteVehicleLabel => 'Vehicle';

  @override
  String get addRouteVehicleHint => 'Select Vehicle for Pickup';

  @override
  String get addRouteSelectDriver => 'Select Driver';

  @override
  String get addRouteDriverHint => 'Select Driver for Pickup';

  @override
  String get addRouteSelectLabour => 'Select Labour';

  @override
  String get addRouteLabourHint => 'Select Labour';

  @override
  String get addRouteDriverNotFound => 'Driver Not Found';

  @override
  String get addRouteDriverNotFoundHint =>
      'No driver added yet. Tap below to add.';

  @override
  String get addRouteLabourNotFound => 'Labour Not Found';

  @override
  String get addRouteLabourNotFoundHint =>
      'No labour added yet. Tap below to add.';

  @override
  String get addRouteAdd => 'Add';

  @override
  String get addRouteVehicleCompany1001 => 'GJ-05-EE-1001';

  @override
  String get addRouteVehicleCompany1234 => 'GJ-05-BX-1234';

  @override
  String get addRouteCompanyTruck => 'Company truck';

  @override
  String get addRouteCapacity => 'Capacity 3000 kg';

  @override
  String get addRouteDriverVikram => 'Vikram Singh (••• 4321)';

  @override
  String get addRouteDriverSuresh => 'Suresh Kumar (••• 5847)';

  @override
  String get addRouteDriverMahesh => 'Mahesh Parmar (••• 2282)';

  @override
  String get addRouteDriverRakesh => 'Rakesh Sharma (••• 2458)';

  @override
  String get addRouteDriverAmit => 'Amit Patel (••• 9510)';

  @override
  String get addRouteLabourRavi => 'Ravi Bisht (••• 5847)';

  @override
  String get addRouteLabourRam => 'Ram Singh (••• 2282)';

  @override
  String get addRouteLabourRamesh => 'Ramesh Yadav (••• 2458)';

  @override
  String get addRouteLabourArjun => 'Arjun Jatav (••• 9510)';

  @override
  String get addRouteDeactivate => 'Deactivate';

  @override
  String get addRouteDeactivateTitle => 'Deactivate?';

  @override
  String get addRouteDeactivateMessage =>
      'Are you sure you want to deactivate this person?';

  @override
  String get addRouteCancel => 'Cancel';

  @override
  String get addRouteYes => 'Yes';

  @override
  String get addRouteAddNewDriverPrefix => 'Add New ';

  @override
  String get addRouteDriverWord => 'Driver';

  @override
  String get addRouteLabourWord => 'Labour';

  @override
  String get addRouteFullName => 'Full Name';

  @override
  String get addRouteFullNameHint => 'Enter Full Name';

  @override
  String get addRouteMobileNumber => 'Mobile Number';

  @override
  String get addRouteMobileNumberHint => 'Enter Mobile number';

  @override
  String get addRouteCountryCode => '+91';

  @override
  String get addRouteCapturePhoto => 'Capture Photo';

  @override
  String get addRouteSaveSelect => 'Save & Select';

  @override
  String get addRouteFullNameRequired => 'Please enter the full name.';

  @override
  String get addRouteFullNameMinLength =>
      'Full name must be at least 2 characters.';

  @override
  String get addRouteMobileRequired => 'Please enter the mobile number.';

  @override
  String get addRouteMobileInvalid =>
      'Enter a valid 10-digit mobile number starting with 6–9.';

  @override
  String get addRouteReviewShift => 'Morning (8 am–2 pm)';

  @override
  String get addRouteReviewVehicle => 'GJ-05-EE-1001';

  @override
  String get addRouteReviewCompany => '(Company Truck)';

  @override
  String get addRouteReviewDriver => 'Vikram Singh (12345 43210)';

  @override
  String get addRouteReviewLabour => 'Ravi Bisht (23456 58492)';

  @override
  String get addRouteAddToRoute => 'Save route';

  @override
  String get addRouteSavedTitle => 'Route Saved!';

  @override
  String addRouteSavedSubtitle(String route) {
    return '$route is in Routes.';
  }

  @override
  String get sourcesUnassignedTitle => 'Unassigned sources';

  @override
  String get sourcesManageSubtitle => 'Manage collection sources';

  @override
  String get sourcesSearchHint => 'Search sources';

  @override
  String get sourcesTabCount => 'Sources (3)';

  @override
  String get sourcesExtraTabCount => 'Extra Pickups (1)';

  @override
  String get sourcesAdajanTextileSorted => 'Adajan Textile Mill · Sorted';

  @override
  String get sourcesAddressShort => 'U 9, 10, Siddhgiri Tower, B/H Navyug...';

  @override
  String get sourcesMonThuSchedule => 'Mon, Thu · 8–10 am';

  @override
  String get sourcesUnassignedStatus => 'Unassigned';

  @override
  String get sourcesShreeSaiMixed => 'Shree Sai Dairy · Mixed';

  @override
  String get sourcesEmbraneAddress => 'X 3, 10, Embrane Zone, navyug plus...';

  @override
  String get sourcesExceptSunSchedule => 'Except Sun · 9–11 am';

  @override
  String get sourcesShreeSaiSorted => 'Shree Sai Dairy · Sorted';

  @override
  String get sourcesSecondWedSchedule => '2nd Wed of the month · 10–11 am';

  @override
  String get sourcesMahavirSorted => 'Mahavir Paper Mill · Sorted';

  @override
  String get sourcesExtraPickupSchedule => 'Sat 24 Oct · 11 am–12 pm';

  @override
  String get sourcesEmptyMessage => 'No pickup points waiting for a route';

  @override
  String get sourcesAbcTextileMills => 'ABC Textile Mills';

  @override
  String get sourcesShreeSaiDairy => 'Shree Sai Dairy';

  @override
  String get sourcesMahavirPaperMill => 'Mahavir Paper Mill';

  @override
  String get sourcesAddress => 'Address';

  @override
  String get sourcesFullAddress =>
      'U 9, 10, Siddhgiri Tower, B/H Navyug College Rd, Navyug Society, Sangana Society, Adajan, Surat, Gujarat 395009';

  @override
  String get sourcesOpenMaps => 'Open in Google Maps';

  @override
  String get sourcesSchedule => 'Schedule';

  @override
  String get sourcesContactNumber => 'Contact Number';

  @override
  String get sourcesPhone => '9876543210';

  @override
  String get sourcesMaterial => 'Material';

  @override
  String get sourcesSorted => 'Sorted';

  @override
  String get sourcesMixed => 'Mixed';

  @override
  String get sourcesMaterialsList => 'Milk Pouch, Card Board';

  @override
  String get sourcesPickupStatus => 'Pickup Status';

  @override
  String get sourcesAddToRoute => 'Add to route';

  @override
  String get sourcesAdajanMorning => 'Adajan Morning';

  @override
  String get sourcesVehicleGj051824 => 'GJ 05 1824';

  @override
  String get sourcesMorningTime => 'Morning (08:00 AM – 02:00 PM)';

  @override
  String get sourcesAssignedCount => 'Assigned Sources : 2';

  @override
  String get sourcesPalGamMorning => 'Pal Gam Morning';

  @override
  String get sourcesVehicleGj052564 => 'GJ 05 2564';

  @override
  String get sourcesPalGamTime => 'Morning Shift (10:00 AM – 12:00 PM)';

  @override
  String get sourcesVesuEvening => 'Vesu Evening';

  @override
  String get sourcesTimeClashWarning =>
      'Time clash: Adajan Morning reaches here at about 1:30 pm, but the pickup window is 9–11 am.\n4.2 km off the route: about 20 min more on each trip.\nPal Gam Morning passes nearby at 9:40 am.';

  @override
  String get sourcesAddNew => 'Add New';

  @override
  String get sourcesAssignAnyway => 'Assign anyway';

  @override
  String get sourcesAddedToRoute => 'Source Added to Route';

  @override
  String get sourcesAddedMessage =>
      'ABC Textile Mills is now assigned to GJ 05 1824 (Morning Shift).';

  @override
  String get sourcesBackToRequests => 'Back to Requests';

  @override
  String get profileTitle => 'User Profile';

  @override
  String get profileSubtitle => 'Account details & info';

  @override
  String get profileLanguageCode => 'EN';

  @override
  String get profileUserName => 'Kiran Shah';

  @override
  String get profileRole => 'Pickup Supervisor';

  @override
  String get profileAccountInformation => 'Account Information';

  @override
  String get profileMyAreas => 'My areas';

  @override
  String get profileAreasValue => 'Adajan, Vesu, Pal';

  @override
  String get profileMobileNumber => 'Mobile Number';

  @override
  String get profileMobileValue => '+91 98765 43210';

  @override
  String get profileRoleLabel => 'Role';

  @override
  String get profileSessionExpires => 'Session Expires';

  @override
  String get profileSessionValue => 'Expires in 6h 24m';

  @override
  String get profileActions => 'Actions';

  @override
  String get profileSyncData => 'Sync Data';

  @override
  String get profileSyncDataSubtitle => 'Sync your offline data';

  @override
  String get profileAccount => 'Account';

  @override
  String get profileLogout => 'Logout';

  @override
  String get profileLogoutSubtitle => 'Sign out from your account';

  @override
  String get profileSyncOfflineData => 'Sync Offline Data';

  @override
  String get profileChangesNotSent => '3 changes not sent yet';

  @override
  String get profileSyncNow => 'Sync Now';

  @override
  String get profileDataAlreadySynced => 'Data Already Synced';

  @override
  String get profileBack => 'Back';

  @override
  String get profileLogoutQuestion => 'Are you sure you want to log out?';

  @override
  String get profileLogoutMessage =>
      'Any unsynced offline data will remain on this device until your next sign-in.';

  @override
  String get profileSendChangesWarning => 'Send changes to notify drivers';

  @override
  String get profileNo => 'No';

  @override
  String get profileYes => 'Yes';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profileToday => 'Today';

  @override
  String get profileEarlier => 'Earlier';

  @override
  String get profileOfflineMode => 'Offline Mode';

  @override
  String get profileOfflineModeMessage =>
      'No internet connection. Data will sync automatically when Connection Restored.';

  @override
  String get profileJustNow => 'Just now';

  @override
  String get profileNewSourceUnassigned => 'New Source Unassigned';

  @override
  String get profileNewSourceMessage =>
      'Global Garments (Adajan) needs a route assignment.';

  @override
  String get profileTenMinutesAgo => '10 Mins ago';

  @override
  String get profileDriverEscalation => 'Driver Escalation';

  @override
  String get profileDriverEscalationMessage =>
      'Driver Ramesh reported gate entry delay at Pal spot.';

  @override
  String get profileYesterdayTime => 'Yesterday, 11:30 AM';

  @override
  String get profilePickupSkipped => 'Pickup Skipped';

  @override
  String get profilePickupSkippedMessage =>
      'Siddhgiri Traders Skipped collection.';

  @override
  String get profilePickupSkippedTime => '24 Oct, 08:00 AM';

  @override
  String get profileAllCaughtUp => 'All Caught Up!';

  @override
  String get profileNoNotifications =>
      'You have no new notifications. Check back later for system alerts and Admin updates.';

  @override
  String get profileHelpSupport => 'Help & Support';

  @override
  String get profileCallSupport => 'Call Support';

  @override
  String get profileCallSupportSubtitle => 'Available 24/7 for field issues';

  @override
  String get profileInstantHelp => 'Instant Help';

  @override
  String get profileInstantHelpSubtitle => 'Chat with a support agent';

  @override
  String get profileFaqTitle => 'Frequently Asked Questions';

  @override
  String get profileFaqDailyTrips => 'How do daily trips work?';

  @override
  String get profileFaqDailyTripsAnswer =>
      'Generated automatically each morning from your Master Routes.';

  @override
  String get profileFaqSwapDriver => 'How to swap a driver for today?';

  @override
  String get profileFaqSwapDriverAnswer =>
      'Open today\'s route and use the driver edit action.';

  @override
  String get profileFaqUnassigned => 'What is the unassigned sources?';

  @override
  String get profileFaqUnassignedAnswer =>
      'Sources that are not currently attached to a route.';

  @override
  String get profileFaqSkipping => 'What does Skipping a stop do?';

  @override
  String get profileFaqSkippingAnswer =>
      'It records the stop as skipped for the current trip.';

  @override
  String get profileClosedDayArtwork => 'Now Time to\nCLOSED The Day';

  @override
  String get driverProfileUserName => 'Ramesh Kumar';

  @override
  String get driverProfileWarehouseLabel => 'My warehouse';

  @override
  String get driverProfileWarehouseValue => 'Magdalla Warehouse';

  @override
  String get driverProfileDriverCodeLabel => 'Driver code';

  @override
  String get driverProfileDriverCodeValue => 'SUR-DRV-0007';

  @override
  String get driverProfileMobileValue => '+91 98765 43226';

  @override
  String get driverProfileRoleValue => 'Driver';

  @override
  String get driverProfileLogoutWarning =>
      '3 collections not sent yet: sync first';

  @override
  String get dlDriverDirectory => 'Driver Directory';

  @override
  String get dlLabourDirectory => 'Labour Directory';

  @override
  String get dlFilterActive => 'Active';

  @override
  String get dlFilterInactive => 'Inactive';

  @override
  String dlTabDrivers(int count) {
    return 'Driver ($count)';
  }

  @override
  String dlTabLabour(int count) {
    return 'Labour ($count)';
  }

  @override
  String get dlSearchHint => 'Search Here...';

  @override
  String get dlAddDriver => 'Add Driver';

  @override
  String get dlAddLabour => 'Add Labour';

  @override
  String get dlAddLabourer => 'Add labour';

  @override
  String get dlNoDetailsFound => 'No Details Found';

  @override
  String get dlNoPhone => '--';

  @override
  String get dlAddNewDriver => 'Add New Driver';

  @override
  String get dlAddNewLabour => 'Add New Labour';

  @override
  String get dlEditDriver => 'Edit Driver';

  @override
  String get dlEditLabour => 'Edit Labour';

  @override
  String get dlFullName => 'Full Name';

  @override
  String get dlEnterFullName => 'Enter Full Name';

  @override
  String get dlMobileNumber => 'Mobile Number';

  @override
  String get dlEnterMobileNumber => 'Enter Mobile number';

  @override
  String get dlCountryCode => '+91';

  @override
  String get dlProfilePhoto => 'Profile Photo / ID Proof';

  @override
  String get dlCapturePhoto => 'Capture Photo';

  @override
  String get dlCancel => 'Cancel';

  @override
  String get dlDeactivate => 'Deactivate';

  @override
  String get dlEdit => 'Edit';

  @override
  String get supervisorTripsToday => 'Trips today';

  @override
  String get tpTitle => 'Trips plan';

  @override
  String get tpAreas => 'Adajan, Vesu, Pal';

  @override
  String get tpChoiceToday => 'Today';

  @override
  String get tpChoiceTomorrow => 'Tomorrow';

  @override
  String get tpChoiceWeek => 'This week';

  @override
  String get tpDateToday => 'Thu 22 Oct 2026';

  @override
  String get tpDateTomorrow => 'Fri 23 Oct 2026';

  @override
  String get tpDateNoTrips => 'Sun 8 Nov 2026';

  @override
  String tpTripsStops(int trips, int stops) {
    String _temp0 = intl.Intl.pluralLogic(
      trips,
      locale: localeName,
      other: '$trips trips',
      one: '1 trip',
    );
    String _temp1 = intl.Intl.pluralLogic(
      stops,
      locale: localeName,
      other: '$stops stops',
      one: '1 stop',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String tpExtraPickups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count extra pickups',
      one: '1 extra pickup',
    );
    return '$_temp0';
  }

  @override
  String tpSourcePaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources paused',
      one: '1 source paused',
    );
    return '$_temp0';
  }

  @override
  String get tpNoTrips => 'No trips';

  @override
  String get tpStatusOnRoute => 'On route';

  @override
  String get tpStatusApproved => 'Approved';

  @override
  String get tpStatusPlanned => 'Planned';

  @override
  String get tpOwnVehicle => 'Own vehicle';

  @override
  String get tpContractVehicle => 'Contract vehicle';

  @override
  String tpVehicleTag(String plate, String vehicle) {
    return '$plate · $vehicle';
  }

  @override
  String get tpChangedForToday => 'Changed for today';

  @override
  String get tpDriverNotUsingApp => 'Driver not using app';

  @override
  String tpCoverFor(String substitute, String original) {
    return '$substitute (for $original)';
  }

  @override
  String tpTransporterDriver(String transporter, String driver) {
    return '$transporter · Driver $driver';
  }

  @override
  String tpStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$_temp0';
  }

  @override
  String tpDaily(int count) {
    return 'Daily $count';
  }

  @override
  String tpWeekly(int count) {
    return 'Weekly $count';
  }

  @override
  String tpMonthly(int count) {
    return 'Monthly $count';
  }

  @override
  String tpBiWeekly(int count) {
    return 'Bi-weekly $count';
  }

  @override
  String tpOnCall(int count) {
    return 'On call $count';
  }

  @override
  String tpPaused(int count) {
    return '$count paused';
  }

  @override
  String tpCollectedOf(int done, int total) {
    return '$done of $total collected';
  }

  @override
  String tpRecordedOf(int done, int total) {
    return '$done of $total recorded in the app';
  }

  @override
  String tpCollectedMissed(int collected, int missed) {
    return '$collected collected · $missed missed';
  }

  @override
  String tpWeightKg(String kg) {
    return '$kg kg';
  }

  @override
  String get tpCallDriver => 'Call driver';

  @override
  String tpOwnVehicleCount(int count) {
    return 'Own vehicle $count';
  }

  @override
  String tpContractCount(int count) {
    return 'Contract $count';
  }

  @override
  String get tpDay0 => 'Thu 22 Oct · Today';

  @override
  String get tpDay1 => 'Fri 23 Oct';

  @override
  String get tpDay2 => 'Sat 24 Oct';

  @override
  String get tpDay3 => 'Sun 25 Oct';

  @override
  String get tpDay4 => 'Mon 26 Oct';

  @override
  String get tpDay5 => 'Tue 27 Oct';

  @override
  String get tpDay6 => 'Wed 28 Oct';

  @override
  String get tpEmptyTitle => 'No trips on this day';

  @override
  String get tpEmptyMessage =>
      'The warehouse is closed that day (holiday). Pickups due that day move to the next working day or are skipped, as each pickup point’s holiday rule says.';

  @override
  String get rdNext7Days => 'Next 7 Days';

  @override
  String get rdDateToday => 'Thu, 22 Oct 2026';

  @override
  String get rdDateRange => 'Fri 23 Oct – Thu 29 Oct';

  @override
  String rdShift(String time) {
    return 'Morning ($time)';
  }

  @override
  String rdAssignedSources(int count) {
    return 'Assigned Sources : $count';
  }

  @override
  String rdAssignedSourcesPaused(int count, int paused) {
    return 'Assigned Sources : $count ($paused paused)';
  }

  @override
  String rdDriverLine(String name, String phone) {
    return 'Driver : $name ($phone)';
  }

  @override
  String rdLabourLine(String name) {
    return 'Labour : $name';
  }

  @override
  String get rdList => 'List';

  @override
  String get rdMap => 'Map';

  @override
  String get rdFilterAll => 'All';

  @override
  String get rdFilterCollected => 'Collected';

  @override
  String get rdFilterPending => 'Pending';

  @override
  String get rdFilterZeroKg => '0 kg';

  @override
  String get rdFilterMissed => 'Missed';

  @override
  String get rdFilterCancelled => 'Cancelled';

  @override
  String get rdFilterInactive => 'Inactive';

  @override
  String get rdFreqDaily => 'Daily';

  @override
  String get rdFreqWeekly => 'Weekly';

  @override
  String get rdTypeSorted => 'Sorted';

  @override
  String get rdTypeMixed => 'Mixed';

  @override
  String rdStopTitle(String name, String type) {
    return '$name · $type';
  }

  @override
  String rdSchedEveryDay(String time) {
    return 'Every day · $time';
  }

  @override
  String rdSchedDays(String days, String time) {
    return '$days · $time';
  }

  @override
  String rdSchedExceptSun(String time) {
    return 'Except Sun, $time';
  }

  @override
  String rdSchedSecondWed(String time) {
    return 'Second Wed, $time';
  }

  @override
  String rdSchedOnce(String date, String time) {
    return '(Once) $date, $time';
  }

  @override
  String rdSchedPausedTill(String date) {
    return 'Paused till $date';
  }

  @override
  String get rdWeekdayMon => 'Mon';

  @override
  String get rdWeekdayThu => 'Thu';

  @override
  String get rdStatusCollected => 'Collected';

  @override
  String get rdStatusZeroKg => '0 kg';

  @override
  String get rdStatusCancelledBySource => 'Cancelled by source';

  @override
  String get rdStatusNextStop => 'Next stop';

  @override
  String get rdStatusPending => 'Pending';

  @override
  String get rdStatusInactive => 'Inactive';

  @override
  String rdAmountKgPcs(String kg, String pcs) {
    return '$kg kg + $pcs pcs';
  }

  @override
  String get rdNoteNoMaterial => 'No material today';

  @override
  String get rdNoteClosedStocktaking => 'Closed for stock-taking';

  @override
  String get rdNotePausedRenovation => 'Source paused (renovation)';

  @override
  String rdTagCollectedAt(String time) {
    return 'Collected $time';
  }

  @override
  String rdTagVisitedAt(String time) {
    return 'Visited $time';
  }

  @override
  String get rdTagNoteFromDriver => 'Note from driver';

  @override
  String rdTagVoiceNote(String duration) {
    return 'Voice note $duration';
  }

  @override
  String get rdLegendCollected => 'Collected';

  @override
  String get rdLegendZeroKg => '0 kg';

  @override
  String get rdLegendCancelled => 'Cancelled';

  @override
  String get rdLegendNextStop => 'Next stop';

  @override
  String get rdLegendPending => 'Pending';

  @override
  String get rdLegendPaused => 'Paused';

  @override
  String get rdLegendWarehouse => 'Warehouse';

  @override
  String rdMapNext(int number, String name, String time, String distance) {
    return 'Next: $number · $name · $time · $distance away';
  }

  @override
  String get rdMapHint =>
      'Stops in visiting order. The solid line is done; the dashed line is still to go, back to the warehouse. Tap a stop to open it.';

  @override
  String get rdAddedLastHint =>
      'It is added as the last stop. You can change the order on the route\'s page.';

  @override
  String get rdAddSources => 'Add sources';

  @override
  String get sdAddress => 'Address';

  @override
  String get sdSchedule => 'Schedule';

  @override
  String get sdPersonAtPickup => 'Person at the pickup point';

  @override
  String get sdIecExecutive => 'IEC Executive';

  @override
  String get sdRoleManager => 'Manager';

  @override
  String sdContactLine(String name, String role, String phone) {
    return '$name · $role · $phone';
  }

  @override
  String sdIecLine(String name, String phone) {
    return '$name · $phone';
  }

  @override
  String get skTitle => 'Skip this pickup';

  @override
  String get skReasonLabel => 'Reason for Skip';

  @override
  String get skReasonClosed => 'Source closed';

  @override
  String get skReasonHoliday => 'Holiday';

  @override
  String get skReasonVehicle => 'Vehicle unavailable';

  @override
  String get skReasonOther => 'Other';

  @override
  String get skRemarks => 'Remarks';

  @override
  String get skMaxChars => 'Max 150 Characters';

  @override
  String get skConfirm => 'Confirm Skip';

  @override
  String get apToApprove => 'To approve';

  @override
  String get apDone => 'Done';

  @override
  String get apCorrectionDoneDetail =>
      'PET Bottles 50 kg → 60 kg. The stop’s record is changed; Vikram Singh is told.';

  @override
  String get apApprovedToday => 'Approved by you today, 10:20 am';

  @override
  String get apExtraPickupDoneDetail =>
      'Sat 25 Oct, 10 am – 12 pm · about 40 kg · added to Adajan Morning';

  @override
  String get apApproved21Oct => 'Approved by you 21 Oct';

  @override
  String get apStartPickupsFromIec => 'Start pickups · from IEC';

  @override
  String get apGreenLeafNisha => 'Green Leaf Hotel · Nisha Mehta';

  @override
  String get apDeclineReplyDetail =>
      'Your reply: “No room on Adajan Morning until 1 Dec. Ask again then.”';

  @override
  String get apDeclined20Oct => 'Declined by you 20 Oct';

  @override
  String get apDeclineCorrectionTitle => 'Decline the correction';

  @override
  String get apDeclineCorrectionBody =>
      'Vikram Singh sees your reply. The stop stays as recorded.';

  @override
  String get apDeclineCorrectionReply =>
      'The scale photo shows 50 kg. If it was more, ask the gate team to weigh it again.';

  @override
  String get apDeclineExtraTitle => 'Decline the extra pickup';

  @override
  String get apDeclineExtraBody =>
      'ABC Plastic Manufacture sees your reply. No pickup is added.';

  @override
  String get apReplyHint => 'Write your reply';

  @override
  String get apDeclineAndReply => 'Decline and reply';

  @override
  String get apCancel => 'Cancel';

  @override
  String get apExtraApprovedTitle => 'Extra pickup approved';

  @override
  String get apExtraApprovedBody =>
      'ABC Plastic Manufacture is added to Adajan Morning on Sat 25 Oct.';

  @override
  String get rpTitle => 'Collection report';

  @override
  String get rpShare => 'Share';

  @override
  String get rpCollectedToday => 'Collected today';

  @override
  String get rpCollectedYesterday => 'Collected yesterday';

  @override
  String get rpCollectedThisWeek => 'Collected this week';

  @override
  String get rpCollectedThisMonth => 'Collected this month';

  @override
  String get rpCollectedTheseDates => 'Collected on these dates';

  @override
  String rpTotal(String kg, String pcs) {
    return '$kg kg + $pcs pcs';
  }

  @override
  String rpKg(String kg) {
    return '$kg kg';
  }

  @override
  String rpStopsDue(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count stops due',
      one: '$count stop due',
    );
    return '$_temp0';
  }

  @override
  String get rpByRoute => 'By route';

  @override
  String get rpByCategory => 'By pickup category';

  @override
  String get rpStopsToLook => 'Stops to look at';

  @override
  String rpOfStops(int n, String done, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$done of $total stops',
      one: '$done of $total stop',
    );
    return '$_temp0';
  }

  @override
  String rpStops(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count stops',
      one: '$count stop',
    );
    return '$_temp0';
  }

  @override
  String get rpOwn => 'Own';

  @override
  String get rpContract => 'Contract';

  @override
  String get rpCancelledBySource => 'Cancelled by source';

  @override
  String rpNamesMore(String first, String second, String count) {
    return '$first, $second and $count more';
  }

  @override
  String rpNamesPlus(String first, String second, String count) {
    return '$first, $second +$count';
  }

  @override
  String rpCollectedStops(int n, String label, String done, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$label · $done of $total stops',
      one: '$label · $done of $total stop',
    );
    return '$_temp0';
  }

  @override
  String get rpPdfTitle => 'Report PDF';

  @override
  String rpPdfSubtitle(String range) {
    return 'Collection report · $range';
  }

  @override
  String get rpCompany => 'Ecovision Environmental Resources LLP';

  @override
  String rpPdfSupervisor(String name, String period, String range) {
    return 'Pickup Supervisor: $name · $period, $range';
  }

  @override
  String get rpPeriodToday => 'Today';

  @override
  String get rpPeriodYesterday => 'Yesterday';

  @override
  String get rpPeriodThisWeek => 'This week';

  @override
  String get rpPeriodThisMonth => 'This month';

  @override
  String get rpPeriodDates => 'Selected dates';

  @override
  String rpPdfSummary(
    String due,
    String collected,
    String zero,
    String missed,
    String cancelled,
  ) {
    return '$due stops due · Collected $collected · 0 kg $zero · Missed $missed · Cancelled $cancelled';
  }

  @override
  String get rpColRoute => 'Route';

  @override
  String get rpColVehicle => 'Vehicle';

  @override
  String get rpColStops => 'Stops';

  @override
  String get rpColCollected => 'Collected';

  @override
  String get rpColCategory => 'Category';

  @override
  String get rpColOutcome => 'Outcome';

  @override
  String get rpColPickupPoints => 'Pickup points';

  @override
  String rpOf(String done, String total) {
    return '$done of $total';
  }

  @override
  String rpPdfMade(String date, String time) {
    return 'Made $date, $time · Page 1 of 1';
  }

  @override
  String get rpPdfPageHint => 'Page 1 of 1 · pinch to zoom';

  @override
  String get rpSharePdf => 'Share PDF';

  @override
  String get calClear => 'Clear';

  @override
  String get calApply => 'Apply';

  @override
  String get calPrevMonth => 'Previous month';

  @override
  String get calNextMonth => 'Next month';

  @override
  String calSelection(String range, String days) {
    return '$range · $days';
  }

  @override
  String calDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get calPickDates => 'Pick dates';

  @override
  String calMonthLong(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String calMonthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      '12': 'Dec',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String calWeekday(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'M',
      '2': 'T',
      '3': 'W',
      '4': 'T',
      '5': 'F',
      '6': 'S',
      '7': 'S',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get supervisorDrawerCashPayments => 'Cash & payments';

  @override
  String lkRouteDate(String route, String date) {
    return '$route · $date';
  }

  @override
  String get lkNotOnRoute => 'Not on a route';

  @override
  String lkContractVehicle(String plate) {
    return 'Contract vehicle · $plate';
  }

  @override
  String lkOwnVehicle(String name) {
    return 'Own vehicle · driver $name';
  }

  @override
  String get lkExtraPickup => 'Extra pickup';

  @override
  String get lkCalledOffIec => 'Called off by the IEC ahead of time';

  @override
  String lkCalledOffAtStop(String name) {
    return 'Called off at the stop · driver $name';
  }

  @override
  String get lkCalledOffByYou => 'Called off by you';

  @override
  String get lkReasonNotRecorded => 'Not recorded by the driver or the gate';

  @override
  String get lkReasonTripCancelled => 'Its trip was cancelled';

  @override
  String get lkReasonNoRoute => 'No route that day';

  @override
  String get lkReasonTakenOff => 'Taken off the trip and not put on another';

  @override
  String get lkReasonClosedToday => 'Closed today';

  @override
  String get lkReasonHoliday => 'Holiday';

  @override
  String get lkReasonShifted => 'Shifted to another day';

  @override
  String get lkReasonNoMaterial => 'No material';

  @override
  String get lkReasonNoMaterialToday => 'No material today';

  @override
  String get lkReasonClosed => 'Closed';

  @override
  String get lkReasonRefused => 'Refused to give';

  @override
  String get lkReasonVehicleFull => 'Vehicle full';

  @override
  String get lkEmpty => 'Nothing to look at for these dates';

  @override
  String calWeekdayShort(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'Mon',
      '2': 'Tue',
      '3': 'Wed',
      '4': 'Thu',
      '5': 'Fri',
      '6': 'Sat',
      '7': 'Sun',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get isTypeSourceProblem => 'Problem at the source';

  @override
  String isDriverRole(String name) {
    return '$name (Driver)';
  }

  @override
  String isRaised(String time) {
    return 'Raised $time';
  }

  @override
  String get isOpen => 'Open';

  @override
  String get isEscalated => 'Escalated';

  @override
  String get isResolved => 'Resolved';

  @override
  String get isTypeLabel => 'Type :';

  @override
  String get isDriverNote => 'Driver’s note :';

  @override
  String get isBy => 'By :';

  @override
  String isByValue(String name, String time) {
    return '$name · $time';
  }

  @override
  String get isWhatWasDone => 'What was done :';

  @override
  String get isTold => 'Told :';

  @override
  String isToldValue(String name) {
    return 'The office and $name (IEC).';
  }

  @override
  String get isEscalate => 'Escalate';

  @override
  String get isMarkResolved => 'Mark resolved';

  @override
  String get isSheetTitle => 'Mark as resolved';

  @override
  String get isSheetBody =>
      'Say what was done. The driver and the office see it.';

  @override
  String get isWhatWasDoneLabel => 'What was done';

  @override
  String get isEscalateTitle => 'Escalate this issue?';

  @override
  String get isEscalateBody =>
      'The office and the source’s IEC are told, and it shows as Escalated. Use it when you cannot sort it out yourself.';

  @override
  String get isResolvedToastTitle => 'Issue Resolved!';

  @override
  String isResolvedToastBody(String name) {
    return '$name is told.';
  }

  @override
  String get isEscalatedToastTitle => 'Issue Escalated!';

  @override
  String get isEscalatedToastBody =>
      'The office and the source’s IEC are told.';

  @override
  String get tpStatusExpected => 'Expected';

  @override
  String get tpExpectedInfo =>
      'Trips are made the day before. This is what the routes and the pickups due that day add up to; the team can still change.';

  @override
  String tpExtra(int count) {
    return 'Extra $count';
  }

  @override
  String tpTodaySuffix(String date) {
    return '$date · Today';
  }

  @override
  String tpWarehouseClosed(String date) {
    return '$date · Warehouse closed';
  }

  @override
  String get tpNoTripsHoliday => 'No trips · warehouse holiday';

  @override
  String get rdTripDetails => 'Trip details';

  @override
  String get rdThisTrip => 'This trip';

  @override
  String rdStarted(String time) {
    return 'Started $time (Start trip)';
  }

  @override
  String get rdLabourNone => 'None';

  @override
  String get rdAtWarehouse => 'At the warehouse';

  @override
  String get rdWeighbridge => 'Weighbridge net :';

  @override
  String get rdDriversTotal => 'Driver’s total :';

  @override
  String get rdBagsReceived => 'Bags received :';

  @override
  String get rdApprovedBy => 'Approved by :';

  @override
  String rdDriversTotalValue(String kg, String diff, String pct) {
    return '$kg kg · difference $diff kg ($pct%)';
  }

  @override
  String rdApprovedByValue(String name, String time) {
    return '$name · $time';
  }

  @override
  String rdTagGate(String time) {
    return 'Entered at gate · $time';
  }

  @override
  String get rdStatusMissed => 'Missed';

  @override
  String get rdNoteNotRecorded => 'Not recorded by the driver';

  @override
  String get rdNoteNoMaterialDriver => 'No material, per the driver';

  @override
  String get rdNoteAskedToSkip => 'Asked to skip today';

  @override
  String rdNextVisits(String dates) {
    return 'Next: $dates';
  }

  @override
  String rdEveryDayVisits(String count) {
    return 'Every day · $count visits';
  }

  @override
  String get rdStatusApprovedTrip => 'Approved';

  @override
  String raOnRouteTitle(String route) {
    return '$route · on route';
  }

  @override
  String get raOnRouteBody =>
      'The trip has started, so its team and stops can’t change.';

  @override
  String get raCompleteTrip => 'Complete trip for the driver';

  @override
  String get raCompleteTripBody => 'The driver can’t finish it in the app';

  @override
  String get raAskHeadBody => 'Need another vehicle or more labour';

  @override
  String raPlannedTitle(String route) {
    return '$route · planned';
  }

  @override
  String get raPlannedBody =>
      'The trip hasn’t started, so you can still change it.';

  @override
  String get raChangeTeam => 'Change driver or labour';

  @override
  String get raChangeTeamBody =>
      'Pick another driver or labourer for this trip';

  @override
  String get raMoveStops => 'Move stops to another trip';

  @override
  String get raMoveStopsBody => 'Send some pickups to a different trip';

  @override
  String get raSwitchOff => 'Switch off this trip';

  @override
  String get raSwitchOffBody => 'No trip that day; its pickups are skipped';

  @override
  String get sdTitle => 'Stop detail';

  @override
  String get sdRoute => 'Route';

  @override
  String get sdDue => 'Due';

  @override
  String get sdOnTrip => 'On the trip';

  @override
  String sdStopOf(String number, String total) {
    return 'Stop $number of $total';
  }

  @override
  String sdStopOfDistance(String number, String total, String km) {
    return 'Stop $number of $total · $km km from the last stop';
  }

  @override
  String sdDueToday(String time) {
    return 'Today · $time';
  }

  @override
  String sdDueOn(String date, String time) {
    return '$date · $time';
  }

  @override
  String get sdCallPerson => 'Call the person at the pickup point';

  @override
  String get sdTripStartedNote =>
      'The trip has started. The driver records what happens at this stop.';

  @override
  String get sdSkipThisPickup => 'Skip this pickup';

  @override
  String sdRouteVehicle(String route, String plate, String vehicle) {
    return '$route · $plate · $vehicle';
  }

  @override
  String sdRoutePlanned(String route, String date, String plate) {
    return '$route · $date · $plate';
  }

  @override
  String get sdOwnVehicleLower => 'own vehicle';

  @override
  String get sdContractVehicleLower => 'contract vehicle';

  @override
  String get sdRoleOwner => 'Owner';

  @override
  String get skReasonSourceAsked => 'Source asked';

  @override
  String get skReasonCapacity => 'Capacity full at warehouse';

  @override
  String get skReasonShift => 'Not enough time in shift';

  @override
  String get skPickupSkippedTitle => 'Pickup Skipped!';

  @override
  String skPickupSkippedBody(String name, String date, String next) {
    return '$name is off $date’s trip. Next visit: $next.';
  }

  @override
  String get rdDateTomorrow => 'Fri, 23 Oct 2026';

  @override
  String get rdFreqMonthly => 'Monthly';

  @override
  String rdSchedFirstOfMonth(String time) {
    return '1st of the month · $time';
  }

  @override
  String get sdRoleStoreManager => 'Store manager';

  @override
  String get sdRoleOffice => 'Office';

  @override
  String sdRouteVehicleTransport(
    String route,
    String plate,
    String vehicle,
    String transport,
  ) {
    return '$route · $plate · $vehicle ($transport)';
  }

  @override
  String sxCollectedTitle(String amount) {
    return 'Collected · $amount';
  }

  @override
  String get sxCollectedAt => 'Collected at';

  @override
  String get sxVisitedAt => 'Visited at';

  @override
  String sxAtDate(String time, String date) {
    return '$time · $date';
  }

  @override
  String sxFromSlip(String time, String date) {
    return '$time · $date (from the driver’s slip)';
  }

  @override
  String get sxDataEntry => 'Data entry';

  @override
  String sxByDriverApp(String name, String time) {
    return 'By $name (driver), in the app · $time';
  }

  @override
  String sxByGate(String name, String time) {
    return 'By $name (back office), at the gate · $time';
  }

  @override
  String get sxEnteredApp => 'Entered in the app';

  @override
  String get sxEnteredGate => 'Entered at gate';

  @override
  String get sxGps => 'GPS location';

  @override
  String sxGpsValue(String coords, String meters) {
    return '$coords · $meters m from the pickup point';
  }

  @override
  String get sxGpsNotRecorded =>
      'Not recorded (entered at the gate, not at the source)';

  @override
  String get sxLocationMatched => 'Location matched';

  @override
  String get sxViewOnMap => 'View on map';

  @override
  String get sxNoteFromDriver => 'Note from driver';

  @override
  String sxQuoted(String text) {
    return '“$text”';
  }

  @override
  String get sxCollectedItems => 'Collected items';

  @override
  String get sxCollected => 'Collected';

  @override
  String get sxKg => 'KG';

  @override
  String get sxPcs => 'PCS';

  @override
  String get sxKgBlock => 'KG Block';

  @override
  String get sxPcsBlock => 'PCS Block';

  @override
  String get sxTotalCollected => 'Total Collected';

  @override
  String sxTotalKg(String amount) {
    return '$amount KG.';
  }

  @override
  String sxTotalPcs(String amount) {
    return '$amount PCS';
  }

  @override
  String get sxZeroTitle => '0 kg · No material today';

  @override
  String get sxPhotoFromDriver => 'Photo from the driver';

  @override
  String get sxAddExtra => 'Add an extra pickup';

  @override
  String get sxAddExtraTomorrow => 'Add an extra pickup tomorrow';

  @override
  String get sxCallDriver => 'Call the driver';

  @override
  String get sxMissedTitle => 'Missed · not recorded';

  @override
  String get sxWhatHappened => 'What happened';

  @override
  String sxMissedBody(String warehouse, String time) {
    return 'The trip reached $warehouse at $time, but neither the driver nor the gate recorded this stop.';
  }

  @override
  String get sxVehicleDriver => 'Vehicle and driver';

  @override
  String sxVehicleDriverValue(
    String plate,
    String driver,
    String transport,
    String phone,
  ) {
    return '$plate · $driver ($transport) · $phone';
  }

  @override
  String get sxReason => 'Reason';

  @override
  String get sxCalledOffBy => 'Called off by';

  @override
  String sxCalledOffValue(String source, String iec, String when) {
    return '$source (source), through $iec (IEC) · $when';
  }

  @override
  String get sxNextPickup => 'Next pickup';

  @override
  String sxPausedTitle(String range) {
    return 'Paused $range';
  }

  @override
  String get sxReasonRenovation => 'Renovation';

  @override
  String get sxAskedBy => 'Asked by';

  @override
  String sxAskedByValue(String date, String iec) {
    return 'The source, on $date · approved by $iec (IEC)';
  }

  @override
  String get sxWhatHappens => 'What happens';

  @override
  String sxPausedBody(String date) {
    return 'Not on any trip until the pause ends. The next pickup is $date.';
  }

  @override
  String get sxAskRestart => 'Ask to restart pickups';

  @override
  String get exDateLabel => 'Pickup date';

  @override
  String get exAmountLabel => 'About how much? (kg)';

  @override
  String get exSubmit => 'Add extra pickup';

  @override
  String get exAddedTitle => 'Extra pickup added';

  @override
  String get exBackToStop => 'Back to the stop';

  @override
  String taSheetTitle(String route, String date) {
    return '$route · $date';
  }

  @override
  String get taSheetBody =>
      'Changes here are for this trip only. The route stays as it is.';

  @override
  String get taChangeTeamBody => 'Someone is absent today';

  @override
  String get taMoveStops => 'Move stops to another vehicle';

  @override
  String get taMoveStopsBody => 'Breakdown, or the vehicle isn’t available';

  @override
  String get taCancelTrip => 'Cancel this trip';

  @override
  String taCancelTripBody(String date) {
    return 'No trip on $date. The route stays on.';
  }

  @override
  String get taSwitchOffRoute => 'Switch off the route';

  @override
  String get taSwitchOffRouteBody => 'No trips until you switch it on';

  @override
  String get ctTitle => 'Change for this trip';

  @override
  String get ctInfo =>
      'Only this trip changes. The route keeps its own team. To change the team for good, edit the route.';

  @override
  String get ctOnRoute => 'On the route';

  @override
  String get ctDriver => 'Driver';

  @override
  String get ctVehicle => 'Vehicle';

  @override
  String get ctLabour => 'Labour';

  @override
  String get ctAbsent => 'Absent';

  @override
  String ctPerson(String name, String tail) {
    return '$name (••• $tail)';
  }

  @override
  String ctPersonNote(String person, String note) {
    return '$person · $note';
  }

  @override
  String get ctVehicleUnavailable => 'Vehicle unavailable';

  @override
  String ctReplacesPlain(String name) {
    return 'Replaces $name';
  }

  @override
  String ctClash(String name, String route, String time) {
    return 'Clash: $name is also on $route, $time.';
  }

  @override
  String ctSavedTeamBody(String date) {
    return 'The change is saved for $date.';
  }

  @override
  String ctChangeLine(String what, String now, String before) {
    return '$what: $now for $before';
  }

  @override
  String ctReasonLine(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get ctChangedStops => 'Changed for this trip only.';

  @override
  String dlAddDriverTo(String warehouse) {
    return 'Add driver to $warehouse';
  }

  @override
  String dlAddLabourTo(String warehouse) {
    return 'Add labour to $warehouse';
  }

  @override
  String get liveNoTripMessage =>
      'No trip has been put for you today. You’ll get a message when one is added.';

  @override
  String liveNoTripMessageFrom(String name) {
    return '$name hasn’t put you on a trip today. You’ll get a message when one is added.';
  }

  @override
  String livePickupPointsNoArea(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pickup points · by category',
      one: '1 pickup point · by category',
    );
    return '$_temp0';
  }

  @override
  String get ctDriverForTrip => 'Driver for this trip';

  @override
  String get ctLabourForTrip => 'Labour for this trip';

  @override
  String ctReplaces(String name) {
    return 'Replaces $name (absent)';
  }

  @override
  String get ctNoChange => 'No change';

  @override
  String get ctFreeToday => 'Free';

  @override
  String get ctReason => 'Reason';

  @override
  String get ctOther => 'Other';

  @override
  String get ctSave => 'Save for this trip';

  @override
  String ctFreeOn(String date, String time) {
    return 'Free on $date, $time';
  }

  @override
  String get ctBusyAtTime => 'Busy at this time';

  @override
  String ctFreeUntil(String route, String time) {
    return '$route, $time: free until then';
  }

  @override
  String ctBusy(String route, String time) {
    return 'Busy: $route, $time';
  }

  @override
  String get ctBusyDriverNote =>
      'You can still choose a busy driver. The app warns you about the clash.';

  @override
  String get ctBusyLabourNote =>
      'You can still choose a busy labour. The app warns you about the clash.';

  @override
  String get ctSavedTitle => 'Saved for this trip!';

  @override
  String ctSavedBody(String name, String date) {
    return '$name drives on $date. Both drivers are told.';
  }

  @override
  String rdChangedOnlyTrip(String driver, String absent) {
    return 'Driver: $driver for $absent (absent). Only this trip.';
  }

  @override
  String rdChangedTomorrow(String driver, String absent) {
    return 'Driver: $driver for $absent (absent). Tomorrow the route’s own team is back.';
  }

  @override
  String rdForPerson(String name) {
    return 'for $name';
  }

  @override
  String rdTodayForPerson(String name) {
    return 'today, for $name';
  }

  @override
  String get rdStatusCancelled => 'Cancelled';

  @override
  String get rdStatusSwitchedOff => 'Switched off';

  @override
  String rdShiftEvening(String time) {
    return 'Evening ($time)';
  }

  @override
  String get msTitle => 'Move stops';

  @override
  String get msWhy => 'Why?';

  @override
  String get msBreakdown => 'Breakdown';

  @override
  String get msVehicleNa => 'Vehicle not available';

  @override
  String get msDriverAbsent => 'Driver absent';

  @override
  String get msMoveTo => 'Move to';

  @override
  String msTripLine(String plate, String driver, String time) {
    return '$plate · $driver · $time';
  }

  @override
  String get msContract => 'Contract';

  @override
  String msStopsToMove(int count) {
    return 'Stops to move ($count ticked)';
  }

  @override
  String msStopLine(String name, String frequency, String time) {
    return '$name · $frequency · $time';
  }

  @override
  String get msHint =>
      'The stops join the end of the chosen trip. Moving every stop cancels this trip.';

  @override
  String msMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move $count stops',
      one: 'Move 1 stop',
    );
    return '$_temp0';
  }

  @override
  String msMovedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stops Moved',
      one: '1 Stop Moved',
    );
    return '$_temp0';
  }

  @override
  String msMovedBody(String names, String trip, String date) {
    return '$names are now at the end of $trip ($date). Both drivers are told.';
  }

  @override
  String msAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String msOpenTrip(String trip) {
    return 'Open $trip’s trip';
  }

  @override
  String get msBackToTrip => 'Back to the trip';

  @override
  String get ahSubtitle => 'Nothing changes until they approve';

  @override
  String get ahWhat => 'What do you need?';

  @override
  String get ahForTrip => 'For a trip';

  @override
  String get ahVehicle => 'Vehicle';

  @override
  String get ahLabour => 'Labour';

  @override
  String get ahForPoint => 'For a pickup point';

  @override
  String get ahChangeDetails => 'Change details';

  @override
  String get ahStartPickups => 'Start pickups';

  @override
  String get ahStopPickups => 'Stop pickups';

  @override
  String get ahPausePickups => 'Pause pickups';

  @override
  String get ahFor => 'For';

  @override
  String get ahDates => 'Dates';

  @override
  String get ahDetails => 'Details and reason';

  @override
  String ahRouteLine(String route, String plate) {
    return '$route · $plate';
  }

  @override
  String get ahInfo =>
      'Goes to Arvind Desai (Collection Head). They answer in the web panel; you see the reply in My requests.';

  @override
  String get ahSend => 'Send request';

  @override
  String get ahWhich => 'Which trip or route?';

  @override
  String get ahWhichPoint => 'Which pickup point?';

  @override
  String get ahYourRoutes => 'Your routes';

  @override
  String get ahYourPoints => 'Your pickup points';

  @override
  String ahRouteOption(String plate, String vehicle, String time) {
    return '$plate · $vehicle · $time';
  }

  @override
  String get ahSheetNote =>
      'For a pickup point request, this list shows your pickup points instead.';

  @override
  String get ahSheetNotePoint =>
      'For a trip request, this list shows your routes instead.';

  @override
  String get ahSentTitle => 'Request sent';

  @override
  String get ahSentBody =>
      'Arvind Desai (Collection Head) answers in the web panel. You see the reply in My requests.';

  @override
  String get ahSeeRequests => 'See my requests';

  @override
  String get ahBackHome => 'Back to home';

  @override
  String ahDayRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get cxTitle => 'Cancel this trip?';

  @override
  String cxBody(String route, String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$route won’t run on $date. Its $count stops go to Unassigned for that day.',
      one:
          '$route won’t run on $date. Its 1 stop goes to Unassigned for that day.',
    );
    return '$_temp0';
  }

  @override
  String get cxKeep => 'Keep the trip';

  @override
  String get cxConfirm => 'Cancel trip';

  @override
  String get cxDoneTitle => 'Trip Cancelled!';

  @override
  String cxDoneBody(String route, String date, String driver) {
    return '$route won’t run on $date. $driver is told.';
  }

  @override
  String cxNote(String reason, int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'This trip is cancelled ($reason). Its $count stops are in Unassigned for $date.',
      one:
          'This trip is cancelled ($reason). Its 1 stop is in Unassigned for $date.',
    );
    return '$_temp0';
  }

  @override
  String get soTitle => 'Switch off the route?';

  @override
  String soBody(String route, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$route makes no trips until you switch it on. Its $count pickup points go to Unassigned.',
      one:
          '$route makes no trips until you switch it on. Its 1 pickup point goes to Unassigned.',
      zero: '$route makes no trips until you switch it on.',
    );
    return '$_temp0';
  }

  @override
  String get soConfirm => 'Switch off';

  @override
  String get soDoneTitle => 'Route Switched Off!';

  @override
  String soDoneBody(String route) {
    return '$route makes no trips until you switch it on.';
  }

  @override
  String soEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Switched off. No trips are made; its $count pickup points show in Unassigned until you switch it on.',
      one:
          'Switched off. No trips are made; its 1 pickup point shows in Unassigned until you switch it on.',
    );
    return '$_temp0';
  }

  @override
  String get soNoTrips => 'No trips';

  @override
  String get soSwitchOn => 'Switch on this route';

  @override
  String get onTitle => 'Switch on the route?';

  @override
  String onBody(String route) {
    return '$route makes trips again from its pickups. The team is checked first.';
  }

  @override
  String get onConfirm => 'Switch on';

  @override
  String get onDoneTitle => 'Route Switched On!';

  @override
  String onDoneBody(String route) {
    return '$route makes trips again from today.';
  }

  @override
  String get routesSwitchedOff => 'Switched off';

  @override
  String get routesNoTripsUntilOn => 'No trips until switched on';

  @override
  String get rdFreqOnCall => 'On call';

  @override
  String rdSchedCalledIn(String time) {
    return 'Called in · today $time';
  }

  @override
  String rdNotUsingAppBody(String driver, String time) {
    return '$driver hasn’t started the trip in the app. The shift started at $time.';
  }

  @override
  String rdMoreStopsPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count more stops, all still pending',
      one: 'and 1 more stop, still pending',
    );
    return '$_temp0';
  }

  @override
  String rdSchedEveryDayExceptSun(String time) {
    return 'Every day except Sun · $time';
  }

  @override
  String get dlNoInactiveDrivers => 'No inactive drivers';

  @override
  String get dlNoInactiveLabour => 'No inactive labour';

  @override
  String get dlIdNumberLabel => 'ID number (Aadhaar or Voter ID)';

  @override
  String get dlIdNumberHint => 'e.g. 1234 5678 9012';

  @override
  String get dlProfilePhotoLabel => 'Profile photo';

  @override
  String get dlIdProofPhoto => 'ID proof photo';

  @override
  String get dlBothOptional => 'Both optional.';

  @override
  String get dlSave => 'Save';

  @override
  String get dlFullNameLower => 'Full name';

  @override
  String get dlMobileLower => 'Mobile number';

  @override
  String get dlIdNumber => 'ID number';

  @override
  String get dlAddedOn => 'Added on';

  @override
  String get dlReactivate => 'Reactivate';

  @override
  String get dlDeactivateDriverTitle => 'Deactivate driver?';

  @override
  String get dlDeactivateLabourTitle => 'Deactivate labour?';

  @override
  String dlDeactivateBody(String name, String warehouse) {
    return '$name is taken off $warehouse and can’t be put on its routes. You can reactivate them later.';
  }

  @override
  String get dlReactivateDriverTitle => 'Reactivate driver?';

  @override
  String get dlReactivateLabourTitle => 'Reactivate labour?';

  @override
  String dlReactivateBody(String name, String warehouse) {
    return '$name is back at $warehouse and can be put on its routes again.';
  }

  @override
  String get dlInUseTitle => 'Can’t deactivate yet';

  @override
  String dlInUseDriverBody(String name, String route) {
    return '$name drives $route. Change the route’s driver first, then deactivate.';
  }

  @override
  String dlInUseLabourBody(String name, String route) {
    return '$name works on $route. Change the route’s labour first, then deactivate.';
  }

  @override
  String get dlOk => 'OK';

  @override
  String get dlDriverDeactivated => 'Driver Deactivated!';

  @override
  String get dlLabourDeactivated => 'Labour Deactivated!';

  @override
  String get dlDriverReactivated => 'Driver Reactivated!';

  @override
  String get dlLabourReactivated => 'Labour Reactivated!';

  @override
  String dlOffWarehouse(String name, String warehouse) {
    return '$name is off $warehouse.';
  }

  @override
  String dlBackAtWarehouse(String name, String warehouse) {
    return '$name is back at $warehouse.';
  }

  @override
  String fgTimeClashLine(String arrive, String ends) {
    return 'Time clash · gets there about $arrive, the window ends at $ends';
  }

  @override
  String fgOffRouteLine(String km, String route) {
    return 'Off the route · $km km from $route';
  }

  @override
  String fgScheduleLine(String schedule) {
    return 'Schedule changed · now $schedule';
  }

  @override
  String fgPausedLine(String dates, String reason) {
    return 'Source paused · $dates, $reason';
  }

  @override
  String get fgNewSourceLine => 'New source, no route yet';

  @override
  String fgExtraLine(String date) {
    return 'Extra pickup, no route · $date';
  }

  @override
  String fgMovedLine(String area) {
    return 'Source moved to you · $area';
  }

  @override
  String get fgTimeClash => 'Time clash';

  @override
  String get fgOffRoute => 'Off the route';

  @override
  String get fgScheduleChanged => 'Schedule changed';

  @override
  String get fgSourcePaused => 'Source paused';

  @override
  String get fgNewSource => 'New source, no route';

  @override
  String get fgExtraPickup => 'Extra pickup, no route';

  @override
  String get fgSourceMoved => 'Source moved to you';

  @override
  String get fgRoute => 'Route';

  @override
  String get fgPickupWindow => 'Pickup window';

  @override
  String get fgTripGetsThere => 'The trip gets there';

  @override
  String get fgDistance => 'Distance';

  @override
  String get fgExtraTime => 'Extra time';

  @override
  String get fgWas => 'Was';

  @override
  String get fgNow => 'Now';

  @override
  String get fgFrom => 'From';

  @override
  String get fgPaused => 'Paused';

  @override
  String get fgReason => 'Reason';

  @override
  String get fgSchedule => 'Schedule';

  @override
  String get fgExtraPickupLabel => 'Extra pickup';

  @override
  String get fgWhy => 'Why';

  @override
  String get fgWhatToDo => 'What to do';

  @override
  String fgRouteVehicle(String route, String plate) {
    return '$route · $plate';
  }

  @override
  String fgArrivalLate(String time, String minutes) {
    return 'About $time, $minutes min after the window';
  }

  @override
  String fgKmOffRoute(String km) {
    return '$km km off the route';
  }

  @override
  String fgMinutesMore(String minutes) {
    return 'About $minutes min more on each trip';
  }

  @override
  String get fgReasonRenovation => 'Renovation';

  @override
  String get fgReasonRenovationLower => 'renovation';

  @override
  String get fgNoneYet => 'None yet';

  @override
  String fgExtraValue(String date, String time, String kg) {
    return '$date · $time · about $kg kg';
  }

  @override
  String fgAreaNowYours(String area) {
    return 'The $area area is now yours';
  }

  @override
  String get fgDoTimeClash =>
      'Move it earlier in the stop order, or onto a trip that gets there sooner.';

  @override
  String get fgDoOffRoute =>
      'Keep it if the extra time is fine, or move it to a route that passes nearby.';

  @override
  String fgDoSchedule(String route) {
    return 'Check that $route still reaches it on the new days and in the new time.';
  }

  @override
  String fgDoPaused(String date) {
    return 'Nothing to change. It stays off every trip until the pause ends. The next pickup is $date.';
  }

  @override
  String get fgDoNewSource => 'Add it to a route so its pickups get on a trip.';

  @override
  String get fgDoExtra =>
      'Add the pickup point to a route so Saturday’s pickup gets on a trip.';

  @override
  String get fgDoMoved =>
      'Its pickups are yours from now on. Add it to one of your routes.';

  @override
  String get fgClosesByItself =>
      'This flag closes by itself once it is on a route.';

  @override
  String get fgOpenRoutes => 'Open your routes';

  @override
  String get fgCheckRoute => 'Check the route';

  @override
  String get fgAddToRoute => 'Add to a route';

  @override
  String get fgDoneTitle => 'Flag marked done';

  @override
  String fgDoneBody(String name) {
    return '$name is off your list';
  }

  @override
  String fgSecondWed(String time) {
    return '2nd Wed of the month · $time';
  }

  @override
  String get cpTitle => 'Cash & Payments';

  @override
  String get cpCashInHand => 'Cash in hand';

  @override
  String get cpPaidThisWeek => 'Paid this week';

  @override
  String get cpRequestCash => 'Request cash';

  @override
  String get cpPointsToPay => 'Pickup points to pay';

  @override
  String cpPointsOwed(int count, String amount) {
    return '$count are owed $amount in all. Pay them from your cash in hand.';
  }

  @override
  String get cpSeeWhoToPay => 'See who to pay';

  @override
  String get cpRecentActivity => 'Recent activity';

  @override
  String get cpPaymentsTab => 'Payments';

  @override
  String get cpCashRequestsTab => 'Cash requests';

  @override
  String get cpToday => 'Today';

  @override
  String cpWhen(String day, String time) {
    return '$day • $time';
  }

  @override
  String get cpWaiting => 'Waiting for the office';

  @override
  String get cpAdded => 'Added to your cash';

  @override
  String get cpRejected => 'Rejected by the office';

  @override
  String cpAskedSent(String asked, String sent) {
    return 'You asked for $asked. The office sent $sent.';
  }

  @override
  String cpOfficeSaid(String text) {
    return 'Office: “$text”';
  }

  @override
  String get cpTagCash => 'Cash';

  @override
  String cpTagUpiRef(String ref) {
    return 'UPI · ref $ref';
  }

  @override
  String get cpTagBank => 'Bank transfer';

  @override
  String get cpAmountLabel => 'Amount (₹)';

  @override
  String get cpReason => 'Reason';

  @override
  String cpMaxChars(int count) {
    return 'Max $count characters';
  }

  @override
  String get cpRequestInfo =>
      'Added to your cash in hand once the office approves.';

  @override
  String get cpSendRequest => 'Send request';

  @override
  String get cpRequestSent => 'Request sent';

  @override
  String cpRequestSentBody(String amount) {
    return 'Your request for $amount is with the office. You see the answer under Cash & Payments.';
  }

  @override
  String get cpBackToCash => 'Back to Cash & Payments';

  @override
  String cpOwedHold(String owed, String hold) {
    return '$owed owed · you hold $hold';
  }

  @override
  String get cpSearchHint => 'Search by name or area';

  @override
  String get cpFilterAll => 'All';

  @override
  String get cpFilterDueToday => 'Due today';

  @override
  String cpDueOn(String date) {
    return 'Due $date';
  }

  @override
  String cpPointTitle(String name, String type) {
    return '$name · $type';
  }

  @override
  String cpPerKg(String amount) {
    return 'Per kg $amount';
  }

  @override
  String cpFixed(String amount) {
    return 'Fixed $amount';
  }

  @override
  String get cpPerItem => 'Per item';

  @override
  String cpWeeklyOn(String day) {
    return 'weekly on $day';
  }

  @override
  String get cpMonthly30th => 'monthly on the 30th';

  @override
  String get cpMonthlyLastDay => 'monthly, last day';

  @override
  String get cpMethodCash => 'cash';

  @override
  String get cpMethodUpi => 'UPI';

  @override
  String get cpMethodBank => 'bank';

  @override
  String cpTermsLine(String rate, String schedule, String method) {
    return '$rate · $schedule · $method';
  }

  @override
  String cpOwed(String amount) {
    return 'Owed $amount';
  }

  @override
  String cpOwedLastPaid(String amount, String date) {
    return 'Owed $amount · last paid $date';
  }

  @override
  String cpPayTitle(String name) {
    return 'Pay $name';
  }

  @override
  String get cpHowPaid => 'How did you pay?';

  @override
  String get cpChipCash => 'Cash';

  @override
  String get cpChipUpi => 'UPI';

  @override
  String get cpChipBank => 'Bank';

  @override
  String get cpReference => 'Reference (UPI or bank)';

  @override
  String get cpPaidOn => 'Paid on';

  @override
  String cpTodayDate(String date) {
    return 'Today, $date';
  }

  @override
  String get cpReceiptPhoto => 'Receipt photo';

  @override
  String get cpReceiptHint =>
      'Optional. A photo of the receipt or the UPI screen.';

  @override
  String get cpNote => 'Note';

  @override
  String cpPayInfo(String owed, String hold) {
    return 'Owed $owed · you hold $hold. You can’t pay more than either.';
  }

  @override
  String get cpRecordPayment => 'Record payment';

  @override
  String get cpPaymentRecorded => 'Payment recorded';

  @override
  String cpPaymentRecordedBody(String amount, String name, String hold) {
    return '$amount to $name. You now hold $hold.';
  }

  @override
  String get cpBackToPoints => 'Back to pickup points to pay';

  @override
  String get cpNothingToPay => 'Nobody is owed right now.';

  @override
  String cpDayName(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'Monday',
      '2': 'Tuesday',
      '3': 'Wednesday',
      '4': 'Thursday',
      '5': 'Friday',
      '6': 'Saturday',
      '7': 'Sunday',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get arHiredTruck => 'Hired truck';

  @override
  String get arHiredTruckHint => 'Type its number, transporter and driver';

  @override
  String get arHiredDetails => 'Hired truck details';

  @override
  String get arTruckNumber => 'Truck number';

  @override
  String get arTruckNumberHint => 'e.g. GJ-05-EE-1002';

  @override
  String get arTransporter => 'Transporter';

  @override
  String get arTransporterHint => 'Transport company name';

  @override
  String get arDriverName => 'Driver’s name';

  @override
  String get arDriverNameHint => 'Enter driver’s name';

  @override
  String get arDriverPhone => 'Driver’s phone';

  @override
  String get arDriverPhoneHint => 'Enter mobile number';

  @override
  String get arCapacityKg => 'Capacity (KG)';

  @override
  String get arCapacityHint => 'e.g. 3000';

  @override
  String get arHiredNote =>
      'A hired truck’s driver has no app: they keep a slip and the gate team enters the stops at the warehouse.';

  @override
  String arCapacityValue(String kg) {
    return 'Capacity $kg kg';
  }

  @override
  String get vlRequired => 'This field is required.';

  @override
  String get vlNumbersOnly => 'Enter numbers only.';

  @override
  String get vlAmountPositive => 'Enter an amount more than 0.';

  @override
  String get vlWeightPositive => 'Enter a weight more than 0.';

  @override
  String get vlCapacityPositive => 'Enter a capacity more than 0.';

  @override
  String vlMaxDecimals(int count) {
    return 'Use up to $count decimal places.';
  }

  @override
  String vlMaxAmount(String amount) {
    return 'Can’t be more than $amount.';
  }

  @override
  String get vlIdNumber =>
      'Enter a 12-digit Aadhaar number or a valid Voter ID.';

  @override
  String get vlVehicleNumber =>
      'Enter a valid vehicle number, e.g. GJ-05-EE-1002.';

  @override
  String get dhDateAdajan => 'Thu, 22 Oct · Adajan';

  @override
  String get dhEverythingSynced => 'Everything is synced';

  @override
  String get dhNotStarted => 'Not started';

  @override
  String get dhStartTrip => 'Start trip';

  @override
  String get dhStartTripHint =>
      'Tap when you leave the warehouse. Your supervisor sees the time and place.';

  @override
  String dhMorningTripTime(int count) {
    return '8:00 am – 2:00 pm · $count stops';
  }

  @override
  String get dhVehicleCrew => 'GJ-05-BX-1234 · Vikram, Ravi';

  @override
  String get dhDropAdajan => 'Drop at Adajan Central Warehouse';

  @override
  String get dhZeroSoFar => '0 kg so far';

  @override
  String liveTripTitle(int index, String shift) {
    return 'Trip $index · $shift';
  }

  @override
  String liveTripTime(String start, String end, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$start – $end · $_temp0';
  }

  @override
  String liveDropAt(String warehouse) {
    return 'Drop at $warehouse';
  }

  @override
  String liveKgSoFar(String kg) {
    return '$kg kg so far';
  }

  @override
  String liveKg(String kg) {
    return '$kg kg';
  }

  @override
  String get liveAnyTime => 'Any time';

  @override
  String liveHandedOverNet(String kg) {
    return 'Handed over · $kg kg net';
  }

  @override
  String get liveHandedOver => 'Handed over';

  @override
  String get liveNoSupervisor => 'No supervisor set';

  @override
  String liveDateAndPlace(String date, String place) {
    return '$date · $place';
  }

  @override
  String get liveNeedsConnection => 'Needs a connection';

  @override
  String get liveSaved => 'Saved. It will be sent when online.';

  @override
  String liveCollectedOf(String name, int done, int total) {
    return '$name  •  $done of $total collected';
  }

  @override
  String get liveRentedTruck => 'Rented truck';

  @override
  String liveNotSent(int count) {
    return '$count changes not sent yet';
  }

  @override
  String get liveAllSent => 'Everything is sent';

  @override
  String get liveNoTripsToday => 'No trips today';

  @override
  String liveTripsTodayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips today',
      one: '1 trip today',
    );
    return '$_temp0';
  }

  @override
  String livePickupPointsByCategory(int count, String areas) {
    return '$count in $areas · by category';
  }

  @override
  String get liveAtGate => 'At the gate';

  @override
  String get liveReasonHoliday => 'Holiday';

  @override
  String get liveReasonShifted => 'Moved to another day';

  @override
  String get liveNotVisitedHint =>
      'Tick the stops the vehicle did not reach. They go back to Unassigned; the others wait for the gate team.';

  @override
  String liveCollectedCount(int done, int total) {
    return '$done of $total collected';
  }

  @override
  String get liveNoTripToday => 'No trip today';

  @override
  String get liveKindVehicle => 'Vehicle';

  @override
  String get liveKindLabour => 'Labour';

  @override
  String get liveKindPointChange => 'Pickup point change';

  @override
  String get liveKindStart => 'Start pickups';

  @override
  String get liveKindStop => 'Stop pickups';

  @override
  String get liveKindPause => 'Pause pickups';

  @override
  String get liveKindSchedule => 'Schedule change';

  @override
  String get liveKindRoute => 'Route or vehicle';

  @override
  String get liveKindOther => 'Other';

  @override
  String get liveKindCorrection => 'Correction';

  @override
  String liveKindFrom(String kind, String who) {
    return '$kind · from $who';
  }

  @override
  String liveKindFor(String kind, String target) {
    return '$kind · $target';
  }

  @override
  String liveAllCount(int count) {
    return 'All $count';
  }

  @override
  String liveWaitingCount(int count) {
    return 'Waiting $count';
  }

  @override
  String liveApprovedCount(int count) {
    return 'Approved $count';
  }

  @override
  String liveDeclinedCount(int count) {
    return 'Declined $count';
  }

  @override
  String liveSentOn(String date) {
    return 'Sent $date';
  }

  @override
  String liveAnsweredBy(String name, String date) {
    return '$name · $date';
  }

  @override
  String liveSourcesTab(int count) {
    return 'Sources ($count)';
  }

  @override
  String livePickupsTab(int count) {
    return 'Extra Pickups ($count)';
  }

  @override
  String liveSourceAdded(String source, String route) {
    return '$source is now on $route.';
  }

  @override
  String liveAssignedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pickup points',
      one: '1 pickup point',
    );
    return '$_temp0';
  }

  @override
  String get liveNoExtraPickups => 'No extra pickups waiting for a trip';

  @override
  String liveDifferenceLess(String kg, String pct) {
    return '$kg kg less ($pct%)';
  }

  @override
  String liveDifferenceMore(String kg, String pct) {
    return '$kg kg more ($pct%)';
  }

  @override
  String get liveNoDifference => 'No difference';

  @override
  String get liveNoPhone => 'No phone number';

  @override
  String liveCannotCall(String number) {
    return 'Could not open the dialer for $number';
  }

  @override
  String liveCannotMessage(String number) {
    return 'Could not open messages for $number';
  }

  @override
  String liveTripReceivedTitle(int index) {
    return 'Trip $index · received';
  }

  @override
  String liveReceivedBy(String time, String name) {
    return 'Received at $time by $name, Warehouse Incharge. If the difference looks wrong, raise an issue.';
  }

  @override
  String get liveHideSummary => 'Hide summary';

  @override
  String get liveShowSummary => 'Show summary';

  @override
  String get liveNoMapLocation => 'No map location for this place';

  @override
  String get liveCannotOpenMaps => 'Could not open Google Maps';

  @override
  String liveSyncWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes not sent yet',
      one: '1 change not sent yet',
    );
    return '$_temp0';
  }

  @override
  String liveSyncFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes could not be sent',
      one: '1 change could not be sent',
    );
    return '$_temp0';
  }

  @override
  String liveLastSynced(String time) {
    return 'Last synced: $time';
  }

  @override
  String get liveNeverSynced => 'Not synced yet';

  @override
  String get liveSyncNotDoneTitle => 'Not Synced Yet';

  @override
  String get liveSyncOfflineHint =>
      'Check your internet. They will send by themselves once you are online.';

  @override
  String get liveSyncAllSentHint =>
      'Everything on this phone has reached the server.';

  @override
  String liveLogoutNotSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes not sent yet: sync first',
      one: '1 change not sent yet: sync first',
    );
    return '$_temp0';
  }

  @override
  String get liveOfflineStatus => 'You’re Offline';

  @override
  String liveStopSaved(String source, String amount) {
    return '$source · $amount saved.';
  }

  @override
  String get liveStopSavedPlain => 'Pickup saved.';

  @override
  String livePcs(String count) {
    return '$count pcs';
  }

  @override
  String liveAllStopsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ALL $count STOPS OF THIS TRIP DONE',
      one: 'THE STOP OF THIS TRIP IS DONE',
    );
    return '$_temp0';
  }

  @override
  String liveTakeLoadTo(String warehouse) {
    return 'Take the load to $warehouse';
  }

  @override
  String liveNotCollectedCount(int count) {
    return 'Not collected ($count)';
  }

  @override
  String liveTripAtWarehouse(int index) {
    return 'Trip $index · at the warehouse';
  }

  @override
  String liveHandedOverAt(String time) {
    return 'Handed over at $time. The Warehouse Incharge is weighing the vehicle; the weighbridge weight shows here when they save it.';
  }

  @override
  String get liveWeighingNoTime =>
      'The Warehouse Incharge is weighing the vehicle; the weighbridge weight shows here when they save it.';

  @override
  String liveSupervisorChecksPhotos(String name) {
    return '$name checks it against your photos';
  }

  @override
  String get liveSupervisorChecksPhotosNoName =>
      'Your supervisor checks it against your photos';

  @override
  String liveWhatIsWrongAt(String source, int stop) {
    return 'What is wrong? $source · stop $stop';
  }

  @override
  String get liveShouldRead => 'What it should read';

  @override
  String get liveCorrectionNoteHint =>
      'What is wrong, and why. Example: the scale photo shows a different weight.';

  @override
  String get livePcsUnit => 'pcs';

  @override
  String get liveCorrectionNeedsNote => 'Choose what is wrong and add a note';

  @override
  String get liveCorrectionNotSaved =>
      'This stop has no saved record to correct yet';

  @override
  String get liveCorrectionBadValue =>
      'Enter a value more than 0 for every row';

  @override
  String get liveCorrectionFailed => 'Could not save the request. Try again.';

  @override
  String liveStopCollection(int stop) {
    return 'Stop $stop · collection';
  }

  @override
  String get liveCorrectionRequested => 'Correction requested';

  @override
  String liveLocationMatchedAt(String metres) {
    return 'Location matched · $metres m from the pickup point';
  }

  @override
  String liveLocationNotMatchedAt(String metres) {
    return 'Location not matched · $metres m from the pickup point';
  }

  @override
  String get liveLocationUnknown =>
      'Location not checked: GPS is off or this pickup point has no map point';

  @override
  String get liveVoiceNoteLabel => 'Voice note';

  @override
  String liveZeroTitle(String reason) {
    return '0 kg · $reason';
  }

  @override
  String liveAhInfo(String name) {
    return 'Goes to $name (Collection Head). They answer in the web panel; you see the reply in My requests.';
  }

  @override
  String liveAhSentBody(String name) {
    return '$name (Collection Head) answers in the web panel. You see the reply in My requests.';
  }

  @override
  String get liveTheOffice => 'the office';

  @override
  String get liveAddPickupsEmpty => 'No other pickups are due that day.';

  @override
  String liveAddPickupsOnTrip(String route) {
    return 'On $route';
  }

  @override
  String liveAddPickupsSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count pickups',
      one: 'Add 1 pickup',
      zero: 'Add to this trip',
    );
    return '$_temp0';
  }

  @override
  String liveAddPickupsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pickups added to this trip.',
      one: '1 pickup added to this trip.',
    );
    return '$_temp0';
  }

  @override
  String get liveMapNoPoints =>
      'This trip\'s pickup points have no map points yet.';

  @override
  String get liveRetakePhoto => 'Retake photo';

  @override
  String get liveNoWarehouse =>
      'No warehouse on this phone yet. Sync and try again.';

  @override
  String liveDeclineCorrectionBody(String name) {
    return '$name sees your reply. The stop stays as recorded.';
  }

  @override
  String liveDeclineExtraBody(String source) {
    return '$source sees your reply. No pickup is added.';
  }

  @override
  String liveCorrectionApprovedBody(String source, String name) {
    return '$source\'s record is corrected. $name is told.';
  }

  @override
  String liveExtraApprovedBody(String source) {
    return '$source is added as an extra pickup. It joins its route\'s trip that day.';
  }

  @override
  String get liveThey => 'They';

  @override
  String get liveFgDoScheduleNoRoute =>
      'Add it to a route that reaches it on the new days and in the new time.';

  @override
  String liveFgDoExtra(String day) {
    return 'Add the pickup point to a route so the $day pickup gets on a trip.';
  }

  @override
  String get liveToldOffice => 'The office.';

  @override
  String liveRoutesFilterAll(int count) {
    return 'All $count';
  }

  @override
  String liveRoutesFilterOwn(int count) {
    return 'Own vehicle $count';
  }

  @override
  String liveRoutesFilterContract(int count) {
    return 'Contract vehicle $count';
  }

  @override
  String get liveExtraPickupDue => 'Extra pickup';

  @override
  String get liveNoDataFound => 'No data found';

  @override
  String get liveSaveFailedTryAgain => 'Could not save. Try again.';

  @override
  String livePickupPointsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pickup points',
      one: '1 pickup point',
    );
    return '$_temp0';
  }

  @override
  String get liveApprovalsEmpty => 'Nothing to approve';

  @override
  String get liveApprovalsEmptyBody =>
      'Corrections from your drivers and extra pickups from IEC Executives show up here for you to approve.';

  @override
  String get liveApprovalsEmptyDone => 'Nothing decided yet';

  @override
  String get liveApprovalsEmptyDoneBody =>
      'Requests you approve or decline show up here.';

  @override
  String get liveMyRequestsEmpty => 'No requests yet';

  @override
  String liveMyRequestsEmptyBody(String name) {
    return 'When you ask $name for a vehicle, labour or a change to a pickup point, it shows up here with the answer.';
  }

  @override
  String get liveMyRequestsEmptyFilter => 'Nothing here';

  @override
  String get liveMyRequestsEmptyFilterBody =>
      'None of your requests is in this state.';

  @override
  String get liveLookAtEmptyMissed => 'No missed stops';

  @override
  String get liveLookAtEmptyMissedBody =>
      'Stops not recorded this week show up here, with why they were missed.';

  @override
  String get liveLookAtEmptyCancelled => 'No cancelled stops';

  @override
  String get liveLookAtEmptyCancelledBody =>
      'Stops called off this week show up here, with who called them off and why.';

  @override
  String get liveLookAtEmptyZeroKg => 'No 0 kg stops';

  @override
  String get liveLookAtEmptyZeroKgBody =>
      'Stops where nothing was collected this week show up here, with the reason.';

  @override
  String get liveNobodyOwed => 'Nobody is owed money right now.';

  @override
  String get liveNoCashRequestsYet => 'No cash requests yet';

  @override
  String get liveNoCashRequestsYetBody =>
      'When you ask the office for cash, your request and the office’s answer show up here.';

  @override
  String get liveNoPaymentsYet => 'No payments yet';

  @override
  String get liveNoPaymentsYetBody =>
      'Payments you make to pickup points show up here.';

  @override
  String liveNothingOwedHold(String hold) {
    return 'Nothing owed · you hold $hold';
  }

  @override
  String get liveNobodyToPay => 'Nobody to pay right now';

  @override
  String get liveNobodyToPayBody =>
      'Pickup points show up here when they are owed money for the material they handed over.';

  @override
  String get liveNoneInAreaYet => 'None in your area yet';

  @override
  String get liveNoPickupPointsYet => 'No pickup points yet';

  @override
  String get liveNoPickupPointsYetBody =>
      'Pickup points show up here once an IEC Executive signs up sources in your area.';

  @override
  String get liveNoIssues => 'No issues';

  @override
  String get liveNoIssuesBody =>
      'When a driver reports a problem on a trip, such as a breakdown or trouble at a source, it shows up here.';

  @override
  String get sourcesNoRoutesTitle => 'No data found';

  @override
  String get sourcesNoRoutesMessage =>
      'There are no active routes yet. Add a new route, then assign this pickup point to it.';

  @override
  String get uxAddRouteTitle => 'Add a new route';

  @override
  String get uxSourceDetailTitle => 'Pickup point details';

  @override
  String get uxIssueDetailTitle => 'Issue details';

  @override
  String get uxDriverDetailsTitle => 'Driver details';

  @override
  String get uxLabourDetailsTitle => 'Labour details';

  @override
  String get toastCheckDetails => 'Check the Details';

  @override
  String get toastIssueSent => 'Issue Sent!';

  @override
  String get toastIssueNotSent => 'Issue Not Sent';

  @override
  String get toastIssueNotUpdated => 'Issue Not Updated';

  @override
  String get toastRouteNotSaved => 'Route Not Saved';

  @override
  String get toastRouteNotChanged => 'Route Not Changed';

  @override
  String get toastSourceNotAdded => 'Pickup Point Not Added';

  @override
  String get toastAnswerNotSent => 'Answer Not Sent';

  @override
  String get toastRequestNotSent => 'Request Not Sent';

  @override
  String get toastTeamNotChanged => 'Team Not Changed';

  @override
  String get toastTripNotCompleted => 'Trip Not Completed';

  @override
  String get toastTripNotCancelled => 'Trip Not Cancelled';

  @override
  String get toastStopsNotMoved => 'Stops Not Moved';

  @override
  String get toastPickupNotAdded => 'Extra Pickup Not Added';

  @override
  String get toastPickupNotSkipped => 'Pickup Not Skipped';

  @override
  String get toastPaymentNotSaved => 'Payment Not Saved';

  @override
  String get toastDriverSaved => 'Driver Saved!';

  @override
  String get toastLabourSaved => 'Labour Saved!';

  @override
  String toastPersonSavedBody(String name) {
    return '$name’s details are saved.';
  }

  @override
  String get toastDriverNotSaved => 'Driver Not Saved';

  @override
  String get toastLabourNotSaved => 'Labour Not Saved';

  @override
  String get toastStopNotSaved => 'Stop Not Saved';

  @override
  String get toastHandoverNotSaved => 'Handover Not Saved';

  @override
  String get toastBagsNeeded => 'Enter the number of bags, 0 to 10,000.';

  @override
  String get toastCannotCall => 'Cannot Call';

  @override
  String get toastCannotMessage => 'Cannot Open Messages';

  @override
  String get toastCannotOpenMap => 'Cannot Open Map';

  @override
  String get toastVoiceNotRecorded => 'Voice Note Not Recorded';

  @override
  String get toastVoiceNotPlayed => 'Voice Note Not Played';

  @override
  String get toastCorrectionNotSent => 'Correction Not Sent';

  @override
  String get toastCorrectionDeclined => 'Correction Declined!';

  @override
  String get toastExtraDeclined => 'Extra Pickup Declined!';

  @override
  String get rdStatusChecking => 'Being checked';

  @override
  String get rpNotSharedTitle => 'Report Not Shared';

  @override
  String get rpNotSharedOffline =>
      'Needs a connection. Check your internet and try again.';

  @override
  String get rpNotSharedPeriod => 'Pick 366 days or fewer, then share again.';

  @override
  String get rpNotSharedFailed =>
      'The PDF could not be made. Please try again.';

  @override
  String get apDayPassed => 'The day has passed. You can only decline it.';

  @override
  String apAboutKg(String kg) {
    return 'About $kg kg';
  }

  @override
  String apAskedBy(String name) {
    return 'Asked by $name';
  }

  @override
  String get liveKindComplaint => 'Complaint';

  @override
  String get apAnswer => 'Answer';

  @override
  String get apAnswerComplaintTitle => 'Answer the complaint';

  @override
  String apAnswerComplaintBody(String name) {
    return '$name sees your answer in My requests.';
  }

  @override
  String get apSendAnswer => 'Send answer';

  @override
  String get apAnswered => 'Answered';

  @override
  String get toastComplaintAnswered => 'Complaint answered';

  @override
  String get psPickupPoint => 'Pickup point';

  @override
  String get psOnARoute => 'On a route';

  @override
  String get psNotOnRoute => 'Not on a route';

  @override
  String psLastPickup(String date) {
    return 'Last pickup $date';
  }

  @override
  String psMissedCount(int count) {
    return '$count missed';
  }

  @override
  String get psPayment => 'Payment';

  @override
  String get psOwedNow => 'Owed now';

  @override
  String get psNextPaymentDay => 'Next payment day';

  @override
  String get psLastPaid => 'Last paid';

  @override
  String get psPaymentTerms => 'Payment terms';

  @override
  String get psPay => 'Pay';

  @override
  String get psNextPickups => 'Next pickups';

  @override
  String get psRecentStops => 'Recent stops';

  @override
  String get psWaitingRequests => 'Waiting requests';

  @override
  String get psCallPerson => 'Call the person';

  @override
  String get psCallIec => 'Call the IEC Executive';

  @override
  String get psOpenRoute => 'Open the route';

  @override
  String psFromDate(String date) {
    return 'From $date';
  }

  @override
  String psFromToDate(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String psReply(String text) {
    return 'Reply: $text';
  }

  @override
  String psSentBy(String name) {
    return 'From $name';
  }

  @override
  String get psWhatChanges => 'Recorded → should be';

  @override
  String get psTotalWeight => 'Total weight';

  @override
  String get psSeePhoto => 'See the photo';

  @override
  String get psFollowUp => 'Follow up';

  @override
  String psFollowUpsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Followed up $count times',
      one: 'Followed up once',
    );
    return '$_temp0';
  }

  @override
  String get psFollowUpTomorrow => 'You can follow up again tomorrow';

  @override
  String psWaitingWith(String name) {
    return 'With $name';
  }

  @override
  String get toastFollowUpSent => 'Follow-up Sent!';

  @override
  String psFollowUpSentBody(String name) {
    return '$name will be reminded about this request.';
  }

  @override
  String get toastFollowUpNotSent => 'Follow-up Not Sent';

  @override
  String get psReasonMissed => 'Missed pickup';

  @override
  String get psReasonStaff => 'Staff behaviour';

  @override
  String get psReasonWrongWeight => 'Wrong weight';

  @override
  String get psReasonFeedback => 'Feedback or suggestion';

  @override
  String get psReasonWeight => 'Weight';

  @override
  String get psReasonItem => 'Item';

  @override
  String get psReasonDate => 'Date or time';

  @override
  String get psReasonVehicle => 'Vehicle';

  @override
  String psTimeClash(String route, String time, String window) {
    return 'Time clash: $route reaches here at about $time, after its $window pickup time.';
  }

  @override
  String psOffRoute(String km, String minutes) {
    return '$km km off the route: about $minutes min more on each trip.';
  }

  @override
  String psAboutTime(String time) {
    return 'About $time';
  }

  @override
  String get psAddTodayTrip => 'Add to today’s trip';

  @override
  String get psAddTomorrowTrip => 'Add to tomorrow’s trip';

  @override
  String get psNoPlannedTrip => 'No planned trip on this day';

  @override
  String get psNoPlannedTripBody =>
      'A pickup can join only a trip that has not started. Add the pickup point to a route instead.';

  @override
  String get toastPickupAddedTrip => 'Pickup Added!';

  @override
  String psPickupAddedBody(String name, String route) {
    return '$name is the last stop of $route.';
  }

  @override
  String get psPlanFailed => 'The plan did not load';

  @override
  String get psPlanFailedBody => 'Check your connection and try again.';

  @override
  String get psPlanTooFar =>
      'The plan goes up to 14 days ahead. Pick closer dates.';

  @override
  String get psTryAgain => 'Try again';

  @override
  String get psNoPickupsWeek => 'No pickups on this route in the next 7 days.';

  @override
  String psAtWarehouseTitle(String route) {
    return '$route · at the warehouse';
  }

  @override
  String get psAtWarehouseBody =>
      'The driver has handed over. The warehouse is checking the trip.';

  @override
  String get psRouteDetails => 'Route details';

  @override
  String get psOneTime => 'One time';

  @override
  String get psChooseTrip => 'Choose a trip';

  @override
  String get psAddTripNote =>
      'The pickup becomes the last stop of the trip, for that day only.';

  @override
  String psOnRouteName(String route) {
    return 'On $route';
  }

  @override
  String psRouteSwitchedOff(String route) {
    return '$route is switched off';
  }

  @override
  String get psNothingPlanned => 'No pickups in the next days';

  @override
  String get psStopMissed => 'Missed';

  @override
  String psCollectedKg(String kg) {
    return '$kg kg collected';
  }

  @override
  String get fgWhatHappened => 'What happened';

  @override
  String get psNoTripsBody => 'No route has a pickup on this day.';

  @override
  String get psTrips => 'Trips';

  @override
  String get psNoMatch => 'No pickup points here';

  @override
  String get psNoMatchBody => 'Try another category or search.';

  @override
  String get psNoArea => 'No area';

  @override
  String get psTileExtra => 'Extra pickups';

  @override
  String get isEscalateBodyOffice =>
      'The office is told, and it shows as Escalated. Use it when you cannot sort it out yourself.';

  @override
  String get isEscalatedToastBodyOffice => 'The office is told.';

  @override
  String get apRequestApproved => 'Request approved';

  @override
  String apRequestApprovedBody(String name) {
    return '$name is told.';
  }

  @override
  String get apDeclineRequestTitle => 'Decline the request';

  @override
  String apDeclineRequestBody(String name) {
    return '$name sees your reply.';
  }

  @override
  String get toastRequestDeclined => 'Request Declined!';

  @override
  String get exIntro =>
      'It joins the trip that covers that day, or waits in Unassigned.';

  @override
  String exAddedBody(String name, String when) {
    return '$name on $when. It joins the trip that covers that day, or waits in Unassigned.';
  }

  @override
  String get exTimeLabel => 'Time (optional)';

  @override
  String get exTimeFrom => 'From';

  @override
  String get exTimeTo => 'To';

  @override
  String get exTimeBoth => 'Choose both times, or clear them for any time.';

  @override
  String get exTimeOrder => 'The end time must be after the start time.';

  @override
  String get rdExtra => 'Extra';

  @override
  String get sxMissedNotStarted =>
      'The trip was never started that day, so nobody recorded this stop.';

  @override
  String sxMissedNotHandedOver(String warehouse) {
    return 'The day ended before the trip was handed over at $warehouse, and nobody recorded this stop.';
  }

  @override
  String get msNoOtherTrip =>
      'No other planned trip of this day goes to the same warehouse, so there is nowhere to move these stops.';

  @override
  String get dlAltNumber => 'Alternative number';

  @override
  String get dlAltNumberHint => 'Another number to reach them on';

  @override
  String get dlWhoseNumber => 'Whose number';

  @override
  String get dlWhoseNumberHint => 'Select whose number it is';

  @override
  String get dlAltInvalid => 'Enter a number of 10 to 15 digits.';

  @override
  String get dlAltRelationNeeded =>
      'Say whose the alternative number is (son, wife…).';

  @override
  String get dlAltSameAsMobile =>
      'The alternative number is the same as their mobile. Enter a different one.';

  @override
  String get dlRelWife => 'Wife';

  @override
  String get dlRelHusband => 'Husband';

  @override
  String get dlRelSon => 'Son';

  @override
  String get dlRelDaughter => 'Daughter';

  @override
  String get dlRelFather => 'Father';

  @override
  String get dlRelMother => 'Mother';

  @override
  String get dlRelBrother => 'Brother';

  @override
  String get dlRelSister => 'Sister';

  @override
  String get dlRelRelative => 'Other relative';

  @override
  String get dlRelFriend => 'Friend or neighbour';

  @override
  String get dlRelOther => 'Other';

  @override
  String get ctBusyElsewhere => 'Busy: on another trip at this time';

  @override
  String ctClashElsewhere(String name) {
    return 'Clash: $name is also on another trip at this time.';
  }

  @override
  String psPickupOf(String day) {
    return 'Pickup of $day';
  }

  @override
  String get rpPdfNotDrawn =>
      'This phone could not show the PDF. You can still share it.';
}
