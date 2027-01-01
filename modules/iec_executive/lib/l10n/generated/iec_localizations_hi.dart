// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'iec_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class IecLocalizationsHi extends IecLocalizations {
  IecLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get welcomeBack => 'वापसी पर स्वागत है';

  @override
  String get openMenu => 'मेनू खोलें';

  @override
  String get notifications => 'सूचनाएँ';

  @override
  String get onlineStatus => 'आप ऑनलाइन हैं';

  @override
  String get lastSyncedJustNow => 'अभी-अभी सिंक हुआ';

  @override
  String lastSyncedMinutes(int count) {
    return 'आख़िरी सिंक $count मिनट पहले';
  }

  @override
  String get syncNow => 'अभी सिंक करें';

  @override
  String get todaysSummary => 'आज का सारांश';

  @override
  String get newLeadsThisWeek => 'इस हफ़्ते की नई लीड';

  @override
  String get followUpsDueToday => 'आज के बाकी फ़ॉलो-अप';

  @override
  String get waitingForApproval => 'मंज़ूरी का इंतज़ार';

  @override
  String get rejected => 'अस्वीकृत';

  @override
  String get collectionHead => 'कलेक्शन हेड';

  @override
  String get call => 'कॉल';

  @override
  String get quickActions => 'त्वरित कार्य';

  @override
  String get inbox => 'इनबॉक्स';

  @override
  String inboxToApprove(int count) {
    return '$count मंज़ूरी के लिए';
  }

  @override
  String inboxComplaints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शिकायतें',
      one: '$count शिकायत',
    );
    return '$_temp0';
  }

  @override
  String inboxEscalations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एस्केलेशन',
      one: '$count एस्केलेशन',
    );
    return '$_temp0';
  }

  @override
  String get inboxEmpty => 'अभी कुछ बाकी नहीं है';

  @override
  String get openInbox => 'इनबॉक्स खोलें';

  @override
  String get myPickupPoints => 'मेरे पिकअप पॉइंट';

  @override
  String pickupPointsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पिकअप पॉइंट',
      one: '$count पिकअप पॉइंट',
    );
    return '$_temp0';
  }

  @override
  String pickupPointsRegistered(int count) {
    return '$count आपके पंजीकृत';
  }

  @override
  String pickupPointsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पर ध्यान ज़रूरी',
      one: '$count पर ध्यान ज़रूरी',
    );
    return '$_temp0';
  }

  @override
  String get pickupPointsEmpty =>
      'अभी कोई नहीं · आपके पंजीकरण मंज़ूर होने पर यहाँ दिखेंगे';

  @override
  String get seeMyPickupPoints => 'मेरे पिकअप पॉइंट देखें';

  @override
  String get askForApproval => 'मंज़ूरी माँगें';

  @override
  String get askForApprovalDescription => 'सुपरवाइज़र या कलेक्शन हेड से पूछें';

  @override
  String get myRequests => 'मेरे अनुरोध';

  @override
  String get newRequest => 'नया अनुरोध';

  @override
  String get logVisit => 'विज़िट दर्ज करें';

  @override
  String get logVisitDescription => 'नई लीड या फ़ॉलो-अप विज़िट';

  @override
  String get registerSource => 'सोर्स पंजीकृत करें';

  @override
  String get registerSourceDescription => 'आज सहमत हुए व्यवसाय के लिए';

  @override
  String get navHome => 'होम';

  @override
  String get navMyVisits => 'मेरी विज़िट';

  @override
  String get navMyRegistrations => 'मेरे पंजीकरण';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get comingSoon => 'यह स्क्रीन जल्द आ रही है।';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get drawerSyncStatus => 'सिंक स्टेटस';

  @override
  String get drawerHelpSupport => 'सहायता और सपोर्ट';

  @override
  String get drawerLogout => 'लॉगआउट';

  @override
  String get drawerPoweredBy => 'इको विज़न द्वारा संचालित';

  @override
  String get iecExecutiveRole => 'IEC एक्ज़िक्यूटिव';

  @override
  String get inboxSubtitle => 'आपके सोर्स और उनके पिकअप सुपरवाइज़र की ओर से';

  @override
  String get inboxTabToApprove => 'मंज़ूरी के लिए';

  @override
  String get inboxTabComplaints => 'शिकायतें';

  @override
  String get inboxTabEscalations => 'एस्केलेशन';

  @override
  String get inboxTabRecommendations => 'सिफ़ारिशें';

  @override
  String get inboxTabDone => 'पूरा हुआ';

  @override
  String get statusWaiting => 'प्रतीक्षा में';

  @override
  String get requestScheduleChange => 'शेड्यूल बदलाव';

  @override
  String get requestLocationChange => 'लोकेशन बदलाव';

  @override
  String get requestPersonAtPickupPoint => 'पिकअप पॉइंट पर मौजूद व्यक्ति';

  @override
  String requestSentOn(String date) {
    return 'भेजा गया $date';
  }

  @override
  String get inboxEmptyTitle => 'मंज़ूरी के लिए कुछ नहीं';

  @override
  String get inboxEmptyMessage =>
      'जब कोई सोर्स अपने पिकअप, पता या संपर्क व्यक्ति बदलना चाहता है, तो वह यहाँ दिखेगा।';

  @override
  String get askedBy => 'किसने माँगा';

  @override
  String get sentLabel => 'भेजा गया';

  @override
  String get whatChanges => 'क्या बदलेगा';

  @override
  String get changeNow => 'अभी';

  @override
  String get changeAskedFor => 'माँगा गया';

  @override
  String get reasonLabel => 'कारण';

  @override
  String get noteLabel => 'नोट';

  @override
  String get fromLabel => 'कब से';

  @override
  String get categoryWeekly => 'साप्ताहिक';

  @override
  String get categoryDaily => 'रोज़ाना';

  @override
  String scheduleApproveInfo(String name, String route) {
    return 'आप मंज़ूर करेंगे तो $name (पिकअप सुपरवाइज़र) को $route रूट जाँचने को कहा जाएगा।';
  }

  @override
  String get decline => 'अस्वीकार करें';

  @override
  String get approve => 'मंज़ूर करें';

  @override
  String metersApart(int meters) {
    return '$meters मी. दूर';
  }

  @override
  String mapLegendNow(String place) {
    return 'अभी · $place';
  }

  @override
  String mapLegendAsked(String place, int meters) {
    return 'माँगा गया · $place, $meters मी. दूर';
  }

  @override
  String get viewOnMap => 'मैप पर देखें';

  @override
  String get newAddress => 'नया पता';

  @override
  String get fromNewPin => 'नए पिन से';

  @override
  String areaAndSupervisorUnchanged(String area, String name) {
    return 'क्षेत्र: $area (कोई बदलाव नहीं) · पिकअप सुपरवाइज़र: $name (कोई बदलाव नहीं)';
  }

  @override
  String get checkNewPin =>
      'पक्का न हो तो अगली विज़िट पर नया पिन जाँचें। ड्राइवर का फ़ोन इसी पिन पर स्टॉप खोजेगा।';

  @override
  String get approvedTitle => 'अनुरोध मंज़ूर हुआ';

  @override
  String approvedMessage(String source) {
    return '$source को यह मेरे अनुरोध में दिखेगा।';
  }

  @override
  String approvedScheduleExtra(String name, String route) {
    return '$name (पिकअप सुपरवाइज़र) को $route रूट जाँचने को कहा गया है।';
  }

  @override
  String get approvedLocationExtra =>
      'ड्राइवर का फ़ोन कल से नए पिन पर स्टॉप खोजेगा।';

  @override
  String get backToInbox => 'इनबॉक्स पर वापस';

  @override
  String get declineSheetTitle => 'अनुरोध अस्वीकार करें';

  @override
  String declineSheetSubtitle(String source) {
    return '$source को आपका जवाब मेरे अनुरोध में दिखेगा।';
  }

  @override
  String get declineReplyHint => 'अपना जवाब लिखें';

  @override
  String get declineAndReply => 'अस्वीकार कर जवाब दें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get declinedToastTitle => 'अनुरोध अस्वीकार किया!';

  @override
  String declinedToastMessage(String source) {
    return '$source को आपका जवाब दिखेगा।';
  }

  @override
  String get pickupPointsSubtitle => 'आपके पंजीकृत या आपको सौंपे गए';

  @override
  String get searchByNameOrArea => 'नाम या क्षेत्र से खोजें';

  @override
  String registeredByMeTab(int count) {
    return 'मेरे पंजीकृत · $count';
  }

  @override
  String assignedToMeTab(int count) {
    return 'मुझे सौंपे गए · $count';
  }

  @override
  String get statusActive => 'सक्रिय';

  @override
  String get categoryOnCall => 'बुलाने पर';

  @override
  String get materialSorted => 'छँटा हुआ';

  @override
  String get materialMixed => 'मिश्रित';

  @override
  String lastPickup(String date, String kg) {
    return 'पिछला पिकअप $date · $kg किलो';
  }

  @override
  String requestsWaitingForYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अनुरोध आपके इंतज़ार में',
      one: '$count अनुरोध आपके इंतज़ार में',
    );
    return '$_temp0';
  }

  @override
  String missedPickupsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इस हफ़्ते $count पिकअप छूटे',
      one: 'इस हफ़्ते $count पिकअप छूटा',
    );
    return '$_temp0';
  }

  @override
  String get noOpenIssues => 'कोई खुली समस्या नहीं';

  @override
  String get personAtPickupPoint => 'पिकअप पॉइंट पर मौजूद व्यक्ति';

  @override
  String get pickupSupervisor => 'पिकअप सुपरवाइज़र';

  @override
  String registeredBy(String name) {
    return '$name द्वारा पंजीकृत';
  }

  @override
  String get noPickupPointsTitle => 'अभी कोई पिकअप पॉइंट नहीं';

  @override
  String get noPickupPointsMessage =>
      'आपके पंजीकृत सोर्स मंज़ूर होने पर यहाँ दिखेंगे, आपको सौंपे गए पिकअप पॉइंट के साथ।';

  @override
  String get noSearchResults => 'आपकी खोज से कोई पिकअप पॉइंट नहीं मिला।';

  @override
  String get askApprovalSubtitle => 'उनके मंज़ूर करने तक कुछ नहीं बदलेगा';

  @override
  String get pickupPointLabel => 'पिकअप पॉइंट';

  @override
  String get sendToLabel => 'किसे भेजें';

  @override
  String get whatForLabel => 'किस लिए';

  @override
  String get kindStartPickups => 'पिकअप शुरू करें';

  @override
  String get kindPausePickups => 'पिकअप रोकें';

  @override
  String get kindRouteOrVehicle => 'रूट या वाहन';

  @override
  String get kindOther => 'अन्य';

  @override
  String get toLabel => 'कब तक';

  @override
  String get selectDate => 'तारीख़ चुनें';

  @override
  String get detailsAndReasonLabel => 'विवरण और कारण';

  @override
  String get detailsHint => 'विवरण लिखें';

  @override
  String get detailsRequired => 'विवरण और कारण लिखें।';

  @override
  String supervisorGetsIt(String name) {
    return '$name को यह ऐप में मिलेगा। जवाब मेरे अनुरोध में दिखेगा।';
  }

  @override
  String headGetsIt(String name) {
    return '$name को यह मिलेगा। जवाब मेरे अनुरोध में दिखेगा।';
  }

  @override
  String get sendRequest => 'अनुरोध भेजें';

  @override
  String get requestSentTitle => 'अनुरोध भेजा गया';

  @override
  String requestSentToSupervisor(String name) {
    return '$name (पिकअप सुपरवाइज़र) को यह ऐप में मिलेगा। जवाब मेरे अनुरोध में दिखेगा।';
  }

  @override
  String requestSentToHead(String name) {
    return '$name (कलेक्शन हेड) को यह मिलेगा। जवाब मेरे अनुरोध में दिखेगा।';
  }

  @override
  String get seeMyRequests => 'मेरे अनुरोध देखें';

  @override
  String get backToHome => 'होम पर वापस';

  @override
  String get myRequestsSubtitle => 'पिकअप सुपरवाइज़र और कलेक्शन हेड को';

  @override
  String get filterAll => 'सभी';

  @override
  String get statusApproved => 'मंज़ूर';

  @override
  String get statusDeclined => 'अस्वीकृत';

  @override
  String withSupervisor(String name, int count) {
    return '$name (पिकअप सुपरवाइज़र) के पास · फ़ॉलो-अप: $count';
  }

  @override
  String withHead(String name, int count) {
    return '$name (कलेक्शन हेड) के पास · फ़ॉलो-अप: $count';
  }

  @override
  String requestReply(String name, String reply) {
    return '$name: “$reply”';
  }

  @override
  String get sentToday => 'आज भेजा';

  @override
  String sentOn(String date) {
    return '$date को भेजा';
  }

  @override
  String get followUp => 'फ़ॉलो-अप करें';

  @override
  String escalateAfter(int count) {
    return '$count के बाद आगे भेजें';
  }

  @override
  String get escalate => 'आगे भेजें';

  @override
  String get followUpSentTitle => 'फ़ॉलो-अप भेजा गया';

  @override
  String followUpSentMessage(String name) {
    return '$name को याद दिलाया गया।';
  }

  @override
  String get escalatedTitle => 'आगे भेजा गया';

  @override
  String escalatedMessage(String name) {
    return 'अब यह $name के पास है।';
  }

  @override
  String get noRequestsTitle => 'अभी कोई अनुरोध नहीं';

  @override
  String noRequestsMessage(String name) {
    return 'जब आप $name या पिकअप सुपरवाइज़र से मंज़ूरी माँगेंगे, तो वह जवाब के साथ यहाँ दिखेगा।';
  }

  @override
  String get noRequestsInFilter => 'यहाँ कोई अनुरोध नहीं।';

  @override
  String get myVisitsSubtitle => 'आपके मिले लीड और उनके फ़ॉलो-अप';

  @override
  String get followUpsDue => 'बाकी फ़ॉलो-अप';

  @override
  String get filterClosed => 'बंद';

  @override
  String get logVisitCardDescription => 'नया लीड या फ़ॉलो-अप विज़िट';

  @override
  String get today => 'आज';

  @override
  String get yesterday => 'कल';

  @override
  String get leadNew => 'नया लीड';

  @override
  String get outcomeInterested => 'रुचि है';

  @override
  String get outcomeNeedsFollowUp => 'फ़ॉलो-अप ज़रूरी';

  @override
  String get outcomeNotInterested => 'रुचि नहीं';

  @override
  String get closedNotInterested => 'बंद · रुचि नहीं';

  @override
  String get followUpToday => 'आज फ़ॉलो-अप';

  @override
  String followUpOn(String date) {
    return 'फ़ॉलो-अप $date';
  }

  @override
  String followUpOverdue(String date) {
    return 'फ़ॉलो-अप बकाया · $date';
  }

  @override
  String get noVisitsTitle => 'अभी कोई विज़िट नहीं';

  @override
  String get noVisitsMessage =>
      'विज़िट दर्ज करते ही हर व्यवसाय अपने फ़ॉलो-अप के साथ यहाँ दिखेगा।';

  @override
  String get noVisitsHere => 'यहाँ कोई विज़िट नहीं।';

  @override
  String get logVisitStepSubtitle => 'नया लीड या किसी जाने-पहचाने की विज़िट';

  @override
  String get businessNameLabel => 'व्यवसाय का नाम';

  @override
  String get businessNameHint => 'व्यवसाय का नाम लिखें';

  @override
  String get typeLabel => 'प्रकार';

  @override
  String get select => 'चुनें';

  @override
  String get contactPersonLabel => 'संपर्क व्यक्ति';

  @override
  String get contactPersonHint => 'नाम लिखें';

  @override
  String get roleLabel => 'पद (वैकल्पिक)';

  @override
  String get mobileLabel => 'मोबाइल';

  @override
  String get mobileHint => 'मोबाइल नंबर लिखें';

  @override
  String get mobileInvalid => '10 अंकों का मोबाइल नंबर लिखें।';

  @override
  String mobileAlreadyWith(String name) {
    return 'यह नंबर पहले से $name के पास है।';
  }

  @override
  String get addressLabel => 'पता';

  @override
  String get addressHint => 'पता लिखें';

  @override
  String maxCharacters(int count) {
    return 'अधिकतम $count अक्षर';
  }

  @override
  String get useCurrentLocation => 'मौजूदा स्थान लें';

  @override
  String pinSet(String lat, String lng) {
    return 'पिन सेट · $lat° N, $lng° E';
  }

  @override
  String get pinRequired => 'स्थान का पिन लगाएँ।';

  @override
  String get areaFromPin => 'इलाका (पिन से)';

  @override
  String areaFromPinValue(String area) {
    return '$area (पिन से)';
  }

  @override
  String get change => 'बदलें';

  @override
  String get fieldRequired => 'यह ज़रूरी है।';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get typeHotel => 'होटल';

  @override
  String get typeDairy => 'डेयरी';

  @override
  String get typeHousingSociety => 'हाउसिंग सोसाइटी';

  @override
  String get typeShop => 'दुकान';

  @override
  String get typeOffice => 'ऑफ़िस';

  @override
  String get typeInstitution => 'संस्थान';

  @override
  String get typeEvent => 'इवेंट';

  @override
  String get roleOwner => 'मालिक';

  @override
  String get roleManager => 'मैनेजर';

  @override
  String get roleStaff => 'स्टाफ़';

  @override
  String get outcomeLabel => 'नतीजा';

  @override
  String get reasonHasBuyer => 'खरीदार या डीलर है';

  @override
  String get reasonBetterRate => 'बेहतर रेट चाहिए';

  @override
  String get reasonTooLittleWaste => 'कचरा बहुत कम';

  @override
  String get notesLabel => 'नोट';

  @override
  String get notesHint => 'क्या बात हुई';

  @override
  String get nextFollowUpDateLabel => 'अगले फ़ॉलो-अप की तारीख़';

  @override
  String get pastDaysNote => 'बीते दिन नहीं चुन सकते।';

  @override
  String get done => 'हो गया';

  @override
  String get photoOptionalLabel => 'फ़ोटो (वैकल्पिक)';

  @override
  String get takePhoto => 'फ़ोटो लें';

  @override
  String get photoHelp => 'जगह या उसके कचरे की फ़ोटो।';

  @override
  String get removePhoto => 'फ़ोटो हटाएँ';

  @override
  String get checkAndSave => 'जाँचें और सहेजें';

  @override
  String get businessLabel => 'व्यवसाय';

  @override
  String get areaLabel => 'इलाका';

  @override
  String get nextFollowUpLabel => 'अगला फ़ॉलो-अप';

  @override
  String get photoLabel => 'फ़ोटो';

  @override
  String get saveVisit => 'विज़िट सहेजें';

  @override
  String get saveAndRegister => 'सहेजें और रजिस्टर करें';

  @override
  String get visitSavedTitle => 'विज़िट सहेजी गई';

  @override
  String visitSavedFollowUp(String name, String date) {
    return '$name: $date को फ़ॉलो-अप करें। यह मेरी विज़िट में है।';
  }

  @override
  String visitSavedClosed(String name) {
    return '$name “रुचि नहीं” के रूप में सहेजा गया। यह मेरी विज़िट में है।';
  }

  @override
  String get seeMyVisits => 'मेरी विज़िट देखें';

  @override
  String get roleSecretary => 'सेक्रेटरी';

  @override
  String get leadDetailsTitle => 'लीड का विवरण';

  @override
  String get statusLabel => 'स्थिति';

  @override
  String dueTodaySuffix(String state) {
    return '$state · आज बाकी';
  }

  @override
  String overdueSuffix(String state) {
    return '$state · बकाया';
  }

  @override
  String get recommendedByLabel => 'सिफ़ारिश की';

  @override
  String todayDate(String date) {
    return 'आज, $date';
  }

  @override
  String get visitsTitle => 'विज़िट';

  @override
  String get noteOptionalLabel => 'नोट (वैकल्पिक)';

  @override
  String get closedOnLabel => 'बंद करने की तारीख़';

  @override
  String get reopen => 'फिर खोलें';

  @override
  String get registerSourceButton => 'स्रोत रजिस्टर करें';

  @override
  String get updateFollowUp => 'फ़ॉलो-अप अपडेट करें';

  @override
  String get leadLabel => 'लीड';

  @override
  String get whatWasOutcome => 'क्या नतीजा रहा?';

  @override
  String get answerAgreed => 'ग्राहक सहमत';

  @override
  String get answerAgreedHelp => 'अब उन्हें स्रोत के रूप में रजिस्टर करें';

  @override
  String get answerMoreTime => 'और समय चाहिए';

  @override
  String get answerMoreTimeHelp => 'नई फ़ॉलो-अप तारीख़ रखें';

  @override
  String get answerNoHelp => 'कारण के साथ लीड बंद करें';

  @override
  String get save => 'सहेजें';

  @override
  String get back => 'वापस';

  @override
  String get closeTheLead => 'लीड बंद करें';

  @override
  String followUpSetTitle(String date) {
    return 'फ़ॉलो-अप $date के लिए तय';
  }

  @override
  String leadClosedTitle(String name) {
    return '$name बंद किया';
  }

  @override
  String get leadClosedMessage => 'यह “बंद” में है। इसे फिर खोल सकते हैं।';

  @override
  String fromYourLead(String name) {
    return 'आपके लीड से: $name';
  }

  @override
  String get fromLeadHelp => 'आपके लीड से। आप यहाँ बदल सकते हैं।';

  @override
  String get personSection => 'पिकअप पॉइंट पर व्यक्ति';

  @override
  String get personSectionHelp =>
      'उन्हें EERL ऐप मिलेगा और वे इस मोबाइल नंबर या ईमेल से लॉगिन करेंगे।';

  @override
  String get nameLabel => 'नाम';

  @override
  String get roleOnlyLabel => 'पद';

  @override
  String get mobileNumberLabel => 'मोबाइल नंबर';

  @override
  String get emailLabel => 'ईमेल';

  @override
  String get emailHint => 'ईमेल लिखें';

  @override
  String get locationSection => 'स्थान';

  @override
  String get locationHelp =>
      'पिन गेट पर लगाएँ। ड्राइवर का फ़ोन इसी से स्टॉप ढूँढता है।';

  @override
  String get warehouseLabel => 'वेयरहाउस';

  @override
  String get scheduleSection => 'समय-सारणी';

  @override
  String get pickupPatternLabel => 'पिकअप का तरीका';

  @override
  String get patternWeekly => 'साप्ताहिक (दिन चुनें)';

  @override
  String get patternOneTime => 'एक बार';

  @override
  String get patternDaily => 'रोज़';

  @override
  String get patternOnCall => 'बुलाने पर';

  @override
  String categoryFromSchedule(String name) {
    return 'श्रेणी: $name (समय-सारणी से)';
  }

  @override
  String get daysLabel => 'दिन';

  @override
  String get dateLabel => 'तारीख़';

  @override
  String get timeWindowLabel => 'समय';

  @override
  String get windowAnyTime => 'कभी भी';

  @override
  String get windowMorning => 'सुबह 8–12';

  @override
  String get windowAfternoon => 'दोपहर 12–4';

  @override
  String get windowEvening => 'शाम 4–7';

  @override
  String get windowChoose => 'समय चुनें';

  @override
  String get timeToLabel => 'तक';

  @override
  String get startingFromLabel => 'कब से';

  @override
  String get endDateLabel => 'अंतिम तारीख़';

  @override
  String get allowExtraTitle => 'अतिरिक्त पिकअप की अनुमति';

  @override
  String get allowExtraHelp => 'उनके माँगने पर पिकअप सुपरवाइज़र जोड़ सकता है।';

  @override
  String get nextPickupsCaption => 'अगले पिकअप';

  @override
  String get pickupCaption => 'पिकअप';

  @override
  String onePickup(String when) {
    return 'एक पिकअप: $when';
  }

  @override
  String get materialSection => 'सामग्री';

  @override
  String get sortedOrMixedLabel => 'छाँटा हुआ या मिश्रित';

  @override
  String get sorted => 'छाँटा हुआ';

  @override
  String get mixed => 'मिश्रित';

  @override
  String get itemsLabel => 'क्या सामान देते हैं';

  @override
  String itemsInKg(String items) {
    return '$items (सब kg में)';
  }

  @override
  String get paymentSection => 'भुगतान की शर्तें';

  @override
  String get noPayment => 'कोई भुगतान नहीं';

  @override
  String get perKg => 'प्रति kg';

  @override
  String get fixedAmount => 'तय रकम';

  @override
  String get ratePerKgLabel => 'प्रति kg रेट';

  @override
  String get rateHint => 'हर सामान के ₹';

  @override
  String get amountLabel => 'रकम';

  @override
  String get amountHint => 'हर भुगतान के दिन ₹';

  @override
  String get howOftenLabel => 'कितनी बार';

  @override
  String get howLabel => 'कैसे';

  @override
  String get payMonday => 'हर सोमवार';

  @override
  String get paySaturday => 'हर शनिवार';

  @override
  String get payMonthStart => 'हर महीने की 1 तारीख़';

  @override
  String get payMonthEnd => 'हर महीने के आख़िरी दिन';

  @override
  String get methodCash => 'नकद';

  @override
  String get methodUpi => 'UPI';

  @override
  String get methodBank => 'बैंक ट्रांसफ़र';

  @override
  String get upiIdLabel => 'UPI ID';

  @override
  String get bankNameLabel => 'बैंक का नाम';

  @override
  String get accountNameLabel => 'खाताधारक';

  @override
  String get accountNumberLabel => 'खाता संख्या';

  @override
  String get ifscLabel => 'IFSC';

  @override
  String get noPaymentSummary => 'कोई भुगतान नहीं: हम मुफ़्त ले जाते हैं';

  @override
  String perKgFigure(String rate) {
    return '₹$rate प्रति kg';
  }

  @override
  String paidSummary(String what, String when, String method) {
    return 'भुगतान $what · $when · $method';
  }

  @override
  String get documentsSection => 'दस्तावेज़ (वैकल्पिक)';

  @override
  String get documentsHelp => 'GSTIN, PAN और अनुबंध';

  @override
  String get documentsHelpShort => 'GSTIN और PAN';

  @override
  String stillToFill(String sections) {
    return 'अभी भरना बाकी: $sections';
  }

  @override
  String get gstinLabel => 'GSTIN (हो तो)';

  @override
  String get panLabel => 'PAN (हो तो)';

  @override
  String get agreementSection => 'अनुबंध (वैकल्पिक)';

  @override
  String get agreementHelp => 'अगर हो। स्रोत को ऐप में “अनुबंध कब तक” दिखेगा।';

  @override
  String get uploadAgreement => 'अनुबंध अपलोड करें';

  @override
  String fileUploaded(String file) {
    return '$file · अपलोड हो गया';
  }

  @override
  String get agreementTillLabel => 'अनुबंध कब तक';

  @override
  String get submitForApproval => 'मंज़ूरी के लिए भेजें';

  @override
  String get saveAsDraft => 'ड्राफ़्ट सहेजें';

  @override
  String get draftSavedTitle => 'ड्राफ़्ट सहेजा गया';

  @override
  String get draftSavedMessage => 'बाद में मेरे रजिस्ट्रेशन से पूरा करें।';

  @override
  String get sentForApprovalTitle => 'मंज़ूरी के लिए भेजा गया';

  @override
  String sentForApprovalMessage(String name) {
    return '$name ऑफ़िस की मंज़ूरी के इंतज़ार में है। आपको सूचना मिलेगी; यह मेरे रजिस्ट्रेशन में “मंज़ूरी के इंतज़ार में” है।';
  }

  @override
  String get seeMyRegistrations => 'मेरे रजिस्ट्रेशन देखें';

  @override
  String get statusDraft => 'ड्राफ़्ट';

  @override
  String get myRegistrationsSubtitle => 'हर रजिस्ट्रेशन कहाँ तक पहुँचा';

  @override
  String get noRegistrationsTitle => 'अभी कोई रजिस्ट्रेशन नहीं';

  @override
  String get noRegistrationsMessage =>
      'आप जो स्रोत रजिस्टर करें या ड्राफ़्ट सहेजें, वह अपनी स्थिति के साथ यहाँ दिखेगा।';

  @override
  String get noRegistrationsHere => 'यहाँ कोई रजिस्ट्रेशन नहीं।';

  @override
  String sentOnDay(String date) {
    return 'भेजा $date';
  }

  @override
  String approvedOnDay(String date) {
    return 'मंज़ूर $date';
  }

  @override
  String rejectedOnDay(String date) {
    return 'अस्वीकृत $date';
  }

  @override
  String savedOnDay(String date) {
    return 'सहेजा $date';
  }

  @override
  String get unnamedSource => 'बिना नाम का स्रोत';

  @override
  String get draftNotSent => 'ड्राफ़्ट · भेजा नहीं';

  @override
  String get numberPending => 'सिंक के बाद नंबर मिलेगा';

  @override
  String get whyRejected => 'ऑफ़िस ने क्यों अस्वीकार किया';

  @override
  String get whatWasRegistered => 'क्या रजिस्टर हुआ';

  @override
  String goesToSupervisor(String name) {
    return 'यह $name (पिकअप सुपरवाइज़र) के पास जाता है, जो इसे रूट में जोड़ेंगे।';
  }

  @override
  String get draftOnPhone => 'भेजने तक सिर्फ़ इस फ़ोन में।';

  @override
  String get areaAndWarehouse => 'इलाका और वेयरहाउस';

  @override
  String get notChosenYet => 'अभी नहीं चुना';

  @override
  String get gstinAndPan => 'GSTIN और PAN';

  @override
  String get notGiven => 'नहीं दिया';

  @override
  String get agreementShort => 'अनुबंध';

  @override
  String get none => 'कोई नहीं';

  @override
  String get openTheSource => 'स्रोत खोलें';

  @override
  String get delete => 'हटाएँ';

  @override
  String get continueDraft => 'ड्राफ़्ट जारी रखें';

  @override
  String get edit => 'बदलें';

  @override
  String get editAndResubmit => 'सुधारकर फिर भेजें';

  @override
  String get deleteDraftTitle => 'यह ड्राफ़्ट हटाएँ?';

  @override
  String deleteDraftMessage(String name) {
    return '$name का ड्राफ़्ट इस फ़ोन से हटेगा। लीड मेरी विज़िट में रहेगा।';
  }

  @override
  String get keepIt => 'रहने दें';

  @override
  String activeSince(String number, String date) {
    return '$number · $date से चालू';
  }

  @override
  String get active => 'चालू';

  @override
  String get routeAndVehicle => 'रूट और वाहन';

  @override
  String collectedIn(String month) {
    return '$month में एकत्र';
  }

  @override
  String get upcomingPickups => 'आने वाले पिकअप';

  @override
  String get recentPickups => 'हाल के पिकअप';

  @override
  String get waitingForYou => 'आपके इंतज़ार में';

  @override
  String get noPickupsPlanned => 'अभी कोई पिकअप तय नहीं।';

  @override
  String get noPickupsYet => 'अभी कोई पिकअप नहीं।';

  @override
  String get nothingWaiting => 'कुछ बाकी नहीं।';

  @override
  String get changeSchedule => 'समय बदलें';

  @override
  String get cancelForSource => 'स्रोत की ओर से पिकअप रद्द करें';

  @override
  String get stateScheduled => 'तय';

  @override
  String get extraTag => 'अतिरिक्त';

  @override
  String get extra => 'अतिरिक्त';

  @override
  String get stateCollected => 'लिया गया';

  @override
  String get stateSkipped => 'छोड़ा गया';

  @override
  String get cancelledBySource => 'स्रोत ने रद्द किया';

  @override
  String get cancelPickupTitle => 'पिकअप रद्द करें';

  @override
  String theyCalledYou(String name) {
    return '$name · उन्होंने फ़ोन किया';
  }

  @override
  String get whichPickup => 'कौन-सा पिकअप?';

  @override
  String get cancelClosed => 'बंद या छुट्टी';

  @override
  String get cancelNoWaste => 'इस बार कचरा नहीं';

  @override
  String get cancelRenovation => 'मरम्मत';

  @override
  String cancelInfo(String name) {
    return '$name और ड्राइवर को यह “स्रोत ने रद्द किया” दिखेगा। अगले पिकअप तय के अनुसार रहेंगे।';
  }

  @override
  String get cancelThisPickup => 'यह पिकअप रद्द करें';

  @override
  String get pickupCancelledTitle => 'पिकअप रद्द हुआ';

  @override
  String pickupCancelledMessage(String date, String source, String supervisor) {
    return '$source का $date रद्द हुआ। $supervisor और ड्राइवर को बताया जाएगा; अगले पिकअप तय के अनुसार रहेंगे।';
  }

  @override
  String get backToSource => 'स्रोत पर वापस';

  @override
  String pickupsCount(int count) {
    return '$count पिकअप';
  }

  @override
  String pickupsOf(int done, int total) {
    return '$total में से $done पिकअप';
  }

  @override
  String get navRegister => 'रजिस्टर';

  @override
  String get navActivity => 'विज़िट';

  @override
  String get myAreas => 'मेरे इलाके';

  @override
  String get signedInUntil => 'कब तक साइन इन';

  @override
  String get yourAccount => 'आपका खाता';

  @override
  String get accountInformation => 'खाते की जानकारी';

  @override
  String get actions => 'कार्रवाई';

  @override
  String get account => 'खाता';

  @override
  String get syncNowHelp => 'इस फ़ोन में सहेजा हुआ भेजें';

  @override
  String get logoutHelp => 'ऐप से साइन आउट करें';

  @override
  String get deleteAccount => 'खाता हटाएँ';

  @override
  String get deleteAccountHelp => 'अपना खाता हमेशा के लिए हटाएँ';

  @override
  String get everythingSent => 'सब भेज दिया गया';

  @override
  String get sendSaved => 'सहेजा हुआ भेजें';

  @override
  String notSent(String what) {
    return '$what नहीं भेजा गया';
  }

  @override
  String get logoutQuestion => 'लॉग आउट करें?';

  @override
  String logoutAllSent(String name) {
    return 'सब भेज दिया गया है। फिर साइन इन करने के लिए $name (कलेक्शन हेड) से कोड चाहिए होगा।';
  }

  @override
  String logoutNotSent(String what) {
    return '$what अभी नहीं भेजा गया। यह इस फ़ोन में रहेगा और दोबारा साइन इन करने पर भेजा जाएगा।';
  }

  @override
  String get staySignedIn => 'साइन इन रहें';

  @override
  String get areYouSure => 'क्या आप पक्के हैं?';

  @override
  String headGetsCode(String name) {
    return 'मंज़ूरी के लिए $name (कलेक्शन हेड) को कोड मिलेगा।';
  }

  @override
  String get deleteYourAccount => 'अपना खाता हटाएँ?';

  @override
  String get actionPermanent => 'यह कार्रवाई स्थायी है।';

  @override
  String get loseAccess => 'आप मोबाइल ऐप का उपयोग नहीं कर पाएँगे।';

  @override
  String get dataRemoved => 'आपका नाम और नंबर ऐप से हटा दिया जाएगा।';

  @override
  String get cannotUndo => 'इसे वापस नहीं किया जा सकता।';

  @override
  String get enterTheCode => 'कोड डालें';

  @override
  String codeSentTo(String name, String phone) {
    return 'हमने $name (कलेक्शन हेड) को कोड भेजा है, जो इसे मंज़ूर करेंगे ($phone)।';
  }

  @override
  String get verify => 'सत्यापित करें';

  @override
  String get resendCode => 'कोड नहीं मिला? दोबारा भेजें';

  @override
  String get accountDeleted => 'खाता हटा दिया गया';

  @override
  String get accountDeletedMessage =>
      'आप इस फ़ोन से साइन आउट हो गए हैं। आपकी विज़िट और रजिस्ट्रेशन ऑफ़िस के पास रहेंगे।';

  @override
  String get backToSignIn => 'साइन इन पर वापस';

  @override
  String get earlierThisWeek => 'पहले';

  @override
  String get noNotificationsTitle => 'कोई सूचना नहीं';

  @override
  String get noNotificationsMessage =>
      'मंज़ूरी, आपके अनुरोधों के जवाब और फ़ॉलो-अप रिमाइंडर यहाँ दिखेंगे।';

  @override
  String get callSupport => 'सपोर्ट को कॉल करें';

  @override
  String get callSupportHelp => 'फ़ील्ड समस्याओं के लिए 24/7 उपलब्ध';

  @override
  String get instantHelp => 'तुरंत मदद';

  @override
  String get instantHelpHelp => 'सपोर्ट एजेंट से चैट करें';

  @override
  String get commonQuestions => 'आम सवाल';

  @override
  String get faqNotSentQ => 'विज़िट या रजिस्ट्रेशन नहीं भेजा गया। क्या करूँ?';

  @override
  String get faqNotSentA =>
      'साइड मेनू में सिंक स्थिति खोलें और अभी सिंक करें दबाएँ। तब तक यह इस फ़ोन में सुरक्षित है; कुछ नहीं खोता।';

  @override
  String get faqRejectedQ => 'अस्वीकृत रजिस्ट्रेशन कैसे सुधारूँ?';

  @override
  String get faqRejectedA =>
      'मेरे रजिस्ट्रेशन › अस्वीकृत खोलें, फिर सुधारकर फिर भेजें।';

  @override
  String get faqNeedsQ => 'रजिस्ट्रेशन के लिए क्या चाहिए?';

  @override
  String get faqNeedsA =>
      'व्यवसाय, पिकअप पॉइंट पर व्यक्ति, पिन, वेयरहाउस, समय-सारणी और सामग्री। GSTIN और PAN हो तभी।';

  @override
  String get faqRequestsQ => 'सुपरवाइज़र को भेजे अनुरोध कहाँ हैं?';

  @override
  String get faqRequestsA => 'होम › मंज़ूरी माँगें › मेरे अनुरोध।';

  @override
  String get faqGpsQ => 'क्या GPS के बिना स्रोत रजिस्टर कर सकता हूँ?';

  @override
  String get faqGpsA => 'हाँ। नक्शे पर गेट पर हाथ से पिन लगाएँ।';

  @override
  String visitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विज़िट',
      one: '1 विज़िट',
    );
    return '$_temp0';
  }

  @override
  String registrationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रजिस्ट्रेशन',
      one: '1 रजिस्ट्रेशन',
    );
    return '$_temp0';
  }

  @override
  String changesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बदलाव',
      one: '1 बदलाव',
    );
    return '$_temp0';
  }

  @override
  String get stateZeroKg => '0 kg';

  @override
  String get stateMissed => 'छूट गया';

  @override
  String logVisitStep(int step, int total, String name) {
    return 'चरण $step / $total · $name';
  }

  @override
  String get visitStepDetails => 'विज़िट की जानकारी';

  @override
  String get comingSoonTitle => 'जल्द आ रहा है';

  @override
  String get noPickupsPlannedTitle => 'अभी कोई पिकअप नहीं';

  @override
  String get requestNotSent => 'अनुरोध नहीं भेजा गया';

  @override
  String get requestNotSentMessage => 'कृपया फिर से कोशिश करें।';

  @override
  String get noSupervisorForPoint =>
      'इस पिकअप पॉइंट का अभी कोई पिकअप सुपरवाइज़र नहीं है। इसे कलेक्शन हेड को भेजें।';

  @override
  String get requestPausePickups => 'पिकअप रोकें';

  @override
  String get requestPointDetails => 'पिकअप पॉइंट की जानकारी';

  @override
  String get requestComplaint => 'शिकायत';

  @override
  String get answer => 'जवाब दें';

  @override
  String get answerSheetTitle => 'शिकायत का जवाब दें';

  @override
  String get answerReplyHint => 'अपना जवाब लिखें';

  @override
  String get answerAndSend => 'जवाब भेजें';

  @override
  String get answeredToastTitle => 'शिकायत का जवाब दिया गया!';

  @override
  String answeredToastMessage(String source) {
    return '$source को आपका जवाब दिखेगा।';
  }

  @override
  String get statusAnswered => 'जवाब दिया';

  @override
  String get pauseNone => 'अभी कोई रोक नहीं';

  @override
  String pauseRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String pauseUntilResumed(String from) {
    return '$from से, फिर शुरू होने तक';
  }

  @override
  String get reqReasonHours => 'काम के घंटे बदले';

  @override
  String get reqReasonMore => 'ज़्यादा कचरा';

  @override
  String get reqReasonLess => 'कम कचरा';

  @override
  String get reqReasonClosed => 'बंद या मरम्मत';

  @override
  String get reqReasonFestival => 'त्योहार या छुट्टी';

  @override
  String get reqReasonOther => 'अन्य';

  @override
  String get aboutMissed => 'पिकअप छूट गया';

  @override
  String get aboutStaff => 'स्टाफ़ का व्यवहार';

  @override
  String get aboutWeight => 'गलत वज़न';

  @override
  String get aboutFeedback => 'सुझाव या प्रतिक्रिया';

  @override
  String get complaintAbout => 'यह किस बारे में है';

  @override
  String get complaintWhat => 'क्या हुआ';

  @override
  String get complaintPickup => 'पिकअप';

  @override
  String get complaintPhoto => 'एक फ़ोटो जुड़ी है';

  @override
  String get yourReply => 'आपका जवाब';

  @override
  String get inboxTabEmptyTitle => 'यहाँ कुछ नहीं';

  @override
  String get inboxTabEmptyMessage => 'यह सूची अभी खाली है।';

  @override
  String get decisionNotSaved => 'निर्णय सेव नहीं हुआ';

  @override
  String recommendedByName(String name) {
    return '$name ने सुझाया';
  }

  @override
  String lastPickupOn(String date) {
    return 'पिछला पिकअप $date';
  }

  @override
  String get noPickupYetLine => 'अभी तक कोई पिकअप नहीं';

  @override
  String get statusPaused => 'रोका गया';

  @override
  String get categoryBiWeekly => 'हर दो हफ़्ते';

  @override
  String get categoryMonthly => 'मासिक';

  @override
  String get categoryOneTime => 'एक बार';

  @override
  String get pickupNotCancelled => 'पिकअप रद्द नहीं हुआ';

  @override
  String numberOnly(String number) {
    return '$number';
  }

  @override
  String get emailInvalid => 'सही ईमेल पता लिखें।';

  @override
  String get gstinInvalid =>
      'GSTIN में 15 अक्षर होते हैं, जैसे 24ABCDE1234F1Z5।';

  @override
  String get panInvalid => 'PAN में 10 अक्षर होते हैं, जैसे ABCDE1234F।';

  @override
  String get gstinPanMismatch => 'यह PAN GSTIN में दिए PAN से अलग है।';

  @override
  String get upiInvalid => 'name@bank जैसी UPI ID लिखें।';

  @override
  String get accountInvalid => '6 से 20 अंक लिखें।';

  @override
  String get ifscInvalid => 'SBIN0001234 जैसा IFSC लिखें।';

  @override
  String get dateHasPassed => 'यह दिन बीत चुका है। नया दिन चुनें।';

  @override
  String get endDateInvalid =>
      'शुरुआत के बाद का दिन चुनें, ज़्यादा से ज़्यादा 60 दिन बाद।';

  @override
  String get endTimeInvalid => 'समाप्ति का समय शुरुआत के बाद होना चाहिए।';

  @override
  String get visitNotSaved => 'विज़िट सेव नहीं हुई';

  @override
  String get registrationNotSent => 'रजिस्ट्रेशन नहीं भेजा गया';

  @override
  String get couldNotOpen => 'नहीं खुल सका';

  @override
  String get locationNotFound => 'स्थान नहीं मिला';

  @override
  String get locationNotFoundMessage =>
      'इस ऐप के लिए लोकेशन चालू करें और फिर से कोशिश करें।';

  @override
  String get noMatchTitle => 'कुछ नहीं मिला';

  @override
  String get noVisitsMatch => 'इस फ़िल्टर या खोज में कोई विज़िट नहीं।';

  @override
  String get noRegistrationsMatch =>
      'इस फ़िल्टर या खोज में कोई रजिस्ट्रेशन नहीं।';

  @override
  String get filterNewThisWeek => 'इस हफ़्ते नए';

  @override
  String get leadRegistered => 'स्रोत के रूप में रजिस्टर';

  @override
  String get pointNotOnPhoneTitle => 'पिकअप पॉइंट नहीं मिला';

  @override
  String get pointNotOnPhoneMessage =>
      'यह अभी इस फ़ोन पर नहीं है। सिंक करके फिर से कोशिश करें।';

  @override
  String get decisionRefusedTitle => 'अनुरोध मंज़ूर नहीं हुआ';

  @override
  String get stateCancelled => 'रद्द';

  @override
  String get skipSourceClosed => 'पिकअप पॉइंट बंद';

  @override
  String get skipHoliday => 'छुट्टी';

  @override
  String get skipSourceAsked => 'उन्होंने छोड़ने को कहा';

  @override
  String get skipVehicle => 'गाड़ी उपलब्ध नहीं';

  @override
  String get skipCapacity => 'गाड़ी भरी हुई';

  @override
  String get skipTime => 'समय कम था';

  @override
  String get cancelShifted => 'दूसरी जगह चले गए';

  @override
  String lastSyncedHours(int count) {
    return 'आख़िरी सिंक $count घंटे पहले';
  }

  @override
  String get scheduleNow => 'अभी की समय-सारणी';

  @override
  String get patternWeekdays => 'कार्यदिवस (सोम–शनि)';

  @override
  String get patternAlternate => 'एक दिन छोड़कर';

  @override
  String get patternBiWeekly => 'हर 2 सप्ताह';

  @override
  String get patternMonthly => 'मासिक (तारीखें चुनें)';

  @override
  String get datesLabel => 'तारीखें';

  @override
  String get lastDay => 'आख़िरी दिन';

  @override
  String get monthDaysNote =>
      'जिस महीने में चुनी तारीख़ नहीं है, उसमें आख़िरी दिन लिया जाता है।';

  @override
  String get addAnotherTime => 'एक और समय जोड़ें';

  @override
  String get removeTime => 'यह समय हटाएँ';

  @override
  String get timesOverlap => 'दो समय एक-दूसरे पर नहीं आ सकते।';

  @override
  String get scheduleDateNote =>
      'नई समय-सारणी आज से या बाद के किसी दिन से शुरू हो सकती है।';

  @override
  String get moreOptions => 'और विकल्प';

  @override
  String get holidaysSkip => 'छुट्टी पर: नहीं';

  @override
  String get holidaysNextDay => 'छुट्टी पर: अगला कार्यदिवस';

  @override
  String get extraAllowed => 'अतिरिक्त पिकअप की अनुमति';

  @override
  String get extraNotAllowed => 'अतिरिक्त पिकअप नहीं';

  @override
  String endsOnDay(String date) {
    return '$date को ख़त्म';
  }

  @override
  String get endsOnOptional => 'कब ख़त्म (वैकल्पिक)';

  @override
  String get endsOnLabel => 'कब ख़त्म';

  @override
  String get noEndDate => 'कोई अंतिम तारीख़ नहीं';

  @override
  String get removeEndDate => 'अंतिम तारीख़ हटाएँ';

  @override
  String get endBeforeStart => 'शुरुआत के बाद का दिन चुनें।';

  @override
  String get onHoliday => 'वेयरहाउस की छुट्टी पर';

  @override
  String get holidaySkip => 'पिकअप छोड़ें';

  @override
  String get holidayNextDay => 'अगला कार्यदिवस';

  @override
  String get planExtraHelp => 'आप और स्रोत एक और माँग सकते हैं।';

  @override
  String get oneTimePlanNote =>
      'इस तारीख को एक पिकअप, फिर कोई नियमित पिकअप नहीं। कुछ समय के लिए रोकना हो तो “पिकअप रोकें” का उपयोग करें।';

  @override
  String newScheduleFrom(String date) {
    return '$date से नई समय-सारणी';
  }

  @override
  String nextPickupsOn(String days) {
    return 'अगले पिकअप: $days';
  }

  @override
  String get scheduleKeepsNote =>
      'जो पिकअप आगे बढ़ाए गए, छोड़े गए या अतिरिक्त माँगे गए हैं, वे वैसे ही रहेंगे।';

  @override
  String replacesPlanned(String date) {
    return 'यह $date से तय बदलाव की जगह लेगा।';
  }

  @override
  String get saveSchedule => 'समय-सारणी सेव करें';

  @override
  String get scheduleChangedTitle => 'समय-सारणी बदल गई';

  @override
  String scheduleChangedLater(String source, String date, String supervisor) {
    return '$source की नई समय-सारणी $date से शुरू होगी। तब तक पिकअप वैसे ही रहेंगे। $supervisor को रूट देखने के लिए बताया जाएगा।';
  }

  @override
  String scheduleChangedToday(String source, String supervisor) {
    return '$source की नई समय-सारणी आज से शुरू है। $supervisor को रूट देखने के लिए बताया जाएगा।';
  }

  @override
  String get scheduleNotSaved => 'समय-सारणी सेव नहीं हुई';

  @override
  String plannedFrom(String date, String summary) {
    return '$date से: $summary';
  }

  @override
  String get everyDay => 'हर दिन';

  @override
  String get everyDayButSunday => 'रविवार छोड़कर हर दिन';

  @override
  String get everyTwoDays => 'हर 2 दिन में';

  @override
  String everyDays(String days) {
    return 'हर $days';
  }

  @override
  String everyTwoWeeksOn(String days) {
    return 'हर 2 सप्ताह में $days';
  }

  @override
  String everyMonthOn(String dates) {
    return 'हर महीने $dates तारीख़ को';
  }

  @override
  String get lastDayInList => 'आख़िरी';

  @override
  String oneTimeOn(String date) {
    return 'एक बार, $date को';
  }

  @override
  String listAnd(String first, String last) {
    return '$first और $last';
  }

  @override
  String dayRange(String from, String to) {
    return '$from से $to';
  }

  @override
  String get changePauseTitle => 'रोक बदलें';

  @override
  String get pausePlanned => 'रोक तय है';

  @override
  String get pausedNow => 'अभी रुका है';

  @override
  String get pauseUntilLabel => 'कब तक';

  @override
  String get untilDate => 'एक तारीख़';

  @override
  String get untilResumed => 'फिर शुरू होने तक';

  @override
  String get pauseHasBegun =>
      'रोक शुरू हो चुकी है, इसलिए पहला दिन नहीं बदलेगा।';

  @override
  String get pauseDateNote => 'पिकअप आज से या बाद के किसी दिन से रुक सकते हैं।';

  @override
  String pauseOverlap(String range) {
    return 'पहले से रोक है: $range। दूसरे दिन चुनें, या वह रोक बदलें।';
  }

  @override
  String get addNote => 'नोट लिखें';

  @override
  String get noteTooShort => 'कम से कम 3 अक्षर लिखें।';

  @override
  String noPickupsOn(String days) {
    return '$days को पिकअप नहीं';
  }

  @override
  String noPickupsInRange(String range) {
    return 'पिकअप नहीं: $range';
  }

  @override
  String get noneInPause => 'इन दिनों में कोई नियमित पिकअप नहीं है';

  @override
  String noPickupsFromUntilResumed(String date) {
    return '$date से पिकअप नहीं, जब तक आप फिर शुरू न करें';
  }

  @override
  String get noPickupsFromToday => 'आज से पिकअप नहीं, जब तक आप फिर शुरू न करें';

  @override
  String pickupsStartAgain(String date) {
    return 'पिकअप $date से फिर शुरू होंगे';
  }

  @override
  String pickupsCancelled(String days) {
    return 'रद्द: $days';
  }

  @override
  String pickupsCancelledCount(String count) {
    return 'रद्द होने वाले पिकअप: $count';
  }

  @override
  String pauseEndsOn(String date) {
    return 'रोक $date को ख़त्म होगी';
  }

  @override
  String get pauseSavedTitle => 'रोक सेव हो गई';

  @override
  String get pickupsPausedTitle => 'पिकअप रुक गए';

  @override
  String pauseSavedRange(String source, String range, String supervisor) {
    return '$source के पिकअप नहीं होंगे: $range। $supervisor को बताया जाएगा।';
  }

  @override
  String pauseSavedOpen(String source, String date, String supervisor) {
    return '$date से $source के पिकअप नहीं होंगे। खुलने पर इसके पेज से फिर शुरू करें। $supervisor को बताया जाएगा।';
  }

  @override
  String pauseSavedToday(String source, String supervisor) {
    return 'आज से $source के पिकअप नहीं होंगे। खुलने पर इसके पेज से फिर शुरू करें। $supervisor को बताया जाएगा।';
  }

  @override
  String get saveChanges => 'बदलाव सेव करें';

  @override
  String get removePause => 'रोक हटाएँ';

  @override
  String get removePauseTitle => 'रोक हटाएँ?';

  @override
  String removePauseMessage(String source) {
    return 'यह अभी शुरू नहीं हुई है। $source के पिकअप तय के अनुसार चलेंगे।';
  }

  @override
  String get resumePickups => 'पिकअप फिर शुरू करें';

  @override
  String get resumeTitle => 'पिकअप फिर शुरू करें?';

  @override
  String resumeMessage(String source, String pickup) {
    return 'रोक अभी ख़त्म होगी। $source का अगला पिकअप $pickup है।';
  }

  @override
  String resumeMessagePlain(String source) {
    return 'रोक अभी ख़त्म होगी और $source के पिकअप आज से फिर शुरू होंगे।';
  }

  @override
  String get resumeShort => 'शुरू करें';

  @override
  String get removeShort => 'हटाएँ';

  @override
  String get resumedTitle => 'पिकअप फिर शुरू';

  @override
  String resumedMessage(String source, String pickup) {
    return '$source का अगला पिकअप $pickup है।';
  }

  @override
  String resumedMessagePlain(String source) {
    return '$source के पिकअप आज से फिर शुरू हैं।';
  }

  @override
  String get pauseChangedTitle => 'रोक बदली गई';

  @override
  String get pauseRemovedTitle => 'रोक हटाई गई';

  @override
  String get pauseNotSaved => 'रोक सेव नहीं हुई';

  @override
  String sinceUntilResumed(String date) {
    return '$date से, फिर शुरू होने तक';
  }

  @override
  String pausedTill(String date) {
    return '$date तक';
  }

  @override
  String get noPickupsPaused => 'रोक के दौरान पिकअप नहीं।';

  @override
  String get paymentNow => 'अभी का भुगतान';

  @override
  String get newTerms => 'नई शर्तें';

  @override
  String get rateLabel => 'रेट';

  @override
  String get oneRate => 'एक ही रेट';

  @override
  String get ratePerItem => 'हर आइटम का रेट';

  @override
  String get itemRateHint => '₹ प्रति kg';

  @override
  String get paymentDay => 'भुगतान का दिन';

  @override
  String get lastDayOfMonth => 'महीने का आख़िरी दिन';

  @override
  String dayOfMonth(String day) {
    return 'महीने की $day तारीख़';
  }

  @override
  String get paidBy => 'भुगतान का तरीक़ा';

  @override
  String get amountEachDay => 'हर भुगतान पर रकम';

  @override
  String get bankNameOptional => 'बैंक का नाम (वैकल्पिक)';

  @override
  String newTermsFrom(String date) {
    return '$date से नई शर्तें';
  }

  @override
  String payEvery(String day) {
    return 'हर $day';
  }

  @override
  String payOnMonthDay(String day) {
    return 'हर महीने की $day तारीख़ को';
  }

  @override
  String get payOnLastDay => 'हर महीने के आख़िरी दिन';

  @override
  String get byCash => 'नकद';

  @override
  String get byUpi => 'UPI से';

  @override
  String get byBank => 'बैंक में';

  @override
  String get byItem => 'आइटम के हिसाब से';

  @override
  String paidPlan(String what, String when, String method) {
    return 'भुगतान $what, $when, $method';
  }

  @override
  String get termsDateNote =>
      'नई शर्तें आज से या बाद के किसी दिन से शुरू हो सकती हैं।';

  @override
  String get savePaymentTerms => 'भुगतान की शर्तें सेव करें';

  @override
  String get termsSavedTitle => 'भुगतान की शर्तें सेव हुईं';

  @override
  String termsSavedLater(String source, String date) {
    return '$source की नई शर्तें $date से शुरू होंगी। तब तक भुगतान वैसा ही रहेगा।';
  }

  @override
  String termsSavedToday(String source) {
    return '$source की नई शर्तें आज से शुरू हैं।';
  }

  @override
  String get termsNotSaved => 'भुगतान की शर्तें सेव नहीं हुईं';
}
