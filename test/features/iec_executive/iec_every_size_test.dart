import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/approval/data/iec_approval_mock_data.dart';
import 'package:iec_executive/features/approval/view/iec_ask_approval_screen.dart';
import 'package:iec_executive/features/home/data/iec_home_mock_data.dart';
import 'package:iec_executive/features/home/view/iec_home_screen.dart';
import 'package:iec_executive/features/inbox/data/iec_inbox_mock_data.dart';
import 'package:iec_executive/features/inbox/view/iec_inbox_screen.dart';
import 'package:iec_executive/features/my_requests/data/iec_my_requests_mock_data.dart';
import 'package:iec_executive/features/my_requests/view/iec_my_requests_screen.dart';
import 'package:iec_executive/features/pickup_points/data/iec_pickup_points_mock_data.dart';
import 'package:iec_executive/features/pickup_points/view/iec_pickup_points_screen.dart';
import 'package:iec_executive/features/profile/data/iec_profile_mock_data.dart';
import 'package:iec_executive/features/profile/view/iec_delete_account_flow.dart';
import 'package:iec_executive/features/profile/view/iec_help_screen.dart';
import 'package:iec_executive/features/profile/view/iec_notifications_screen.dart';
import 'package:iec_executive/features/profile/view/iec_profile_screen.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/register_source/view/iec_register_source_screen.dart';
import 'package:iec_executive/features/registrations/data/iec_registrations_mock_data.dart';
import 'package:iec_executive/features/registrations/view/iec_my_registrations_screen.dart';
import 'package:iec_executive/features/registrations/view/iec_registration_screen.dart';
import 'package:iec_executive/features/request/view/iec_request_screen.dart';
import 'package:iec_executive/features/source/data/iec_source_mock_data.dart';
import 'package:iec_executive/features/source/model/iec_source_detail.dart';
import 'package:iec_executive/features/source/model/iec_source_plan.dart';
import 'package:iec_executive/features/source/view/iec_cancel_pickup_screen.dart';
import 'package:iec_executive/features/source/view/iec_change_schedule_screen.dart';
import 'package:iec_executive/features/source/view/iec_pause_screen.dart';
import 'package:iec_executive/features/source/view/iec_payment_terms_screen.dart';
import 'package:iec_executive/features/source/view/iec_source_detail_screen.dart';
import 'package:iec_executive/features/visits/data/iec_visits_mock_data.dart';
import 'package:iec_executive/features/visits/view/iec_lead_detail_screen.dart';
import 'package:iec_executive/features/visits/view/iec_log_visit_screen.dart';
import 'package:iec_executive/features/visits/view/iec_my_visits_screen.dart';
import 'package:iec_executive/features/visits/view/iec_not_interested_screen.dart';
import 'package:iec_executive/features/visits/view/iec_update_follow_up_screen.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

/// Every IEC screen on the phones and tablets the app runs on, in the three
/// languages, with large text, and its form with the keyboard open. An
/// overflow throws, so a test that passes has none.
final _visits = IecVisitsMockData.visits;
final _lead = _visits.leads.first;
final _source = IecSourceMockData.active('Riverside Cafe');

/// Paused now, and with everything that can be planned.
IecSourceDetail _paused() {
  final plan = _source.plan!;
  final later = DateTime(2026, 11, 2);
  final schedule = IecSchedule(
    pattern: IecSchedulePattern.monthly,
    startsOn: later,
    monthDays: const {1, 5, 10, 15, 20, 25, iecLastDay},
    slots: const [('08:00', '10:30'), ('11:00', '13:00'), ('16:00', '19:00')],
  );
  const terms = IecPaymentTerms(
    type: IecPaymentType.perKg,
    itemRates: {'milk-pouch': 1400.5, 'cardboard': 9},
    monthDay: iecLastDay,
    method: IecPayMethod.bank,
    accountName: 'Shree Sai Dairy',
    accountNumber: '000012345678',
    ifsc: 'SBIN0001234',
  );
  return _source.copyWith(
    paused: true,
    plan: plan.copyWith(
      schedules: [
        IecScheduleVersion(
          from: DateTime(2026, 3, 12),
          summary: 'Every month on the 1st, 5th, 10th and last day',
          schedule: schedule,
        ),
        IecScheduleVersion(
          from: later,
          summary: 'Every Mon, Wed, Fri and Sat, 08:00–10:00',
          schedule: schedule,
        ),
      ],
      terms: [
        IecTermsVersion(
          from: DateTime(2026, 3, 12),
          summary: 'Paid by item',
          terms: terms,
        ),
        IecTermsVersion(
          from: later,
          summary: 'Paid ₹12 per kg, every Monday, in cash',
        ),
      ],
      pauses: [
        IecPause(
          id: 'p-1',
          from: DateTime(2026, 10, 20),
          to: DateTime(2026, 10, 30),
          reason: 'Closed or renovation: New floor in the back room',
        ),
        IecPause(
          id: 'p-2',
          from: DateTime(2026, 11, 7),
          reason: 'Festival or holiday',
        ),
      ],
    ),
  );
}

