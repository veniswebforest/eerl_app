// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'customer_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class CustomerLocalizationsGu extends CustomerLocalizations {
  CustomerLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get notifications => 'સૂચનાઓ';

  @override
  String get profile => 'પ્રોફાઇલ';

  @override
  String get myCollection => 'મારું કલેક્શન';

  @override
  String get periodToday => 'આજે';

  @override
  String get periodYesterday => 'ગઈકાલે';

  @override
  String get periodWeek => 'અઠવાડિયું';

  @override
  String get periodMonth => 'મહિનો';

  @override
  String get periodYear => 'વર્ષ';

  @override
  String get seeDetails => 'વિગતો જુઓ';

  @override
  String get collectionToday => 'આજે';

  @override
  String get collectionThisWeek => 'આ અઠવાડિયે';

  @override
  String get collectionThisMonth => 'આ મહિને';

  @override
  String get collectionThisYear => 'આ વર્ષે';

  @override
  String weightKg(String value) {
    return '$value કિગ્રા';
  }

  @override
  String pickupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count પિકઅપ',
      one: '1 પિકઅપ',
    );
    return '$_temp0';
  }

  @override
  String get noPickupsYet => 'હજી કોઈ પિકઅપ નથી';

  @override
  String changeOn(String change, String period) {
    return '$period કરતાં $change';
  }

  @override
  String changeComparedWith(String change, String period) {
    return '$period ની સરખામણીમાં $change';
  }

  @override
  String get previousYesterday => 'ગઈકાલ';

  @override
  String get previousDayBefore => 'આગલા દિવસ';

  @override
  String get previousWeek => 'ગયા અઠવાડિયા';

  @override
  String get milestoneReached => 'સિદ્ધિ મેળવી';

  @override
  String milestoneThanks(String amount) {
    return 'તમે $amount રિસાયકલ કર્યું. આભાર!';
  }

  @override
  String get share => 'શેર કરો';

  @override
  String get nextPickup => 'આગલું પિકઅપ';

  @override
  String get allPickups => 'બધા પિકઅપ';

  @override
  String dayToday(String date) {
    return 'આજે · $date';
  }

  @override
  String dayTomorrow(String date) {
    return 'આવતીકાલે · $date';
  }

  @override
  String get anyTime => 'કોઈ પણ સમયે';

  @override
  String get timeAm => 'am';

  @override
  String get timePm => 'pm';

  @override
  String usualVehicle(String number) {
    return 'નિયમિત વાહન · $number';
  }

  @override
  String lastPickup(String date, String weight) {
    return 'છેલ્લું પિકઅપ · $date · $weight';
  }

  @override
  String get firstPickupTitle => 'તમારું પહેલું પિકઅપ નક્કી થઈ રહ્યું છે';

  @override
  String get firstPickupBody => 'અમારી ટીમ તમને દિવસ અને સમય જણાવશે.';

  @override
  String get quickActions => 'ઝડપી કાર્યો';

  @override
  String get extraPickup => 'વધારાનું પિકઅપ';

  @override
  String get extraPickupHint => 'તમારા શેડ્યૂલ બહારનું પિકઅપ માગો';

  @override
  String get myRequests => 'મારી વિનંતીઓ';

  @override
  String get myRequestsHint => 'તમે જે માગ્યું છે તેની સ્થિતિ જુઓ';

  @override
  String waitingCount(int count) {
    return '$count બાકી';
  }

  @override
  String get recommendBusiness => 'કોઈ વ્યવસાયની ભલામણ કરો';

  @override
  String get recommendBusinessHint =>
      'રિસાયકલ લાયક કચરાવાળો કોઈ વ્યવસાય જાણો છો? અમને કહો';

  @override
  String get complaint => 'ફરિયાદ અથવા પ્રતિભાવ';

  @override
  String get complaintHint => 'સમસ્યા જણાવો, અથવા કહો અમારું કામ કેવું છે';

  @override
  String get myPickups => 'મારા પિકઅપ';

  @override
  String get byDay => 'દિવસ પ્રમાણે';

  @override
  String get byWeek => 'અઠવાડિયા પ્રમાણે';

  @override
  String get byMonth => 'મહિના પ્રમાણે';

  @override
  String get chartNoteDay => 'દરરોજ એકત્ર કિગ્રા';

  @override
  String get chartNoteWeek => 'દર અઠવાડિયે એકત્ર કિગ્રા';

  @override
  String get chartNoteMonth => 'દર મહિને એકત્ર કિગ્રા';

  @override
  String chartNoteWaiting(String note, String label) {
    return '$note · $label માં હજી કોઈ પિકઅપ નથી';
  }

  @override
  String get byItem => 'વસ્તુ પ્રમાણે';

  @override
  String milestoneRecycled(String amount) {
    return '$amount રિસાયકલ';
  }

  @override
  String milestoneSince(String month) {
    return '$month થી';
  }

  @override
  String milestoneNext(String amount) {
    return 'આગળ: $amount';
  }

  @override
  String get nothingCollectedTitle => 'હજી કશું એકત્ર થયું નથી';

  @override
  String get nothingCollectedBody =>
      'તમારા પહેલા પિકઅપ પછી, કુલ વજન અને દરેક વસ્તુ અહીં દેખાશે.';

  @override
  String shareCardBody(String name, String amount, String month) {
    return '$name એ $month થી Ecovision સાથે $amount કચરો રિસાયકલ કર્યો છે.';
  }

  @override
  String shareCardFooter(String place) {
    return 'ECOVISION · $place';
  }

  @override
  String shareMessage(String amount, String city) {
    return 'અમે Ecovision સાથે $amount કચરો રિસાયકલ કર્યો! ♻️ #Recycle$city';
  }

  @override
  String get noValue => '—';

  @override
  String get back => 'પાછા';

  @override
  String get comingSoonTitle => 'ટૂંક સમયમાં';

  @override
  String get comingSoon => 'આ સ્ક્રીન ટૂંક સમયમાં આવશે.';

  @override
  String get logout => 'લૉગઆઉટ';

  @override
  String usualDays(String name, String days) {
    return '$name · નિયમિત દિવસો $days';
  }

  @override
  String get dateLabel => 'તારીખ';

  @override
  String get chooseDate => 'તારીખ પસંદ કરો';

  @override
  String get dateNote =>
      'ઝાંખા દિવસો પસંદ ન થઈ શકે: વીતેલા દિવસો, 60 દિવસથી આગળના દિવસો, વેરહાઉસ બંધ હોય તે દિવસો (લાલ ટપકું) અને તમારા પિકઅપ રોકાયેલા હોય તે દિવસો. કારણ જોવા કોઈ એક પર ટૅપ કરો.';

  @override
  String get cancel => 'રદ કરો';

  @override
  String get done => 'થઈ ગયું';

  @override
  String get dayNotAvailable => 'દિવસ ઉપલબ્ધ નથી';

  @override
  String dayPast(String date) {
    return '$date વીતી ગયો છે.';
  }

  @override
  String dayTooFar(String date) {
    return '$date 60 દિવસથી આગળ છે.';
  }

  @override
  String dayClosed(String date) {
    return '$date ના રોજ વેરહાઉસ બંધ છે.';
  }

  @override
  String dayPaused(String date) {
    return '$date ના રોજ તમારા પિકઅપ રોકાયેલા છે.';
  }

  @override
  String get timeLabel => 'સમય';

  @override
  String timeMorning(String window) {
    return 'સવારે $window';
  }

  @override
  String timeAfternoon(String window) {
    return 'બપોરે $window';
  }

  @override
  String timeEvening(String window) {
    return 'સાંજે $window';
  }

  @override
  String get chooseTimes => 'સમય પસંદ કરો';

  @override
  String get timeFrom => 'થી';

  @override
  String get timeTo => 'સુધી';

  @override
  String get chooseTime => 'પસંદ કરો';

  @override
  String get timeOrderError => 'પૂરો થવાનો સમય શરૂઆતના સમય પછી હોવો જોઈએ.';

  @override
  String get kgLabel => 'આશરે કેટલા કિગ્રા?';

  @override
  String get kgHint => 'દા.ત. 80';

  @override
  String get sizeSmall => 'નાનું';

  @override
  String get sizeMedium => 'મધ્યમ';

  @override
  String get sizeLarge => 'મોટું';

  @override
  String get sizeNote =>
      'ખાતરી નથી? કોઈ કદ ટૅપ કરો અને અમે તે ભરી દઈશું: નાનું 50 કિગ્રા સુધી · મધ્યમ 50–200 કિગ્રા · મોટું 200 કિગ્રાથી વધુ.';

  @override
  String get noteLabel => 'નોંધ (વૈકલ્પિક)';

  @override
  String get noteHint => 'દા.ત. તહેવારના સ્ટૉકના વધારાના કાર્ડબોર્ડ બૉક્સ';

  @override
  String noteCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String get askForPickup => 'આ પિકઅપ માગો';

  @override
  String get requestSent => 'વિનંતી મોકલાઈ ગઈ';

  @override
  String requestSentBody(String name) {
    return '$name, તમારા પિકઅપ સુપરવાઇઝર, તેની પુષ્ટિ કરશે. તમને સૂચના મળશે, અને તમે તેને મારી વિનંતીઓમાં જોઈ શકશો.';
  }

  @override
  String get requestSentBodyNoName =>
      'તમારા પિકઅપ સુપરવાઇઝર તેની પુષ્ટિ કરશે. તમને સૂચના મળશે, અને તમે તેને મારી વિનંતીઓમાં જોઈ શકશો.';

  @override
  String get seeMyRequests => 'મારી વિનંતીઓ જુઓ';

  @override
  String get changeScheduleTitle => 'શેડ્યૂલ બદલો';

  @override
  String get changeScheduleBody => 'પિકઅપના દિવસો અથવા સમય બદલો';

  @override
  String get pausePickups => 'પિકઅપ રોકો';

  @override
  String get pausePickupsBody =>
      'રજા કે બંધ હોય ત્યારે થોડા સમય માટે પિકઅપ રોકો';

  @override
  String get currentSchedule => 'હાલનું શેડ્યૂલ';

  @override
  String get howOften => 'કેટલી વાર';

  @override
  String get choose => 'પસંદ કરો';

  @override
  String get patternDaily => 'દરરોજ';

  @override
  String get patternWeekdays => 'કામના દિવસો (સોમ–શનિ)';

  @override
  String get patternAlternate => 'એકાંતરે દિવસે';

  @override
  String get patternWeekly => 'સાપ્તાહિક (દિવસો પસંદ કરો)';

  @override
  String get patternBiWeekly => 'દર 2 અઠવાડિયે';

  @override
  String get patternMonthly => 'માસિક (તારીખો પસંદ કરો)';

  @override
  String get patternOneTime => 'એક વાર';

  @override
  String get oneTimeNote =>
      'આ તારીખે એક પિકઅપ, પછી કોઈ નિયમિત પિકઅપ નહીં. થોડા સમય માટે રોકવું હોય તો Pause વાપરો.';

  @override
  String get daysLabel => 'દિવસો';

  @override
  String get datesLabel => 'તારીખો';

  @override
  String get startsFrom => 'થી શરૂ';

  @override
  String nextPickups(String days) {
    return 'તમારા આગલા પિકઅપ: $days…';
  }

  @override
  String get reasonForChange => 'બદલાવનું કારણ';

  @override
  String get reasonHoursChanged => 'વ્યવસાયનો સમય બદલાયો';

  @override
  String get reasonMoreWaste => 'હવે કચરો વધુ છે';

  @override
  String get reasonLessWaste => 'કચરો ઓછો છે';

  @override
  String get reasonOther => 'અન્ય';

  @override
  String get addNote => 'નોંધ ઉમેરો (વૈકલ્પિક)';

  @override
  String get sendRequest => 'વિનંતી મોકલો';

  @override
  String requestCheckedBy(String name) {
    return 'અમારી ટીમમાંથી $name તે જોઈને તમને જણાવશે.';
  }

  @override
  String get requestCheckedByOffice => 'અમારી ઑફિસ તે જોઈને તમને જણાવશે.';

  @override
  String get untilPickupsStay => 'ત્યાં સુધી તમારા પિકઅપ જેમ છે તેમ રહેશે.';

  @override
  String get untilPickupsGoOn => 'ત્યાં સુધી પિકઅપ રાબેતા મુજબ ચાલુ રહેશે.';

  @override
  String get pauseFrom => 'થી';

  @override
  String get pauseTo => 'સુધી';

  @override
  String pauseNoPickupsOn(String days) {
    return '$days ના રોજ કોઈ પિકઅપ નહીં.';
  }

  @override
  String get pauseNoneInRange => 'આ દિવસોમાં કોઈ પિકઅપ આવતું નથી.';

  @override
  String pauseStartAgain(String date) {
    return '$date થી પિકઅપ ફરી શરૂ થશે.';
  }

  @override
  String listAnd(String first, String last) {
    return '$first અને $last';
  }

  @override
  String get reasonForPause => 'રોકવાનું કારણ';

  @override
  String get reasonClosed => 'બંધ / રિનોવેશન';

  @override
  String get reasonFestival => 'તહેવાર / રજા';

  @override
  String get sendTo => 'કોને મોકલવું';

  @override
  String sendToSupervisor(String name) {
    return 'પિકઅપ સુપરવાઇઝર · $name';
  }

  @override
  String sendToIec(String name) {
    return 'IEC એક્ઝિક્યુટિવ · $name';
  }

  @override
  String get aboutLabel => 'આ શેના વિશે છે?';

  @override
  String get aboutMissed => 'ચૂકી ગયેલું પિકઅપ';

  @override
  String get aboutStaff => 'સ્ટાફનું વર્તન';

  @override
  String get aboutWeight => 'ખોટું વજન';

  @override
  String get aboutFeedback => 'પ્રતિભાવ અથવા સૂચન';

  @override
  String get whichPickup => 'કયું પિકઅપ? (વૈકલ્પિક)';

  @override
  String get choosePickup => 'પિકઅપ પસંદ કરો';

  @override
  String get noPickupChosen => 'કોઈ પિકઅપ નહીં';

  @override
  String get whatHappened => 'શું થયું?';

  @override
  String get whatHappenedHint => 'દા.ત. બુધ 14 ઑક્ટોના રોજ વાહન આવ્યું નહીં';

  @override
  String get addPhoto => 'ફોટો ઉમેરો (વૈકલ્પિક)';

  @override
  String get escalateNote =>
      '3 ફૉલો-અપ પછી પણ જવાબ નથી? તમે તેને મારી વિનંતીઓમાંથી Collection Head સુધી લઈ જઈ શકો છો.';

  @override
  String get send => 'મોકલો';

  @override
  String complaintSentTo(String name) {
    return 'ફરિયાદ $name ને મોકલાઈ';
  }

  @override
  String get complaintSent => 'ફરિયાદ મોકલાઈ ગઈ';

  @override
  String get followInRequests => 'તેને મારી વિનંતીઓમાં જુઓ.';

  @override
  String get recommendSubtitle =>
      'રિસાયકલ લાયક કચરાવાળો કોઈ વ્યવસાય જાણો છો? અમારી ટીમ તેમનો સંપર્ક કરશે.';

  @override
  String get businessName => 'વ્યવસાયનું નામ';

  @override
  String get businessNameHint => 'દા.ત. Hotel Rajdhani';

  @override
  String get contactPerson => 'સંપર્ક વ્યક્તિ (વૈકલ્પિક)';

  @override
  String get contactPersonHint => 'દા.ત. Rakesh Joshi';

  @override
  String get mobileNumber => 'મોબાઇલ નંબર';

  @override
  String get mobileNumberHint => 'દા.ત. 98765 43210';

  @override
  String get areaLabel => 'વિસ્તાર';

  @override
  String get chooseArea => 'વિસ્તાર પસંદ કરો';

  @override
  String get addressLabel => 'સરનામું અથવા લૅન્ડમાર્ક (વૈકલ્પિક)';

  @override
  String get addressHint => 'દા.ત. Vesu Char Rasta પાસે';

  @override
  String get businessType => 'વ્યવસાયનો પ્રકાર (વૈકલ્પિક)';

  @override
  String get recommendNoteHint => 'દા.ત. દર અઠવાડિયે આશરે 50 કિગ્રા કાર્ડબોર્ડ';

  @override
  String get thankYou => 'આભાર!';

  @override
  String teamWillContact(String name) {
    return 'અમારી ટીમ ટૂંક સમયમાં $name નો સંપર્ક કરશે.';
  }

  @override
  String get recommendAnother => 'બીજો સૂચવો';

  @override
  String get tabUpcoming => 'આવનારા';

  @override
  String get tabPast => 'પાછલા';

  @override
  String get groupThisWeek => 'આ અઠવાડિયે';

  @override
  String get groupNextWeek => 'આવતા અઠવાડિયે';

  @override
  String get groupLastWeek => 'ગયા અઠવાડિયે';

  @override
  String get groupLater => 'પછી';

  @override
  String get groupEarlier => 'અગાઉ';

  @override
  String pickupExtra(String date) {
    return '$date · વધારાનું પિકઅપ';
  }

  @override
  String aboutKg(String weight) {
    return 'આશરે $weight';
  }

  @override
  String get statusScheduled => 'નક્કી';

  @override
  String get statusConfirmed => 'પુષ્ટિ થઈ';

  @override
  String get statusWaiting => 'બાકી';

  @override
  String get statusDeclined => 'નકારાઈ';

  @override
  String get statusCollected => 'એકત્ર કર્યું';

  @override
  String get statusSkipped => 'છોડી દેવાયું';

  @override
  String get statusCancelled => 'રદ';

  @override
  String get statusNotCollected => 'એકત્ર થયું નથી';

  @override
  String get statusNothingCollected => 'કશું એકત્ર થયું નથી';

  @override
  String collectedAtTime(String time) {
    return '$time વાગ્યે એકત્ર';
  }

  @override
  String skippedBecause(String reason) {
    return 'છોડી દેવાયું · $reason';
  }

  @override
  String get tagWeightCorrected => 'વજન સુધારાયું';

  @override
  String tagComplaint(String status) {
    return 'ફરિયાદ · $status';
  }

  @override
  String tagCorrection(String status) {
    return 'સુધારો · $status';
  }

  @override
  String get tagWaiting => 'બાકી';

  @override
  String get tagAnswered => 'જવાબ મળ્યો';

  @override
  String get tagApproved => 'મંજૂર';

  @override
  String get tagDeclined => 'નકારાઈ';

  @override
  String get noUpcomingTitle => 'હજી કોઈ પિકઅપ નક્કી નથી';

  @override
  String get noUpcomingBody =>
      'અમારી ટીમ તમારા પહેલા પિકઅપનો દિવસ અને સમય નક્કી કરશે, પછી તમારા પિકઅપ અહીં દેખાશે.';

  @override
  String get noPastTitle => 'હજી કોઈ પાછલું પિકઅપ નથી';

  @override
  String get noPastBody =>
      'દરેક પિકઅપ પૂરું થયા પછી અહીં દેખાશે, શું એકત્ર થયું અને તેનું વજન કેટલું હતું તે સાથે.';

  @override
  String pickupOn(String date) {
    return 'પિકઅપ · $date';
  }

  @override
  String get pickupDetails => 'પિકઅપની વિગતો';

  @override
  String get pickupRecord => 'પિકઅપનો રેકોર્ડ';

  @override
  String get whenLabel => 'ક્યારે';

  @override
  String whenValue(String day, String time) {
    return '$day · $time';
  }

  @override
  String dayTodayComma(String date) {
    return 'આજે, $date';
  }

  @override
  String dayTomorrowComma(String date) {
    return 'આવતીકાલે, $date';
  }

  @override
  String get vehicleAndDriver => 'વાહન અને ડ્રાઇવર';

  @override
  String get vehicleShownDayBefore => 'એક દિવસ પહેલાં દેખાશે';

  @override
  String get statusLabel => 'સ્થિતિ';

  @override
  String get collectedOn => 'એકત્ર કર્યાની તારીખ';

  @override
  String get itemsCollected => 'એકત્ર વસ્તુઓ';

  @override
  String totalKg(String weight) {
    return 'કુલ $weight';
  }

  @override
  String get photos => 'ફોટા';

  @override
  String get correctionsAndComplaints => 'સુધારા અને ફરિયાદો';

  @override
  String get whySkipped => 'તે કેમ છોડી દેવાયું';

  @override
  String nextPickupOn(String when) {
    return 'આગલું પિકઅપ: $when';
  }

  @override
  String whenComma(String date, String time) {
    return '$date, $time';
  }

  @override
  String get complainAboutPickup => 'આ પિકઅપ વિશે ફરિયાદ કરો';

  @override
  String get reportMistake => 'ભૂલ જણાવો';

  @override
  String pickupOnAt(String when) {
    return '$when નું પિકઅપ';
  }

  @override
  String get whatIsWrong => 'શું ખોટું છે?';

  @override
  String get wrongWeight => 'વજન';

  @override
  String get wrongItem => 'વસ્તુ';

  @override
  String get wrongDateTime => 'તારીખ અથવા સમય';

  @override
  String get wrongVehicle => 'વાહન નંબર';

  @override
  String get itemLabel => 'વસ્તુ';

  @override
  String get recordedLabel => 'નોંધાયેલું';

  @override
  String get correctWeight => 'સાચું વજન';

  @override
  String get correctWeightHint => 'દા.ત. 10.5';

  @override
  String get mistakeNote => 'નોંધ';

  @override
  String get mistakeNoteHint => 'અમને કહો શું ખોટું છે';

  @override
  String mistakeInfo(String name) {
    return '$name તેને વેબ્રિજ સ્લિપ સાથે સરખાવીને તમને જણાવશે. પુષ્ટિ થયા પછી રેકોર્ડ બદલાશે.';
  }

  @override
  String get mistakeInfoNoName =>
      'અમારી ટીમ તેને વેબ્રિજ સ્લિપ સાથે સરખાવીને તમને જણાવશે. પુષ્ટિ થયા પછી રેકોર્ડ બદલાશે.';

  @override
  String get untilRecordStays => 'ત્યાં સુધી રેકોર્ડ જેમ છે તેમ રહેશે.';

  @override
  String get notificationsTitle => 'સૂચનાઓ';

  @override
  String get noticeToday => 'આજે';

  @override
  String get noticeEarlier => 'અગાઉ';

  @override
  String get justNow => 'હમણાં';

  @override
  String minutesAgo(int count) {
    return '$count મિનિટ પહેલાં';
  }

  @override
  String yesterdayAt(String time) {
    return 'ગઈકાલે, $time';
  }

  @override
  String get noNotificationsTitle => 'હજી કોઈ સૂચના નથી';

  @override
  String get noNotificationsBody =>
      'તમારા પિકઅપ અને વિનંતીઓના સમાચાર અહીં દેખાશે.';

  @override
  String get yourDetails => 'તમારી વિગતો';

  @override
  String get addressShort => 'સરનામું';

  @override
  String get signedInWith => 'આનાથી સાઇન ઇન';

  @override
  String get account => 'ખાતું';

  @override
  String get myPickupPoint => 'મારું પિકઅપ પૉઇન્ટ';

  @override
  String get myPickupPointBody => 'વિગતો, લોકો અને સ્થાન';

  @override
  String get myRequestsBody => 'તમારી વિનંતીઓ અને જવાબો';

  @override
  String get logoutBody => 'તમારા ખાતામાંથી સાઇન આઉટ કરો';

  @override
  String get logoutQuestion => 'લૉગ આઉટ કરવું છે?';

  @override
  String get logoutMessage =>
      'ફરી સાઇન ઇન કરવા તમારા ફોન કે ઇમેઇલ પર મોકલેલો કોડ જોઈશે.';

  @override
  String get logOut => 'લૉગ આઉટ';

  @override
  String get aboutTitle => 'વિશે';

  @override
  String get categoryLabel => 'શ્રેણી';

  @override
  String get scheduleLabel => 'શેડ્યૂલ';

  @override
  String get materialLabel => 'સામગ્રી';

  @override
  String get zoneAndArea => 'ઝોન અને વિસ્તાર';

  @override
  String get registeredOn => 'નોંધણીની તારીખ';

  @override
  String get agreementTill => 'કરારની મુદત';

  @override
  String get ourTeam => 'તમારા માટે અમારી ટીમ';

  @override
  String get roleIec => 'IEC એક્ઝિક્યુટિવ';

  @override
  String get roleSupervisor => 'પિકઅપ સુપરવાઇઝર';

  @override
  String get roleHead => 'Collection Head';

  @override
  String get call => 'કૉલ';

  @override
  String get usualVehicleLabel => 'સામાન્ય રીતે આવતું વાહન';

  @override
  String get personAtPoint => 'પિકઅપ પૉઇન્ટ પરની વ્યક્તિ';

  @override
  String get nameAndRole => 'નામ અને ભૂમિકા';

  @override
  String get mobileLabel => 'મોબાઇલ';

  @override
  String get emailLabel => 'ઇમેઇલ';

  @override
  String waitingToBeConfirmed(String change) {
    return 'પુષ્ટિની રાહમાં: $change';
  }

  @override
  String get editPerson => 'વ્યક્તિ બદલો';

  @override
  String get addressAndLocation => 'સરનામું અને સ્થાન';

  @override
  String get editAddress => 'સરનામું અને સ્થાન બદલો';

  @override
  String get nameLabel => 'નામ';

  @override
  String get roleOptional => 'ભૂમિકા (વૈકલ્પિક)';

  @override
  String get roleHint => 'દા.ત. મેનેજર';

  @override
  String get driverCallsNote =>
      'ડ્રાઇવર આને કૉલ કરે છે. તેનાથી તમારો સાઇન ઇન નંબર બદલાતો નથી.';

  @override
  String get emailHint => 'દા.ત. manager@example.in';

  @override
  String personChangeInfo(String name) {
    return 'અમારી ટીમમાંથી $name આ જોઈને તમને જણાવશે. ત્યાં સુધી તમારી હાલની વિગતો રહેશે.';
  }

  @override
  String get personChangeInfoOffice =>
      'અમારી ઑફિસ આ જોઈને તમને જણાવશે. ત્યાં સુધી તમારી હાલની વિગતો રહેશે.';

  @override
  String get untilDetailsStay => 'ત્યાં સુધી તમારી હાલની વિગતો રહેશે.';

  @override
  String get myRequestsSubtitle => 'તમે જે માગ્યું તે બધું, અને જવાબો';

  @override
  String get filterAll => 'બધા';

  @override
  String get filterWaiting => 'બાકી';

  @override
  String get filterApproved => 'મંજૂર';

  @override
  String get filterDeclined => 'નકારાઈ';

  @override
  String get filterAnswered => 'જવાબ મળ્યો';

  @override
  String withPerson(String name, String role) {
    return '$name ($role) પાસે';
  }

  @override
  String get withOffice => 'અમારી ઑફિસ પાસે';

  @override
  String followUpsCount(int count) {
    return 'ફૉલો-અપ: $count';
  }

  @override
  String noAnswerSince(String date) {
    return '$date થી કોઈ જવાબ નથી';
  }

  @override
  String sentOn(String date) {
    return '$date ના રોજ મોકલ્યું';
  }

  @override
  String get followUp => 'ફૉલો અપ';

  @override
  String get escalate => 'આગળ મોકલો';

  @override
  String get noRequestsTitle => 'હજી કોઈ વિનંતી નથી';

  @override
  String get noRequestsBody =>
      'તમે મોકલેલા વધારાના પિકઅપ, ફેરફાર અને ફરિયાદો અમારા જવાબ સાથે અહીં દેખાય છે.';

  @override
  String get followUpSent => 'ફૉલો-અપ મોકલાઈ ગયું';

  @override
  String followUpSentBody(String name, String subject, int count, int limit) {
    return 'અમે $name ને તમારા $subject વિશે યાદ અપાવ્યું છે (ફૉલો-અપ $count). $limit પછી પણ જવાબ ન મળે, તો તમે તેને Collection Head સુધી લઈ જઈ શકો છો.';
  }

  @override
  String get ok => 'ઓકે';

  @override
  String get escalateTitle => 'ફરિયાદ આગળ મોકલો';

  @override
  String escalateSubtitle(String subject) {
    return 'Collection Head ને · $subject';
  }

  @override
  String notAnswered(String name, String role, int count, String dates) {
    return '$name ($role) એ $count ફૉલો-અપ પછી પણ જવાબ આપ્યો નથી: $dates.';
  }

  @override
  String get stillWrong => 'હજી શું ખોટું છે (વૈકલ્પિક)';

  @override
  String get stillWrongHint => 'કહો હજી શું ઠીક થયું નથી';

  @override
  String goesToHead(String name) {
    return 'આ તમારા ફૉલો-અપ સાથે $name (Collection Head) ને જશે. જવાબ તમે મારી વિનંતીઓમાં જોશો.';
  }

  @override
  String get goesToHeadNoName =>
      'આ તમારા ફૉલો-અપ સાથે અમારા Collection Head ને જશે. જવાબ તમે મારી વિનંતીઓમાં જોશો.';

  @override
  String get sendToHead => 'Collection Head ને મોકલો';

  @override
  String get sentToHead => 'Collection Head ને મોકલાઈ ગયું';

  @override
  String sentToHeadBody(String name, int count) {
    return '$name, અમારા Collection Head, તમારી ફરિયાદ અને તમારા $count ફૉલો-અપ જોઈ શકે છે. જવાબ મારી વિનંતીઓમાં દેખાશે.';
  }

  @override
  String sentToHeadBodyNoName(int count) {
    return 'અમારા Collection Head તમારી ફરિયાદ અને તમારા $count ફૉલો-અપ જોઈ શકે છે. જવાબ મારી વિનંતીઓમાં દેખાશે.';
  }

  @override
  String get dragPinNote =>
      'નકશો ખસેડો જેથી પિન તમારા ગેટ પર આવે. વાહન તમને આ પિનથી શોધે છે.';

  @override
  String get useMyLocation => 'મારું હાલનું સ્થાન વાપરો';

  @override
  String get locationUnavailableTitle => 'સ્થાન મળ્યું નથી';

  @override
  String get locationUnavailable =>
      'લોકેશન ચાલુ કરો અને ઍપને પરવાનગી આપો, પછી ફરી પ્રયત્ન કરો.';

  @override
  String get buildingLabel => 'બિલ્ડિંગ';

  @override
  String get buildingHint => 'દા.ત. U 9, 10, Siddhgiri Tower';

  @override
  String get streetLabel => 'રસ્તો';

  @override
  String get streetHint => 'દા.ત. B/H Navyug College Rd';

  @override
  String get newAreaNote => 'નવો વિસ્તાર તમારા પિકઅપ સુપરવાઇઝરને બદલી શકે છે.';

  @override
  String get pinCodeLabel => 'પિન કોડ';

  @override
  String get pinCodeHint => 'દા.ત. 395009';

  @override
  String addressChangeInfo(String name) {
    return 'અમારી ટીમમાંથી $name નવું સરનામું અને પિન તપાસશે, પછી જ વાહન તે વાપરશે. ત્યાં સુધી તમારું હાલનું સરનામું રહેશે.';
  }

  @override
  String get addressChangeInfoOffice =>
      'અમારી ઑફિસ નવું સરનામું અને પિન તપાસશે, પછી જ વાહન તે વાપરશે. ત્યાં સુધી તમારું હાલનું સરનામું રહેશે.';

  @override
  String get untilAddressStays => 'ત્યાં સુધી તમારું હાલનું સરનામું રહેશે.';

  @override
  String get requestSchedule => 'શેડ્યૂલમાં ફેરફાર';

  @override
  String get requestPause => 'વિરામ';

  @override
  String get requestPoint => 'પિકઅપ પોઇન્ટની વિગતો';

  @override
  String requestCorrection(String day) {
    return 'સુધારો · $day નું પિકઅપ';
  }

  @override
  String get requestCorrectionPlain => 'સુધારો';

  @override
  String get requestComplaint => 'ફરિયાદ';

  @override
  String requestComplaintAbout(String about) {
    return 'ફરિયાદ · $about';
  }

  @override
  String get requestExtra => 'વધારાનું પિકઅપ';

  @override
  String get requestOther => 'વિનંતી';

  @override
  String pauseRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String pauseUntilResumed(String from) {
    return '$from થી, ફરી શરૂ થાય ત્યાં સુધી';
  }

  @override
  String replyBy(String name, String reply) {
    return '$name: “$reply”';
  }

  @override
  String reasonWith(String summary, String reason) {
    return '$summary · કારણ: $reason';
  }

  @override
  String get skipSourceClosed => 'પિકઅપ પોઇન્ટ બંધ હતો';

  @override
  String get skipHoliday => 'રજા';

  @override
  String get skipSourceAsked => 'તમે તે છોડવા કહ્યું';

  @override
  String get skipVehicle => 'કોઈ વાહન ઉપલબ્ધ ન હતું';

  @override
  String get skipCapacity => 'વાહન ભરાઈ ગયું હતું';

  @override
  String get skipTime => 'પૂરતો સમય ન હતો';

  @override
  String get skipOther => 'અન્ય કારણ';

  @override
  String get cancelledPaused => 'વિરામ પર';

  @override
  String get cancelledHoliday => 'વેરહાઉસની રજા';

  @override
  String get modeSorted => 'અલગ કરેલું';

  @override
  String get modeMixed => 'મિશ્ર';

  @override
  String materialSorted(String items) {
    return 'અલગ કરેલું: $items';
  }

  @override
  String get mixedWaste => 'મિશ્ર કચરો';

  @override
  String get couldNotSend => 'મોકલી શકાયું નથી';

  @override
  String get tryAgain => 'કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get offlineTitle => 'તમે ઑફલાઇન છો';

  @override
  String get offlineRecommend =>
      'વ્યવસાય સૂચવવા ઇન્ટરનેટ જોઈએ. કનેક્ટ કરીને ફરી પ્રયાસ કરો.';

  @override
  String get changePointDetails => 'પિકઅપ પોઇન્ટની વિગતો બદલો';

  @override
  String get callYourContact => 'કૃપા કરીને તમારા Ecovision સંપર્કને કૉલ કરો.';

  @override
  String pointChangePerson(String value) {
    return 'વ્યક્તિ: $value';
  }

  @override
  String pointChangeMobile(String value) {
    return 'મોબાઇલ: $value';
  }

  @override
  String pointChangeEmail(String value) {
    return 'ઇમેઇલ: $value';
  }

  @override
  String pointChangeAddress(String value) {
    return 'સરનામું: $value';
  }

  @override
  String get summaryTitle => 'સારાંશ';

  @override
  String get summaryUpcoming => 'આવનારા પિકઅપ';

  @override
  String get summaryPast => 'અગાઉના પિકઅપ';

  @override
  String get summaryWaiting => 'રાહ જોતી વિનંતીઓ';

  @override
  String get escalateTitleRequest => 'વિનંતી આગળ મોકલો';

  @override
  String notAnsweredPlain(String name, String role, int count) {
    return '$name ($role) એ $count ફૉલો-અપ પછી પણ જવાબ આપ્યો નથી.';
  }

  @override
  String sentToHeadBodyRequest(String name, int count) {
    return '$name, અમારા Collection Head, તમારી વિનંતી અને તમારા $count ફૉલો-અપ જોઈ શકે છે. જવાબ મારી વિનંતીઓમાં દેખાશે.';
  }

  @override
  String sentToHeadBodyRequestNoName(int count) {
    return 'અમારા Collection Head તમારી વિનંતી અને તમારા $count ફૉલો-અપ જોઈ શકે છે. જવાબ મારી વિનંતીઓમાં દેખાશે.';
  }

  @override
  String get statusNotAnswered => 'જવાબ મળ્યો નથી';

  @override
  String scheduleFrom(String date) {
    return '$date થી નવું શેડ્યૂલ';
  }

  @override
  String escalateHint(int limit, int done) {
    return '$limit ફૉલો-અપ પછી પણ જવાબ ન મળે તો આગળ મોકલવાનું ખૂલે છે. અત્યાર સુધી: $limit માંથી $done. તમે દિવસમાં એક વાર ફૉલો-અપ કરી શકો છો.';
  }

  @override
  String get extraCallSupervisor =>
      'વધારાના પિકઅપ માટે તમારા પિકઅપ સુપરવાઇઝરને કૉલ કરો.';

  @override
  String get escalateNotYet => 'આગળ મોકલવાનું હજી ખૂલ્યું નથી';

  @override
  String decidedByName(String name) {
    return '$name દ્વારા';
  }

  @override
  String iecWillContact(String name) {
    return 'અમારી ટીમમાંથી $name તેમનો સંપર્ક કરશે.';
  }
}
