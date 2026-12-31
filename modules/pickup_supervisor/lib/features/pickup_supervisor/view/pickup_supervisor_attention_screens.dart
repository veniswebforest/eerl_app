import 'package:pickup_supervisor/core/widgets/module_button.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/features/outbound/data/outbound_writes.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/layout/driver_layout.dart';
import 'package:pickup_supervisor/core/widgets/module_status_accent.dart';
import 'package:pickup_supervisor/core/widgets/module_empty_state.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/data/requests_live_data.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/data/sources_live_data.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_sources_screens.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/widgets/module_count_chip.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/widgets/pickup_supervisor_approval_widgets.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

const _assetRoot = 'assets/icons/supervisor/attention';
const _assetPackage = 'pickup_supervisor';
const _shadow = <BoxShadow>[
  BoxShadow(color: Color(0x1F000000), blurRadius: 5, offset: Offset(0, 2)),
];

/// Approval requests opened from "Needs your attention" → Approvals.
///
/// "To approve" lists pending requests with Decline (reply sheet) and Approve
/// (success popup); "Done" lists approved and declined requests.
class PickupSupervisorApprovalRequestsScreen extends StatefulWidget {
  const PickupSupervisorApprovalRequestsScreen({
    super.key,
    this.initialShowDone = false,
  });

  final bool initialShowDone;

  @override
  State<PickupSupervisorApprovalRequestsScreen> createState() =>
      _PickupSupervisorApprovalRequestsScreenState();
}

enum _ApprovalKind { correction, extraPickup, request }

