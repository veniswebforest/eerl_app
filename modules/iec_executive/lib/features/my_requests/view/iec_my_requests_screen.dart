import 'package:eerl_app/shared/widgets/app_pull_to_refresh.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_filter_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_page_header.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/features/my_requests/model/iec_my_request.dart';
import 'package:iec_executive/features/my_requests/widgets/iec_my_request_card.dart';
import 'package:iec_executive/features/my_requests/widgets/iec_my_requests_empty.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:iec_executive/core/iec_layout.dart';

/// IEC-M01 My Requests. Opens from Home › My requests, the side drawer and
/// "Request sent"; back returns there.
class IecMyRequestsScreen extends StatefulWidget {
  const IecMyRequestsScreen({
    super.key,
    required this.data,
    this.onFollowUp,
    this.onEscalate,
    this.onRefresh,
  });

  final IecMyRequestsData data;

  /// Save a follow-up and an escalation (the phone's database and outbox,
  /// in the main app). When one throws, its message is shown and the card
  /// stays as it was. Left out on sample data.
  final Future<void> Function(IecMyRequest request)? onFollowUp;
  final Future<void> Function(IecMyRequest request)? onEscalate;

  /// Pull to refresh: syncs and answers the list as the phone now holds it.
  final Future<IecMyRequestsData> Function()? onRefresh;

  @override
  State<IecMyRequestsScreen> createState() => _IecMyRequestsScreenState();
}

class _IecMyRequestsScreenState extends State<IecMyRequestsScreen> {
  late var _requests = [...widget.data.requests];
  var _saving = false;

  /// Null shows all.
  IecRequestStatus? _filter;

  int _count(IecRequestStatus? status) => status == null
      ? _requests.length
      : _requests.where((r) => r.status == status).length;

  void _toast(String title, String message) => ModuleToast.show(
    context,
    kind: ModuleToastKind.success,
    title: title,
    message: message,
  );

  Future<void> _refresh() async {
    final data = await widget.onRefresh!();
    if (mounted) setState(() => _requests = [...data.requests]);
  }

  /// Runs a save. False (with the reason shown) when it was refused:
  /// nothing on the card changes then.
  Future<bool> _saved(Future<void> Function()? save) async {
    if (save == null) return true;
    if (_saving) return false;
    _saving = true;
    try {
      await save();
      return true;
    } catch (error) {
      if (mounted) {
        final l10n = IecLocalizations.of(context);
        ModuleToast.show(
          context,
          kind: ModuleToastKind.error,
          title: l10n.requestNotSent,
          message: error is LocalWriteValidationException
              ? error.message
              : l10n.requestNotSentMessage,
        );
      }
      return false;
    } finally {
      _saving = false;
    }
  }

  // On sample data the change lasts while the screen is open; in the app
  // it is saved first.
  Future<void> _followUp(int index) async {
    final request = _requests[index];
    final save = widget.onFollowUp;
    if (!await _saved(save == null ? null : () => save(request))) return;
    if (!mounted) return;
    setState(() => _requests[index] = request.followedUp());
    final l10n = IecLocalizations.of(context);
    _toast(
      l10n.followUpSentTitle,
      l10n.followUpSentMessage(request.receiverName),
    );
  }

  Future<void> _escalate(int index) async {
    final head = widget.data.collectionHeadName;
    final request = _requests[index];
    final save = widget.onEscalate;
    if (!await _saved(save == null ? null : () => save(request))) return;
    if (!mounted) return;
    setState(() => _requests[index] = request.escalatedTo(head));
    final l10n = IecLocalizations.of(context);
    _toast(l10n.escalatedTitle, l10n.escalatedMessage(head));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final padding = MediaQuery.paddingOf(context);
    const filters = [null, ...IecRequestStatus.values];
    final labels = [
      l10n.filterAll,
      l10n.statusWaiting,
      l10n.statusApproved,
      l10n.statusDeclined,
    ];
    final shown = [
      for (var i = 0; i < _requests.length; i++)
        if (_filter == null || _requests[i].status == _filter) i,
    ];

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardPageHeader(
          title: l10n.myRequests,
          subtitle: l10n.myRequestsSubtitle,
          onBack: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(height: 16),
        DashboardFilterChips(
          selectedIndex: filters.indexOf(_filter),
          onSelected: (i) => setState(() => _filter = filters[i]),
          chips: [
            for (var i = 0; i < filters.length; i++)
              DashboardFilterChip(
                key: Key('iec-request-filter-${filters[i]?.name ?? 'all'}'),
                label: labels[i],
                count: _count(filters[i]),
              ),
          ],
        ),
      ],
    );

    return AppPullToRefresh(
      onRefresh: widget.onRefresh == null ? null : _refresh,
      child: Scaffold(
        key: const Key('iec-my-requests-screen'),
        backgroundColor: AppColors.backgroundColor,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: IecLayout.pageMaxWidth),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(20, padding.top + 18, 20, 16),
                  sliver: SliverToBoxAdapter(child: header),
                ),
                if (_requests.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: IecMyRequestsEmpty(
                      collectionHeadName: widget.data.collectionHeadName,
                    ),
                  )
                else if (shown.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        l10n.noRequestsInFilter,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.mediumSH8_14.copyWith(
                          color: AppColors.neutral700,
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      0,
                      20,
                      padding.bottom + 20,
                    ),
                    sliver: SliverList.separated(
                      itemCount: shown.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 16),
                      itemBuilder: (context, i) => IecMyRequestCard(
                        request: _requests[shown[i]],
                        today: widget.data.today,
                        onFollowUp: () => _followUp(shown[i]),
                        onEscalate: () => _escalate(shown[i]),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
