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
}
