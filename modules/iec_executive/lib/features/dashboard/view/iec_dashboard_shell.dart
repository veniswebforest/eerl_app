import 'package:iec_executive/features/live/iec_live_notifications.dart';
import 'package:iec_executive/features/live/iec_live_plan.dart';
import 'package:iec_executive/features/live/iec_live_points.dart';
import 'package:iec_executive/features/pickup_points/model/iec_pickup_point.dart';
import 'package:iec_executive/features/source/model/iec_source_detail.dart';
import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/live/iec_live_inbox.dart';
import 'package:eerl_app/shared/widgets/app_pull_to_refresh.dart';
import 'package:iec_executive/features/live/iec_live_requests.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/features/outbound/data/outbound_answer_warning.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:iec_executive/features/approval/model/iec_approval_request.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/dashboard/widgets/dynamic_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/live/iec_live_data.dart';
import 'package:iec_executive/features/live/iec_live_registrations.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_labels.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:iec_executive/features/approval/data/iec_approval_mock_data.dart';
import 'package:iec_executive/features/approval/view/iec_ask_approval_screen.dart';
import 'package:iec_executive/features/my_requests/data/iec_my_requests_mock_data.dart';
import 'package:iec_executive/features/my_requests/view/iec_my_requests_screen.dart';
import 'package:iec_executive/core/iec_navigation.dart';
import 'package:iec_executive/features/inbox/data/iec_inbox_mock_data.dart';
import 'package:iec_executive/features/inbox/view/iec_inbox_screen.dart';
import 'package:iec_executive/features/pickup_points/data/iec_pickup_points_mock_data.dart';
import 'package:iec_executive/features/pickup_points/view/iec_pickup_points_screen.dart';
import 'package:iec_executive/features/dashboard/model/iec_drawer_action.dart';
import 'package:iec_executive/features/dashboard/widgets/iec_drawer.dart';
import 'package:iec_executive/features/dashboard/model/iec_tab.dart';
import 'package:iec_executive/features/home/data/iec_home_mock_data.dart';
import 'package:iec_executive/features/home/model/iec_home_data.dart';
import 'package:iec_executive/features/home/view/iec_home_screen.dart';
import 'package:iec_executive/core/iec_bell_scope.dart';
import 'package:iec_executive/features/profile/data/iec_profile_mock_data.dart';
import 'package:iec_executive/features/profile/model/iec_profile.dart';
import 'package:iec_executive/features/profile/view/iec_delete_account_flow.dart';
import 'package:iec_executive/features/profile/view/iec_help_screen.dart';
import 'package:iec_executive/features/profile/view/iec_notifications_screen.dart';
import 'package:iec_executive/features/profile/view/iec_profile_screen.dart';
import 'package:iec_executive/features/profile/widgets/iec_profile_popups.dart';
import 'package:iec_executive/features/register_source/view/iec_register_source_screen.dart';
import 'package:iec_executive/features/registrations/data/iec_registrations_mock_data.dart';
import 'package:iec_executive/features/registrations/model/iec_registration.dart';
import 'package:iec_executive/features/registrations/model/iec_registration_from_form.dart';
import 'package:iec_executive/features/registrations/view/iec_my_registrations_screen.dart';
import 'package:iec_executive/features/registrations/view/iec_registration_screen.dart';
import 'package:iec_executive/features/source/data/iec_source_mock_data.dart';
import 'package:iec_executive/features/source/view/iec_source_detail_screen.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:iec_executive/features/visits/data/iec_visits_mock_data.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/view/iec_lead_detail_screen.dart';
import 'package:iec_executive/features/visits/view/iec_log_visit_screen.dart';
import 'package:iec_executive/features/visits/view/iec_my_visits_screen.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

/// The IEC Executive's dashboard: bottom navigation over an [IndexedStack],
/// so each tab keeps its state.
class IecDashboardShell extends StatefulWidget {
  const IecDashboardShell({
    super.key,
    this.homeData,
    this.grantedPermissions = const <String>{},
    this.onLogout,
    this.live = false,
  });

