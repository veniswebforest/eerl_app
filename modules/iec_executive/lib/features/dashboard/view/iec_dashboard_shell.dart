import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/features/dashboard/model/bottom_nav_item_model.dart';
import 'package:eerl_app/features/dashboard/widgets/dynamic_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_coming_soon.dart';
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
  void dispose() {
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
            child: Scaffold(
              key: _scaffoldKey,
              extendBody: true,
              backgroundColor: AppColors.backgroundColor,
              drawer: IecDrawer(data: _data, onSelected: _onDrawerAction),
              drawerScrimColor: Colors.black.withValues(alpha: 0.6),
              body: IndexedStack(
                index: index,
                children: [
                  for (final item in items)
                    KeyedSubtree(
                      key: ValueKey('iec-page-${item.pageKey}'),
                      child: item.page,
                    ),
                ],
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

  void _openTab(IecTab tab) => setState(() => _selected = tab);

  void _openInbox() => pushIecScreen<void>(
    context,
    (_) => IecInboxScreen(
      data: _isLive ? IecInboxMockData.empty : IecInboxMockData.current,
    ),
  );

  void _openPickupPoints() => pushIecScreen<void>(
    context,
    (_) => IecPickupPointsScreen(
      data: _isLive
          ? IecPickupPointsMockData.empty
          : IecPickupPointsMockData.current,
    ),
  );

  /// Writes that are not joined yet say so instead of losing what was typed.
  bool _notJoined() {
    if (_isLive) showIecComingSoon(_scaffoldKey.currentContext ?? context);
    return _isLive;
  }

  Future<void> _newRequest() async {
    if (_notJoined()) return;
    final seeRequests = await pushIecScreen<bool>(
      context,
      (_) => IecAskApprovalScreen(data: IecApprovalMockData.form),
    );
    if (seeRequests == true && mounted) _openRequests();
  }

  void _openRequests() => pushIecScreen<void>(
    context,
    (_) => IecMyRequestsScreen(
      data: _isLive
          ? IecMyRequestsMockData.empty
          : IecMyRequestsMockData.current,
    ),
  );

  Future<void> _logVisit() async {
    final result = await pushIecScreen<IecVisitResult>(
      context,
      (_) => IecLogVisitScreen(data: _visits),
    );
    if (result == null || !mounted) return;
    final session = _session;
    var saved = result.lead;
    if (session != null) {
      saved = saved.withId(await IecLiveData.saveNewVisit(session, result));
    }
    if (!mounted) return;
    setState(() {
      if (session == null) {
        _visits = _visits.withLeads([result.lead, ..._visits.leads]);
      }
      _selected = result.seeVisits ? IecTab.myVisits : IecTab.home;
    });
    if (result.register) _registerSource(saved);
  }

  /// A lead's detail; what was done there comes back to the list.
  Future<void> _openLead(IecLead lead) async {
    final change = await pushIecScreen<IecLeadChange>(
      context,
      (_) => IecLeadDetailScreen(lead: lead, today: _visits.today),
    );
    if (change == null || !mounted) return;
    final session = _session;
    // "Register a source" alone leaves the lead as it was.
    final visited = change.lead.visits.length > lead.visits.length;
    if (session != null && visited) {
      final reason = change.lead.visits.first.reason;
      await IecLiveData.addVisit(
        session,
        change.lead,
        reason: reason == null
            ? null
            : iecReasonLabel(
                IecLocalizations.of(_scaffoldKey.currentContext!),
                reason,
              ),
      );
    }
    if (!mounted) return;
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
      (_) => IecRegisterSourceScreen(
        today: _visits.today,
        lead: editing == null ? lead : editing.asLead(),
        form: form,
      ),
    );
    final inside = _scaffoldKey.currentContext;
    if (outcome == null || !mounted || inside == null || !inside.mounted) {
      return;
    }
    final l10n = IecLocalizations.of(inside);
    final draft = outcome.result == IecRegisterResult.draft;
    if (session != null) {
      await IecLiveRegistrations.save(session, outcome.form, l10n);
    }
    if (!mounted || !inside.mounted) return;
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
        if (_notJoined()) return;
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

  Future<void> _sync() async {
    final session = _session;
    if (session != null) {
      Future<IecUnsent> unsent() async =>
          IecUnsent(changes: await session.queries.unsentChanges());
      _unsent = await unsent();
      if (!mounted) return;
      if (await showIecSyncPopup(_inside, _unsent) != true) return;
      await session.syncNow(waitForRefresh: false);
      final left = await unsent();
      if (!mounted) return;
      setState(() => _unsent = left);
      await showIecSyncPopup(_inside, _unsent);
      return;
    }
    if (_unsent.nothing) {
      await showIecSyncPopup(_inside, _unsent);
      return;
    }
    final send = await showIecSyncPopup(_inside, _unsent);
    if (send != true || !mounted) return;
    // Static: everything counts as sent.
    setState(() => _unsent = const IecUnsent());
    await showIecSyncPopup(_inside, _unsent);
  }

  Future<void> _logout() async {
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

  Future<void> _openNotifications() async {
    final target = await pushIecScreen<IecNoteTarget>(
      context,
      (_) => IecNotificationsScreen(
        notifications: _isLive
            ? const IecNotifications()
            : IecProfileMockData.notifications,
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
