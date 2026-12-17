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
  const IecInboxScreen({super.key, required this.data});

  final IecInboxData data;

  @override
  State<IecInboxScreen> createState() => _IecInboxScreenState();
}

class _IecInboxScreenState extends State<IecInboxScreen> {
  var _tab = 0;

  /// Decided requests leave "To approve" and count under "Done".
  late final _toApprove = [...widget.data.toApprove];
  late var _done = widget.data.done;

  Future<void> _open(IecInboxRequest request) async {
    final outcome = await pushIecScreen<IecRequestOutcome>(
      context,
      (_) => IecRequestScreen(request: request),
    );
    if (outcome == null || !mounted) return;
    setState(() {
      _toApprove.remove(request);
      _done++;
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
                      count: data.complaints,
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

  Widget _body(BuildContext context, IecLocalizations l10n) {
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
        request: _toApprove[i],
        onTap: () => _open(_toApprove[i]),
      ),
    );
  }
}
