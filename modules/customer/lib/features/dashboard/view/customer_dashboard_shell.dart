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
  final Future<void> Function(CustomerRecommendation recommendation)?
  onRecommend;
  final Future<void> Function(CustomerMistakeReport report)? onReportMistake;

  /// Follow up a waiting request, take it to the Collection Head, and ask to
  /// change the person at the pickup point.
  final Future<void> Function(CustomerRequest request)? onFollowUp;
  final Future<void> Function(CustomerRequest request, String stillWrong)?
  onEscalate;
  final Future<void> Function(CustomerPersonChange change)? onChangePerson;
  final Future<void> Function(CustomerAddressChange change)? onChangeAddress;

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

  List<CustomerRequest> get _requests => [
    for (final request in _data.requests) _changed[request.id] ?? request,
  ];

  CustomerHomeData get _data =>
      widget.homeData ??
      (widget.live
          ? CustomerHomeData.empty(DateUtils.dateOnly(DateTime.now()))
          : CustomerHomeMockData.current);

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
      Builder(
        builder: (context) => CustomerCollectionScreen(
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
    StatefulBuilder(
      builder: (listContext, refresh) => CustomerRequestsScreen(
        requests: _requests,
        onFollowUp: (request) => _followUp(listContext, request, refresh),
        onEscalate: (request) => _escalate(listContext, request, refresh),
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
    await send?.call(request);
    final next = request.copyWith(
      followUps: request.followUps + 1,
      followUpDates: [...request.followUpDates, _data.today],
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
        onSubmit: (text) async => send?.call(request, text),
        onSent: (formContext) async {
          final l10n = CustomerLocalizations.of(formContext);
          // It is the Collection Head's now: nobody above to escalate to.
          _changed[request.id] = request.copyWith(
            withName: head ?? '',
            withRole: l10n.roleHead,
            canFollowUp: false,
          );
          Navigator.of(formContext).pop();
          refresh(() {});
          if (!context.mounted) return;
          final name = head?.trim() ?? '';
          await showCustomerOkPopup(
            context,
            popupKey: const Key('customer-escalation-sent'),
            title: l10n.sentToHead,
            message: name.isEmpty
                ? l10n.sentToHeadBodyNoName(request.followUps)
                : l10n.sentToHeadBody(name, request.followUps),
          );
        },
      ),
    );
  }

  /// Notifications: each one opens what it is about.
  void _notifications(BuildContext context) {
    final data = _data;
    _push(
      context,
      Builder(
        builder: (listContext) => CustomerNotificationsScreen(
          notices: data.notices,
          now: data.now ?? data.today,
          onOpen: (notice) {
            switch (notice.target) {
              case CustomerNoticeTarget.pickup:
                final pickup = data.pickups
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
                onSubmit: (change) async => send?.call(change),
                onSent: (formContext) async {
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
                onSubmit: (change) async => send?.call(change),
                onSent: (formContext) async {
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
        onSubmit: (request) async => save?.call(request),
        onSent: (formContext) async {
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
        onSubmit: (request) async => send?.call(request),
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
        onSubmit: (request) async => send?.call(request),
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
    final data = _data;
    _push(
      context,
      Builder(
        builder: (listContext) => CustomerPickupsScreen(
          pickups: data.pickups,
          today: data.today,
          showPast: past,
          onOpen: (pickup) => _pickup(listContext, pickup),
        ),
      ),
    );
  }

  /// One pickup, with what can be asked about it.
  void _pickup(BuildContext context, CustomerPickupRecord pickup) {
    final data = _data;
    _push(
      context,
      Builder(
        builder: (detailContext) => CustomerPickupDetailScreen(
          pickup: pickup,
          today: data.today,
          onComplain: () => _complaint(detailContext),
          onReportMistake: () => _mistake(detailContext, pickup),
        ),
      ),
    );
  }

  /// Report a mistake, then "Request sent" and back to the record.
  void _mistake(BuildContext context, CustomerPickupRecord pickup) {
    final send = widget.onReportMistake;
    if (widget.live && send == null) {
      showCustomerComingSoon(context);
      return;
    }
    final data = _data;
    _push(
      context,
      CustomerMistakeScreen(
        pickup: pickup,
        supervisorName: data.supervisorName,
        onAddPhoto: () => showCustomerComingSoon(context),
        onSubmit: (report) async => send?.call(report),
        onSent: (formContext) async {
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
    _push(
      context,
      CustomerRecommendScreen(
        areas: data.areas,
        businessTypes: data.businessTypes,
        onSubmit: (recommendation) async => send?.call(recommendation),
        onSent: (formContext, businessName) async {
          if (cannotSend) {
            showCustomerComingSoon(formContext);
            return false;
          }
          final another = await showCustomerThankYouPopup(
            formContext,
            businessName: businessName,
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
    if (widget.live && send == null) {
      showCustomerComingSoon(context);
      return;
    }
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
        onSubmit: (complaint) async => send?.call(complaint),
        onSent: (formContext, sentTo) {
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
