import 'package:eerl_app/shared/widgets/app_pull_to_refresh.dart';
import 'package:customer/core/customer_send_refused.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:customer/core/customer_coming_soon.dart';
import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/features/account/view/customer_edit_address_screen.dart';
import 'package:customer/features/account/view/customer_edit_person_screen.dart';
import 'package:customer/features/account/view/customer_escalate_screen.dart';
import 'package:customer/features/account/view/customer_notifications_screen.dart';
import 'package:customer/features/account/view/customer_pickup_point_screen.dart';
import 'package:customer/features/account/view/customer_profile_screen.dart';
import 'package:customer/features/account/view/customer_requests_screen.dart';
import 'package:customer/features/account/widgets/customer_popups.dart';
import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/features/collection/view/customer_collection_screen.dart';
import 'package:customer/features/collection/view/customer_share_screen.dart';
import 'package:customer/features/complaint/model/customer_complaint.dart';
import 'package:customer/features/complaint/view/customer_complaint_screen.dart';
import 'package:customer/features/extra_pickup/model/customer_extra_pickup.dart';
import 'package:customer/features/extra_pickup/view/customer_extra_pickup_screen.dart';
import 'package:customer/features/extra_pickup/widgets/customer_request_sent_popup.dart';
import 'package:customer/features/home/data/customer_home_mock_data.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/features/home/view/customer_home_screen.dart';
import 'package:customer/features/pickups/model/customer_pickup_record.dart';
import 'package:customer/features/pickups/view/customer_mistake_screen.dart';
import 'package:customer/features/pickups/view/customer_pickup_detail_screen.dart';
import 'package:customer/features/pickups/view/customer_pickups_screen.dart';
import 'package:customer/features/recommend/model/customer_recommendation.dart';
import 'package:customer/features/recommend/view/customer_recommend_screen.dart';
import 'package:customer/features/schedule/model/customer_schedule.dart';
import 'package:customer/features/schedule/view/customer_change_schedule_screen.dart';
import 'package:customer/features/schedule/view/customer_pause_screen.dart';
import 'package:customer/l10n/customer_localization_scope.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';

/// The Customer's app: Home, with every other screen pushed over it. The
/// design has no bottom bar; Profile and Notifications open from the header.
class CustomerDashboardShell extends StatefulWidget {
  const CustomerDashboardShell({
    super.key,
    this.homeData,
    this.onLogout,
    this.live = false,
    this.onAskExtraPickup,
    this.onAskScheduleChange,
    this.onAskPause,
    this.onSendComplaint,
    this.onRecommend,
    this.onReportMistake,
    this.onFollowUp,
    this.onEscalate,
    this.onChangePerson,
    this.onChangeAddress,
    this.onNoticeOpened,
    this.pendingCount = 0,
    this.onSync,
    this.onRefresh,
    this.locate,
  });

  /// In the app: never the sample data. Until the phone's Source tables are
  /// read, Home shows the new user's state.
  final bool live;

  /// What Home shows; the sample data when left out (and not [live]).
  final CustomerHomeData? homeData;

  /// Saves an extra pickup request (the phone's database and outbox, in the
  /// main app). Without it, inside the app the form is not offered yet.
  final Future<void> Function(CustomerExtraPickup request)? onAskExtraPickup;

  /// Save a schedule change, a pause and a complaint, as [onAskExtraPickup]
  /// does for an extra pickup: without them, inside the app the forms are
  /// not offered yet.
  final Future<void> Function(CustomerScheduleChange request)?
  onAskScheduleChange;
  final Future<void> Function(CustomerPause request)? onAskPause;
  final Future<void> Function(CustomerComplaint complaint)? onSendComplaint;

  /// Answers the IEC the server gave the lead to, when it names one.
  final Future<String?> Function(CustomerRecommendation recommendation)?
  onRecommend;
  final Future<void> Function(CustomerMistakeReport report)? onReportMistake;

  /// Follow up a waiting request, take it to the Collection Head, and ask to
  /// change the person at the pickup point.
  final Future<void> Function(CustomerRequest request)? onFollowUp;
  final Future<void> Function(CustomerRequest request, String stillWrong)?
  onEscalate;
  final Future<void> Function(CustomerPersonChange change)? onChangePerson;
  final Future<void> Function(CustomerAddressChange change)? onChangeAddress;