  /// In the app: show the phone's data, never the sample data.
  final bool live;

  /// What Home shows; the mock data when left out.
  final IecHomeData? homeData;

  /// Module keys of the role; empty shows every tab.
  final Set<String> grantedPermissions;

  /// The host signs out and navigates; the module only asks.
  final Future<void> Function(BuildContext context)? onLogout;

  @override
  State<IecDashboardShell> createState() => _IecDashboardShellState();
}

class _IecDashboardShellState extends State<IecDashboardShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  var _selected = IecTab.home;

  /// The filter My visits and My registrations open with. Each count on Home
  /// opens its list afresh, so the two always agree.
  final _filters = <IecTab, int>{};
  final _turns = <IecTab, int>{};

  /// Saved visits join the list while the app is open.
  var _visits = IecVisitsMockData.current;
  late var _unsent = widget.live && !_sample
      ? const IecUnsent()
      : IecProfileMockData.unsent;

  /// Drafts and sent registrations, newest first, while the app is open.
  final _registrations = [...IecRegistrationsMockData.current];

  /// The phone's database, once the signed-in user is known.
  OutboundLiveSession? _session;
  IecLiveData? _live;

  IecHomeData get _data =>
      widget.homeData ?? _live?.home ?? IecHomeMockData.current;

  /// `--dart-define=IEC_SAMPLE=true`: a design preview on sample data, even
  /// with a real login. Nothing is read from or written to the database.
  static const _sample = bool.fromEnvironment('IEC_SAMPLE');

  bool get _isLive => !_sample && (widget.live || _session != null);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = _sample ? null : OutboundLiveSession.of(context);
    // On a first login the session appears only after the first /bootstrap:
    // read the database then, not at the next sync or write.
    var read = false;
    if (session != _session) {
      _session?.changes.removeListener(_reload);
      _session = session;
      session?.changes.addListener(_reload);
      read = session != null;
    }
    if (_isLive && _live == null) {
      _apply(IecLiveData.empty(DateUtils.dateOnly(DateTime.now())));
      read = true;
    }
    if (read) _reload();
  }

  @override
  void initState() {
    super.initState();
    OutboundAnswerWarning.refused.addListener(_showWarning);
  }

  /// What the server answered to something sent from this phone, e.g. why an
  /// approval was refused.
  void _showWarning() {
    final warning = OutboundAnswerWarning.refused.value;
    final inside = _scaffoldKey.currentContext;
    if (warning == null || inside == null || !inside.mounted) return;
    OutboundAnswerWarning.refused.value = null;
    ModuleToast.show(
      inside,
      kind: ModuleToastKind.error,
      title: IecLocalizations.of(inside).decisionRefusedTitle,
      message: warning,
    );
  }

  @override
  void dispose() {
    OutboundAnswerWarning.refused.removeListener(_showWarning);
    _session?.changes.removeListener(_reload);
    super.dispose();
  }

  Future<void> _reload() async {
    final session = _session;
    if (session == null) return;
    final data = await IecLiveData.load(session);
    // What waits in the outbox, for the home's online card.
    final unsent = IecUnsent(changes: await session.queries.unsentChanges());
    if (mounted) {
      setState(() {
        _apply(data);
        _unsent = unsent;
      });
    }
  }

  void _apply(IecLiveData data) {
    _live = data;
    _registrations
      ..clear()
      ..addAll(data.registrations);
    _visits = data.visits;
  }

  @override
  Widget build(BuildContext context) {
    return IecLocalizationScope(
      child: Builder(
        builder: (context) {
          final items = _items(IecLocalizations.of(context))
              .where(
                (item) => item.isVisibleFor(
                  DashboardUserRole.iecAgent,
                  widget.grantedPermissions,
                ),
              )
              .toList(growable: false);
          final found = items.indexWhere(
            (item) => item.pageKey == _selected.pageKey,
          );
          final index = found < 0 ? 0 : found;
          return IecBellScope(
            onBell: _openNotifications,
            unread: _data.hasUnreadNotifications,
            child: Scaffold(
              key: _scaffoldKey,
              extendBody: true,
              backgroundColor: AppColors.backgroundColor,
              drawer: IecDrawer(data: _data, onSelected: _onDrawerAction),
              drawerScrimColor: Colors.black.withValues(alpha: 0.6),
              // Pull down on Home, My visits or My registrations: what
              // waits is sent, then /bootstrap downloads.
              body: AppPullToRefresh(
                onRefresh: _refreshAction,
                child: IndexedStack(
                  index: index,
                  children: [
                    for (final item in items)
                      KeyedSubtree(
                        key: ValueKey('iec-page-${item.pageKey}'),
                        child: item.page,
                      ),
                  ],
                ),
              ),
              bottomNavigationBar: DynamicBottomNavBar(
                items: items,
                selectedIndex: index,
                onItemSelected: (i) => _openPage(items[i].pageKey),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openPage(String pageKey) =>
      _openTab(IecTab.values.firstWhere((tab) => tab.pageKey == pageKey));

  /// With a [filter] the tab's list starts again on it, without a search.
  void _openTab(IecTab tab, {int? filter}) => setState(() {
    _selected = tab;
    if (filter != null) {
      _filters[tab] = filter;
      _turns.update(tab, (turn) => turn + 1, ifAbsent: () => 1);
    }
  });

  var _reading = false;

  /// Reads what a screen needs before it opens. Null when it could not be
  /// read (said in a toast) or when a second tap came while it was reading.
  Future<T?> _read<T extends Object>(Future<T> Function() read) async {
    if (_reading) return null;
    _reading = true;
    try {
      return await read();
    } catch (_) {
      final inside = _scaffoldKey.currentContext;
      if (inside != null && inside.mounted) {
        final l10n = IecLocalizations.of(inside);
        ModuleToast.show(
          inside,
          kind: ModuleToastKind.error,
          title: l10n.couldNotOpen,
          message: l10n.requestNotSentMessage,
        );
      }
      return null;
    } finally {
      _reading = false;
    }
  }

  /// Opens a screen on the phone's data. It reads again after every write
  /// and sync while it is open, and a pull syncs first.
  Future<R?> _pushLive<T extends Object, R>(
    OutboundLiveSession session, {
    required T first,
    required Future<T?> Function() read,
    required Widget Function(BuildContext context, T value) page,
  }) async {
    final data = ValueNotifier<T>(first);
    var open = true;
    Future<void> reload() async {
      final T? next;
      try {
        next = await read();
      } catch (_) {
        return; // What is shown stays; the next change reads again.
      }
      if (open && next != null) data.value = next;
    }

    session.changes.addListener(reload);
    try {
      return await pushIecScreen<R>(
        context,
        (pageContext) => ValueListenableBuilder<T>(
          valueListenable: data,
          builder: (_, value, _) => AppPullToRefresh(
            onRefresh: () async {
              await session.syncNow();
              await reload();
            },
            child: page(pageContext, value),
          ),
        ),
      );
    } finally {
      open = false;
      session.changes.removeListener(reload);
      data.dispose();
    }
  }

  /// Pull to refresh in the app: send the outbox, then download. The
  /// screens read the database again when it ends. Null on sample data.
  Future<void> Function()? get _refreshAction {
    final session = _isLive ? _session : null;
    return session?.syncNow;
  }

  /// The Inbox. In the app it lists what customers sent to this IEC, read
  /// from the phone, and a decision is saved before the request leaves its
  /// list; a refresh syncs and reads the lists again.
  Future<void> _openInbox() async {
    final session = _isLive ? _session : null;
    if (session == null) {
      await pushIecScreen<void>(
        context,
        (_) => IecInboxScreen(
          data: _isLive ? IecInboxMockData.empty : IecInboxMockData.current,
        ),
      );
      return;
    }
    final inside = _scaffoldKey.currentContext ?? context;
    final l10n = IecLocalizations.of(inside);
    final locale = Localizations.localeOf(inside).toString();
    Future<IecInboxData> read() =>
        IecLiveInbox.load(session, l10n: l10n, locale: locale);
    final first = await _read(read);
    if (first == null || !mounted) return;
    await _pushLive<IecInboxData, void>(
      session,
      first: first,
      read: read,
      page: (_, value) => IecInboxScreen(
        data: value,
        onDecide: (request, outcome, reply) =>
            IecLiveInbox.decide(session, request, outcome, reply),
        // The recommendation's lead, as My visits holds it.
        onOpenLead: (lead) {
          for (final known in _visits.leads) {
            if (known.id == lead.id) {
              _openLead(known);
              return;
            }
          }
        },
      ),
    );
  }

  /// My pickup points. In the app both tabs are read from the phone, a
  /// card opens that pickup point, and a refresh syncs and reads again.
  Future<void> _openPickupPoints() async {
    final session = _isLive ? _session : null;
    if (session == null) {
      await pushIecScreen<void>(
        context,
        (_) => IecPickupPointsScreen(
          data: _isLive
              ? IecPickupPointsMockData.empty
              : IecPickupPointsMockData.current,
        ),
      );
      return;
    }
    Future<IecPickupPointsData> read() => IecLivePoints.list(session);
    final first = await _read(read);
    if (first == null || !mounted) return;
    await _pushLive<IecPickupPointsData, void>(
      session,
      first: first,
      read: read,
      page: (_, value) => IecPickupPointsScreen(
        data: value,
        onOpen: (point) => _openSource(point.id ?? ''),
      ),
    );
  }

  /// One pickup point on the phone's data: its pickups can be called off
  /// and what it sent can be decided, each saved before the screen says so.
  Future<void> _openSource(String sourceId) async {
    final session = _session;
    if (session == null || sourceId.isEmpty) return;
    final inside = _scaffoldKey.currentContext ?? context;
    final l10n = IecLocalizations.of(inside);
    final locale = Localizations.localeOf(inside).toString();
    Future<IecSourceDetail?> read() async {
      final inbox = await IecLiveInbox.load(
        session,
        l10n: l10n,
        locale: locale,
      );
      return IecLivePoints.detail(
        session,
        sourceId,
        l10n: l10n,
        waiting: [...inbox.toApprove, ...inbox.complaintList],
      );
    }

    final found = await _read(() async => (detail: await read()));
    if (found == null || !mounted) return;
    final first = found.detail;
    if (first == null) {
      if (!inside.mounted) return;
      // Not on the phone (yet): say so instead of an empty screen.
      AppSnackbar.show(
        inside,
        title: l10n.pointNotOnPhoneTitle,
        message: l10n.pointNotOnPhoneMessage,
      );
      return;
    }
    await _pushLive<IecSourceDetail, void>(
      session,
      first: first,
      read: read,
      page: (_, value) => IecSourceDetailScreen(
        source: value,
        onCancelPickup: (pickup, reason, note) =>
            IecLivePoints.cancelPickup(session, pickup, reason, note, l10n),
        onDecide: (request, outcome, reply) =>
            IecLiveInbox.decide(session, request, outcome, reply),
        onSaveSchedule: (schedule) =>
            IecLivePlan.saveSchedule(session, sourceId, schedule, l10n),
        onSavePause: (pause) => IecLivePlan.savePause(session, sourceId, pause),
        onEndPause: (pause) => IecLivePlan.endPause(session, sourceId, pause),
        onSaveTerms: (terms, from) =>
            IecLivePlan.saveTerms(session, sourceId, terms, from, l10n),
      ),
    );
  }

  /// Home's New request: the Ask for approval form. In the app it is
  /// filled from the pickup points on the phone and saved with the main
  /// app's `askRequest` (the row and its outbox item in one transaction).
  Future<void> _newRequest() async {
    var form = IecApprovalMockData.form;
    if (_isLive) {
      final session = _session;
      final points = session == null
          ? const <IecApprovalPoint>[]
          : await _read(() => IecLiveRequests.points(session));
      if (points == null || !mounted) return;
      if (points.isEmpty) {
        // Nothing to ask about until a registration is approved.
        // The module's texts live under the shell's own scaffold.
        final inside = _scaffoldKey.currentContext ?? context;
        if (!inside.mounted) return;
        final l10n = IecLocalizations.of(inside);
        AppSnackbar.show(
          inside,
          title: l10n.noPickupPointsTitle,
          message: l10n.noPickupPointsMessage,
        );
        return;
      }
      final today = DateUtils.dateOnly(DateTime.now());
      form = IecApprovalFormData(
        today: today,
        from: today,
        points: points,
        collectionHeadName: _live?.home.collectionHead?.name ?? '',
      );
    }
    final seeRequests = await pushIecScreen<bool>(
      context,
      (_) => IecAskApprovalScreen(
        data: form,
        onSubmit: _isLive ? _saveRequest : null,
      ),
    );
    if (seeRequests == true && mounted) _openRequests();
  }

  /// Saves an Ask for approval through the main app's write.
  Future<void> _saveRequest(IecApprovalRequest request) async {
    final l10n = IecLocalizations.of(_scaffoldKey.currentContext ?? context);
    final session = _session;
    if (session == null) {
      throw LocalWriteValidationException(l10n.requestNotSentMessage);
    }
    await IecLiveRequests.save(session, request, l10n);
  }

  /// My requests. In the app they are read from the phone, and a follow-up
  /// or an escalation is saved before the card changes.
  Future<void> _openRequests() async {
    final session = _isLive ? _session : null;
    var data = _isLive
        ? IecMyRequestsMockData.empty
        : IecMyRequestsMockData.current;
    if (session != null) {
      final read = await _read(() => IecLiveRequests.myRequests(session));
      if (read == null || !mounted) return;
      data = read;
    }
    await pushIecScreen<void>(
      context,
      (_) => IecMyRequestsScreen(
        data: data,
        onFollowUp: session == null
            ? null
            : (request) => IecLiveRequests.followUp(session, request),
        onEscalate: session == null
            ? null
            : (request) => IecLiveRequests.escalate(session, request),
        // Pull to refresh: sync, then the list is read again.
        onRefresh: session == null
            ? null
            : () async {
                await session.syncNow();
                return IecLiveRequests.myRequests(session);
              },
      ),
    );
  }

  Future<void> _logVisit() async {
    final session = _session;
    final result = await pushIecScreen<IecVisitResult>(
      context,
      (_) => IecLogVisitScreen(
        data: _visits,
        onSave: session == null
            ? null
            : (result) async {
                final id = await IecLiveData.saveNewVisit(session, result);
                return result.lead.withId(id).pinnedAt(result.lat, result.lng);
              },
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (session == null) {
        _visits = _visits.withLeads([result.lead, ..._visits.leads]);
      }
      _selected = result.seeVisits ? IecTab.myVisits : IecTab.home;
    });
    if (result.register) _registerSource(result.lead);
  }

  /// A lead's detail; what was done there comes back to the list.
  Future<void> _openLead(IecLead lead) async {
    final session = _session;
    final change = await pushIecScreen<IecLeadChange>(
      context,
      (pageContext) => IecLeadDetailScreen(
        lead: lead,
        today: _visits.today,
        onSave: session == null
            ? null
            : (lead) {
                final reason = lead.visits.first.reason;
                return IecLiveData.addVisit(
                  session,
                  lead,
                  reason: reason == null
                      ? null
                      : iecReasonLabel(
                          IecLocalizations.of(pageContext),
                          reason,
                        ),
                );
              },
      ),
    );
    if (change == null || !mounted) return;
    setState(() {
      if (session == null) {
        _visits = _visits.withLeads([
          for (final other in _visits.leads)
            identical(other, lead) ? change.lead : other,
        ]);
      }
      _selected = IecTab.myVisits;
    });
    // The toast speaks the module's language, found below its scope.
    final inside = _scaffoldKey.currentContext;
    if (inside == null || !inside.mounted) return;
    if (change.register) {
      _registerSource(change.lead);
    } else {
      showIecLeadToast(inside, change.lead);
    }
  }

  /// Filled from [lead]; empty from Home. [editing] is replaced by what
  /// comes back.
  Future<void> _registerSource([
    IecLead? lead,
    IecRegistration? editing,
  ]) async {
    final session = _session;
    // Without the database there is nowhere to keep it.
    if (_isLive && session == null) return;
    final options = session == null ? null : _live?.options;
    final form =
        editing?.form ??
        (options == null
            ? null
            : IecSourceDraft(
                today: _visits.today,
                lead: lead ?? editing?.asLead(),
                options: options,
              ));
    final outcome = await pushIecScreen<IecRegisterOutcome>(
      context,
      (pageContext) => IecRegisterSourceScreen(
        today: _visits.today,
        lead: editing == null ? lead : editing.asLead(),
        form: form,
        onSubmit: session == null
            ? null
            : (form) => IecLiveRegistrations.save(
                session,
                form,
                IecLocalizations.of(pageContext),
              ),
      ),
    );
    final inside = _scaffoldKey.currentContext;
    // Left without sending: an edited form is read again from the phone, so
    // what was typed does not look saved.
    if (outcome == null && editing != null && session != null) _reload();
    if (outcome == null || !mounted || inside == null || !inside.mounted) {
      return;
    }
    final l10n = IecLocalizations.of(inside);
    final draft = outcome.result == IecRegisterResult.draft;
    setState(() {
      if (session == null) {
        if (editing != null) _registrations.remove(editing);
        _registrations.insert(
          0,
          iecRegistrationFromForm(
            l10n,
            Localizations.localeOf(inside).toString(),
            outcome.form,
            status: draft
                ? IecRegistrationStatus.draft
                : IecRegistrationStatus.waiting,
          ),
        );
      }
      _selected = outcome.result == IecRegisterResult.home
          ? IecTab.home
          : IecTab.myRegistrations;
    });
    if (draft) {
      ModuleToast.show(
        inside,
        kind: ModuleToastKind.success,
        title: l10n.draftSavedTitle,
        message: l10n.draftSavedMessage,
      );
    }
  }

  Future<void> _openRegistration(IecRegistration registration) async {
    final action = await pushIecScreen<IecRegistrationAction>(
      context,
      (_) => IecRegistrationScreen(registration: registration),
    );
    if (action == null || !mounted) return;
    switch (action) {
      case IecRegistrationAction.edit:
        await _registerSource(null, registration);
      case IecRegistrationAction.delete:
        setState(() => _registrations.remove(registration));
      case IecRegistrationAction.openSource:
        if (_isLive) {
          // The approved registration is this pickup point.
          await _openSource(registration.id ?? '');
          return;
        }
        await pushIecScreen<void>(
          context,
          // Just approved: nothing collected yet.
          (_) => IecSourceDetailScreen(
            source: IecSourceMockData.fresh(registration.name),
          ),
        );
    }
  }

  /// The popups speak the module's language, found below its scope.
  BuildContext get _inside => _scaffoldKey.currentContext!;

  Future<bool?> _showSync() => showIecSyncPopup(
    _inside,
    _unsent,
    minutesSinceSync: _isLive ? _data.minutesSinceSync : 2,
  );

  /// One question at a time: a second tap while the phone's data is read
  /// must not open a second popup.
  var _asking = false;
  Future<void> _ask(Future<void> Function() question) async {
    if (_asking) return;
    _asking = true;
    try {
      await question();
    } finally {
      _asking = false;
    }
  }

  Future<void> _sync() => _ask(_askSync);

  Future<void> _askSync() async {
    final session = _session;
    if (session != null) {
      Future<IecUnsent> unsent() async =>
          IecUnsent(changes: await session.queries.unsentChanges());
      _unsent = await unsent();
      if (!mounted) return;
      if (await _showSync() != true) return;
      await session.syncNow(waitForRefresh: false);
      // Also how long ago the last sync was.
      await _reload();
      if (!mounted) return;
      await _showSync();
      return;
    }
    if (_unsent.nothing) {
      await _showSync();
      return;
    }
    final send = await _showSync();
    if (send != true || !mounted) return;
    // Static: everything counts as sent.
    setState(() => _unsent = const IecUnsent());
    await _showSync();
  }

  Future<void> _logout() => _ask(_askLogout);

  Future<void> _askLogout() async {
    final session = _session;
    if (session != null) {
      _unsent = IecUnsent(changes: await session.queries.unsentChanges());
      if (!mounted) return;
    }
    final yes = await showIecLogoutPopup(
      _inside,
      unsent: _unsent,
      headName: _isLive
          ? _data.collectionHead?.name ?? ''
          : IecProfileMockData.profile.headName,
    );
    if (yes == true && mounted) await widget.onLogout?.call(context);
  }

  /// The design sample only: its code step needs a server call that does not
  /// exist yet. A signed-in user gets the app's own Delete Account screen.
  Future<void> _deleteAccount() async {
    final deleted = await pushIecScreen<bool>(
      context,
      (_) => IecDeleteAccountFlow(profile: IecProfileMockData.profile),
    );
    if (deleted == true && mounted) await widget.onLogout?.call(context);
  }

  /// Notifications on the phone's data: a tapped one is marked read, then
  /// opens what it is about. One that points at nothing on this phone (an
  /// escalated issue, an extra pickup) keeps its words in the list.
  Future<void> _openLiveNotifications(OutboundLiveSession session) async {
    final locale = Localizations.localeOf(
      _scaffoldKey.currentContext ?? context,
    ).toString();
    Future<IecNotifications> read() =>
        IecLiveNotifications.load(session, locale: locale);
    final first = await _read(read);
    if (first == null || !mounted) return;
    final opened = await _pushLive<IecNotifications, IecNote>(
      session,
      first: first,
      read: read,
      page: (pageContext, value) => IecNotificationsScreen(
        notifications: value,
        onOpen: (note) async {
          await IecLiveNotifications.markRead(session, note);
          if (!pageContext.mounted || note.target == IecNoteTarget.none) return;
          Navigator.of(pageContext).pop(note);
        },
      ),
    );
    if (!mounted || opened == null) return;
    final id = opened.recordId ?? '';
    switch (opened.target) {
      case IecNoteTarget.myRequests:
        _openRequests();
      case IecNoteTarget.myVisits:
        _openTab(IecTab.myVisits);
      case IecNoteTarget.registrations:
        _openTab(IecTab.myRegistrations);
      case IecNoteTarget.inbox:
        _openInbox();
      case IecNoteTarget.source:
        // The approved registration's pickup point.
        await _openSource(id);
      case IecNoteTarget.lead:
        // The recommended lead, as My visits holds it; else the Inbox,
        // where Recommendations lists it.
        for (final known in _visits.leads) {
          if (known.id == id) return _openLead(known);
        }
        _openInbox();
      case IecNoteTarget.none:
        break;
    }
  }

  Future<void> _openNotifications() async {
    final session = _isLive ? _session : null;
    if (session != null) return _openLiveNotifications(session);
    final target = await pushIecScreen<IecNoteTarget>(
      context,
      (_) => AppPullToRefresh(
        onRefresh: _refreshAction,
        child: IecNotificationsScreen(
          notifications: _isLive
              ? const IecNotifications()
              : IecProfileMockData.notifications,
        ),
      ),
    );
    if (!mounted) return;
    switch (target) {
      case IecNoteTarget.myRequests:
        _openRequests();
      case IecNoteTarget.myVisits:
        _openTab(IecTab.myVisits);
      case IecNoteTarget.registrations:
        _openTab(IecTab.myRegistrations);
      // Only the app's own notifications lead there.
      case IecNoteTarget.inbox || IecNoteTarget.lead || IecNoteTarget.source:
        break;
      case IecNoteTarget.none || null:
        break;
    }
  }

  void _onDrawerAction(IecDrawerAction action) {
    switch (action) {
      case IecDrawerAction.myVisits:
        _openTab(IecTab.myVisits);
      case IecDrawerAction.myRegistrations:
        _openTab(IecTab.myRegistrations);
      case IecDrawerAction.inbox:
        _openInbox();
      case IecDrawerAction.myPickupPoints:
        _openPickupPoints();
      case IecDrawerAction.myRequests:
        _openRequests();
      case IecDrawerAction.logout:
        _logout();
      case IecDrawerAction.syncStatus:
        _sync();
      case IecDrawerAction.notifications:
        _openNotifications();
      case IecDrawerAction.helpSupport:
        pushIecScreen<void>(
          context,
          (_) => IecHelpScreen(
            supportPhone: _live?.supportPhone,
            supportWhatsapp: _live?.supportWhatsapp,
          ),
        );
    }
  }

  IecProfile get _liveProfile => IecProfile(
    name: _data.userName,
    areas: _data.areas,
    mobile: _session?.actor.phone ?? '',
    headName: _data.collectionHead?.name ?? '',
    headPhone: _data.collectionHead?.phone ?? '',
    signedInUntil: _live?.signedInUntil,
  );

  List<BottomNavItemModel> _items(IecLocalizations l10n) {
    BottomNavItemModel item(
      IecTab tab, {
      required String title,
      required String icon,
      required Widget page,
    }) => BottomNavItemModel(
      title: title,
      // One export per tab; the bar tints it for the selected state.
      selectedIcon: icon,
      unselectedIcon: icon,
      page: page,
      pageKey: tab.pageKey,
      roles: const {DashboardUserRole.iecAgent},
      permission: tab.permission,
    );

    return [
      item(
        IecTab.home,
        title: l10n.navHome,
        icon: IecAssets.navHome,
        page: IecHomeScreen(
          data: _data,
          onOpenTab: _openTab,
          onOpenMenu: () => _scaffoldKey.currentState?.openDrawer(),
          onOpenInbox: _openInbox,
          onOpenPickupPoints: _openPickupPoints,
          onNewRequest: _newRequest,
          onOpenRequests: _openRequests,
          onLogVisit: _logVisit,
          onRegisterSource: _registerSource,
          pendingCount:
              _unsent.visits + _unsent.registrations + _unsent.changes,
          onSync: _sync,
        ),
      ),
      item(
        IecTab.myVisits,
        title: l10n.navActivity,
        icon: IecAssets.navVisits,
        page: IecMyVisitsScreen(
          key: ValueKey('visits-${_turns[IecTab.myVisits]}'),
          filter: _filters[IecTab.myVisits] ?? 0,
          data: _visits,
          onLogVisit: _logVisit,
          onOpenLead: _openLead,
        ),
      ),
      item(
        IecTab.myRegistrations,
        title: l10n.navRegister,
        icon: IecAssets.navRegistrations,
        page: IecMyRegistrationsScreen(
          key: ValueKey('registrations-${_turns[IecTab.myRegistrations]}'),
          filter: _filters[IecTab.myRegistrations] ?? 0,
          registrations: _registrations,
          onRegisterSource: _registerSource,
          onOpen: _openRegistration,
        ),
      ),
      item(
        IecTab.profile,
        title: l10n.navProfile,
        icon: IecAssets.navProfile,
        page: IecProfileScreen(
          profile: _isLive ? _liveProfile : IecProfileMockData.profile,
          onSync: _sync,
          onLogout: _logout,
          onDeleteAccount: widget.live ? null : _deleteAccount,
        ),
      ),
    ];
  }
}
