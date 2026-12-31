import 'dart:async';

import 'package:customer/core/customer_send_refused.dart';
import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/features/complaint/model/customer_complaint.dart';
import 'package:customer/features/dashboard/view/customer_dashboard_shell.dart';
import 'package:customer/features/extra_pickup/model/customer_extra_pickup.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/features/live/customer_live_data.dart';
import 'package:customer/features/pickups/model/customer_pickup_record.dart';
import 'package:customer/features/recommend/model/customer_recommendation.dart';
import 'package:customer/features/schedule/model/customer_schedule.dart';
import 'package:customer/l10n/customer_localization_scope.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/features/outbound/data/outbound_answer_warning.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/outbound/data/outbound_writes.dart';
import 'package:eerl_app/features/outbound/data/source_remote_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';

/// The Customer's app on the phone's own data: reads `source_profile`, the
/// pickups, the requests and the notifications through the host app's
/// queries, and sends every form through its writes (row and outbox in one
/// transaction). My collection and Recommend a business are online calls.
///
/// Before the first download, and with no session (the phone has not stored
/// who is signed in yet), the screens show the new user's state: never
/// sample data.
class CustomerLiveShell extends StatelessWidget {
  const CustomerLiveShell({super.key, this.onLogout});

  /// The host signs out and navigates; the module only asks.
  final Future<void> Function(BuildContext context)? onLogout;

  @override
  Widget build(BuildContext context) =>
      CustomerLocalizationScope(child: _CustomerLive(onLogout: onLogout));
}

class _CustomerLive extends StatefulWidget {
  const _CustomerLive({this.onLogout});

  final Future<void> Function(BuildContext context)? onLogout;

  @override
  State<_CustomerLive> createState() => _CustomerLiveState();
}

class _CustomerLiveState extends State<_CustomerLive> {
  OutboundLiveSession? _session;
  CustomerHomeData? _data;
  String? _locale;

  /// My collection as last fetched (online only, never stored).
  var _collections = <CustomerPeriod, CustomerCollection>{};
  CustomerMilestone? _milestone;
  DateTime? _collectionsAt;
  bool _fetching = false;

