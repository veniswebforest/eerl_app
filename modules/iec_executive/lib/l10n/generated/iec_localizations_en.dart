// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'iec_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class IecLocalizationsEn extends IecLocalizations {
  IecLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get openMenu => 'Open menu';

  @override
  String get notifications => 'Notifications';

  @override
  String get onlineStatus => 'You’re Online';

  @override
  String get lastSyncedJustNow => 'Last synced just now';

  @override
  String lastSyncedMinutes(int count) {
    return 'Last synced $count min ago';
  }

  @override
  String get syncNow => 'Sync Now';

  @override
  String get todaysSummary => 'Today’s summary';

  @override
  String get newLeadsThisWeek => 'New leads this week';

  @override
  String get followUpsDueToday => 'Follow-ups due today';

  @override
  String get waitingForApproval => 'Waiting for approval';

  @override
  String get rejected => 'Rejected';

  @override
  String get collectionHead => 'Collection Head';

  @override
  String get call => 'Call';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get inbox => 'Inbox';

  @override
  String inboxToApprove(int count) {
    return '$count to approve';
  }

  @override
  String inboxComplaints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count complaints',
      one: '$count complaint',
    );
    return '$_temp0';
  }

  @override
  String inboxEscalations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count escalations',
      one: '$count escalation',
    );
    return '$_temp0';
  }

  @override
  String get inboxEmpty => 'Nothing waiting yet';

  @override
  String get openInbox => 'Open Inbox';

  @override
  String get myPickupPoints => 'My pickup points';

  @override
  String pickupPointsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pickup points',
      one: '$count pickup point',
    );
    return '$_temp0';
  }

  @override
  String pickupPointsRegistered(int count) {
    return '$count registered by you';
  }

  @override
  String pickupPointsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count need your attention',
      one: '$count needs your attention',
    );
    return '$_temp0';
  }

  @override
  String get pickupPointsEmpty =>
      'None yet · they show up once your registrations are approved';

  @override
  String get seeMyPickupPoints => 'See my pickup points';

  @override
  String get askForApproval => 'Ask for approval';

  @override
  String get askForApprovalDescription =>
      'Ask the supervisor or the Collection Head';

  @override
  String get myRequests => 'My requests';

  @override
  String get newRequest => 'New request';

  @override
  String get logVisit => 'Log a visit';

  @override
  String get logVisitDescription => 'A new lead or a follow-up visit';

  @override
  String get registerSource => 'Register a source';

  @override
  String get registerSourceDescription => 'For a business that agreed today';

  @override
  String get navHome => 'Home';

  @override
  String get navMyVisits => 'My visits';

  @override
  String get navMyRegistrations => 'My registrations';

  @override
  String get navProfile => 'Profile';

  @override
  String get comingSoon => 'This screen is coming soon.';

  @override
  String get logout => 'Log out';
}
