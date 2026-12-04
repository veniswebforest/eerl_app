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
}