/// The tabs are shown inside the shell's Scaffold.
final _screens = <String, Widget Function()>{
  'Home': () => Scaffold(
    body: IecHomeScreen(
      data: IecHomeMockData.workingDay,
      onOpenTab: (_, {filter}) {},
      onOpenMenu: () {},
      onOpenInbox: () {},
      onOpenPickupPoints: () {},
      onNewRequest: () {},
      onOpenRequests: () {},
      onLogVisit: () {},
      onRegisterSource: () {},
      onSync: () async {},
    ),
  ),
  'My visits': () => Scaffold(
    body: IecMyVisitsScreen(
      data: _visits,
      onLogVisit: () {},
      onOpenLead: (_) {},
    ),
  ),
  'My registrations': () => Scaffold(
    body: IecMyRegistrationsScreen(
      registrations: IecRegistrationsMockData.all,
      onRegisterSource: () {},
      onOpen: (_) {},
    ),
  ),
  'Profile': () => Scaffold(
    body: IecProfileScreen(
      profile: IecProfileMockData.profile,
      onSync: () {},
      onLogout: () {},
    ),
  ),
  'Lead details': () => IecLeadDetailScreen(lead: _lead, today: _visits.today),
  'Not interested': () =>
      IecNotInterestedScreen(lead: _lead, today: _visits.today),
  'Registration': () =>
      IecRegistrationScreen(registration: IecRegistrationsMockData.all.last),
  'Inbox': () => IecInboxScreen(data: IecInboxMockData.requests),
  'Request': () =>
      IecRequestScreen(request: IecInboxMockData.requests.toApprove.first),
  'My requests': () =>
      IecMyRequestsScreen(data: IecMyRequestsMockData.requests),
  'Pickup points': () =>
      IecPickupPointsScreen(data: IecPickupPointsMockData.points),
  'Source': () => IecSourceDetailScreen(source: _source),
  'Paused source': () => IecSourceDetailScreen(source: _paused()),
  'Notifications': () => const IecNotificationsScreen(
    notifications: IecProfileMockData.notifications,
  ),
  'Help': () => const IecHelpScreen(
    supportPhone: '9825000000',
    supportWhatsapp: '9825000000',
  ),
};

/// Screens one types in.
final _forms = <String, Widget Function()>{
  'Log a visit': () => IecLogVisitScreen(data: _visits),
  'Update follow-up': () =>
      IecUpdateFollowUpScreen(lead: _lead, today: _visits.today),
  'Register a source': () =>
      IecRegisterSourceScreen(today: _visits.today, lead: _lead),
  'New request': () => IecAskApprovalScreen(data: IecApprovalMockData.form),
  'Cancel a pickup': () => IecCancelPickupScreen(source: _source),
  'Change schedule': () =>
      IecChangeScheduleScreen(source: _source, plan: _source.plan!),
  'Change a monthly schedule': () =>
      IecChangeScheduleScreen(source: _paused(), plan: _paused().plan!),
  'Pause pickups': () => IecPauseScreen(source: _source, plan: _source.plan!),
  'Change a pause': () {
    final plan = _paused().plan!;
    return IecPauseScreen(
      source: _source,
      plan: plan,
      pause: plan.pauses.first,
    );
  },
  'Payment terms': () =>
      IecPaymentTermsScreen(source: _paused(), plan: _paused().plan!),
  'Delete account': () =>
      IecDeleteAccountFlow(profile: IecProfileMockData.profile),
};

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  required Size size,
  String language = 'en',
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: IecLocalizationScope(child: screen),
    ),
  );
  await tester.pumpAndSettle();
}

/// Brings the rest of the page into view, as a long page builds as it goes.
Future<void> _scrollThrough(WidgetTester tester) async {
  final pages = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  if (pages.evaluate().isEmpty) return;
  for (var i = 0; i < 4; i++) {
    await tester.drag(pages.first, const Offset(0, -500), warnIfMissed: false);
    await tester.pumpAndSettle();
  }
}

void main() {
  void reset(WidgetTester tester) {
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  for (final MapEntry(key: name, value: screen) in {
    ..._screens,
    ..._forms,
  }.entries) {
    testWidgets('$name fits phones and tablets', (tester) async {
      reset(tester);
      for (final size in const [
        Size(320, 568),
        Size(390, 844),
        Size(768, 1024),
        Size(1024, 1366),
      ]) {
        await _pump(tester, screen(), size: size);
        await _scrollThrough(tester);
        expect(tester.takeException(), isNull, reason: '$name at $size');
      }
    });

    testWidgets('$name fits in Hindi, Gujarati and large text', (tester) async {
      reset(tester);
      for (final (language, scale) in const [
        ('hi', 1.0),
        ('gu', 1.0),
        ('en', 1.3),
      ]) {
        await _pump(
          tester,
          screen(),
          size: const Size(320, 640),
          language: language,
          textScale: scale,
        );
        await _scrollThrough(tester);
        expect(
          tester.takeException(),
          isNull,
          reason: '$name $language $scale',
        );
      }
    });
  }

  for (final MapEntry(key: name, value: screen) in _forms.entries) {
    testWidgets('$name: the field stays in sight over the keyboard', (
      tester,
    ) async {
      reset(tester);
      await _pump(tester, screen(), size: const Size(360, 640));
      final fields = find.byType(EditableText);
      if (fields.evaluate().isEmpty) return;
      await tester.ensureVisible(fields.first);
      await tester.pumpAndSettle();
      await tester.tap(fields.first);
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getRect(fields.first).top, greaterThanOrEqualTo(0));
      expect(tester.getRect(fields.first).bottom, lessThanOrEqualTo(640 - 280));
    });
  }
}
