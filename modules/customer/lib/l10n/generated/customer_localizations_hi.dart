// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'customer_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class CustomerLocalizationsHi extends CustomerLocalizations {
  CustomerLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get notifications => 'सूचनाएँ';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get myCollection => 'मेरा संग्रह';

  @override
  String get periodToday => 'आज';

  @override
  String get periodYesterday => 'कल';

  @override
  String get periodWeek => 'सप्ताह';

  @override
  String get periodMonth => 'महीना';

  @override
  String get periodYear => 'वर्ष';

  @override
  String get seeDetails => 'विवरण देखें';

  @override
  String get collectionToday => 'आज';

  @override
  String get collectionThisWeek => 'इस सप्ताह';

  @override
  String get collectionThisMonth => 'इस महीने';

  @override
  String get collectionThisYear => 'इस वर्ष';

  @override
  String weightKg(String value) {
    return '$value किग्रा';
  }

  @override
  String pickupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पिकअप',
      one: '1 पिकअप',
    );
    return '$_temp0';
  }

  @override
  String get noPickupsYet => 'अभी कोई पिकअप नहीं';

  @override
  String changeOn(String change, String period) {
    return '$period से $change';
  }

  @override
  String changeComparedWith(String change, String period) {
    return '$period की तुलना में $change';
  }

  @override
  String get previousYesterday => 'कल';

  @override
  String get previousDayBefore => 'एक दिन पहले';

  @override
  String get previousWeek => 'पिछले सप्ताह';

  @override
  String get milestoneReached => 'उपलब्धि हासिल';

  @override
  String milestoneThanks(String amount) {
    return 'आपने $amount रीसायकल किया। धन्यवाद!';
  }

  @override
  String get share => 'शेयर करें';

  @override
  String get nextPickup => 'अगला पिकअप';

  @override
  String get allPickups => 'सभी पिकअप';

  @override
  String dayToday(String date) {
    return 'आज · $date';
  }

  @override
  String dayTomorrow(String date) {
    return 'कल · $date';
  }

  @override
  String get anyTime => 'किसी भी समय';

  @override
  String get timeAm => 'am';

  @override
  String get timePm => 'pm';

  @override
  String usualVehicle(String number) {
    return 'सामान्य वाहन · $number';
  }

  @override
  String lastPickup(String date, String weight) {
    return 'पिछला पिकअप · $date · $weight';
  }

  @override
  String get firstPickupTitle => 'आपका पहला पिकअप तय हो रहा है';

  @override
  String get firstPickupBody => 'हमारी टीम आपको दिन और समय बताएगी।';

  @override
  String get quickActions => 'त्वरित कार्य';

  @override
  String get extraPickup => 'अतिरिक्त पिकअप';

  @override
  String get extraPickupHint => 'अपने शेड्यूल के बाहर पिकअप माँगें';

  @override
  String get myRequests => 'मेरे अनुरोध';

  @override
  String get myRequestsHint => 'आपने जो भी माँगा है उसकी स्थिति देखें';

  @override
  String waitingCount(int count) {
    return '$count प्रतीक्षा में';
  }

  @override
  String get recommendBusiness => 'किसी व्यवसाय की सिफ़ारिश करें';

  @override
  String get recommendBusinessHint =>
      'रीसायकल योग्य कचरे वाला कोई व्यवसाय जानते हैं? हमें बताएँ';

  @override
  String get complaint => 'शिकायत या सुझाव';

  @override
  String get complaintHint => 'समस्या बताएँ, या बताएँ हमारा काम कैसा है';

  @override
  String get myPickups => 'मेरे पिकअप';

  @override
  String get byDay => 'दिन के अनुसार';

  @override
  String get byWeek => 'सप्ताह के अनुसार';

  @override
  String get byMonth => 'महीने के अनुसार';

  @override
  String get chartNoteDay => 'हर दिन एकत्र किग्रा';

  @override
  String get chartNoteWeek => 'हर सप्ताह एकत्र किग्रा';

  @override
  String get chartNoteMonth => 'हर महीने एकत्र किग्रा';

  @override
  String chartNoteWaiting(String note, String label) {
    return '$note · $label में अभी कोई पिकअप नहीं';
  }

  @override
  String get byItem => 'सामग्री के अनुसार';

  @override
  String milestoneRecycled(String amount) {
    return '$amount रीसायकल';
  }

  @override
  String milestoneSince(String month) {
    return '$month से';
  }

  @override
  String milestoneNext(String amount) {
    return 'अगला: $amount';
  }

  @override
  String get nothingCollectedTitle => 'अभी कुछ एकत्र नहीं हुआ';

  @override
  String get nothingCollectedBody =>
      'आपके पहले पिकअप के बाद, कुल वज़न और हर सामग्री यहाँ दिखेगी।';

  @override
  String shareCardBody(String name, String amount, String month) {
    return '$name ने $month से Ecovision के साथ $amount कचरा रीसायकल किया है।';
  }

  @override
  String shareCardFooter(String place) {
    return 'ECOVISION · $place';
  }

  @override
  String shareMessage(String amount, String city) {
    return 'हमने Ecovision के साथ $amount कचरा रीसायकल किया! ♻️ #Recycle$city';
  }

  @override
  String get noValue => '—';

  @override
  String get back => 'वापस';

  @override
  String get comingSoonTitle => 'जल्द आ रहा है';

  @override
  String get comingSoon => 'यह स्क्रीन जल्द आ रही है।';

  @override
  String get logout => 'लॉगआउट';

  @override
  String usualDays(String name, String days) {
    return '$name · सामान्य दिन $days';
  }

  @override
  String get dateLabel => 'तारीख';

  @override
  String get chooseDate => 'तारीख चुनें';

  @override
  String get dateNote =>
      'धूसर दिन नहीं चुने जा सकते: बीते दिन, 60 दिन से आगे के दिन, जिन दिनों गोदाम बंद है (लाल बिंदु) और जिन दिनों आपके पिकअप रुके हैं। कारण देखने के लिए किसी पर टैप करें।';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get done => 'हो गया';

  @override
  String get dayNotAvailable => 'दिन उपलब्ध नहीं';

  @override
  String dayPast(String date) {
    return '$date बीत चुका है।';
  }

  @override
  String dayTooFar(String date) {
    return '$date 60 दिन से आगे है।';
  }

  @override
  String dayClosed(String date) {
    return '$date को गोदाम बंद है।';
  }

  @override
  String dayPaused(String date) {
    return '$date को आपके पिकअप रुके हैं।';
  }

  @override
  String get timeLabel => 'समय';

  @override
  String timeMorning(String window) {
    return 'सुबह $window';
  }

  @override
  String timeAfternoon(String window) {
    return 'दोपहर $window';
  }

  @override
  String timeEvening(String window) {
    return 'शाम $window';
  }

  @override
  String get chooseTimes => 'समय चुनें';

  @override
  String get timeFrom => 'से';

  @override
  String get timeTo => 'तक';

  @override
  String get chooseTime => 'चुनें';

  @override
  String get timeOrderError => 'समाप्ति का समय शुरू के समय के बाद होना चाहिए।';

  @override
  String get kgLabel => 'लगभग कितने किग्रा?';

  @override
  String get kgHint => 'जैसे 80';

  @override
  String get sizeSmall => 'छोटा';

  @override
  String get sizeMedium => 'मध्यम';

  @override
  String get sizeLarge => 'बड़ा';

  @override
  String get sizeNote =>
      'पक्का नहीं? कोई आकार टैप करें और हम इसे भर देंगे: छोटा 50 किग्रा तक · मध्यम 50–200 किग्रा · बड़ा 200 किग्रा से अधिक।';

  @override
  String get noteLabel => 'नोट (वैकल्पिक)';

  @override
  String get noteHint => 'जैसे त्योहार के स्टॉक के अतिरिक्त गत्ते के डिब्बे';

  @override
  String noteCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String get askForPickup => 'यह पिकअप माँगें';

  @override
  String get requestSent => 'अनुरोध भेज दिया गया';

  @override
  String requestSentBody(String name) {
    return '$name, आपके पिकअप सुपरवाइज़र, इसकी पुष्टि करेंगे। आपको सूचना मिलेगी, और आप इसे मेरे अनुरोध में देख सकते हैं।';
  }

  @override
  String get requestSentBodyNoName =>
      'आपके पिकअप सुपरवाइज़र इसकी पुष्टि करेंगे। आपको सूचना मिलेगी, और आप इसे मेरे अनुरोध में देख सकते हैं।';

  @override
  String get seeMyRequests => 'मेरे अनुरोध देखें';

  @override
  String get changeScheduleTitle => 'शेड्यूल बदलें';

  @override
  String get changeScheduleBody => 'पिकअप के दिन या समय बदलें';

  @override
  String get pausePickups => 'पिकअप रोकें';

  @override
  String get pausePickupsBody =>
      'छुट्टी या बंद होने पर कुछ समय के लिए पिकअप रोकें';

  @override
  String get currentSchedule => 'वर्तमान शेड्यूल';

  @override
  String get howOften => 'कितनी बार';

  @override
  String get choose => 'चुनें';

  @override
  String get patternDaily => 'रोज़';

  @override
  String get patternWeekdays => 'कार्यदिवस (सोम–शनि)';

  @override
  String get patternAlternate => 'एक दिन छोड़कर';

  @override
  String get patternWeekly => 'साप्ताहिक (दिन चुनें)';

  @override
  String get patternBiWeekly => 'हर 2 सप्ताह';

  @override
  String get patternMonthly => 'मासिक (तारीखें चुनें)';

  @override
  String get patternOneTime => 'एक बार';

  @override
  String get oneTimeNote =>
      'इस तारीख को एक पिकअप, फिर कोई नियमित पिकअप नहीं। कुछ समय के लिए रोकना हो तो Pause का उपयोग करें।';

  @override
  String get daysLabel => 'दिन';

  @override
  String get datesLabel => 'तारीखें';

  @override
  String get startsFrom => 'से शुरू';

  @override
  String nextPickups(String days) {
    return 'आपके अगले पिकअप: $days…';
  }

  @override
  String get reasonForChange => 'बदलाव का कारण';

  @override
  String get reasonHoursChanged => 'कारोबार का समय बदला';

  @override
  String get reasonMoreWaste => 'अब कचरा ज़्यादा है';

  @override
  String get reasonLessWaste => 'कचरा कम है';

  @override
  String get reasonOther => 'अन्य';

  @override
  String get addNote => 'नोट जोड़ें (वैकल्पिक)';

  @override
  String get sendRequest => 'अनुरोध भेजें';

  @override
  String requestCheckedBy(String name) {
    return 'हमारी टीम से $name इसे देखकर आपको बताएँगे।';
  }

  @override
  String get requestCheckedByOffice => 'हमारा कार्यालय इसे देखकर आपको बताएगा।';

  @override
  String get untilPickupsStay => 'तब तक आपके पिकअप जैसे हैं वैसे रहेंगे।';

  @override
  String get untilPickupsGoOn => 'तब तक पिकअप पहले की तरह चलते रहेंगे।';

  @override
  String get pauseFrom => 'से';

  @override
  String get pauseTo => 'तक';

  @override
  String pauseNoPickupsOn(String days) {
    return '$days को कोई पिकअप नहीं।';
  }

  @override
  String get pauseNoneInRange => 'इन दिनों में कोई पिकअप नहीं पड़ता।';

  @override
  String pauseStartAgain(String date) {
    return '$date से पिकअप फिर शुरू होंगे।';
  }

  @override
  String listAnd(String first, String last) {
    return '$first और $last';
  }

  @override
  String get reasonForPause => 'रोकने का कारण';

  @override
  String get reasonClosed => 'बंद / मरम्मत';

  @override
  String get reasonFestival => 'त्योहार / छुट्टी';

  @override
  String get sendTo => 'किसे भेजें';

  @override
  String sendToSupervisor(String name) {
    return 'पिकअप सुपरवाइज़र · $name';
  }

  @override
  String sendToIec(String name) {
    return 'IEC एग्ज़िक्यूटिव · $name';
  }

  @override
  String get aboutLabel => 'यह किस बारे में है?';

  @override
  String get aboutMissed => 'छूटा हुआ पिकअप';

  @override
  String get aboutStaff => 'कर्मचारी का व्यवहार';

  @override
  String get aboutWeight => 'गलत वज़न';

  @override
  String get aboutFeedback => 'प्रतिक्रिया या सुझाव';

  @override
  String get whichPickup => 'कौन सा पिकअप? (वैकल्पिक)';

  @override
  String get choosePickup => 'पिकअप चुनें';

  @override
  String get noPickupChosen => 'कोई पिकअप नहीं';

  @override
  String get whatHappened => 'क्या हुआ?';

  @override
  String get whatHappenedHint => 'जैसे बुध 14 अक्टू को गाड़ी नहीं आई';

  @override
  String get addPhoto => 'फ़ोटो जोड़ें (वैकल्पिक)';

  @override
  String get escalateNote =>
      '3 बार याद दिलाने पर भी जवाब नहीं? आप इसे मेरे अनुरोध से Collection Head तक ले जा सकते हैं।';

  @override
  String get send => 'भेजें';

  @override
  String complaintSentTo(String name) {
    return 'शिकायत $name को भेजी गई';
  }

  @override
  String get complaintSent => 'शिकायत भेज दी गई';

  @override
  String get followInRequests => 'इसे मेरे अनुरोध में देखें।';

  @override
  String get recommendSubtitle =>
      'रीसायकल योग्य कचरे वाला कोई व्यवसाय जानते हैं? हमारी टीम उनसे संपर्क करेगी।';

  @override
  String get businessName => 'व्यवसाय का नाम';

  @override
  String get businessNameHint => 'जैसे Hotel Rajdhani';

  @override
  String get contactPerson => 'संपर्क व्यक्ति (वैकल्पिक)';

  @override
  String get contactPersonHint => 'जैसे Rakesh Joshi';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get mobileNumberHint => 'जैसे 98765 43210';

  @override
  String get areaLabel => 'क्षेत्र';

  @override
  String get chooseArea => 'क्षेत्र चुनें';

  @override
  String get addressLabel => 'पता या लैंडमार्क (वैकल्पिक)';

  @override
  String get addressHint => 'जैसे Vesu Char Rasta के पास';

  @override
  String get businessType => 'व्यवसाय का प्रकार (वैकल्पिक)';

  @override
  String get recommendNoteHint => 'जैसे हर सप्ताह लगभग 50 किग्रा गत्ता';

  @override
  String get thankYou => 'धन्यवाद!';

  @override
  String teamWillContact(String name) {
    return 'हमारी टीम जल्द ही $name से संपर्क करेगी।';
  }

  @override
  String get recommendAnother => 'एक और सुझाएँ';

  @override
  String get tabUpcoming => 'आने वाले';

  @override
  String get tabPast => 'पिछले';

  @override
  String get groupThisWeek => 'इस सप्ताह';

  @override
  String get groupNextWeek => 'अगले सप्ताह';

  @override
  String get groupLastWeek => 'पिछले सप्ताह';

  @override
  String get groupLater => 'बाद में';

  @override
  String get groupEarlier => 'पहले';

  @override
  String pickupExtra(String date) {
    return '$date · अतिरिक्त पिकअप';
  }

  @override
  String aboutKg(String weight) {
    return 'लगभग $weight';
  }

  @override
  String get statusScheduled => 'तय';

  @override
  String get statusConfirmed => 'पुष्टि हुई';

  @override
  String get statusWaiting => 'प्रतीक्षा में';

  @override
  String get statusDeclined => 'अस्वीकृत';

  @override
  String get statusCollected => 'एकत्र किया';

  @override
  String get statusSkipped => 'छोड़ा गया';

  @override
  String get statusCancelled => 'रद्द';

  @override
  String get statusNotCollected => 'एकत्र नहीं हुआ';

  @override
  String get statusNothingCollected => 'कुछ एकत्र नहीं हुआ';

  @override
  String collectedAtTime(String time) {
    return '$time पर एकत्र';
  }

  @override
  String skippedBecause(String reason) {
    return 'छोड़ा गया · $reason';
  }

  @override
  String get tagWeightCorrected => 'वज़न सुधारा गया';

  @override
  String tagComplaint(String status) {
    return 'शिकायत · $status';
  }

  @override
  String tagCorrection(String status) {
    return 'सुधार · $status';
  }

  @override
  String get tagWaiting => 'प्रतीक्षा में';

  @override
  String get tagAnswered => 'उत्तर मिला';

  @override
  String get tagApproved => 'स्वीकृत';

  @override
  String get tagDeclined => 'अस्वीकृत';

  @override
  String get noUpcomingTitle => 'अभी कोई पिकअप तय नहीं';

  @override
  String get noUpcomingBody =>
      'हमारी टीम आपके पहले पिकअप का दिन और समय तय करेगी, तब आपके पिकअप यहाँ दिखेंगे।';

  @override
  String get noPastTitle => 'अभी कोई पिछला पिकअप नहीं';

  @override
  String get noPastBody =>
      'हर पिकअप पूरा होने पर यहाँ दिखेगा, क्या एकत्र हुआ और उसका वज़न कितना था।';

  @override
  String pickupOn(String date) {
    return 'पिकअप · $date';
  }

  @override
  String get pickupDetails => 'पिकअप का विवरण';

  @override
  String get pickupRecord => 'पिकअप का रिकॉर्ड';

  @override
  String get whenLabel => 'कब';

  @override
  String whenValue(String day, String time) {
    return '$day · $time';
  }

  @override
  String dayTodayComma(String date) {
    return 'आज, $date';
  }

  @override
  String dayTomorrowComma(String date) {
    return 'कल, $date';
  }

  @override
  String get vehicleAndDriver => 'वाहन और ड्राइवर';

  @override
  String get vehicleShownDayBefore => 'एक दिन पहले दिखेगा';

  @override
  String get statusLabel => 'स्थिति';

  @override
  String get collectedOn => 'एकत्र करने की तारीख';

  @override
  String get itemsCollected => 'एकत्र सामग्री';

  @override
  String totalKg(String weight) {
    return 'कुल $weight';
  }

  @override
  String get photos => 'फ़ोटो';

  @override
  String get correctionsAndComplaints => 'सुधार और शिकायतें';

  @override
  String get whySkipped => 'यह क्यों छोड़ा गया';

  @override
  String nextPickupOn(String when) {
    return 'अगला पिकअप: $when';
  }

  @override
  String whenComma(String date, String time) {
    return '$date, $time';
  }

  @override
  String get complainAboutPickup => 'इस पिकअप की शिकायत करें';

  @override
  String get reportMistake => 'गलती बताएँ';

  @override
  String pickupOnAt(String when) {
    return '$when का पिकअप';
  }

  @override
  String get whatIsWrong => 'क्या गलत है?';

  @override
  String get wrongWeight => 'वज़न';

  @override
  String get wrongItem => 'सामग्री';

  @override
  String get wrongDateTime => 'तारीख या समय';

  @override
  String get wrongVehicle => 'वाहन नंबर';

  @override
  String get itemLabel => 'सामग्री';

  @override
  String get recordedLabel => 'दर्ज';

  @override
  String get correctWeight => 'सही वज़न';

  @override
  String get correctWeightHint => 'जैसे 10.5';

  @override
  String get mistakeNote => 'नोट';

  @override
  String get mistakeNoteHint => 'हमें बताएँ क्या गलत है';

  @override
  String mistakeInfo(String name) {
    return '$name इसे वेब्रिज पर्ची से मिलाकर आपको बताएँगे। पुष्टि होने पर रिकॉर्ड बदलेगा।';
  }

  @override
  String get mistakeInfoNoName =>
      'हमारी टीम इसे वेब्रिज पर्ची से मिलाकर आपको बताएगी। पुष्टि होने पर रिकॉर्ड बदलेगा।';

  @override
  String get untilRecordStays => 'तब तक रिकॉर्ड जैसा है वैसा रहेगा।';

  @override
  String get notificationsTitle => 'सूचनाएँ';

  @override
  String get noticeToday => 'आज';

  @override
  String get noticeEarlier => 'पहले';

  @override
  String get justNow => 'अभी';

  @override
  String minutesAgo(int count) {
    return '$count मिनट पहले';
  }

  @override
  String yesterdayAt(String time) {
    return 'कल, $time';
  }

  @override
  String get noNotificationsTitle => 'अभी कोई सूचना नहीं';

  @override
  String get noNotificationsBody =>
      'आपके पिकअप और अनुरोधों की ख़बर यहाँ दिखेगी।';

  @override
  String get yourDetails => 'आपका विवरण';

  @override
  String get addressShort => 'पता';

  @override
  String get signedInWith => 'इससे साइन इन';

  @override
  String get account => 'खाता';

  @override
  String get myPickupPoint => 'मेरा पिकअप पॉइंट';

  @override
  String get myPickupPointBody => 'विवरण, लोग और स्थान';

  @override
  String get myRequestsBody => 'आपके अनुरोध और जवाब';

  @override
  String get logoutBody => 'अपने खाते से साइन आउट करें';

  @override
  String get logoutQuestion => 'लॉग आउट करें?';

  @override
  String get logoutMessage =>
      'फिर से साइन इन करने के लिए आपके फ़ोन या ईमेल पर भेजा गया कोड चाहिए होगा।';

  @override
  String get logOut => 'लॉग आउट';

  @override
  String get aboutTitle => 'जानकारी';

  @override
  String get categoryLabel => 'श्रेणी';

  @override
  String get scheduleLabel => 'शेड्यूल';

  @override
  String get materialLabel => 'सामग्री';

  @override
  String get zoneAndArea => 'ज़ोन और क्षेत्र';

  @override
  String get registeredOn => 'पंजीकरण की तारीख';

  @override
  String get agreementTill => 'अनुबंध की अवधि';

  @override
  String get ourTeam => 'आपके लिए हमारी टीम';

  @override
  String get roleIec => 'IEC एग्ज़िक्यूटिव';

  @override
  String get roleSupervisor => 'पिकअप सुपरवाइज़र';

  @override
  String get roleHead => 'Collection Head';

  @override
  String get call => 'कॉल';

  @override
  String get usualVehicleLabel => 'आमतौर पर आने वाला वाहन';

  @override
  String get personAtPoint => 'पिकअप पॉइंट पर व्यक्ति';

  @override
  String get nameAndRole => 'नाम और भूमिका';

  @override
  String get mobileLabel => 'मोबाइल';

  @override
  String get emailLabel => 'ईमेल';

  @override
  String waitingToBeConfirmed(String change) {
    return 'पुष्टि की प्रतीक्षा में: $change';
  }

  @override
  String get editPerson => 'व्यक्ति बदलें';

  @override
  String get addressAndLocation => 'पता और स्थान';

  @override
  String get editAddress => 'पता और स्थान बदलें';

  @override
  String get nameLabel => 'नाम';

  @override
  String get roleOptional => 'भूमिका (वैकल्पिक)';

  @override
  String get roleHint => 'जैसे मैनेजर';

  @override
  String get driverCallsNote =>
      'ड्राइवर इसी को कॉल करता है। इससे आपका साइन इन का नंबर नहीं बदलता।';

  @override
  String get emailHint => 'जैसे manager@example.in';

  @override
  String personChangeInfo(String name) {
    return 'हमारी टीम से $name इसे देखकर आपको बताएँगे। तब तक आपका वर्तमान विवरण रहेगा।';
  }

  @override
  String get personChangeInfoOffice =>
      'हमारा कार्यालय इसे देखकर आपको बताएगा। तब तक आपका वर्तमान विवरण रहेगा।';

  @override
  String get untilDetailsStay => 'तब तक आपका वर्तमान विवरण रहेगा।';

  @override
  String get myRequestsSubtitle => 'आपने जो भी माँगा, और उसके जवाब';

  @override
  String get filterAll => 'सभी';

  @override
  String get filterWaiting => 'प्रतीक्षा में';

  @override
  String get filterApproved => 'स्वीकृत';

  @override
  String get filterDeclined => 'अस्वीकृत';

  @override
  String get filterAnswered => 'उत्तर मिला';

  @override
  String withPerson(String name, String role) {
    return '$name ($role) के पास';
  }

  @override
  String get withOffice => 'हमारे कार्यालय के पास';

  @override
  String followUpsCount(int count) {
    return 'याद दिलाया: $count';
  }

  @override
  String noAnswerSince(String date) {
    return '$date से कोई जवाब नहीं';
  }

  @override
  String sentOn(String date) {
    return '$date को भेजा';
  }

  @override
  String get followUp => 'याद दिलाएँ';

  @override
  String get escalate => 'आगे बढ़ाएँ';

  @override
  String get noRequestsTitle => 'अभी कोई अनुरोध नहीं';

  @override
  String get noRequestsBody =>
      'आप जो अतिरिक्त पिकअप, बदलाव और शिकायतें भेजते हैं वे हमारे जवाब के साथ यहाँ दिखती हैं।';

  @override
  String get followUpSent => 'याद दिला दिया गया';

  @override
  String followUpSentBody(String name, String subject, int count, int limit) {
    return 'हमने $name को आपके $subject के बारे में याद दिलाया है (बार $count)। $limit के बाद भी जवाब न मिले, तो आप इसे Collection Head तक ले जा सकते हैं।';
  }

  @override
  String get ok => 'ठीक है';

  @override
  String get escalateTitle => 'शिकायत आगे बढ़ाएँ';

  @override
  String escalateSubtitle(String subject) {
    return 'Collection Head को · $subject';
  }

  @override
  String notAnswered(String name, String role, int count, String dates) {
    return '$name ($role) ने $count बार याद दिलाने के बाद भी जवाब नहीं दिया: $dates।';
  }

  @override
  String get stillWrong => 'अभी भी क्या गलत है (वैकल्पिक)';

  @override
  String get stillWrongHint => 'बताएँ क्या अभी तक ठीक नहीं हुआ';

  @override
  String goesToHead(String name) {
    return 'यह आपके फ़ॉलो-अप के साथ $name (Collection Head) को जाएगा। जवाब आप मेरे अनुरोध में देखेंगे।';
  }

  @override
  String get goesToHeadNoName =>
      'यह आपके फ़ॉलो-अप के साथ हमारे Collection Head को जाएगा। जवाब आप मेरे अनुरोध में देखेंगे।';

  @override
  String get sendToHead => 'Collection Head को भेजें';

  @override
  String get sentToHead => 'Collection Head को भेज दिया गया';

  @override
  String sentToHeadBody(String name, int count) {
    return '$name, हमारे Collection Head, आपकी शिकायत और आपके $count फ़ॉलो-अप देख सकते हैं। जवाब मेरे अनुरोध में दिखेगा।';
  }

  @override
  String sentToHeadBodyNoName(int count) {
    return 'हमारे Collection Head आपकी शिकायत और आपके $count फ़ॉलो-अप देख सकते हैं। जवाब मेरे अनुरोध में दिखेगा।';
  }

  @override
  String get dragPinNote =>
      'नक्शा खींचें ताकि पिन आपके गेट पर आ जाए। वाहन आपको इसी पिन से ढूँढता है।';

  @override
  String get useMyLocation => 'मेरा मौजूदा स्थान लें';

  @override
  String get locationUnavailableTitle => 'स्थान नहीं मिला';

  @override
  String get locationUnavailable =>
      'लोकेशन चालू करें और ऐप को अनुमति दें, फिर दोबारा कोशिश करें।';

  @override
  String get buildingLabel => 'इमारत';

  @override
  String get buildingHint => 'जैसे U 9, 10, Siddhgiri Tower';

  @override
  String get streetLabel => 'सड़क';

  @override
  String get streetHint => 'जैसे B/H Navyug College Rd';

  @override
  String get newAreaNote => 'नया क्षेत्र आपके पिकअप सुपरवाइज़र को बदल सकता है।';

  @override
  String get pinCodeLabel => 'पिन कोड';

  @override
  String get pinCodeHint => 'जैसे 395009';

  @override
  String addressChangeInfo(String name) {
    return 'हमारी टीम से $name नया पता और पिन जाँचेंगे, उसके बाद ही वाहन उनका उपयोग करेगा। तब तक आपका वर्तमान पता रहेगा।';
  }

  @override
  String get addressChangeInfoOffice =>
      'हमारा कार्यालय नया पता और पिन जाँचेगा, उसके बाद ही वाहन उनका उपयोग करेगा। तब तक आपका वर्तमान पता रहेगा।';

  @override
  String get untilAddressStays => 'तब तक आपका वर्तमान पता रहेगा।';

  @override
  String get requestSchedule => 'शेड्यूल में बदलाव';

  @override
  String get requestPause => 'रोक';

  @override
  String get requestPoint => 'पिकअप पॉइंट की जानकारी';

  @override
  String requestCorrection(String day) {
    return 'सुधार · $day का पिकअप';
  }

  @override
  String get requestCorrectionPlain => 'सुधार';

  @override
  String get requestComplaint => 'शिकायत';

  @override
  String requestComplaintAbout(String about) {
    return 'शिकायत · $about';
  }

  @override
  String get requestExtra => 'अतिरिक्त पिकअप';

  @override
  String get requestOther => 'अनुरोध';

  @override
  String pauseRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String pauseUntilResumed(String from) {
    return '$from से, फिर शुरू होने तक';
  }

  @override
  String replyBy(String name, String reply) {
    return '$name: “$reply”';
  }

  @override
  String reasonWith(String summary, String reason) {
    return '$summary · कारण: $reason';
  }

  @override
  String get skipSourceClosed => 'पिकअप पॉइंट बंद था';

  @override
  String get skipHoliday => 'छुट्टी';

  @override
  String get skipSourceAsked => 'आपने इसे छोड़ने को कहा';

  @override
  String get skipVehicle => 'कोई वाहन उपलब्ध नहीं था';

  @override
  String get skipCapacity => 'वाहन भरा हुआ था';

  @override
  String get skipTime => 'पर्याप्त समय नहीं था';

  @override
  String get skipOther => 'अन्य कारण';

  @override
  String get cancelledPaused => 'रोका गया';

  @override
  String get cancelledHoliday => 'वेयरहाउस की छुट्टी';

  @override
  String get modeSorted => 'छांटा हुआ';

  @override
  String get modeMixed => 'मिश्रित';

  @override
  String materialSorted(String items) {
    return 'छांटा हुआ: $items';
  }

  @override
  String get mixedWaste => 'मिश्रित कचरा';

  @override
  String get couldNotSend => 'भेजा नहीं जा सका';

  @override
  String get tryAgain => 'कृपया फिर से कोशिश करें।';

  @override
  String get offlineTitle => 'आप ऑफ़लाइन हैं';

  @override
  String get offlineRecommend =>
      'व्यवसाय सुझाने के लिए इंटरनेट चाहिए। कनेक्ट करके फिर कोशिश करें।';

  @override
  String get changePointDetails => 'पिकअप पॉइंट की जानकारी बदलें';

  @override
  String get callYourContact => 'कृपया अपने Ecovision संपर्क को कॉल करें।';

  @override
  String pointChangePerson(String value) {
    return 'व्यक्ति: $value';
  }

  @override
  String pointChangeMobile(String value) {
    return 'मोबाइल: $value';
  }

  @override
  String pointChangeEmail(String value) {
    return 'ईमेल: $value';
  }

  @override
  String pointChangeAddress(String value) {
    return 'पता: $value';
  }

  @override
  String get summaryTitle => 'सारांश';

  @override
  String get summaryUpcoming => 'आने वाले पिकअप';

  @override
  String get summaryPast => 'पिछले पिकअप';

  @override
  String get summaryWaiting => 'प्रतीक्षा में अनुरोध';

  @override
  String get escalateTitleRequest => 'अनुरोध आगे बढ़ाएँ';

  @override
  String notAnsweredPlain(String name, String role, int count) {
    return '$name ($role) ने $count बार याद दिलाने के बाद भी जवाब नहीं दिया।';
  }

  @override
  String sentToHeadBodyRequest(String name, int count) {
    return '$name, हमारे Collection Head, आपका अनुरोध और आपके $count फ़ॉलो-अप देख सकते हैं। जवाब मेरे अनुरोध में दिखेगा।';
  }

  @override
  String sentToHeadBodyRequestNoName(int count) {
    return 'हमारे Collection Head आपका अनुरोध और आपके $count फ़ॉलो-अप देख सकते हैं। जवाब मेरे अनुरोध में दिखेगा।';
  }

  @override
  String get statusNotAnswered => 'जवाब नहीं मिला';

  @override
  String scheduleFrom(String date) {
    return '$date से नया शेड्यूल';
  }

  @override
  String escalateHint(int limit, int done) {
    return '$limit फ़ॉलो-अप के बाद भी जवाब न मिले तो आगे बढ़ाना खुलता है। अब तक: $limit में से $done। आप दिन में एक बार फ़ॉलो-अप कर सकते हैं।';
  }

  @override
  String get extraCallSupervisor =>
      'अतिरिक्त पिकअप के लिए अपने पिकअप सुपरवाइज़र को कॉल करें।';

  @override
  String get escalateNotYet => 'आगे बढ़ाना अभी नहीं खुला';

  @override
  String decidedByName(String name) {
    return '$name द्वारा';
  }

  @override
  String iecWillContact(String name) {
    return 'हमारी टीम से $name उनसे संपर्क करेंगे।';
  }
}
