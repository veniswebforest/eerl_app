import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_filter_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_page_header.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_navigation.dart';
import 'package:iec_executive/features/request/model/iec_request_outcome.dart';
import 'package:iec_executive/features/request/view/iec_request_screen.dart';
import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/inbox/widgets/iec_inbox_empty.dart';
import 'package:iec_executive/features/inbox/widgets/iec_inbox_request_card.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:iec_executive/core/iec_layout.dart';

/// IEC-M05 Inbox. Opens from Home › Open Inbox and the side drawer; back
/// returns there.
class IecInboxScreen extends StatefulWidget {
  const IecInboxScreen({
    super.key,
    required this.data,
    this.onDecide,
    this.onOpenLead,
  });

  final IecInboxData data;

  /// Saves a decision on a request (in the main app). With it the screen
  /// is on the phone's data: every tab lists what it counts.
  final Future<void> Function(
    IecInboxRequest request,
    IecRequestOutcome outcome,
    String? reply,
  )?
  onDecide;

  /// Opens the lead of a recommendation.
  final void Function(IecInboxLead lead)? onOpenLead;

  @override
  State<IecInboxScreen> createState() => _IecInboxScreenState();
}

class _IecInboxScreenState extends State<IecInboxScreen> {
  var _tab = 0;

  /// Decided requests leave "To approve" and count under "Done".
  late var _toApprove = [...widget.data.toApprove];
  late var _complaints = [...widget.data.complaintList];
  late var _doneList = [...widget.data.doneList];
  late var _done = widget.data.done;

  /// On the phone's data: the tabs list what they count.
  bool get _live => widget.onDecide != null;

  @override
  void didUpdateWidget(IecInboxScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A refresh brought the lists as the phone now holds them.
    if (oldWidget.data != widget.data) {
      _toApprove = [...widget.data.toApprove];
      _complaints = [...widget.data.complaintList];
      _doneList = [...widget.data.doneList];
      _done = widget.data.done;
    }
  }