  /// What waits in the outbox, for Home's online card, and Sync Now.
  final int pendingCount;
  final Future<void> Function()? onSync;

  /// Pull to refresh on Home and on every list: sends what waits, then
  /// downloads. Without it (sample data) nothing can be pulled.
  final Future<void> Function()? onRefresh;

  /// A notification was opened: the host marks it read.
  final Future<void> Function(CustomerNotice notice)? onNoticeOpened;

  /// The phone's location for the address form; the device's GPS when left
  /// out.
  final CustomerLocate? locate;

  /// The host signs out and navigates; the module only asks.
  final Future<void> Function(BuildContext context)? onLogout;

  @override
  State<CustomerDashboardShell> createState() => _CustomerDashboardShellState();
}

class _CustomerDashboardShellState extends State<CustomerDashboardShell> {
  /// Follow-ups and escalations made while the app is open, until the next
  /// download brings the server's rows.
  final _changed = <String, CustomerRequest>{};

  /// Ticks when new data arrives, so the lists pushed over Home show it
  /// too (a pushed route does not rebuild with Home).
  final _tick = ValueNotifier<int>(0);

  @override
  void didUpdateWidget(CustomerDashboardShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.homeData != widget.homeData) {
      // What the phone now holds replaces what was shown meanwhile.
      _changed.clear();
      // After this frame: the pushed lists cannot be marked for a rebuild
      // while Home itself is being built.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _tick.value++;
      });
    }
  }

  @override
  void dispose() {
    _tick.dispose();
    super.dispose();
  }

  /// A pushed list on the latest data, with pull to refresh. [builder]
  /// reads [_data] itself, so it is read again on every tick.
  Widget _live(WidgetBuilder builder) => ListenableBuilder(
    listenable: _tick,
    builder: (context, _) => AppPullToRefresh(
      onRefresh: widget.onRefresh,
      child: Builder(builder: builder),
    ),
  );

  List<CustomerRequest> get _requests => [
    for (final request in _data.requests) _changed[request.id] ?? request,
  ];

  CustomerHomeData get _data =>
      widget.homeData ??
      (widget.live
          ? CustomerHomeData.empty(DateUtils.dateOnly(DateTime.now()))
          : CustomerHomeMockData.current);

  /// True when the last form could not be sent: its "sent" popup is not
  /// shown, and the form stays as filled.
  bool _refused = false;

  /// Sends a form. A refusal (the phone's own check, or the server's
  /// answer to an online call) is shown as it comes and remembered in
  /// [_refused]; nothing is ever reported as sent that was not.
  Future<void> _try(Future<void>? Function() send) async {
    _refused = false;
    try {
      await send();
    } catch (error) {
      _refused = true;
      if (!mounted) return;
      final l10n = CustomerLocalizations.of(context);
      AppSnackbar.error(
        context,
        title: l10n.couldNotSend,
        message: switch (error) {
          CustomerSendRefused(:final message) => message,
          LocalWriteValidationException(:final message) => message,
          _ => l10n.tryAgain,
        },
      );
    }
  }

  /// Pushes [page] with the module's texts.
  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomerLocalizationScope(child: page),
      ),
    );
  }

  void _openCollection(BuildContext context, CustomerPeriod period) {
    _push(
      context,
      _live(
        (context) => CustomerCollectionScreen(
          data: _data,
          initialPeriod: period,
          onShare: () => _share(context),
        ),
      ),
    );
  }

  void _share(BuildContext context) {
    final data = _data, milestone = data.milestone;
    if (milestone == null) return;
    _push(
      context,
      CustomerShareScreen(
        milestone: milestone,
        pickupPointName: data.pickupPointName,
        area: data.area,
        city: data.city,
      ),
    );
  }

  /// My requests, with Follow up and Escalate.
  void _openRequests(BuildContext context) => _push(
    context,
    _live(
      (_) => StatefulBuilder(
        builder: (listContext, refresh) => CustomerRequestsScreen(
          requests: _requests,
          onFollowUp: (request) => _followUp(listContext, request, refresh),
          onEscalate: (request) => _escalate(listContext, request, refresh),
        ),
      ),
    ),
  );

  Future<void> _followUp(
    BuildContext context,
    CustomerRequest request,
    StateSetter refresh,
  ) async {
    final send = widget.onFollowUp;
    if (widget.live && send == null) {
      showCustomerComingSoon(context);
      return;
    }
    await _try(() => send?.call(request));
    if (_refused) return;
    final next = request.copyWith(
      followUps: request.followUps + 1,
      followUpDates: [...request.followUpDates, _data.today],
      // Once a day: today's is used.
      canFollowUp: false,
      followUpUsedToday: true,
    );
    _changed[request.id] = next;
    refresh(() {});
    if (!context.mounted) return;
    final l10n = CustomerLocalizations.of(context);
    await showCustomerOkPopup(
      context,
      popupKey: const Key('customer-follow-up-sent'),
      title: l10n.followUpSent,
      message: l10n.followUpSentBody(
        request.withName ?? l10n.withOffice,
        request.subject,
        next.followUps,
        CustomerRequest.followUpsBeforeEscalation,
      ),
    );
  }

  void _escalate(
    BuildContext context,
    CustomerRequest request,
    StateSetter refresh,
  ) {
    final send = widget.onEscalate;
    if (widget.live && send == null) {
      showCustomerComingSoon(context);
      return;
    }
    final head = _data.point.collectionHeadName;
    _push(
      context,
      CustomerEscalateScreen(
        request: request,
        collectionHeadName: head,
        onSubmit: (text) => _try(() => send?.call(request, text)),
        onSent: (formContext) async {
          if (_refused) return;
          final l10n = CustomerLocalizations.of(formContext);
          // It is the Collection Head's now: nobody above to escalate to.
          _changed[request.id] = request.copyWith(
            withName: head ?? '',
            withRole: l10n.roleHead,
            canFollowUp: false,
            // The Collection Head has it: nobody above to go to.
            canGoHigher: false,
          );
          Navigator.of(formContext).pop();
          refresh(() {});
          if (!context.mounted) return;
          final name = head?.trim() ?? '';
          await showCustomerOkPopup(
            context,
            popupKey: const Key('customer-escalation-sent'),
            title: l10n.sentToHead,
            message: switch ((request.isComplaint, name.isEmpty)) {
              (true, true) => l10n.sentToHeadBodyNoName(request.followUps),
              (true, false) => l10n.sentToHeadBody(name, request.followUps),
              (false, true) => l10n.sentToHeadBodyRequestNoName(
                request.followUps,
              ),
              (false, false) => l10n.sentToHeadBodyRequest(
                name,
                request.followUps,
              ),
            },
          );
        },
      ),
    );
  }

  /// Notifications: each one opens what it is about.
  void _notifications(BuildContext context) {
    _push(
      context,
      _live(
        (listContext) => CustomerNotificationsScreen(
          notices: _data.notices,
          now: _data.now ?? _data.today,
          onOpen: (notice) {
            // Marked read by the host; opening it does not wait for that.
            widget.onNoticeOpened?.call(notice).catchError((Object _) {});
            switch (notice.target) {
              case CustomerNoticeTarget.pickup:
                final pickup = _data.pickups
                    .where((p) => p.id == notice.pickupId)
                    .firstOrNull;
                // A pickup that left the history window: nothing to open.
                if (pickup != null) _pickup(listContext, pickup);
              case CustomerNoticeTarget.requests:
                _openRequests(listContext);
              case CustomerNoticeTarget.collection:
                _openCollection(listContext, CustomerPeriod.month);
              case CustomerNoticeTarget.none:
                break;
            }
          },
        ),
      ),
    );
  }

  /// Profile, with My pickup point, My requests and Logout.
  void _profile(BuildContext context) {
    _push(
      context,
      Builder(
        builder: (profileContext) => CustomerProfileScreen(
          data: _data,
          onOpenNotifications: () => _notifications(profileContext),
          onOpenPickupPoint: () => _pickupPoint(profileContext),
          onOpenRequests: () => _openRequests(profileContext),
          onLogout: () async {
            final yes = await showCustomerLogoutPopup(profileContext);
            if (yes != true || !profileContext.mounted) return;
            await widget.onLogout?.call(profileContext);
          },
        ),
      ),
    );
  }

  void _pickupPoint(BuildContext context) {
    final data = _data;
    _push(
      context,
      Builder(
        builder: (pointContext) => CustomerPickupPointScreen(
          data: data,
          onEditAddress: () {
            final send = widget.onChangeAddress;
            if (widget.live && send == null) {
              showCustomerComingSoon(pointContext);
              return;
            }
            _push(
              pointContext,
              CustomerEditAddressScreen(
                pickupPointName: data.pickupPointName,
                point: data.point,
                areas: data.areas,
                areaName: data.area,
                checkedBy: data.iecName,
                locate: widget.locate,
                onSubmit: (change) => _try(() => send?.call(change)),
                onSent: (formContext) async {
                  if (_refused) return;
                  final l10n = CustomerLocalizations.of(formContext);
                  final name = data.iecName?.trim() ?? '';
                  final who = name.isEmpty
                      ? l10n.requestCheckedByOffice
                      : l10n.requestCheckedBy(name);
                  final seeRequests = await showCustomerRequestSentPopup(
                    formContext,
                    message: '$who ${l10n.untilAddressStays}',
                  );
                  if (!formContext.mounted) return;
                  Navigator.of(formContext).pop();
                  if (seeRequests == true && pointContext.mounted) {
                    _openRequests(pointContext);
                  }
                },
              ),
            );
          },
          onEditPerson: () {
            final send = widget.onChangePerson;
            if (widget.live && send == null) {
              showCustomerComingSoon(pointContext);
              return;
            }
            _push(
              pointContext,
              CustomerEditPersonScreen(
                pickupPointName: data.pickupPointName,
                point: data.point,
                checkedBy: data.iecName,
                onSubmit: (change) => _try(() => send?.call(change)),
                onSent: (formContext) async {
                  if (_refused) return;
                  final l10n = CustomerLocalizations.of(formContext);
                  final name = data.iecName?.trim() ?? '';
                  final who = name.isEmpty
                      ? l10n.requestCheckedByOffice
                      : l10n.requestCheckedBy(name);
                  final seeRequests = await showCustomerRequestSentPopup(
                    formContext,
                    message: '$who ${l10n.untilDetailsStay}',
                  );
                  if (!formContext.mounted) return;
                  Navigator.of(formContext).pop();
                  if (seeRequests == true && pointContext.mounted) {
                    _openRequests(pointContext);
                  }
                },
              ),
            );
          },
        ),
      ),
    );
  }

  /// Extra pickup, straight from Home: the form, then "Request sent" over
  /// it. Inside the app the form always opens; until the host can save the
  /// request, "Ask for this pickup" answers Coming Soon instead: nothing is
  /// ever reported as sent that was not.
  void _extraPickup(BuildContext context) {
    final save = widget.onAskExtraPickup;
    final cannotSave = widget.live && save == null;
    final data = _data;
    _push(
      context,
      CustomerExtraPickupScreen(
        info: CustomerExtraPickupContext(
          today: data.today,
          pickupPointName: data.pickupPointName,
          scheduleDays: data.scheduleDays,
          supervisorName: data.supervisorName,
          closedDays: data.closedDays,
          pausedDays: data.pausedDays,
        ),
        onSubmit: (request) => _try(() => save?.call(request)),
        onSent: (formContext) async {
          if (_refused) return;
          if (cannotSave) {
            showCustomerComingSoon(formContext);
            return;
          }
          final seeRequests = await showCustomerRequestSentPopup(
            formContext,
            supervisorName: data.supervisorName,
          );
          if (!formContext.mounted) return;
          Navigator.of(formContext).pop();
          if (seeRequests == true && context.mounted) _openRequests(context);
        },
      ),
    );
  }

  CustomerScheduleContext get _schedule {
    final data = _data;
    return CustomerScheduleContext(
      today: data.today,
      pickupPointName: data.pickupPointName,
      scheduleSummary: data.scheduleSummary,
      scheduleWeekdays: data.scheduleWeekdays,
      closedDays: data.closedDays,
      pausedDays: data.pausedDays,
    );
  }

  /// "Request sent" over a schedule or pause form, then back to Home or on
  /// to My requests. With [canSend] false nothing was sent, and it says so.
  Future<void> _requestSent(
    BuildContext homeContext,
    BuildContext formContext,
    String meanwhile, {
    required bool canSend,
  }) async {
    if (_refused) return;
    if (!canSend) {
      showCustomerComingSoon(formContext);
      return;
    }
    final l10n = CustomerLocalizations.of(formContext);
    final name = _data.iecName?.trim() ?? '';
    final who = name.isEmpty
        ? l10n.requestCheckedByOffice
        : l10n.requestCheckedBy(name);
    final seeRequests = await showCustomerRequestSentPopup(
      formContext,
      message: '$who $meanwhile',
    );
    if (!formContext.mounted) return;
    Navigator.of(formContext).popUntil((route) => route.isFirst);
    if (seeRequests == true && homeContext.mounted) _openRequests(homeContext);
  }

  /// Change schedule, straight from Home. Inside the app the form always
  /// opens; until the host can save it, Send request answers Coming Soon
  /// instead of "Request sent".
  void _changeSchedule(BuildContext context) {
    final send = widget.onAskScheduleChange;
    _push(
      context,
      CustomerChangeScheduleScreen(
        info: _schedule,
        onSubmit: (request) => _try(() => send?.call(request)),
        onSent: (formContext) => _requestSent(
          context,
          formContext,
          CustomerLocalizations.of(formContext).untilPickupsStay,
          canSend: !(widget.live && send == null),
        ),
      ),
    );
  }

  /// Pause pickups, straight from Home, as [_changeSchedule].
  void _pause(BuildContext context) {
    final send = widget.onAskPause;
    _push(
      context,
      CustomerPauseScreen(
        info: _schedule,
        onSubmit: (request) => _try(() => send?.call(request)),
        onSent: (formContext) => _requestSent(
          context,
          formContext,
          CustomerLocalizations.of(formContext).untilPickupsGoOn,
          canSend: !(widget.live && send == null),
        ),
      ),
    );
  }

  /// My pickups: Upcoming and Past. A card opens the pickup.
  void _pickups(BuildContext context, {bool past = false}) {
    _push(
      context,
      _live(
        (listContext) => CustomerPickupsScreen(
          pickups: _data.pickups,
          today: _data.today,
          showPast: past,
          onOpen: (pickup) => _pickup(listContext, pickup),
        ),
      ),
    );
  }

  /// One pickup, with what can be asked about it.
  void _pickup(BuildContext context, CustomerPickupRecord pickup) {
    _push(
      context,
      // Read again when the data changes: a report just sent shows on the
      // record, and its button goes, without leaving the screen.
      _live((detailContext) {
        final data = _data;
        final now = data.pickups.firstWhere(
          (p) => p.id == pickup.id,
          orElse: () => pickup,
        );
        return CustomerPickupDetailScreen(
          pickup: now,
          today: data.today,
          onComplain: () => _complaint(detailContext),
          onReportMistake: () => _mistake(detailContext, now),
        );
      }),
    );
  }

  /// Report a mistake, then "Request sent" and back to the record.
  void _mistake(BuildContext context, CustomerPickupRecord pickup) {
    final send = widget.onReportMistake;
    // Inside the app the form always opens. Until the host can send it,
    // Send request answers Coming Soon instead of "Request sent".
    final cannotSend = widget.live && send == null;
    final data = _data;
    _push(
      context,
      CustomerMistakeScreen(
        pickup: pickup,
        supervisorName: data.supervisorName,
        onAddPhoto: () => showCustomerComingSoon(context),
        onSubmit: (report) => _try(() => send?.call(report)),
        onSent: (formContext) async {
          if (_refused) return;
          if (cannotSend) {
            showCustomerComingSoon(formContext);
            return;
          }
          final l10n = CustomerLocalizations.of(formContext);
          final name = data.supervisorName?.trim() ?? '';
          final who = name.isEmpty
              ? l10n.requestCheckedByOffice
              : l10n.requestCheckedBy(name);
          final seeRequests = await showCustomerRequestSentPopup(
            formContext,
            message: '$who ${l10n.untilRecordStays}',
          );
          if (!formContext.mounted) return;
          Navigator.of(formContext).pop();
          if (seeRequests == true && context.mounted) _openRequests(context);
        },
      ),
    );
  }

  /// The form, then "Thank you!": Recommend another clears the form, Done
  /// goes back to Home.
  void _recommend(BuildContext context) {
    final send = widget.onRecommend;
    // Inside the app the form always opens from Home. Until the host can
    // send it, Send answers Coming Soon instead of "Thank you!": nothing is
    // ever reported as sent that was not.
    final cannotSend = widget.live && send == null;
    final data = _data;
    String? iecName;
    _push(
      context,
      CustomerRecommendScreen(
        areas: data.areas,
        businessTypes: data.businessTypes,
        onSubmit: (recommendation) => _try(() async {
          iecName = await send?.call(recommendation);
        }),
        onSent: (formContext, businessName) async {
          if (_refused) return false;
          if (cannotSend) {
            showCustomerComingSoon(formContext);
            return false;
          }
          final another = await showCustomerThankYouPopup(
            formContext,
            businessName: businessName,
            iecName: iecName,
          );
          if (another == true) return true;
          if (formContext.mounted) Navigator.of(formContext).pop();
          return false;
        },
      ),
    );
  }

  /// The form, then back to Home with the "Complaint sent" toast.
  void _complaint(BuildContext context) {
    final send = widget.onSendComplaint;
    // Inside the app the form always opens. Until the host can send it,
    // Send answers Coming Soon instead of "Complaint sent".
    final cannotSend = widget.live && send == null;
    final data = _data;
    _push(
      context,
      CustomerComplaintScreen(
        supervisorName: data.supervisorName,
        iecName: data.iecName,
        pickups: data.recentPickups,
        // The photo is uploaded by the host; until it is, the box answers
        // Coming Soon.
        onAddPhoto: () => showCustomerComingSoon(context),
        onSubmit: (complaint) => _try(() => send?.call(complaint)),
        onSent: (formContext, sentTo) {
          if (_refused) return;
          if (cannotSend) {
            showCustomerComingSoon(formContext);
            return;
          }
          final l10n = CustomerLocalizations.of(formContext);
          final name =
              (sentTo == CustomerComplaintTo.supervisor
                      ? data.supervisorName
                      : data.iecName)
                  ?.trim() ??
              '';
          Navigator.of(formContext).pop();
          if (!context.mounted) return;
          AppSnackbar.success(
            context,
            title: name.isEmpty
                ? l10n.complaintSent
                : l10n.complaintSentTo(name),
            message: l10n.followInRequests,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomerLocalizationScope(
      child: Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: CustomerHomeScreen(
              data: _data,
              onOpenNotifications: () => _notifications(context),
              onOpenProfile: () => _profile(context),
              onOpenCollection: (period) => _openCollection(context, period),
              onShareMilestone: () => _share(context),
              onOpenPickups: () => _pickups(context),
              onOpenPastPickups: () => _pickups(context, past: true),
              pendingCount: widget.pendingCount,
              onSync: widget.onSync,
              onRefresh: widget.onRefresh,
              onOpenNextPickup: () {
                // The soonest pickup still to come; the list without one.
                final today = DateUtils.dateOnly(_data.today);
                final upcoming =
                    _data.pickups
                        .where(
                          (p) => p.state.isUpcoming && !p.date.isBefore(today),
                        )
                        .toList()
                      ..sort((a, b) => a.date.compareTo(b.date));
                if (upcoming.isEmpty) {
                  _pickups(context);
                } else {
                  _pickup(context, upcoming.first);
                }
              },
              onExtraPickup: () => _extraPickup(context),
              onChangeSchedule: () => _changeSchedule(context),
              onPause: () => _pause(context),
              onOpenRequests: () => _openRequests(context),
              onRecommend: () => _recommend(context),
              onComplaint: () => _complaint(context),
            ),
          );
        },
      ),
    );
  }
}