class _PickupSupervisorApprovalRequestsScreenState
    extends State<PickupSupervisorApprovalRequestsScreen> {
  static const _pendingCount = 2;
  static const _doneCount = 12;

  late bool _showDone = widget.initialShowDone;

  /// Live approvals: (to approve, done); null shows the design samples.
  (List<LiveApproval>, List<LiveApproval>)? _live;

  @override
  Widget build(BuildContext context) {
    return DriverLocalizationScope(
      child: Builder(
        builder: (context) {
          final l10n = DriverLocalizations.of(context);
          return OutboundLiveBuilder<(List<LiveApproval>, List<LiveApproval>)>(
            pullToRefresh: true,
            load: (session) async => (
              await LiveApproval.load(session, l10n, toApprove: true),
              await LiveApproval.load(session, l10n, toApprove: false),
            ),
            fallback: _page(context, l10n, null),
            builder: (context, live, _) => _page(context, l10n, live),
          );
        },
      ),
    );
  }

  Widget _page(
    BuildContext context,
    DriverLocalizations l10n,
    (List<LiveApproval>, List<LiveApproval>)? live,
  ) {
    _live = live;
    return _AttentionScaffold(
      screenKey: const Key('supervisor-approval-requests-screen'),
      header: _AttentionHeader(
        title: l10n.attentionApprovalRequests,
        subtitle: l10n.attentionApprovalSubtitle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ModuleCountChip(
                key: const Key('approval-tab-pending'),
                label: l10n.apToApprove,
                count: '${live?.$1.length ?? _pendingCount}',
                selected: !_showDone,
                onTap: () => setState(() => _showDone = false),
              ),
              ModuleCountChip(
                key: const Key('approval-tab-done'),
                label: l10n.apDone,
                count: '${live?.$2.length ?? _doneCount}',
                selected: _showDone,
                onTap: () => setState(() => _showDone = true),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if ((_showDone ? _doneCards(l10n) : _pendingCards(context, l10n))
              .isEmpty)
            // Figma PS-M01 Approval Requests · Empty.
            ModuleEmptyState(
              key: Key(
                _showDone ? 'approvals-empty-done' : 'approvals-empty-pending',
              ),
              illustration: const ApprovalsEmptyIllustration(),
              title: _showDone
                  ? l10n.liveApprovalsEmptyDone
                  : l10n.liveApprovalsEmpty,
              message: _showDone
                  ? l10n.liveApprovalsEmptyDoneBody
                  : l10n.liveApprovalsEmptyBody,
            )
          else
            ...(_showDone ? _doneCards(l10n) : _pendingCards(context, l10n))
                .expand((card) => [card, const SizedBox(height: 16)]),
        ],
      ),
    );
  }

  List<Widget> _pendingCards(BuildContext context, DriverLocalizations l10n) {
    final live = _live;
    if (live != null) {
      return [
        for (final a in live.$1)
          ApprovalRequestCard(
            key: Key('approval-request-${a.id}'),
            title: a.title,
            source: a.source,
            from: _from(l10n, a),
            meta: _meta(l10n, a),
            changes: a.changes,
            changesLabel: l10n.psWhatChanges,
            photoLabel: l10n.psSeePhoto,
            onPhoto: _photo(context, a),
            detail: a.detail,
            time: a.time,
            // Its day went by unanswered: only Decline.
            note: a.dayPassed ? l10n.apDayPassed : null,
            // A complaint is answered, not approved or declined.
            declineLabel: a.isComplaint ? null : l10n.attentionDecline,
            approveLabel: a.isComplaint
                ? l10n.apAnswer
                : a.dayPassed
                ? null
                : l10n.attentionApprove,
            onDecline: () => _decline(
              context,
              l10n,
              a.isExtraPickup
                  ? _ApprovalKind.extraPickup
                  : a.isCorrection
                  ? _ApprovalKind.correction
                  : _ApprovalKind.request,
              live: a,
            ),
            onApprove: a.isComplaint
                ? () => _answer(context, l10n, a)
                : () => _approve(
                    context,
                    l10n,
                    a.isExtraPickup
                        ? _ApprovalKind.extraPickup
                        : a.isCorrection
                        ? _ApprovalKind.correction
                        : _ApprovalKind.request,
                    live: a,
                  ),
          ),
      ];
    }
    return [
      ApprovalRequestCard(
        key: const Key('approval-request-correction'),
        title: l10n.attentionCorrectionFromDriver,
        source: l10n.attentionHotelRajdhaniStop,
        detail: l10n.attentionDriverCorrectionDetail,
        time: l10n.attentionSentToday,
        declineLabel: l10n.attentionDecline,
        approveLabel: l10n.attentionApprove,
        onDecline: () => _decline(context, l10n, _ApprovalKind.correction),
        onApprove: () => _approve(context, l10n, _ApprovalKind.correction),
      ),
      ApprovalRequestCard(
        key: const Key('approval-request-extra'),
        title: l10n.attentionExtraPickup,
        source: l10n.attentionAbcPlastic,
        detail: l10n.attentionExtraPickupDetail,
        time: l10n.attentionSent21Oct,
        declineLabel: l10n.attentionDecline,
        approveLabel: l10n.attentionApprove,
        onDecline: () => _decline(context, l10n, _ApprovalKind.extraPickup),
        onApprove: () => _approve(context, l10n, _ApprovalKind.extraPickup),
      ),
    ];
  }

  List<Widget> _doneCards(DriverLocalizations l10n) {
    Widget approved() => ApprovalStatusTag(
      status: ApprovalStatus.approved,
      label: l10n.attentionApproved,
    );
    final live = _live;
    if (live != null) {
      return [
        for (final a in live.$2)
          ApprovalRequestCard(
            title: a.title,
            source: a.source,
            from: _from(l10n, a),
            meta: _meta(l10n, a),
            changes: a.changes,
            changesLabel: l10n.psWhatChanges,
            photoLabel: l10n.psSeePhoto,
            onPhoto: _photo(context, a),
            detail: a.detail,
            reply: a.reply.isEmpty ? null : l10n.psReply(a.reply),
            time: a.time,
            tag: a.declined
                ? ApprovalStatusTag(
                    status: ApprovalStatus.declined,
                    label: l10n.attentionDeclined,
                  )
                : a.answered
                ? ApprovalStatusTag(
                    status: ApprovalStatus.approved,
                    label: l10n.apAnswered,
                  )
                : approved(),
          ),
      ];
    }
    return [
      ApprovalRequestCard(
        title: l10n.attentionCorrectionFromDriver,
        source: l10n.attentionHotelRajdhaniStop,
        detail: l10n.apCorrectionDoneDetail,
        time: l10n.apApprovedToday,
        tag: approved(),
      ),
      ApprovalRequestCard(
        title: l10n.attentionExtraPickup,
        source: l10n.attentionAbcPlastic,
        detail: l10n.apExtraPickupDoneDetail,
        time: l10n.apApproved21Oct,
        tag: approved(),
      ),
      ApprovalRequestCard(
        title: l10n.apStartPickupsFromIec,
        source: l10n.apGreenLeafNisha,
        detail: l10n.apDeclineReplyDetail,
        time: l10n.apDeclined20Oct,
        tag: ApprovalStatusTag(
          status: ApprovalStatus.declined,
          label: l10n.attentionDeclined,
        ),
      ),
    ];
  }

  /// Who asked, when it is not the pickup point itself.
  String? _from(DriverLocalizations l10n, LiveApproval a) {
    final who = a.raisedBy.trim();
    return a.isExtraPickup || who.isEmpty || who == a.sourceName.trim()
        ? null
        : l10n.psSentBy(who);
  }

  List<String> _meta(DriverLocalizations l10n, LiveApproval a) => [
    ?a.reason,
    if (a.pickupDay case final day?) l10n.psPickupOf(day),
    ?a.dates,
    if (a.tripNumber.isNotEmpty) a.tripNumber,
  ];

  /// Opens the photo the customer sent, full size.
  VoidCallback? _photo(BuildContext context, LiveApproval a) {
    final url = a.photoUrl?.trim() ?? '';
    return url.isEmpty
        ? null
        : () => AppImagePreviewDialog.showSource(context, url);
  }

  /// Live: queue the answer. A request sent to me is decided
  /// (`/outbound-requests/{id}/decide`); an extra pickup is accepted or
  /// declined (`/due-pickups/{id}/accept|decline`). False when refused.
  Future<bool> _decide(
    LiveApproval approval, {
    required bool approve,
    String? reply,
  }) async {
    final session = OutboundLiveSession.of(context);
    if (session == null) return true;
    try {
      await session.change(
        () => approval.isExtraPickup
            ? session.writes.decidePickup(
                duePickupId: approval.id,
                action: approve
                    ? PickupDecision.accept
                    : PickupDecision.decline,
                declineReason: reply,
              )
            : session.writes.answerRequest(
                requestId: approval.id,
                approve: approve,
                reply: reply,
              ),
      );
      return true;
    } on LocalWriteValidationException catch (error) {
      if (mounted) {
        ModuleToast.show(
          context,
          kind: ModuleToastKind.error,
          title: DriverLocalizations.of(context).toastAnswerNotSent,
          message: error.message,
        );
      }
      return false;
    }
  }

  /// A customer's complaint: the answer is typed, saved, then said.
  Future<void> _answer(
    BuildContext context,
    DriverLocalizations l10n,
    LiveApproval live,
  ) async {
    final who = _orThey(
      l10n,
      live.raisedBy.isEmpty ? live.sourceName : live.raisedBy,
    );
    final reply = await showModuleSheet<String>(
      context,
      builder: (_) => ApprovalDeclineSheet(
        title: l10n.apAnswerComplaintTitle,
        message: l10n.apAnswerComplaintBody(who),
        initialReply: '',
        hint: l10n.apReplyHint,
        confirmLabel: l10n.apSendAnswer,
        cancelLabel: l10n.apCancel,
      ),
    );
    if (reply == null || !mounted) return;
    final session = OutboundLiveSession.of(this.context);
    if (session == null) return;
    try {
      await session.change(
        () => session.writes.decideRequest(
          requestId: live.id,
          decision: RequestDecision.answer,
          reply: reply,
        ),
      );
    } on LocalWriteValidationException catch (error) {
      if (mounted) {
        ModuleToast.show(
          this.context,
          kind: ModuleToastKind.error,
          title: l10n.toastAnswerNotSent,
          message: error.message,
        );
      }
      return;
    }
    if (!mounted) return;
    ModuleToast.show(
      this.context,
      kind: ModuleToastKind.success,
      title: l10n.toastComplaintAnswered,
      message: l10n.apAnswerComplaintBody(who),
    );
  }

  /// The name, or "they" when the server sent none.
  static String _orThey(DriverLocalizations l10n, String name) =>
      name.trim().isEmpty ? l10n.liveThey : name.trim();

  Future<void> _decline(
    BuildContext context,
    DriverLocalizations l10n,
    _ApprovalKind kind, {
    LiveApproval? live,
  }) async {
    final sample = switch (kind) {
      _ApprovalKind.correction => l10n.apDeclineCorrectionBody,
      _ => l10n.apDeclineExtraBody,
    };
    // Live: who sees the reply; the reply starts empty.
    final message = live == null
        ? sample
        : switch (kind) {
            _ApprovalKind.correction => l10n.liveDeclineCorrectionBody(
              _orThey(l10n, live.raisedBy),
            ),
            _ApprovalKind.extraPickup => l10n.liveDeclineExtraBody(
              _orThey(l10n, live.sourceName),
            ),
            _ApprovalKind.request => l10n.apDeclineRequestBody(
              _orThey(l10n, live.raisedBy),
            ),
          };
    final reply = await showModuleSheet<String>(
      context,
      builder: (_) => ApprovalDeclineSheet(
        title: switch (kind) {
          _ApprovalKind.correction => l10n.apDeclineCorrectionTitle,
          _ApprovalKind.extraPickup => l10n.apDeclineExtraTitle,
          _ApprovalKind.request => l10n.apDeclineRequestTitle,
        },
        message: message,
        initialReply: live == null && kind == _ApprovalKind.correction
            ? l10n.apDeclineCorrectionReply
            : '',
        hint: l10n.apReplyHint,
        confirmLabel: l10n.apDeclineAndReply,
        cancelLabel: l10n.apCancel,
      ),
    );
    if (reply == null || live == null || !mounted) return;
    if (!await _decide(live, approve: false, reply: reply)) return;
    if (!mounted) return;
    ModuleToast.show(
      this.context,
      kind: ModuleToastKind.error,
      title: switch (kind) {
        _ApprovalKind.correction => l10n.toastCorrectionDeclined,
        _ApprovalKind.extraPickup => l10n.toastExtraDeclined,
        _ApprovalKind.request => l10n.toastRequestDeclined,
      },
      message: message,
    );
  }

  Future<void> _approve(
    BuildContext context,
    DriverLocalizations l10n,
    _ApprovalKind kind, {
    LiveApproval? live,
  }) async {
    if (live != null && !await _decide(live, approve: true)) return;
    if (!context.mounted) return;
    // Docs: accepting an extra pickup opens Assign source to a route when
    // its pickup point is on no route.
    final session = OutboundLiveSession.of(context);
    if (live != null &&
        live.isExtraPickup &&
        live.sourceId != null &&
        session != null) {
      final point = await LiveSource.load(session, live.sourceId!);
      if (!context.mounted) return;
      if (point != null && point.unassigned) {
        ModuleToast.show(
          context,
          kind: ModuleToastKind.success,
          title: l10n.apExtraApprovedTitle,
          message: l10n.liveExtraApprovedBody(_orThey(l10n, live.sourceName)),
        );
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                PickupSupervisorAssignSourceRouteScreen(source: point),
          ),
        );
        return;
      }
    }
    return showModulePopup<void>(
      context,
      builder: (popupContext) => ApprovalSuccessPopup(
        title: switch (kind) {
          _ApprovalKind.correction => l10n.attentionCorrectionApproved,
          _ApprovalKind.extraPickup => l10n.apExtraApprovedTitle,
          _ApprovalKind.request => l10n.apRequestApproved,
        },
        message: switch (kind) {
          _ApprovalKind.correction =>
            live == null
                ? l10n.attentionCorrectionApprovedMessage
                : l10n.liveCorrectionApprovedBody(
                    _orThey(l10n, live.sourceName),
                    _orThey(l10n, live.raisedBy),
                  ),
          _ApprovalKind.extraPickup =>
            live == null
                ? l10n.apExtraApprovedBody
                : l10n.liveExtraApprovedBody(_orThey(l10n, live.sourceName)),
          _ApprovalKind.request => l10n.apRequestApprovedBody(
            _orThey(l10n, live?.raisedBy ?? ''),
          ),
        },
        primaryLabel: l10n.attentionBackToApprovals,
        secondaryLabel: l10n.attentionBackToHome,
        onPrimary: () => Navigator.pop(popupContext),
        onSecondary: () {
          Navigator.pop(popupContext);
          Navigator.maybePop(context);
        },
      ),
    );
  }
}