  /// What waits in the outbox, for Home's online card.
  int _unsent = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = OutboundLiveSession.of(context);
    final locale = Localizations.localeOf(context).toString();
    final languageChanged = _locale != null && _locale != locale;
    _locale = locale;
    if (session != _session) {
      _session?.changes.removeListener(_reload);
      _session = session;
      session?.changes.addListener(_reload);
      _reload();
    } else if (languageChanged) {
      // The titles and reasons read from the data are words: read again.
      _reload();
    }
  }

  @override
  void initState() {
    super.initState();
    OutboundAnswerWarning.latest.addListener(_showWarning);
  }

  /// What the server adds to a saved extra pickup ("Already has a pickup on
  /// Tue 5 Jan, 12:00–16:00."): shown as it comes; it is not an error.
  void _showWarning() {
    final warning = OutboundAnswerWarning.latest.value;
    if (warning == null || !mounted) return;
    OutboundAnswerWarning.latest.value = null;
    AppSnackbar.show(
      context,
      title: CustomerLocalizations.of(context).requestSent,
      message: warning,
    );
  }

  @override
  void dispose() {
    OutboundAnswerWarning.latest.removeListener(_showWarning);
    _session?.changes.removeListener(_reload);
    super.dispose();
  }

  Future<void> _reload() async {
    final session = _session;
    if (session == null || !mounted) return;
    final data = await CustomerLiveData.load(
      session,
      l10n: CustomerLocalizations.of(context),
      locale: _locale ?? 'en',
      collections: _collections,
      milestone: _milestone,
    );
    final unsent = await session.queries.unsentChanges();
    if (!mounted || session != _session) return;
    setState(() {
      _data = data;
      _unsent = unsent;
    });
    unawaited(_refreshCollections(session));
  }

  /// My collection for every period, at most once a minute. Without a
  /// connection the cards keep what was last fetched.
  Future<void> _refreshCollections(OutboundLiveSession session) async {
    final last = _collectionsAt;
    if (_fetching ||
        (last != null &&
            DateTime.now().difference(last) < const Duration(minutes: 1))) {
      return;
    }
    _fetching = true;
    try {
      final today = DateTime.parse(session.clock.today);
      final fetched = <CustomerPeriod, CustomerCollection>{};
      CustomerMilestone? milestone;
      for (final period in CustomerPeriod.values) {
        final json = await SourceRemoteService.instance.collection(period.name);
        fetched[period] = CustomerLiveData.collection(period, json, today);
        milestone ??= CustomerLiveData.milestone(json);
      }
      _collectionsAt = DateTime.now();
      _collections = fetched;
      _milestone = milestone;
      if (mounted && session == _session) await _reloadKeepingCollections();
    } on SourceRemoteException {
      // Offline or refused: nothing is stored, the cards stay as they are.
    } finally {
      _fetching = false;
    }
  }

  Future<void> _reloadKeepingCollections() async {
    final session = _session;
    if (session == null || !mounted) return;
    final data = await CustomerLiveData.load(
      session,
      l10n: CustomerLocalizations.of(context),
      locale: _locale ?? 'en',
      collections: _collections,
      milestone: _milestone,
    );
    if (mounted && session == _session) setState(() => _data = data);
  }

  static String _ymd(DateTime day) => DateFormat('yyyy-MM-dd').format(day);

  static String? _filled(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? null : text;
  }

  /// Runs [write] on the phone's database, then starts the outbox. Without
  /// a session nothing can be saved.
  Future<void> _write(
    Future<void> Function(OutboundLiveSession session) write,
  ) async {
    final session = _session;
    if (session == null) {
      throw CustomerSendRefused(CustomerLocalizations.of(context).tryAgain);
    }
    await session.change(() => write(session));
  }

  Future<void> _extraPickup(CustomerExtraPickup request) => _write(
    (session) => session.writes.sourceAskExtraPickup(
      id: session.newId(),
      date: _ymd(request.date),
      windowStart: request.windowStart,
      windowEnd: request.windowEnd,
      expectedQtyKg: request.expectedQtyKg,
      note: _filled(request.note),
    ),
  );

  Future<void> _scheduleChange(CustomerScheduleChange change) {
    final l10n = CustomerLocalizations.of(context);
    final note = _filled(change.note);
    final reason = switch (change.reason) {
      CustomerChangeReason.hoursChanged => l10n.reasonHoursChanged,
      CustomerChangeReason.moreWaste => l10n.reasonMoreWaste,
      CustomerChangeReason.lessWaste => l10n.reasonLessWaste,
      CustomerChangeReason.other => l10n.reasonOther,
    };
    final days = change.weekdays.toList()..sort();
    final dates = change.monthDays.toList()..sort();
    final start = change.windowStart, end = change.windowEnd;
    final schedule = <String, Object?>{
      ...switch (change.pattern) {
        CustomerSchedulePattern.daily => {'pattern': 'DAILY'},
        // Monday to Saturday: every day but Sunday.
        CustomerSchedulePattern.weekdays => {
          'pattern': 'DAILY',
          'exceptWeekdays': [7],
        },
        CustomerSchedulePattern.alternate => {
          'pattern': 'EVERY_N_DAYS',
          'intervalN': 2,
        },
        CustomerSchedulePattern.weekly => {
          'pattern': 'WEEKLY',
          'weekdays': days,
        },
        CustomerSchedulePattern.biWeekly => {
          'pattern': 'EVERY_N_WEEKS',
          'intervalN': 2,
          'weekdays': days,
        },
        CustomerSchedulePattern.monthly => {
          'pattern': 'MONTHLY_DATES',
          'monthDays': dates,
        },
        CustomerSchedulePattern.oneTime => {'pattern': 'ONE_TIME'},
      },
      if (start != null && end != null)
        'slots': [
          {'start': start, 'end': end},
        ],
      'startsOn': _ymd(change.startsOn),
    };
    final pattern = switch (change.pattern) {
      CustomerSchedulePattern.daily => l10n.patternDaily,
      CustomerSchedulePattern.weekdays => l10n.patternWeekdays,
      CustomerSchedulePattern.alternate => l10n.patternAlternate,
      CustomerSchedulePattern.weekly => l10n.patternWeekly,
      CustomerSchedulePattern.biWeekly => l10n.patternBiWeekly,
      CustomerSchedulePattern.monthly => l10n.patternMonthly,
      CustomerSchedulePattern.oneTime => l10n.patternOneTime,
    };
    return _write(
      (session) => session.writes.sourceAsk(
        SourceAsk(
          id: session.newId(),
          kind: 'SCHEDULE_CHANGE',
          sendTo: 'IEC',
          reason: change.reason.code,
          details: note,
          detailsShown: note ?? reason,
          fromDate: _ymd(change.startsOn),
          proposed: {'schedule': schedule},
          proposedSummary: [
            pattern,
            if (start != null && end != null) '$start–$end',
          ].join(', '),
        ),
      ),
    );
  }

  Future<void> _pause(CustomerPause pause) {
    final l10n = CustomerLocalizations.of(context);
    final note = _filled(pause.note);
    final reason = switch (pause.reason) {
      CustomerPauseReason.closed => l10n.reasonClosed,
      CustomerPauseReason.festival => l10n.reasonFestival,
      CustomerPauseReason.lessWaste => l10n.reasonLessWaste,
      CustomerPauseReason.other => l10n.reasonOther,
    };
    return _write(
      (session) => session.writes.sourceAsk(
        SourceAsk(
          id: session.newId(),
          kind: 'PAUSE_PICKUPS',
          sendTo: 'IEC',
          reason: pause.reason.code,
          details: note,
          detailsShown: note ?? reason,
          fromDate: _ymd(pause.from),
          toDate: _ymd(pause.to),
        ),
      ),
    );
  }

  Future<void> _complaint(CustomerComplaint complaint) {
    final l10n = CustomerLocalizations.of(context);
    final about = switch (complaint.about) {
      CustomerComplaintAbout.missedPickup => l10n.aboutMissed,
      CustomerComplaintAbout.staffBehaviour => l10n.aboutStaff,
      CustomerComplaintAbout.wrongWeight => l10n.aboutWeight,
      CustomerComplaintAbout.feedback => l10n.aboutFeedback,
      CustomerComplaintAbout.other => l10n.reasonOther,
    };
    // The server needs what happened: with nothing typed, its type says it.
    final details = _filled(complaint.details) ?? about;
    return _write(
      (session) => session.writes.sourceAsk(
        SourceAsk(
          id: session.newId(),
          kind: 'COMPLAINT',
          // Nobody named to choose from: it goes to our office either way.
          sendTo: (complaint.sendTo ?? CustomerComplaintTo.supervisor).code,
          reason: complaint.about.code,
          details: details,
          detailsShown: details,
          duePickupId: complaint.pickupId,
        ),
      ),
    );
  }

  Future<void> _mistake(CustomerMistakeReport report) {
    final l10n = CustomerLocalizations.of(context);
    final kg = report.correctKg;
    final details = [
      if (kg != null)
        [
          ?_filled(report.itemName),
          l10n.weightKg(NumberFormat('0.#', _locale).format(kg)),
        ].join(': '),
      ?_filled(report.note),
    ].join('. ');
    return _write(
      (session) => session.writes.sourceAsk(
        SourceAsk(
          id: session.newId(),
          kind: 'ENTRY_CORRECTION',
          sendTo: 'SUPERVISOR',
          reason: report.kind.code,
          details: details,
          detailsShown: details,
          duePickupId: report.pickupId,
        ),
      ),
    );
  }

  Future<void> _changePerson(CustomerPersonChange change) {
    final l10n = CustomerLocalizations.of(context);
    final now = _data?.point ?? const CustomerPickupPoint();
    final role = _filled(change.role), email = _filled(change.email);
    // Only what changes is sent.
    final point = <String, Object?>{
      if (change.name.trim() != (now.contactName ?? ''))
        'contactName': change.name.trim(),
      if (role != _filled(now.contactRole)) 'contactRole': ?role,
      if (change.phone.trim() != (now.contactPhone ?? ''))
        'contactPhone': change.phone.trim(),
      if (email != _filled(now.contactEmail)) 'contactEmail': ?email,
    };
    final summary = [
      if (point.containsKey('contactName') || point.containsKey('contactRole'))
        l10n.pointChangePerson([change.name.trim(), ?role].join(' · ')),
      if (point.containsKey('contactPhone'))
        l10n.pointChangeMobile(change.phone.trim()),
      if (email != null && point.containsKey('contactEmail'))
        l10n.pointChangeEmail(email),
    ].join(' · ');
    return _pointChange(point, summary);
  }

  Future<void> _changeAddress(CustomerAddressChange change) {
    final l10n = CustomerLocalizations.of(context);
    final address = change.address(city: _data?.city);
    return _pointChange({
      'address': address,
      'lat': change.lat,
      'lng': change.lng,
      'areaId': change.areaId,
    }, l10n.pointChangeAddress(address));
  }

  Future<void> _pointChange(Map<String, Object?> point, String summary) {
    final l10n = CustomerLocalizations.of(context);
    return _write(
      (session) => session.writes.sourceAsk(
        SourceAsk(
          id: session.newId(),
          kind: 'PICKUP_POINT_CHANGE',
          sendTo: 'IEC',
          detailsShown: l10n.changePointDetails,
          proposed: {'pickupPoint': point},
          proposedSummary: summary.isEmpty ? null : summary,
        ),
      ),
    );
  }

  /// Online only, not kept on the phone.
  Future<String?> _recommend(CustomerRecommendation recommendation) async {
    final l10n = CustomerLocalizations.of(context);
    final session = _session;
    if (session == null) throw CustomerSendRefused(l10n.tryAgain);
    try {
      final answer = await SourceRemoteService.instance.recommend(
        id: session.newId(),
        name: recommendation.businessName.trim(),
        contactPhone: recommendation.phone.trim(),
        areaId: recommendation.areaId,
        contactName: recommendation.contactName,
        categoryId: recommendation.categoryId,
        address: recommendation.address,
        notes: recommendation.note,
      );
      final iec = answer['iec'];
      return iec is Map ? _filled(iec['name']?.toString()) : null;
    } on SourceRemoteException catch (error) {
      throw CustomerSendRefused(switch (error) {
        SourceRemoteException(reason: SourceRemoteFailure.offline) =>
          l10n.offlineRecommend,
        SourceRemoteException(code: 'NO_IEC') => l10n.callYourContact,
        _ => _filled(error.message) ?? l10n.tryAgain,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomerDashboardShell(
      live: true,
      homeData: _data,
      onLogout: widget.onLogout,
      onAskExtraPickup: _extraPickup,
      onAskScheduleChange: _scheduleChange,
      onAskPause: _pause,
      onSendComplaint: _complaint,
      onReportMistake: _mistake,
      onRecommend: _recommend,
      onFollowUp: (request) =>
          _write((session) => session.writes.followUpRequest(request.id)),
      onEscalate: (request, stillWrong) => _write(
        (session) =>
            session.writes.sourceEscalate(request.id, details: stillWrong),
      ),
      onChangePerson: _changePerson,
      onChangeAddress: _changeAddress,
      pendingCount: _unsent,
      // Pull to refresh: what waits is sent, then /bootstrap downloads;
      // My collection is fetched again too.
      onRefresh: () async {
        _collectionsAt = null;
        await _session?.syncNow();
      },
      // Sends what waits, then downloads; the screens reload when it ends.
      onSync: () async => _session?.syncNow(),
      onNoticeOpened: (notice) => _write(
        (_) => EerlLocalRepository.instance.markNotificationRead(notice.id),
      ),
    );
  }
}