  Future<void> _open(IecInboxRequest request) async {
    final decide = widget.onDecide;
    final outcome = await pushIecScreen<IecRequestOutcome>(
      context,
      (_) => IecRequestScreen(
        request: request,
        onDecide: decide == null
            ? null
            : (outcome, reply) => decide(request, outcome, reply),
      ),
    );
    if (outcome == null || !mounted) return;
    // It leaves its list and counts under Done.
    setState(() {
      final left = _toApprove.remove(request) || _complaints.remove(request);
      // Counted already when the phone's data was read again meanwhile.
      if (left) _done++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final data = widget.data;
    return Scaffold(
      key: const Key('iec-inbox-screen'),
      backgroundColor: AppColors.backgroundColor,
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.paddingOf(context).top + 18,
          20,
          0,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: IecLayout.pageMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DashboardPageHeader(
                  title: l10n.inbox,
                  subtitle: l10n.inboxSubtitle,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(height: 16),
                DashboardFilterChips(
                  chips: [
                    DashboardFilterChip(
                      key: const Key('iec-inbox-tab-to-approve'),
                      label: l10n.inboxTabToApprove,
                      count: _toApprove.length,
                    ),
                    DashboardFilterChip(
                      key: const Key('iec-inbox-tab-complaints'),
                      label: l10n.inboxTabComplaints,
                      count: _live ? _complaints.length : data.complaints,
                    ),
                    DashboardFilterChip(
                      key: const Key('iec-inbox-tab-escalations'),
                      label: l10n.inboxTabEscalations,
                      count: data.escalations,
                    ),
                    DashboardFilterChip(
                      key: const Key('iec-inbox-tab-recommendations'),
                      label: l10n.inboxTabRecommendations,
                      count: data.recommendations,
                    ),
                    DashboardFilterChip(
                      key: const Key('iec-inbox-tab-done'),
                      label: l10n.inboxTabDone,
                      count: _done,
                    ),
                  ],
                  selectedIndex: _tab,
                  onSelected: (i) => setState(() => _tab = i),
                ),
                const SizedBox(height: 16),
                Expanded(child: _body(context, l10n)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The cards of a tab on the phone's data, or its empty state.
  Widget _list<T>(
    List<T> items,
    Widget Function(T item) card,
    IecLocalizations l10n,
  ) {
    if (items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.only(top: 80),
        children: [
          Text(
            l10n.inboxTabEmptyTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.semiboldH6_20.copyWith(
              color: AppColors.neutral950,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.inboxTabEmptyMessage,
            textAlign: TextAlign.center,
            style: AppTextStyles.mediumSH8_14.copyWith(
              color: AppColors.neutral700,
            ),
          ),
        ],
      );
    }
    return ListView.separated(
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + 16,
      ),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, i) => card(items[i]),
    );
  }

  Widget _body(BuildContext context, IecLocalizations l10n) {
    if (_live) {
      // Complaints, Recommendations and Done list what they count; nothing
      // arrives for Escalations yet, which keeps its empty state.
      switch (_tab) {
        case 1:
          return _list(
            _complaints,
            (request) => IecInboxRequestCard(
              key: Key('iec-inbox-request-${request.id}'),
              request: request,
              onTap: () => _open(request),
            ),
            l10n,
          );
        case 2:
          return _list(
            const <IecInboxRequest>[],
            (_) => const SizedBox(),
            l10n,
          );
        case 3:
          return _list(
            widget.data.recommendationList,
            (lead) => _LeadCard(
              key: Key('iec-inbox-lead-${lead.id}'),
              lead: lead,
              onTap: () => widget.onOpenLead?.call(lead),
            ),
            l10n,
          );
        case 4:
          return _list(
            _doneList,
            (request) => IecInboxRequestCard(
              key: Key('iec-inbox-request-${request.id}'),
              request: request,
              onTap: () => _open(request),
            ),
            l10n,
          );
      }
    }
    if (_tab != 0) {
      // The other tabs have no frames yet: say so in the empty-state style
      // (icon, the tab's name, one line) instead of a bare line of text.
      final label = [
        l10n.inboxTabToApprove,
        l10n.inboxTabComplaints,
        l10n.inboxTabEscalations,
        l10n.inboxTabRecommendations,
        l10n.inboxTabDone,
      ][_tab];
      return Padding(
        padding: const EdgeInsets.only(bottom: 26),
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 335),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: AppColors.primary100,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.hourglass_empty_rounded,
                      size: 32,
                      color: AppColors.primary500,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.semiboldH6_20.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.comingSoon,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.mediumSH8_14.copyWith(
                      color: AppColors.neutral700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    if (_toApprove.isEmpty) return const IecInboxEmpty();
    return ListView.separated(
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + 16,
      ),
      itemCount: _toApprove.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, i) => IecInboxRequestCard(
        key: _toApprove[i].id == null
            ? null
            : Key('iec-inbox-request-${_toApprove[i].id}'),
        request: _toApprove[i],
        onTap: () => _open(_toApprove[i]),
      ),
    );
  }
}

/// A business a customer suggested: its name, who suggested it and who to
/// ask for there. The whole card opens the lead.
class _LeadCard extends StatelessWidget {
  const _LeadCard({super.key, required this.lead, required this.onTap});

  final IecInboxLead lead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final contact = [
      ?lead.contact,
      ?lead.phone,
    ].where((part) => part.trim().isNotEmpty).join(' · ');
    return DashboardCard(
      radius: 14,
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      // A new lead: blue, as in My visits.
      accent: AppColors.secondary500,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lead.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.semiboldH8_16.copyWith(
              color: AppColors.neutral950,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.recommendedByName(lead.recommendedBy),
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.primary600,
            ),
          ),
          if (contact.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              contact,
              style: AppTextStyles.mediumSH8_14.copyWith(
                color: AppColors.neutral700,
              ),
            ),
          ],
          if ((lead.address ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              lead.address!.trim(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.mediumSH9_12.copyWith(
                color: AppColors.neutral600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
