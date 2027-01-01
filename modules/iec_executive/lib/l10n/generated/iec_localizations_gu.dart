// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'iec_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class IecLocalizationsGu extends IecLocalizations {
  IecLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get welcomeBack => 'ફરી સ્વાગત છે';

  @override
  String get openMenu => 'મેનૂ ખોલો';

  @override
  String get notifications => 'સૂચનાઓ';

  @override
  String get onlineStatus => 'તમે ઑનલાઇન છો';

  @override
  String get lastSyncedJustNow => 'હમણાં જ સિંક થયું';

  @override
  String lastSyncedMinutes(int count) {
    return 'છેલ્લું સિંક $count મિનિટ પહેલાં';
  }

  @override
  String get syncNow => 'હવે સિંક કરો';

  @override
  String get todaysSummary => 'આજનો સારાંશ';

  @override
  String get newLeadsThisWeek => 'આ અઠવાડિયાની નવી લીડ્સ';

  @override
  String get followUpsDueToday => 'આજના બાકી ફોલો-અપ';

  @override
  String get waitingForApproval => 'મંજૂરીની રાહમાં';

  @override
  String get rejected => 'નામંજૂર';

  @override
  String get collectionHead => 'કલેક્શન હેડ';

  @override
  String get call => 'કૉલ';

  @override
  String get quickActions => 'ઝડપી ક્રિયાઓ';

  @override
  String get inbox => 'ઇનબૉક્સ';

  @override
  String inboxToApprove(int count) {
    return '$count મંજૂર કરવાના';
  }

  @override
  String inboxComplaints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ફરિયાદો',
      one: '$count ફરિયાદ',
    );
    return '$_temp0';
  }

  @override
  String inboxEscalations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count એસ્કેલેશન',
      one: '$count એસ્કેલેશન',
    );
    return '$_temp0';
  }

  @override
  String get inboxEmpty => 'હજુ કંઈ બાકી નથી';

  @override
  String get openInbox => 'ઇનબૉક્સ ખોલો';

  @override
  String get myPickupPoints => 'મારા પિકઅપ પોઇન્ટ';

  @override
  String pickupPointsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count પિકઅપ પોઇન્ટ',
      one: '$count પિકઅપ પોઇન્ટ',
    );
    return '$_temp0';
  }

  @override
  String pickupPointsRegistered(int count) {
    return '$count તમે નોંધેલા';
  }

  @override
  String pickupPointsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count પર ધ્યાન જરૂરી',
      one: '$count પર ધ્યાન જરૂરી',
    );
    return '$_temp0';
  }

  @override
  String get pickupPointsEmpty =>
      'હજુ કોઈ નથી · તમારી નોંધણીઓ મંજૂર થયા પછી અહીં દેખાશે';

  @override
  String get seeMyPickupPoints => 'મારા પિકઅપ પોઇન્ટ જુઓ';

  @override
  String get askForApproval => 'મંજૂરી માંગો';

  @override
  String get askForApprovalDescription => 'સુપરવાઇઝર અથવા કલેક્શન હેડને પૂછો';

  @override
  String get myRequests => 'મારી વિનંતીઓ';

  @override
  String get newRequest => 'નવી વિનંતી';

  @override
  String get logVisit => 'મુલાકાત નોંધો';

  @override
  String get logVisitDescription => 'નવી લીડ અથવા ફોલો-અપ મુલાકાત';

  @override
  String get registerSource => 'સોર્સ નોંધણી કરો';

  @override
  String get registerSourceDescription => 'આજે સંમત થયેલા વ્યવસાય માટે';

  @override
  String get navHome => 'હોમ';

  @override
  String get navMyVisits => 'મારી મુલાકાતો';

  @override
  String get navMyRegistrations => 'મારી નોંધણીઓ';

  @override
  String get navProfile => 'પ્રોફાઇલ';

  @override
  String get comingSoon => 'આ સ્ક્રીન ટૂંક સમયમાં આવશે.';

  @override
  String get logout => 'લૉગ આઉટ';

  @override
  String get drawerSyncStatus => 'સિંક સ્ટેટસ';

  @override
  String get drawerHelpSupport => 'મદદ અને સપોર્ટ';

  @override
  String get drawerLogout => 'લૉગઆઉટ';

  @override
  String get drawerPoweredBy => 'ઇકો વિઝન દ્વારા સંચાલિત';

  @override
  String get iecExecutiveRole => 'IEC એક્ઝિક્યુટિવ';

  @override
  String get inboxSubtitle => 'તમારા સોર્સ અને તેમના પિકઅપ સુપરવાઇઝર તરફથી';

  @override
  String get inboxTabToApprove => 'મંજૂર કરવાના';

  @override
  String get inboxTabComplaints => 'ફરિયાદો';

  @override
  String get inboxTabEscalations => 'એસ્કેલેશન';

  @override
  String get inboxTabRecommendations => 'ભલામણો';

  @override
  String get inboxTabDone => 'પૂર્ણ';

  @override
  String get statusWaiting => 'પ્રતીક્ષામાં';

  @override
  String get requestScheduleChange => 'શેડ્યૂલ ફેરફાર';

  @override
  String get requestLocationChange => 'લોકેશન ફેરફાર';

  @override
  String get requestPersonAtPickupPoint => 'પિકઅપ પોઇન્ટ પરની વ્યક્તિ';

  @override
  String requestSentOn(String date) {
    return 'મોકલ્યું $date';
  }

  @override
  String get inboxEmptyTitle => 'મંજૂર કરવા જેવું કંઈ નથી';

  @override
  String get inboxEmptyMessage =>
      'જ્યારે કોઈ સોર્સ પોતાના પિકઅપ, સરનામું કે સંપર્ક વ્યક્તિ બદલવા માંગે, ત્યારે તે અહીં દેખાશે.';

  @override
  String get askedBy => 'પૂછનાર';

  @override
  String get sentLabel => 'મોકલ્યાનો સમય';

  @override
  String get whatChanges => 'શું બદલાશે';

  @override
  String get changeNow => 'હાલ';

  @override
  String get changeAskedFor => 'માંગેલું';

  @override
  String get reasonLabel => 'કારણ';

  @override
  String get noteLabel => 'નોંધ';

  @override
  String get fromLabel => 'ક્યારથી';

  @override
  String get categoryWeekly => 'સાપ્તાહિક';

  @override
  String get categoryDaily => 'દૈનિક';

  @override
  String scheduleApproveInfo(String name, String route) {
    return 'તમે મંજૂર કરશો તો $name (પિકઅપ સુપરવાઇઝર) ને $route રૂટ તપાસવા જણાવાશે.';
  }

  @override
  String get decline => 'નામંજૂર કરો';

  @override
  String get approve => 'મંજૂર કરો';

  @override
  String metersApart(int meters) {
    return '$meters મી. દૂર';
  }

  @override
  String mapLegendNow(String place) {
    return 'હાલ · $place';
  }

  @override
  String mapLegendAsked(String place, int meters) {
    return 'માંગેલું · $place, $meters મી. દૂર';
  }

  @override
  String get viewOnMap => 'નકશા પર જુઓ';

  @override
  String get newAddress => 'નવું સરનામું';

  @override
  String get fromNewPin => 'નવા પિન પરથી';

  @override
  String areaAndSupervisorUnchanged(String area, String name) {
    return 'વિસ્તાર: $area (કોઈ ફેરફાર નહીં) · પિકઅપ સુપરવાઇઝર: $name (કોઈ ફેરફાર નહીં)';
  }

  @override
  String get checkNewPin =>
      'ખાતરી ન હોય તો આગલી મુલાકાતે નવો પિન તપાસો. ડ્રાઇવરનો ફોન આ પિન પર સ્ટોપ શોધશે.';

  @override
  String get approvedTitle => 'વિનંતી મંજૂર થઈ';

  @override
  String approvedMessage(String source) {
    return '$source ને તે મારી વિનંતીઓમાં દેખાશે.';
  }

  @override
  String approvedScheduleExtra(String name, String route) {
    return '$name (પિકઅપ સુપરવાઇઝર) ને $route રૂટ તપાસવા જણાવાયું છે.';
  }

  @override
  String get approvedLocationExtra =>
      'ડ્રાઇવરનો ફોન આવતીકાલથી નવા પિન પર સ્ટોપ શોધશે.';

  @override
  String get backToInbox => 'ઇનબૉક્સ પર પાછા';

  @override
  String get declineSheetTitle => 'વિનંતી નામંજૂર કરો';

  @override
  String declineSheetSubtitle(String source) {
    return '$source ને તમારો જવાબ મારી વિનંતીઓમાં દેખાશે.';
  }

  @override
  String get declineReplyHint => 'તમારો જવાબ લખો';

  @override
  String get declineAndReply => 'નામંજૂર કરી જવાબ આપો';

  @override
  String get cancel => 'રદ કરો';

  @override
  String get declinedToastTitle => 'વિનંતી નામંજૂર કરી!';

  @override
  String declinedToastMessage(String source) {
    return '$source ને તમારો જવાબ દેખાશે.';
  }

  @override
  String get pickupPointsSubtitle => 'તમે નોંધેલા અથવા તમને સોંપેલા';

  @override
  String get searchByNameOrArea => 'નામ કે વિસ્તારથી શોધો';

  @override
  String registeredByMeTab(int count) {
    return 'મેં નોંધેલા · $count';
  }

  @override
  String assignedToMeTab(int count) {
    return 'મને સોંપેલા · $count';
  }

  @override
  String get statusActive => 'સક્રિય';

  @override
  String get categoryOnCall => 'બોલાવ્યે';

  @override
  String get materialSorted => 'અલગ કરેલું';

  @override
  String get materialMixed => 'મિશ્ર';

  @override
  String lastPickup(String date, String kg) {
    return 'છેલ્લું પિકઅપ $date · $kg કિલો';
  }

  @override
  String requestsWaitingForYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count વિનંતીઓ તમારી રાહમાં',
      one: '$count વિનંતી તમારી રાહમાં',
    );
    return '$_temp0';
  }

  @override
  String missedPickupsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'આ અઠવાડિયે $count પિકઅપ ચૂક્યા',
      one: 'આ અઠવાડિયે $count પિકઅપ ચૂક્યું',
    );
    return '$_temp0';
  }

  @override
  String get noOpenIssues => 'કોઈ બાકી સમસ્યા નથી';

  @override
  String get personAtPickupPoint => 'પિકઅપ પોઇન્ટ પરની વ્યક્તિ';

  @override
  String get pickupSupervisor => 'પિકઅપ સુપરવાઇઝર';

  @override
  String registeredBy(String name) {
    return '$name એ નોંધેલ';
  }

  @override
  String get noPickupPointsTitle => 'હજુ કોઈ પિકઅપ પોઇન્ટ નથી';

  @override
  String get noPickupPointsMessage =>
      'તમે નોંધેલા સોર્સ મંજૂર થયા પછી અહીં દેખાશે, તમને સોંપેલા પિકઅપ પોઇન્ટ સાથે.';

  @override
  String get noSearchResults => 'તમારી શોધ સાથે કોઈ પિકઅપ પોઇન્ટ મળ્યો નથી.';

  @override
  String get askApprovalSubtitle => 'તેઓ મંજૂર કરે ત્યાં સુધી કંઈ બદલાશે નહીં';

  @override
  String get pickupPointLabel => 'પિકઅપ પોઇન્ટ';

  @override
  String get sendToLabel => 'કોને મોકલવું';

  @override
  String get whatForLabel => 'શેના માટે';

  @override
  String get kindStartPickups => 'પિકઅપ શરૂ કરો';

  @override
  String get kindPausePickups => 'પિકઅપ થોભાવો';

  @override
  String get kindRouteOrVehicle => 'રૂટ કે વાહન';

  @override
  String get kindOther => 'અન્ય';

  @override
  String get toLabel => 'ક્યાં સુધી';

  @override
  String get selectDate => 'તારીખ પસંદ કરો';

  @override
  String get detailsAndReasonLabel => 'વિગત અને કારણ';

  @override
  String get detailsHint => 'વિગત લખો';

  @override
  String get detailsRequired => 'વિગત અને કારણ લખો.';

  @override
  String supervisorGetsIt(String name) {
    return '$name ને તે ઍપમાં મળશે. જવાબ મારી વિનંતીઓમાં દેખાશે.';
  }

  @override
  String headGetsIt(String name) {
    return '$name ને તે મળશે. જવાબ મારી વિનંતીઓમાં દેખાશે.';
  }

  @override
  String get sendRequest => 'વિનંતી મોકલો';

  @override
  String get requestSentTitle => 'વિનંતી મોકલાઈ';

  @override
  String requestSentToSupervisor(String name) {
    return '$name (પિકઅપ સુપરવાઇઝર) ને તે ઍપમાં મળશે. જવાબ મારી વિનંતીઓમાં દેખાશે.';
  }

  @override
  String requestSentToHead(String name) {
    return '$name (કલેક્શન હેડ) ને તે મળશે. જવાબ મારી વિનંતીઓમાં દેખાશે.';
  }

  @override
  String get seeMyRequests => 'મારી વિનંતીઓ જુઓ';

  @override
  String get backToHome => 'હોમ પર પાછા';

  @override
  String get myRequestsSubtitle => 'પિકઅપ સુપરવાઇઝર અને કલેક્શન હેડને';

  @override
  String get filterAll => 'બધી';

  @override
  String get statusApproved => 'મંજૂર';

  @override
  String get statusDeclined => 'નામંજૂર';

  @override
  String withSupervisor(String name, int count) {
    return '$name (પિકઅપ સુપરવાઇઝર) પાસે · ફોલો-અપ: $count';
  }

  @override
  String withHead(String name, int count) {
    return '$name (કલેક્શન હેડ) પાસે · ફોલો-અપ: $count';
  }

  @override
  String requestReply(String name, String reply) {
    return '$name: “$reply”';
  }

  @override
  String get sentToday => 'આજે મોકલી';

  @override
  String sentOn(String date) {
    return '$dateએ મોકલી';
  }

  @override
  String get followUp => 'ફોલો-અપ કરો';

  @override
  String escalateAfter(int count) {
    return '$count પછી આગળ મોકલો';
  }

  @override
  String get escalate => 'આગળ મોકલો';

  @override
  String get followUpSentTitle => 'ફોલો-અપ મોકલ્યું';

  @override
  String followUpSentMessage(String name) {
    return '$name ને યાદ અપાવ્યું.';
  }

  @override
  String get escalatedTitle => 'આગળ મોકલ્યું';

  @override
  String escalatedMessage(String name) {
    return 'હવે તે $name પાસે છે.';
  }

  @override
  String get noRequestsTitle => 'હજી કોઈ વિનંતી નથી';

  @override
  String noRequestsMessage(String name) {
    return 'તમે $name કે પિકઅપ સુપરવાઇઝર પાસે મંજૂરી માગો ત્યારે તે જવાબ સાથે અહીં દેખાશે.';
  }

  @override
  String get noRequestsInFilter => 'અહીં કોઈ વિનંતી નથી.';

  @override
  String get myVisitsSubtitle => 'તમે મળેલા લીડ અને તેમના ફોલો-અપ';

  @override
  String get followUpsDue => 'બાકી ફોલો-અપ';

  @override
  String get filterClosed => 'બંધ';

  @override
  String get logVisitCardDescription => 'નવો લીડ કે ફોલો-અપ મુલાકાત';

  @override
  String get today => 'આજે';

  @override
  String get yesterday => 'ગઈકાલે';

  @override
  String get leadNew => 'નવો લીડ';

  @override
  String get outcomeInterested => 'રસ છે';

  @override
  String get outcomeNeedsFollowUp => 'ફોલો-અપ જરૂરી';

  @override
  String get outcomeNotInterested => 'રસ નથી';

  @override
  String get closedNotInterested => 'બંધ · રસ નથી';

  @override
  String get followUpToday => 'આજે ફોલો-અપ';

  @override
  String followUpOn(String date) {
    return 'ફોલો-અપ $date';
  }

  @override
  String followUpOverdue(String date) {
    return 'ફોલો-અપ મોડું · $date';
  }

  @override
  String get noVisitsTitle => 'હજી કોઈ મુલાકાત નથી';

  @override
  String get noVisitsMessage =>
      'તમે મુલાકાત નોંધો એટલે દરેક વ્યવસાય તેના ફોલો-અપ સાથે અહીં દેખાશે.';

  @override
  String get noVisitsHere => 'અહીં કોઈ મુલાકાત નથી.';

  @override
  String get logVisitStepSubtitle => 'નવો લીડ કે જાણીતાની મુલાકાત';

  @override
  String get businessNameLabel => 'વ્યવસાયનું નામ';

  @override
  String get businessNameHint => 'વ્યવસાયનું નામ લખો';

  @override
  String get typeLabel => 'પ્રકાર';

  @override
  String get select => 'પસંદ કરો';

  @override
  String get contactPersonLabel => 'સંપર્ક વ્યક્તિ';

  @override
  String get contactPersonHint => 'નામ લખો';

  @override
  String get roleLabel => 'હોદ્દો (વૈકલ્પિક)';

  @override
  String get mobileLabel => 'મોબાઇલ';

  @override
  String get mobileHint => 'મોબાઇલ નંબર લખો';

  @override
  String get mobileInvalid => '10 અંકનો મોબાઇલ નંબર લખો.';

  @override
  String mobileAlreadyWith(String name) {
    return 'આ નંબર પહેલેથી $name પાસે છે.';
  }

  @override
  String get addressLabel => 'સરનામું';

  @override
  String get addressHint => 'સરનામું લખો';

  @override
  String maxCharacters(int count) {
    return 'વધુમાં વધુ $count અક્ષર';
  }

  @override
  String get useCurrentLocation => 'હાલનું સ્થાન વાપરો';

  @override
  String pinSet(String lat, String lng) {
    return 'પિન સેટ · $lat° N, $lng° E';
  }

  @override
  String get pinRequired => 'સ્થાનનો પિન સેટ કરો.';

  @override
  String get areaFromPin => 'વિસ્તાર (પિન પરથી)';

  @override
  String areaFromPinValue(String area) {
    return '$area (પિન પરથી)';
  }

  @override
  String get change => 'બદલો';

  @override
  String get fieldRequired => 'આ જરૂરી છે.';

  @override
  String get continueLabel => 'આગળ વધો';

  @override
  String get typeHotel => 'હોટેલ';

  @override
  String get typeDairy => 'ડેરી';

  @override
  String get typeHousingSociety => 'હાઉસિંગ સોસાયટી';

  @override
  String get typeShop => 'દુકાન';

  @override
  String get typeOffice => 'ઑફિસ';

  @override
  String get typeInstitution => 'સંસ્થા';

  @override
  String get typeEvent => 'ઇવેન્ટ';

  @override
  String get roleOwner => 'માલિક';

  @override
  String get roleManager => 'મેનેજર';

  @override
  String get roleStaff => 'સ્ટાફ';

  @override
  String get outcomeLabel => 'પરિણામ';

  @override
  String get reasonHasBuyer => 'ખરીદનાર કે ડીલર છે';

  @override
  String get reasonBetterRate => 'વધુ સારો ભાવ જોઈએ છે';

  @override
  String get reasonTooLittleWaste => 'કચરો બહુ ઓછો';

  @override
  String get notesLabel => 'નોંધ';

  @override
  String get notesHint => 'શું વાત થઈ';

  @override
  String get nextFollowUpDateLabel => 'આગળના ફોલો-અપની તારીખ';

  @override
  String get pastDaysNote => 'વીતેલા દિવસ પસંદ ન થાય.';

  @override
  String get done => 'થઈ ગયું';

  @override
  String get photoOptionalLabel => 'ફોટો (વૈકલ્પિક)';

  @override
  String get takePhoto => 'ફોટો પાડો';

  @override
  String get photoHelp => 'જગ્યા કે તેના કચરાનો ફોટો.';

  @override
  String get removePhoto => 'ફોટો દૂર કરો';

  @override
  String get checkAndSave => 'તપાસો અને સાચવો';

  @override
  String get businessLabel => 'વ્યવસાય';

  @override
  String get areaLabel => 'વિસ્તાર';

  @override
  String get nextFollowUpLabel => 'આગળનું ફોલો-અપ';

  @override
  String get photoLabel => 'ફોટો';

  @override
  String get saveVisit => 'મુલાકાત સાચવો';

  @override
  String get saveAndRegister => 'સાચવો અને નોંધણી કરો';

  @override
  String get visitSavedTitle => 'મુલાકાત સાચવાઈ';

  @override
  String visitSavedFollowUp(String name, String date) {
    return '$name: $dateએ ફોલો-અપ કરો. તે મારી મુલાકાતોમાં છે.';
  }

  @override
  String visitSavedClosed(String name) {
    return '$name “રસ નથી” તરીકે સાચવ્યું. તે મારી મુલાકાતોમાં છે.';
  }

  @override
  String get seeMyVisits => 'મારી મુલાકાતો જુઓ';

  @override
  String get roleSecretary => 'સેક્રેટરી';

  @override
  String get leadDetailsTitle => 'લીડની વિગત';

  @override
  String get statusLabel => 'સ્થિતિ';

  @override
  String dueTodaySuffix(String state) {
    return '$state · આજે બાકી';
  }

  @override
  String overdueSuffix(String state) {
    return '$state · મોડું';
  }

  @override
  String get recommendedByLabel => 'ભલામણ કરનાર';

  @override
  String todayDate(String date) {
    return 'આજે, $date';
  }

  @override
  String get visitsTitle => 'મુલાકાતો';

  @override
  String get noteOptionalLabel => 'નોંધ (વૈકલ્પિક)';

  @override
  String get closedOnLabel => 'બંધ કર્યાની તારીખ';

  @override
  String get reopen => 'ફરી ખોલો';

  @override
  String get registerSourceButton => 'સ્રોત નોંધો';

  @override
  String get updateFollowUp => 'ફોલો-અપ અપડેટ કરો';

  @override
  String get leadLabel => 'લીડ';

  @override
  String get whatWasOutcome => 'શું પરિણામ આવ્યું?';

  @override
  String get answerAgreed => 'ગ્રાહક સંમત';

  @override
  String get answerAgreedHelp => 'હવે તેમને સ્રોત તરીકે નોંધો';

  @override
  String get answerMoreTime => 'વધુ સમય જોઈએ';

  @override
  String get answerMoreTimeHelp => 'નવી ફોલો-અપ તારીખ રાખો';

  @override
  String get answerNoHelp => 'કારણ સાથે લીડ બંધ કરો';

  @override
  String get save => 'સાચવો';

  @override
  String get back => 'પાછા';

  @override
  String get closeTheLead => 'લીડ બંધ કરો';

  @override
  String followUpSetTitle(String date) {
    return 'ફોલો-અપ $date માટે ગોઠવાયું';
  }

  @override
  String leadClosedTitle(String name) {
    return '$name બંધ કર્યું';
  }

  @override
  String get leadClosedMessage => 'તે “બંધ” માં છે. ફરી ખોલી શકાશે.';

  @override
  String fromYourLead(String name) {
    return 'તમારા લીડ પરથી: $name';
  }

  @override
  String get fromLeadHelp => 'તમારા લીડ પરથી. અહીં બદલી શકો છો.';

  @override
  String get personSection => 'પિકઅપ પોઇન્ટ પરની વ્યક્તિ';

  @override
  String get personSectionHelp =>
      'તેમને EERL ઍપ મળશે અને આ મોબાઇલ નંબર કે ઈમેલથી લૉગિન કરશે.';

  @override
  String get nameLabel => 'નામ';

  @override
  String get roleOnlyLabel => 'હોદ્દો';

  @override
  String get mobileNumberLabel => 'મોબાઇલ નંબર';

  @override
  String get emailLabel => 'ઈમેલ';

  @override
  String get emailHint => 'ઈમેલ લખો';

  @override
  String get locationSection => 'સ્થાન';

  @override
  String get locationHelp =>
      'પિન ગેટ પર મૂકો. ડ્રાઇવરનો ફોન તેનાથી સ્ટોપ શોધે છે.';

  @override
  String get warehouseLabel => 'વેરહાઉસ';

  @override
  String get scheduleSection => 'સમયપત્રક';

  @override
  String get pickupPatternLabel => 'પિકઅપની રીત';

  @override
  String get patternWeekly => 'સાપ્તાહિક (દિવસ પસંદ કરો)';

  @override
  String get patternOneTime => 'એક વાર';

  @override
  String get patternDaily => 'રોજ';

  @override
  String get patternOnCall => 'બોલાવે ત્યારે';

  @override
  String categoryFromSchedule(String name) {
    return 'કેટેગરી: $name (સમયપત્રક પરથી)';
  }

  @override
  String get daysLabel => 'દિવસ';

  @override
  String get dateLabel => 'તારીખ';

  @override
  String get timeWindowLabel => 'સમયગાળો';

  @override
  String get windowAnyTime => 'ગમે ત્યારે';

  @override
  String get windowMorning => 'સવારે 8–12';

  @override
  String get windowAfternoon => 'બપોરે 12–4';

  @override
  String get windowEvening => 'સાંજે 4–7';

  @override
  String get windowChoose => 'સમય પસંદ કરો';

  @override
  String get timeToLabel => 'સુધી';

  @override
  String get startingFromLabel => 'ક્યારથી શરૂ';

  @override
  String get endDateLabel => 'અંતિમ તારીખ';

  @override
  String get allowExtraTitle => 'વધારાના પિકઅપ ચાલુ';

  @override
  String get allowExtraHelp => 'તેઓ માગે ત્યારે પિકઅપ સુપરવાઇઝર ઉમેરી શકે.';

  @override
  String get nextPickupsCaption => 'આગળના પિકઅપ';

  @override
  String get pickupCaption => 'પિકઅપ';

  @override
  String onePickup(String when) {
    return 'એક પિકઅપ: $when';
  }

  @override
  String get materialSection => 'સામાન';

  @override
  String get sortedOrMixedLabel => 'છૂટો કે મિશ્ર';

  @override
  String get sorted => 'છૂટો પાડેલો';

  @override
  String get mixed => 'મિશ્ર';

  @override
  String get itemsLabel => 'કઈ વસ્તુઓ આપે છે';

  @override
  String itemsInKg(String items) {
    return '$items (બધું kg માં)';
  }

  @override
  String get paymentSection => 'ચુકવણીની શરતો';

  @override
  String get noPayment => 'ચુકવણી નહીં';

  @override
  String get perKg => 'પ્રતિ kg';

  @override
  String get fixedAmount => 'નક્કી રકમ';

  @override
  String get ratePerKgLabel => 'પ્રતિ kg ભાવ';

  @override
  String get rateHint => 'દરેક વસ્તુના ₹';

  @override
  String get amountLabel => 'રકમ';

  @override
  String get amountHint => 'દરેક ચુકવણીના દિવસે ₹';

  @override
  String get howOftenLabel => 'કેટલા વખતે';

  @override
  String get howLabel => 'કેવી રીતે';

  @override
  String get payMonday => 'દર સોમવારે';

  @override
  String get paySaturday => 'દર શનિવારે';

  @override
  String get payMonthStart => 'દર મહિનાની 1 તારીખે';

  @override
  String get payMonthEnd => 'દર મહિનાના છેલ્લા દિવસે';

  @override
  String get methodCash => 'રોકડ';

  @override
  String get methodUpi => 'UPI';

  @override
  String get methodBank => 'બેંક ટ્રાન્સફર';

  @override
  String get upiIdLabel => 'UPI ID';

  @override
  String get bankNameLabel => 'બેંકનું નામ';

  @override
  String get accountNameLabel => 'ખાતાધારક';

  @override
  String get accountNumberLabel => 'ખાતા નંબર';

  @override
  String get ifscLabel => 'IFSC';

  @override
  String get noPaymentSummary => 'ચુકવણી નહીં: અમે મફત લઈ જઈએ';

  @override
  String perKgFigure(String rate) {
    return 'પ્રતિ kg ₹$rate';
  }

  @override
  String paidSummary(String what, String when, String method) {
    return 'ચુકવણી $what · $when · $method';
  }

  @override
  String get documentsSection => 'દસ્તાવેજ (વૈકલ્પિક)';

  @override
  String get documentsHelp => 'GSTIN, PAN અને કરાર';

  @override
  String get documentsHelpShort => 'GSTIN અને PAN';

  @override
  String stillToFill(String sections) {
    return 'હજી ભરવાનું બાકી: $sections';
  }

  @override
  String get gstinLabel => 'GSTIN (હોય તો)';

  @override
  String get panLabel => 'PAN (હોય તો)';

  @override
  String get agreementSection => 'કરાર (વૈકલ્પિક)';

  @override
  String get agreementHelp => 'હોય તો. સ્રોતને ઍપમાં “કરાર ક્યાં સુધી” દેખાશે.';

  @override
  String get uploadAgreement => 'કરાર અપલોડ કરો';

  @override
  String fileUploaded(String file) {
    return '$file · અપલોડ થયું';
  }

  @override
  String get agreementTillLabel => 'કરાર ક્યાં સુધી';

  @override
  String get submitForApproval => 'મંજૂરી માટે મોકલો';

  @override
  String get saveAsDraft => 'ડ્રાફ્ટ સાચવો';

  @override
  String get draftSavedTitle => 'ડ્રાફ્ટ સાચવ્યો';

  @override
  String get draftSavedMessage => 'પછી મારી નોંધણીમાંથી પૂરું કરો.';

  @override
  String get sentForApprovalTitle => 'મંજૂરી માટે મોકલાયું';

  @override
  String sentForApprovalMessage(String name) {
    return '$name ઑફિસની મંજૂરીની રાહમાં છે. તમને સૂચના મળશે; તે મારી નોંધણીમાં “મંજૂરીની રાહમાં” છે.';
  }

  @override
  String get seeMyRegistrations => 'મારી નોંધણી જુઓ';

  @override
  String get statusDraft => 'ડ્રાફ્ટ';

  @override
  String get myRegistrationsSubtitle => 'દરેક નોંધણી ક્યાં પહોંચી';

  @override
  String get noRegistrationsTitle => 'હજી કોઈ નોંધણી નથી';

  @override
  String get noRegistrationsMessage =>
      'તમે નોંધો કે ડ્રાફ્ટ સાચવો તે દરેક સ્રોત તેની સ્થિતિ સાથે અહીં દેખાશે.';

  @override
  String get noRegistrationsHere => 'અહીં કોઈ નોંધણી નથી.';

  @override
  String sentOnDay(String date) {
    return 'મોકલી $date';
  }

  @override
  String approvedOnDay(String date) {
    return 'મંજૂર $date';
  }

  @override
  String rejectedOnDay(String date) {
    return 'નામંજૂર $date';
  }

  @override
  String savedOnDay(String date) {
    return 'સાચવ્યું $date';
  }

  @override
  String get unnamedSource => 'નામ વગરનો સ્રોત';

  @override
  String get draftNotSent => 'ડ્રાફ્ટ · મોકલ્યો નથી';

  @override
  String get numberPending => 'સિંક પછી નંબર મળશે';

  @override
  String get whyRejected => 'ઑફિસે કેમ નામંજૂર કર્યું';

  @override
  String get whatWasRegistered => 'શું નોંધાયું';

  @override
  String goesToSupervisor(String name) {
    return 'તે $name (પિકઅપ સુપરવાઇઝર) પાસે જાય છે, જે તેને રૂટમાં ઉમેરશે.';
  }

  @override
  String get draftOnPhone => 'મોકલો ત્યાં સુધી ફક્ત આ ફોનમાં.';

  @override
  String get areaAndWarehouse => 'વિસ્તાર અને વેરહાઉસ';

  @override
  String get notChosenYet => 'હજી પસંદ નથી';

  @override
  String get gstinAndPan => 'GSTIN અને PAN';

  @override
  String get notGiven => 'આપ્યું નથી';

  @override
  String get agreementShort => 'કરાર';

  @override
  String get none => 'કોઈ નહીં';

  @override
  String get openTheSource => 'સ્રોત ખોલો';

  @override
  String get delete => 'કાઢી નાખો';

  @override
  String get continueDraft => 'ડ્રાફ્ટ આગળ વધારો';

  @override
  String get edit => 'ફેરફાર કરો';

  @override
  String get editAndResubmit => 'સુધારીને ફરી મોકલો';

  @override
  String get deleteDraftTitle => 'આ ડ્રાફ્ટ કાઢી નાખવો?';

  @override
  String deleteDraftMessage(String name) {
    return '$name નો ડ્રાફ્ટ આ ફોનમાંથી કઢાશે. લીડ મારી મુલાકાતોમાં રહેશે.';
  }

  @override
  String get keepIt => 'રહેવા દો';

  @override
  String activeSince(String number, String date) {
    return '$number · $date થી ચાલુ';
  }

  @override
  String get active => 'ચાલુ';

  @override
  String get routeAndVehicle => 'રૂટ અને વાહન';

  @override
  String collectedIn(String month) {
    return '$month માં ઉઘરાવ્યું';
  }

  @override
  String get upcomingPickups => 'આવનારા પિકઅપ';

  @override
  String get recentPickups => 'તાજેતરના પિકઅપ';

  @override
  String get waitingForYou => 'તમારી રાહમાં';

  @override
  String get noPickupsPlanned => 'હજી કોઈ પિકઅપ નક્કી નથી.';

  @override
  String get noPickupsYet => 'હજી કોઈ પિકઅપ નથી.';

  @override
  String get nothingWaiting => 'કંઈ બાકી નથી.';

  @override
  String get changeSchedule => 'સમયપત્રક બદલો';

  @override
  String get cancelForSource => 'સ્રોત વતી પિકઅપ રદ કરો';

  @override
  String get stateScheduled => 'નક્કી';

  @override
  String get extraTag => 'વધારાનું';

  @override
  String get extra => 'વધારાનું';

  @override
  String get stateCollected => 'લેવાયું';

  @override
  String get stateSkipped => 'છોડ્યું';

  @override
  String get cancelledBySource => 'સ્રોતે રદ કર્યું';

  @override
  String get cancelPickupTitle => 'પિકઅપ રદ કરો';

  @override
  String theyCalledYou(String name) {
    return '$name · તેમણે ફોન કર્યો';
  }

  @override
  String get whichPickup => 'કયું પિકઅપ?';

  @override
  String get cancelClosed => 'બંધ કે રજા';

  @override
  String get cancelNoWaste => 'આ વખતે કચરો નથી';

  @override
  String get cancelRenovation => 'રિનોવેશન';

  @override
  String cancelInfo(String name) {
    return '$name અને ડ્રાઇવરને તે “સ્રોતે રદ કર્યું” દેખાશે. આગળના પિકઅપ નક્કી મુજબ રહેશે.';
  }

  @override
  String get cancelThisPickup => 'આ પિકઅપ રદ કરો';

  @override
  String get pickupCancelledTitle => 'પિકઅપ રદ થયું';

  @override
  String pickupCancelledMessage(String date, String source, String supervisor) {
    return '$source નું $date રદ થયું. $supervisor અને ડ્રાઇવરને જાણ થશે; આગળના પિકઅપ નક્કી મુજબ રહેશે.';
  }

  @override
  String get backToSource => 'સ્રોત પર પાછા';

  @override
  String pickupsCount(int count) {
    return '$count પિકઅપ';
  }

  @override
  String pickupsOf(int done, int total) {
    return '$total માંથી $done પિકઅપ';
  }

  @override
  String get navRegister => 'નોંધણી';

  @override
  String get navActivity => 'મુલાકાત';

  @override
  String get myAreas => 'મારા વિસ્તાર';

  @override
  String get signedInUntil => 'ક્યાં સુધી લૉગિન';

  @override
  String get yourAccount => 'તમારું એકાઉન્ટ';

  @override
  String get accountInformation => 'એકાઉન્ટની માહિતી';

  @override
  String get actions => 'ક્રિયાઓ';

  @override
  String get account => 'એકાઉન્ટ';

  @override
  String get syncNowHelp => 'આ ફોનમાં સાચવેલું મોકલો';

  @override
  String get logoutHelp => 'ઍપમાંથી બહાર નીકળો';

  @override
  String get deleteAccount => 'એકાઉન્ટ કાઢી નાખો';

  @override
  String get deleteAccountHelp => 'તમારું એકાઉન્ટ કાયમ માટે કાઢો';

  @override
  String get everythingSent => 'બધું મોકલાઈ ગયું';

  @override
  String get sendSaved => 'સાચવેલું મોકલો';

  @override
  String notSent(String what) {
    return '$what મોકલાયું નથી';
  }

  @override
  String get logoutQuestion => 'લૉગ આઉટ કરવું?';

  @override
  String logoutAllSent(String name) {
    return 'બધું મોકલાઈ ગયું છે. ફરી લૉગિન કરવા $name (કલેક્શન હેડ) પાસેથી કોડ જોઈશે.';
  }

  @override
  String logoutNotSent(String what) {
    return '$what હજી મોકલાયું નથી. તે આ ફોનમાં રહેશે અને ફરી લૉગિન કરશો ત્યારે મોકલાશે.';
  }

  @override
  String get staySignedIn => 'લૉગિન રહો';

  @override
  String get areYouSure => 'ખાતરી છે?';

  @override
  String headGetsCode(String name) {
    return 'મંજૂરી માટે $name (કલેક્શન હેડ) ને કોડ મળશે.';
  }

  @override
  String get deleteYourAccount => 'તમારું એકાઉન્ટ કાઢવું?';

  @override
  String get actionPermanent => 'આ ક્રિયા કાયમી છે.';

  @override
  String get loseAccess => 'તમે મોબાઇલ ઍપ વાપરી શકશો નહીં.';

  @override
  String get dataRemoved => 'તમારું નામ અને નંબર ઍપમાંથી કઢાશે.';

  @override
  String get cannotUndo => 'આ પાછું ફેરવી શકાશે નહીં.';

  @override
  String get enterTheCode => 'કોડ દાખલ કરો';

  @override
  String codeSentTo(String name, String phone) {
    return 'અમે $name (કલેક્શન હેડ) ને કોડ મોકલ્યો છે, જે મંજૂરી આપશે ($phone).';
  }

  @override
  String get verify => 'ચકાસો';

  @override
  String get resendCode => 'કોડ ન મળ્યો? ફરી મોકલો';

  @override
  String get accountDeleted => 'એકાઉન્ટ કઢાઈ ગયું';

  @override
  String get accountDeletedMessage =>
      'તમે આ ફોનમાંથી લૉગ આઉટ થયા છો. તમારી મુલાકાતો અને નોંધણી ઑફિસ પાસે રહેશે.';

  @override
  String get backToSignIn => 'લૉગિન પર પાછા';

  @override
  String get earlierThisWeek => 'અગાઉ';

  @override
  String get noNotificationsTitle => 'કોઈ સૂચના નથી';

  @override
  String get noNotificationsMessage =>
      'મંજૂરી, તમારી વિનંતીના જવાબ અને ફોલો-અપ રિમાઇન્ડર અહીં દેખાશે.';

  @override
  String get callSupport => 'સપોર્ટને ફોન કરો';

  @override
  String get callSupportHelp => 'ફીલ્ડની સમસ્યા માટે 24/7 ઉપલબ્ધ';

  @override
  String get instantHelp => 'તરત મદદ';

  @override
  String get instantHelpHelp => 'સપોર્ટ એજન્ટ સાથે ચેટ કરો';

  @override
  String get commonQuestions => 'સામાન્ય પ્રશ્નો';

  @override
  String get faqNotSentQ => 'મુલાકાત કે નોંધણી ન મોકલાઈ. શું કરું?';

  @override
  String get faqNotSentA =>
      'સાઇડ મેનુમાં સિંક સ્થિતિ ખોલી હમણાં સિંક કરો દબાવો. ત્યાં સુધી તે આ ફોનમાં સલામત છે; કંઈ ખોવાતું નથી.';

  @override
  String get faqRejectedQ => 'નામંજૂર નોંધણી કેવી રીતે સુધારું?';

  @override
  String get faqRejectedA =>
      'મારી નોંધણી › નામંજૂર ખોલો, પછી સુધારીને ફરી મોકલો.';

  @override
  String get faqNeedsQ => 'નોંધણી માટે શું જોઈએ?';

  @override
  String get faqNeedsA =>
      'વ્યવસાય, પિકઅપ પોઇન્ટ પરની વ્યક્તિ, પિન, વેરહાઉસ, સમયપત્રક અને સામાન. GSTIN અને PAN હોય તો જ.';

  @override
  String get faqRequestsQ => 'સુપરવાઇઝરને મોકલેલી વિનંતી ક્યાં છે?';

  @override
  String get faqRequestsA => 'હોમ › મંજૂરી માગો › મારી વિનંતીઓ.';

  @override
  String get faqGpsQ => 'GPS વગર સ્રોત નોંધી શકું?';

  @override
  String get faqGpsA => 'હા. નકશા પર ગેટ પર હાથથી પિન મૂકો.';

  @override
  String visitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count મુલાકાત',
      one: '1 મુલાકાત',
    );
    return '$_temp0';
  }

  @override
  String registrationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count નોંધણી',
      one: '1 નોંધણી',
    );
    return '$_temp0';
  }

  @override
  String changesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ફેરફાર',
      one: '1 ફેરફાર',
    );
    return '$_temp0';
  }

  @override
  String get stateZeroKg => '0 kg';

  @override
  String get stateMissed => 'ચૂકાયું';

  @override
  String logVisitStep(int step, int total, String name) {
    return 'પગલું $step / $total · $name';
  }

  @override
  String get visitStepDetails => 'મુલાકાતની વિગતો';

  @override
  String get comingSoonTitle => 'ટૂંક સમયમાં';

  @override
  String get noPickupsPlannedTitle => 'હજી કોઈ પિકઅપ નથી';

  @override
  String get requestNotSent => 'વિનંતી મોકલાઈ નથી';

  @override
  String get requestNotSentMessage => 'કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get noSupervisorForPoint =>
      'આ પિકઅપ પોઇન્ટના હજુ કોઈ પિકઅપ સુપરવાઇઝર નથી. તેને કલેક્શન હેડને મોકલો.';

  @override
  String get requestPausePickups => 'પિકઅપ રોકો';

  @override
  String get requestPointDetails => 'પિકઅપ પોઇન્ટની વિગતો';

  @override
  String get requestComplaint => 'ફરિયાદ';

  @override
  String get answer => 'જવાબ આપો';

  @override
  String get answerSheetTitle => 'ફરિયાદનો જવાબ આપો';

  @override
  String get answerReplyHint => 'તમારો જવાબ લખો';

  @override
  String get answerAndSend => 'જવાબ મોકલો';

  @override
  String get answeredToastTitle => 'ફરિયાદનો જવાબ અપાયો!';

  @override
  String answeredToastMessage(String source) {
    return '$source ને તમારો જવાબ દેખાશે.';
  }

  @override
  String get statusAnswered => 'જવાબ અપાયો';

  @override
  String get pauseNone => 'હાલ કોઈ વિરામ નથી';

  @override
  String pauseRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String pauseUntilResumed(String from) {
    return '$from થી, ફરી શરૂ થાય ત્યાં સુધી';
  }

  @override
  String get reqReasonHours => 'કામના કલાકો બદલાયા';

  @override
  String get reqReasonMore => 'વધુ કચરો';

  @override
  String get reqReasonLess => 'ઓછો કચરો';

  @override
  String get reqReasonClosed => 'બંધ અથવા રિનોવેશન';

  @override
  String get reqReasonFestival => 'તહેવાર અથવા રજા';

  @override
  String get reqReasonOther => 'અન્ય';

  @override
  String get aboutMissed => 'પિકઅપ ચૂકી ગયું';

  @override
  String get aboutStaff => 'સ્ટાફનું વર્તન';

  @override
  String get aboutWeight => 'ખોટું વજન';

  @override
  String get aboutFeedback => 'પ્રતિસાદ અથવા સૂચન';

  @override
  String get complaintAbout => 'તે શેના વિશે છે';

  @override
  String get complaintWhat => 'શું થયું';

  @override
  String get complaintPickup => 'પિકઅપ';

  @override
  String get complaintPhoto => 'એક ફોટો જોડાયેલો છે';

  @override
  String get yourReply => 'તમારો જવાબ';

  @override
  String get inboxTabEmptyTitle => 'અહીં કંઈ નથી';

  @override
  String get inboxTabEmptyMessage => 'આ યાદી હાલ ખાલી છે.';

  @override
  String get decisionNotSaved => 'નિર્ણય સેવ થયો નથી';

  @override
  String recommendedByName(String name) {
    return '$name એ સૂચવ્યું';
  }

  @override
  String lastPickupOn(String date) {
    return 'છેલ્લું પિકઅપ $date';
  }

  @override
  String get noPickupYetLine => 'હજુ કોઈ પિકઅપ નથી';

  @override
  String get statusPaused => 'વિરામ પર';

  @override
  String get categoryBiWeekly => 'દર બે અઠવાડિયે';

  @override
  String get categoryMonthly => 'માસિક';

  @override
  String get categoryOneTime => 'એક વાર';

  @override
  String get pickupNotCancelled => 'પિકઅપ રદ થયું નથી';

  @override
  String numberOnly(String number) {
    return '$number';
  }

  @override
  String get emailInvalid => 'સાચું ઈમેલ સરનામું લખો.';

  @override
  String get gstinInvalid =>
      'GSTIN માં 15 અક્ષર હોય છે, જેમ કે 24ABCDE1234F1Z5.';

  @override
  String get panInvalid => 'PAN માં 10 અક્ષર હોય છે, જેમ કે ABCDE1234F.';

  @override
  String get gstinPanMismatch => 'આ PAN GSTIN માં આપેલા PAN થી અલગ છે.';

  @override
  String get upiInvalid => 'name@bank જેવું UPI ID લખો.';

  @override
  String get accountInvalid => '6 થી 20 અંક લખો.';

  @override
  String get ifscInvalid => 'SBIN0001234 જેવો IFSC લખો.';

  @override
  String get dateHasPassed => 'આ દિવસ વીતી ગયો છે. નવો દિવસ પસંદ કરો.';

  @override
  String get endDateInvalid =>
      'શરૂઆત પછીનો દિવસ પસંદ કરો, વધુમાં વધુ 60 દિવસ પછી.';

  @override
  String get endTimeInvalid => 'પૂરો થવાનો સમય શરૂઆત પછીનો હોવો જોઈએ.';

  @override
  String get visitNotSaved => 'મુલાકાત સેવ થઈ નથી';

  @override
  String get registrationNotSent => 'નોંધણી મોકલાઈ નથી';

  @override
  String get couldNotOpen => 'ખૂલી શક્યું નહીં';

  @override
  String get locationNotFound => 'સ્થાન મળ્યું નહીં';

  @override
  String get locationNotFoundMessage =>
      'આ એપ માટે લોકેશન ચાલુ કરો અને ફરી પ્રયાસ કરો.';

  @override
  String get noMatchTitle => 'કંઈ મળ્યું નથી';

  @override
  String get noVisitsMatch => 'આ ફિલ્ટર કે શોધમાં કોઈ મુલાકાત નથી.';

  @override
  String get noRegistrationsMatch => 'આ ફિલ્ટર કે શોધમાં કોઈ નોંધણી નથી.';

  @override
  String get filterNewThisWeek => 'આ અઠવાડિયે નવા';

  @override
  String get leadRegistered => 'સ્રોત તરીકે નોંધાયેલ';

  @override
  String get pointNotOnPhoneTitle => 'પિકઅપ પોઇન્ટ મળ્યો નથી';

  @override
  String get pointNotOnPhoneMessage =>
      'તે હજી આ ફોન પર નથી. સિંક કરીને ફરી પ્રયાસ કરો.';

  @override
  String get decisionRefusedTitle => 'વિનંતી મંજૂર થઈ નથી';

  @override
  String get stateCancelled => 'રદ';

  @override
  String get skipSourceClosed => 'પિકઅપ પોઇન્ટ બંધ';

  @override
  String get skipHoliday => 'રજા';

  @override
  String get skipSourceAsked => 'તેમણે છોડવા કહ્યું';

  @override
  String get skipVehicle => 'વાહન ઉપલબ્ધ નથી';

  @override
  String get skipCapacity => 'વાહન ભરેલું';

  @override
  String get skipTime => 'સમય ઓછો હતો';

  @override
  String get cancelShifted => 'બીજી જગ્યાએ ગયા';

  @override
  String lastSyncedHours(int count) {
    return 'છેલ્લું સિંક $count કલાક પહેલાં';
  }

  @override
  String get scheduleNow => 'અત્યારનું સમયપત્રક';

  @override
  String get patternWeekdays => 'કામના દિવસો (સોમ–શનિ)';

  @override
  String get patternAlternate => 'એકાંતરે દિવસે';

  @override
  String get patternBiWeekly => 'દર 2 અઠવાડિયે';

  @override
  String get patternMonthly => 'માસિક (તારીખો પસંદ કરો)';

  @override
  String get datesLabel => 'તારીખો';

  @override
  String get lastDay => 'છેલ્લો દિવસ';

  @override
  String get monthDaysNote =>
      'જે મહિનામાં પસંદ કરેલી તારીખ નથી, તેમાં છેલ્લો દિવસ લેવાય છે.';

  @override
  String get addAnotherTime => 'બીજો સમય ઉમેરો';

  @override
  String get removeTime => 'આ સમય કાઢી નાખો';

  @override
  String get timesOverlap => 'બે સમય એકબીજા પર આવી ન શકે.';

  @override
  String get scheduleDateNote =>
      'નવું સમયપત્રક આજથી કે પછીના કોઈ દિવસથી શરૂ થઈ શકે.';

  @override
  String get moreOptions => 'વધુ વિકલ્પો';

  @override
  String get holidaysSkip => 'રજામાં: નહીં';

  @override
  String get holidaysNextDay => 'રજામાં: પછીનો કામનો દિવસ';

  @override
  String get extraAllowed => 'વધારાના પિકઅપ ચાલુ';

  @override
  String get extraNotAllowed => 'વધારાના પિકઅપ નહીં';

  @override
  String endsOnDay(String date) {
    return '$date એ પૂરું';
  }

  @override
  String get endsOnOptional => 'ક્યારે પૂરું (વૈકલ્પિક)';

  @override
  String get endsOnLabel => 'ક્યારે પૂરું';

  @override
  String get noEndDate => 'અંતિમ તારીખ નથી';

  @override
  String get removeEndDate => 'અંતિમ તારીખ કાઢી નાખો';

  @override
  String get endBeforeStart => 'શરૂઆત પછીનો દિવસ પસંદ કરો.';

  @override
  String get onHoliday => 'વેરહાઉસની રજામાં';

  @override
  String get holidaySkip => 'પિકઅપ છોડો';

  @override
  String get holidayNextDay => 'પછીનો કામનો દિવસ';

  @override
  String get planExtraHelp => 'તમે અને સ્રોત એક વધુ માગી શકો.';

  @override
  String get oneTimePlanNote =>
      'આ તારીખે એક પિકઅપ, પછી કોઈ નિયમિત પિકઅપ નહીં. થોડા સમય માટે રોકવું હોય તો “પિકઅપ થોભાવો” વાપરો.';

  @override
  String newScheduleFrom(String date) {
    return '$date થી નવું સમયપત્રક';
  }

  @override
  String nextPickupsOn(String days) {
    return 'આગળના પિકઅપ: $days';
  }

  @override
  String get scheduleKeepsNote =>
      'જે પિકઅપ ખસેડાયા, છોડાયા કે વધારાના મગાયા છે, તે એમ જ રહેશે.';

  @override
  String replacesPlanned(String date) {
    return 'આ $date થી નક્કી થયેલા ફેરફારની જગ્યા લેશે.';
  }

  @override
  String get saveSchedule => 'સમયપત્રક સેવ કરો';

  @override
  String get scheduleChangedTitle => 'સમયપત્રક બદલાયું';

  @override
  String scheduleChangedLater(String source, String date, String supervisor) {
    return '$source નું નવું સમયપત્રક $date થી શરૂ થશે. ત્યાં સુધી પિકઅપ એમ જ રહેશે. $supervisor ને રૂટ જોવા જાણ થશે.';
  }

  @override
  String scheduleChangedToday(String source, String supervisor) {
    return '$source નું નવું સમયપત્રક આજથી શરૂ છે. $supervisor ને રૂટ જોવા જાણ થશે.';
  }

  @override
  String get scheduleNotSaved => 'સમયપત્રક સેવ ન થયું';

  @override
  String plannedFrom(String date, String summary) {
    return '$date થી: $summary';
  }

  @override
  String get everyDay => 'દરરોજ';

  @override
  String get everyDayButSunday => 'રવિવાર સિવાય દરરોજ';

  @override
  String get everyTwoDays => 'દર 2 દિવસે';

  @override
  String everyDays(String days) {
    return 'દર $days';
  }

  @override
  String everyTwoWeeksOn(String days) {
    return 'દર 2 અઠવાડિયે $days';
  }

  @override
  String everyMonthOn(String dates) {
    return 'દર મહિને $dates તારીખે';
  }

  @override
  String get lastDayInList => 'છેલ્લી';

  @override
  String oneTimeOn(String date) {
    return 'એક વાર, $date એ';
  }

  @override
  String listAnd(String first, String last) {
    return '$first અને $last';
  }

  @override
  String dayRange(String from, String to) {
    return '$from થી $to';
  }

  @override
  String get changePauseTitle => 'વિરામ બદલો';

  @override
  String get pausePlanned => 'વિરામ નક્કી છે';

  @override
  String get pausedNow => 'અત્યારે વિરામ પર';

  @override
  String get pauseUntilLabel => 'ક્યાં સુધી';

  @override
  String get untilDate => 'એક તારીખ';

  @override
  String get untilResumed => 'ફરી શરૂ થાય ત્યાં સુધી';

  @override
  String get pauseHasBegun =>
      'વિરામ શરૂ થઈ ગયો છે, એટલે પહેલો દિવસ બદલાશે નહીં.';

  @override
  String get pauseDateNote => 'પિકઅપ આજથી કે પછીના કોઈ દિવસથી થોભી શકે.';

  @override
  String pauseOverlap(String range) {
    return 'પહેલેથી વિરામ છે: $range. બીજા દિવસ પસંદ કરો, અથવા તે વિરામ બદલો.';
  }

  @override
  String get addNote => 'નોંધ લખો';

  @override
  String get noteTooShort => 'ઓછામાં ઓછા 3 અક્ષર લખો.';

  @override
  String noPickupsOn(String days) {
    return '$days એ પિકઅપ નહીં';
  }

  @override
  String noPickupsInRange(String range) {
    return 'પિકઅપ નહીં: $range';
  }

  @override
  String get noneInPause => 'આ દિવસોમાં કોઈ નિયમિત પિકઅપ નથી';

  @override
  String noPickupsFromUntilResumed(String date) {
    return '$date થી પિકઅપ નહીં, તમે ફરી શરૂ કરો ત્યાં સુધી';
  }

  @override
  String get noPickupsFromToday =>
      'આજથી પિકઅપ નહીં, તમે ફરી શરૂ કરો ત્યાં સુધી';

  @override
  String pickupsStartAgain(String date) {
    return 'પિકઅપ $date થી ફરી શરૂ થશે';
  }

  @override
  String pickupsCancelled(String days) {
    return 'રદ: $days';
  }

  @override
  String pickupsCancelledCount(String count) {
    return 'રદ થનારા પિકઅપ: $count';
  }

  @override
  String pauseEndsOn(String date) {
    return 'વિરામ $date એ પૂરો થશે';
  }

  @override
  String get pauseSavedTitle => 'વિરામ સેવ થયો';

  @override
  String get pickupsPausedTitle => 'પિકઅપ થોભ્યા';

  @override
  String pauseSavedRange(String source, String range, String supervisor) {
    return '$source ના પિકઅપ નહીં થાય: $range. $supervisor ને જાણ થશે.';
  }

  @override
  String pauseSavedOpen(String source, String date, String supervisor) {
    return '$date થી $source ના પિકઅપ નહીં થાય. ફરી ખૂલે ત્યારે તેના પેજ પરથી શરૂ કરો. $supervisor ને જાણ થશે.';
  }

  @override
  String pauseSavedToday(String source, String supervisor) {
    return 'આજથી $source ના પિકઅપ નહીં થાય. ફરી ખૂલે ત્યારે તેના પેજ પરથી શરૂ કરો. $supervisor ને જાણ થશે.';
  }

  @override
  String get saveChanges => 'ફેરફાર સેવ કરો';

  @override
  String get removePause => 'વિરામ કાઢી નાખો';

  @override
  String get removePauseTitle => 'વિરામ કાઢી નાખવો છે?';

  @override
  String removePauseMessage(String source) {
    return 'તે હજી શરૂ થયો નથી. $source ના પિકઅપ નક્કી મુજબ ચાલશે.';
  }

  @override
  String get resumePickups => 'પિકઅપ ફરી શરૂ કરો';

  @override
  String get resumeTitle => 'પિકઅપ ફરી શરૂ કરવા છે?';

  @override
  String resumeMessage(String source, String pickup) {
    return 'વિરામ અત્યારે પૂરો થશે. $source નો આગળનો પિકઅપ $pickup છે.';
  }

  @override
  String resumeMessagePlain(String source) {
    return 'વિરામ અત્યારે પૂરો થશે અને $source ના પિકઅપ આજથી ફરી શરૂ થશે.';
  }

  @override
  String get resumeShort => 'શરૂ કરો';

  @override
  String get removeShort => 'કાઢી નાખો';

  @override
  String get resumedTitle => 'પિકઅપ ફરી શરૂ';

  @override
  String resumedMessage(String source, String pickup) {
    return '$source નો આગળનો પિકઅપ $pickup છે.';
  }

  @override
  String resumedMessagePlain(String source) {
    return '$source ના પિકઅપ આજથી ફરી શરૂ છે.';
  }

  @override
  String get pauseChangedTitle => 'વિરામ બદલાયો';

  @override
  String get pauseRemovedTitle => 'વિરામ કાઢી નખાયો';

  @override
  String get pauseNotSaved => 'વિરામ સેવ ન થયો';

  @override
  String sinceUntilResumed(String date) {
    return '$date થી, ફરી શરૂ થાય ત્યાં સુધી';
  }

  @override
  String pausedTill(String date) {
    return '$date સુધી';
  }

  @override
  String get noPickupsPaused => 'વિરામ દરમિયાન પિકઅપ નહીં.';

  @override
  String get paymentNow => 'અત્યારની ચુકવણી';

  @override
  String get newTerms => 'નવી શરતો';

  @override
  String get rateLabel => 'ભાવ';

  @override
  String get oneRate => 'એક જ ભાવ';

  @override
  String get ratePerItem => 'દરેક આઇટમનો ભાવ';

  @override
  String get itemRateHint => '₹ પ્રતિ kg';

  @override
  String get paymentDay => 'ચુકવણીનો દિવસ';

  @override
  String get lastDayOfMonth => 'મહિનાનો છેલ્લો દિવસ';

  @override
  String dayOfMonth(String day) {
    return 'મહિનાની $day તારીખ';
  }

  @override
  String get paidBy => 'ચુકવણીની રીત';

  @override
  String get amountEachDay => 'દરેક ચુકવણીની રકમ';

  @override
  String get bankNameOptional => 'બેંકનું નામ (વૈકલ્પિક)';

  @override
  String newTermsFrom(String date) {
    return '$date થી નવી શરતો';
  }

  @override
  String payEvery(String day) {
    return 'દર $day';
  }

  @override
  String payOnMonthDay(String day) {
    return 'દર મહિનાની $day તારીખે';
  }

  @override
  String get payOnLastDay => 'દર મહિનાના છેલ્લા દિવસે';

  @override
  String get byCash => 'રોકડમાં';

  @override
  String get byUpi => 'UPI થી';

  @override
  String get byBank => 'બેંકમાં';

  @override
  String get byItem => 'આઇટમ પ્રમાણે';

  @override
  String paidPlan(String what, String when, String method) {
    return 'ચુકવણી $what, $when, $method';
  }

  @override
  String get termsDateNote => 'નવી શરતો આજથી કે પછીના કોઈ દિવસથી શરૂ થઈ શકે.';

  @override
  String get savePaymentTerms => 'ચુકવણીની શરતો સેવ કરો';

  @override
  String get termsSavedTitle => 'ચુકવણીની શરતો સેવ થઈ';

  @override
  String termsSavedLater(String source, String date) {
    return '$source ની નવી શરતો $date થી શરૂ થશે. ત્યાં સુધી ચુકવણી એમ જ રહેશે.';
  }

  @override
  String termsSavedToday(String source) {
    return '$source ની નવી શરતો આજથી શરૂ છે.';
  }

  @override
  String get termsNotSaved => 'ચુકવણીની શરતો સેવ ન થઈ';
}