class PickupSupervisorMyRequestsScreen extends StatefulWidget {
  const PickupSupervisorMyRequestsScreen({super.key});

  @override
  State<PickupSupervisorMyRequestsScreen> createState() =>
      _PickupSupervisorMyRequestsScreenState();
}

class _PickupSupervisorMyRequestsScreenState
    extends State<PickupSupervisorMyRequestsScreen> {
  var _selectedFilter = 0;

  /// Live: the Collection Head's name (or "the office").
  String? _headName;

  @override
  Widget build(BuildContext context) {
    return DriverLocalizationScope(
      child: Builder(
        builder: (context) {
          final l10n = DriverLocalizations.of(context);
          return OutboundLiveBuilder<List<LiveMyRequest>>(
            pullToRefresh: true,
            load: (session) async {
              // Who the empty state names: the Collection Head.
              final head = await session.queries.collectionHead();
              final name = (head?['name'] as String?)?.trim() ?? '';
              _headName = name.isEmpty ? l10n.liveTheOffice : name;
              return LiveMyRequest.load(session, l10n);
            },
            fallback: _page(context, l10n, null),
            builder: (context, live, _) => _page(context, l10n, live),
          );
        },
      ),
    );
  }

  /// Reminds whoever has the request; once a day (the server's rule, said
  /// here before it is sent).
  Future<void> _followUp(
    BuildContext context,
    DriverLocalizations l10n,
    _MyRequest request,
  ) async {
    final session = OutboundLiveSession.of(context);
    final id = request.id;
    if (session == null || id == null) return;
    try {
      await session.change(() => session.writes.followUpRequest(id));
    } on LocalWriteValidationException catch (error) {
      if (!context.mounted) return;
      ModuleToast.show(
        context,
        kind: ModuleToastKind.error,
        title: l10n.toastFollowUpNotSent,
        message: error.message,
      );
      return;
    }
    if (!context.mounted) return;
    ModuleToast.show(
      context,
      kind: ModuleToastKind.success,
      title: l10n.toastFollowUpSent,
      message: l10n.psFollowUpSentBody(request.assignee),
    );
  }

  Widget _page(
    BuildContext context,
    DriverLocalizations l10n,
    List<LiveMyRequest>? live,
  ) {
    final requests = live != null
        ? [
            for (final r in live)
              _MyRequest(
                title: r.title,
                status: switch (r.status) {
                  'APPROVED' => _RequestStatus.approved,
                  'DECLINED' => _RequestStatus.declined,
                  _ => _RequestStatus.waiting,
                },
                description: r.description,
                response: r.response,
                sent: r.sent,
                id: r.id,
                followUps: r.followUps,
                canFollowUp: r.canFollowUp,
                assignee: r.assignee.isEmpty ? l10n.liveTheOffice : r.assignee,
              ),
          ]
        : [
            _MyRequest(
              title: l10n.attentionVehicleAdajan,
              status: _RequestStatus.waiting,
              description: l10n.attentionVehicleRequestDescription,
              response: l10n.attentionVehicleRequestResponse,
              sent: l10n.attentionSentTodayShort,
            ),
            _MyRequest(
              title: l10n.attentionLabourPalGam,
              status: _RequestStatus.approved,
              description: l10n.attentionLabourRequestDescription,
              response: l10n.attentionLabourRequestResponse,
              sent: l10n.attentionSent19Oct,
            ),
            _MyRequest(
              title: l10n.attentionPauseHotelShivam,
              status: _RequestStatus.approved,
              description: l10n.attentionPauseRequestDescription,
              response: l10n.attentionPauseRequestResponse,
              sent: l10n.attentionSent18Oct,
            ),
            _MyRequest(
              title: l10n.attentionStartSunriseSchool,
              status: _RequestStatus.declined,
              description: l10n.attentionStartRequestDescription,
              response: l10n.attentionStartRequestResponse,
              sent: l10n.attentionSent16Oct,
            ),
          ];
    int count(_RequestStatus s) => requests.where((r) => r.status == s).length;
    final visible = _selectedFilter == 0
        ? requests
        : requests
              .where((item) => item.status.index == _selectedFilter - 1)
              .toList();
    return _AttentionScaffold(
      screenKey: const Key('supervisor-my-requests-screen'),
      header: _AttentionHeader(
        title: l10n.attentionMyRequests,
        subtitle: l10n.attentionToCollectionHead,
      ),
      child: Column(
        children: [
          _ChoiceBar(
            choices: live == null
                ? [
                    l10n.attentionAll4,
                    l10n.attentionWaiting1,
                    l10n.attentionApproved2,
                    l10n.attentionDeclined1,
                  ]
                : [
                    l10n.liveAllCount(requests.length),
                    l10n.liveWaitingCount(count(_RequestStatus.waiting)),
                    l10n.liveApprovedCount(count(_RequestStatus.approved)),
                    l10n.liveDeclinedCount(count(_RequestStatus.declined)),
                  ],
            selected: _selectedFilter,
            onSelected: (value) => setState(() => _selectedFilter = value),
            compact: true,
          ),
          const SizedBox(height: 10),
          if (visible.isEmpty)
            // Figma PS-M01 My Requests to the Collection Head · Empty.
            ModuleEmptyState(
              key: const Key('my-requests-empty'),
              illustration: const RequestsEmptyIllustration(),
              title: requests.isEmpty
                  ? l10n.liveMyRequestsEmpty
                  : l10n.liveMyRequestsEmptyFilter,
              message: requests.isEmpty
                  ? l10n.liveMyRequestsEmptyBody(
                      _headName ?? l10n.liveTheOffice,
                    )
                  : l10n.liveMyRequestsEmptyFilterBody,
            )
          else
            ...visible.map(
              (request) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _MyRequestCard(
                  request: request,
                  l10n: l10n,
                  onFollowUp: () => _followUp(context, l10n, request),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class PickupSupervisorSuggestionsScreen extends StatelessWidget {
  const PickupSupervisorSuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverLocalizationScope(
      child: Builder(
        builder: (context) {
          final l10n = DriverLocalizations.of(context);
          final suggestions = [
            _Suggestion(
              title: l10n.attentionMoveHotelRajdhani,
              description: l10n.attentionMoveHotelDescription,
              secondary: l10n.attentionMoveHotelRoute,
              saving: l10n.attentionSaving31Km,
            ),
            _Suggestion(
              title: l10n.attentionReorderAdajan,
              description: l10n.attentionReorderDescription,
              secondary: l10n.attentionReorderSecondary,
              saving: l10n.attentionSaving12Min,
            ),
            _Suggestion(
              title: l10n.attentionCombineFridayRoutes,
              description: l10n.attentionCombineDescription,
              secondary: l10n.attentionCombineSecondary,
              saving: l10n.attentionSavingOneVehicle,
            ),
          ];
          return _AttentionScaffold(
            screenKey: const Key('supervisor-suggestions-screen'),
            header: _AttentionHeader(
              title: l10n.attentionSuggestions,
              subtitle: l10n.attentionSuggestionsSubtitle,
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _FilterChip(label: l10n.attentionAll3, selected: true),
                ),
                const SizedBox(height: 16),
                ...suggestions.map(
                  (suggestion) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _SuggestionCard(suggestion: suggestion, l10n: l10n),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AttentionScaffold extends StatelessWidget {
  const _AttentionScaffold({
    required this.screenKey,
    required this.header,
    required this.child,
  });

  final Key screenKey;
  final Widget header;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: screenKey,
      backgroundColor: DriverColors.background,
      body: SafeArea(
        bottom: false,
        child: DriverLayout.page(
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.paddingOf(context).bottom + 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [header, const SizedBox(height: 18), child],
            ),
          ),
        ),
      ),
    );
  }
}

class _AttentionHeader extends StatelessWidget {
  const _AttentionHeader({this.title, this.subtitle});

  final String? title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Material(
          color: DriverColors.primary500,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            key: const Key('supervisor-attention-back'),
            onTap: () => Navigator.maybePop(context),
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: SvgPicture.asset(
                  'assets/icons/driver_labour/back.svg',
                  package: _assetPackage,
                ),
              ),
            ),
          ),
        ),
        ...[
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title ?? '',
                  style: DriverTextStyles.semibold20.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: DriverTextStyles.medium12.copyWith(
                      color: DriverColors.neutral600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ChoiceBar extends StatelessWidget {
  const _ChoiceBar({
    required this.choices,
    required this.selected,
    required this.onSelected,
    this.compact = false,
  });

  final List<String> choices;
  final int selected;
  final ValueChanged<int> onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    // 30 px chips in a 44 px row: the whole height takes the tap.
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: choices.length,
        separatorBuilder: (_, _) => SizedBox(width: compact ? 7 : 8),
        itemBuilder: (_, index) => _FilterChip(
          label: choices[index],
          selected: selected == index,
          onTap: () => onSelected(index),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        widthFactor: 1,
        child: Material(
          color: selected ? DriverColors.primary500 : Colors.white,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? DriverColors.primary500 : DriverColors.border,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Text(
              label,
              style: DriverTextStyles.medium12.copyWith(
                color: selected ? Colors.white : DriverColors.neutral900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Surface extends StatelessWidget {
  const _Surface({
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.accent,
  });

  final Widget child;
  final EdgeInsets padding;

  /// The status colour, as a strip down the left edge.
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: _shadow,
      ),
      child: accent == null
          ? Padding(padding: padding, child: child)
          : ModuleStatusAccent(
              color: accent!,
              child: Padding(
                padding: padding.copyWith(left: padding.left + 2),
                child: child,
              ),
            ),
    );
  }
}

enum _RequestStatus { waiting, approved, declined }

class _MyRequest {
  const _MyRequest({
    required this.title,
    required this.status,
    required this.description,
    required this.response,
    required this.sent,
    this.id,
    this.followUps = 0,
    this.canFollowUp = false,
    this.assignee = '',
  });

  /// The live request; null in the design samples (no Follow up there).
  final String? id;
  final int followUps;
  final bool canFollowUp;

  /// Who has it now.
  final String assignee;

  final String title;
  final _RequestStatus status;
  final String description;
  final String response;
  final String sent;
}

class _MyRequestCard extends StatelessWidget {
  const _MyRequestCard({
    required this.request,
    required this.l10n,
    this.onFollowUp,
  });

  final VoidCallback? onFollowUp;
  final _MyRequest request;
  final DriverLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final config = switch (request.status) {
      _RequestStatus.waiting => (
        l10n.attentionWaiting,
        SharedIcons.waiting,
        AppStatusColors.pendingText,
        AppStatusColors.pendingSoft,
      ),
      _RequestStatus.approved => (
        l10n.attentionApproved,
        '$_assetRoot/approved.svg',
        DriverColors.primary500,
        DriverColors.primary50,
      ),
      _RequestStatus.declined => (
        l10n.attentionDeclined,
        '$_assetRoot/declined.svg',
        DriverColors.red500,
        DriverColors.red100,
      ),
    };
    return _Surface(
      padding: const EdgeInsets.all(14),
      // Waiting amber, approved green, declined red: as its chip.
      accent: request.status == _RequestStatus.waiting
          ? AppStatusColors.pending
          : config.$3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  request.title,
                  style: DriverTextStyles.semibold16.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _StatusChip(
                label: config.$1,
                asset: config.$2,
                foreground: config.$3,
                background: config.$4,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            request.description,
            style: DriverTextStyles.regular14.copyWith(
              color: DriverColors.neutral900,
              height: 19 / 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            request.response,
            style: DriverTextStyles.regular12.copyWith(
              color: DriverColors.neutral600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            [
              request.sent,
              if (request.followUps > 0)
                l10n.psFollowUpsCount(request.followUps),
            ].join(' · '),
            style: DriverTextStyles.regular12.copyWith(
              color: DriverColors.neutral500,
            ),
          ),
          if (request.id != null && request.status == _RequestStatus.waiting)
            if (request.canFollowUp) ...[
              const SizedBox(height: 10),
              ModuleButton(
                key: Key('request-follow-up-${request.id}'),
                label: l10n.psFollowUp,
                height: 44,
                variant: ModuleButtonVariant.outline,
                onPressed: onFollowUp,
              ),
            ] else ...[
              const SizedBox(height: 6),
              Text(
                l10n.psFollowUpTomorrow,
                style: DriverTextStyles.regular12.copyWith(
                  color: DriverColors.neutral600,
                ),
              ),
            ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.asset,
    required this.foreground,
    required this.background,
  });

  final String label;
  final String asset;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            asset,
            // The waiting clock is the main app's shared copy.
            package: asset == SharedIcons.waiting ? null : _assetPackage,
            width: 13,
            height: 13,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: DriverTextStyles.medium12.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}

class _Suggestion {
  const _Suggestion({
    required this.title,
    required this.description,
    required this.secondary,
    required this.saving,
  });

  final String title;
  final String description;
  final String secondary;
  final String saving;
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.suggestion, required this.l10n});

  final _Suggestion suggestion;
  final DriverLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: DriverColors.border),
        borderRadius: BorderRadius.circular(12),
        boxShadow: _shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            suggestion.title,
            style: DriverTextStyles.semibold16.copyWith(
              color: DriverColors.neutral950,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            suggestion.description,
            style: DriverTextStyles.regular12.copyWith(
              color: DriverColors.neutral900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            suggestion.secondary,
            style: DriverTextStyles.regular12.copyWith(
              color: DriverColors.neutral500,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 7,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: DriverColors.primary50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      SharedIcons.alert,
                      width: 13,
                      height: 13,
                      colorFilter: SharedIcons.tint(DriverColors.primary500),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        suggestion.saving,
                        style: DriverTextStyles.medium12.copyWith(
                          color: DriverColors.primary500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                l10n.attentionLast30Days,
                style: DriverTextStyles.regular12.copyWith(
                  color: DriverColors.neutral600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _WideButton(
                  label: l10n.attentionDismiss,
                  outlined: true,
                  onPressed: () {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _WideButton(
                  label: l10n.attentionApply,
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WideButton extends StatelessWidget {
  const _WideButton({
    required this.label,
    required this.onPressed,
    this.outlined = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    if (outlined) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(44),
          foregroundColor: DriverColors.primary500,
          side: const BorderSide(color: DriverColors.primary500),
          shape: shape,
        ),
        child: Text(label, style: DriverTextStyles.semibold16),
      );
    }
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(44),
        backgroundColor: DriverColors.primary500,
        foregroundColor: Colors.white,
        shape: shape,
      ),
      child: Text(label, style: DriverTextStyles.semibold16),
    );
  }
}
