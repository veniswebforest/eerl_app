import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:eerl_app/shared/widgets/app_confirmation_dialog.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'reject_collection_screen.dart';
import '../model/verification_entry.dart';
import '../widgets/verification_entry_card.dart';
import '../widgets/verification_filter_chips.dart';
import '../widgets/verification_segmented_control.dart';
import 'package:eerl_app/core/theme/app_layout.dart';
import 'package:eerl_app/shared/widgets/app_load_error_view.dart';
import 'package:eerl_app/shared/widgets/app_screen_header.dart';

class SupervisorVerificationScreen extends StatefulWidget {
  const SupervisorVerificationScreen({
    super.key,
    this.initialStatus = VerificationListStatus.pending,
    this.loadCollections,
    this.approveCollections,
    this.rejectCollections,
    this.askRejection,
  });
  final VerificationListStatus initialStatus;
  final Future<List<CollectionModel>> Function()? loadCollections;

  // Injectable for tests; the defaults write to the phone and open the
  // reject form.
  final Future<int> Function(List<String> ids)? approveCollections;
  final Future<int> Function(
    List<String> ids,
    String reason, {
    String? remarks,
  })?
  rejectCollections;
  final Future<CollectionRejectionDecision?> Function(
    BuildContext context,
    String label,
  )?
  askRejection;
  @override
  State<SupervisorVerificationScreen> createState() =>
      _SupervisorVerificationScreenState();
}

class _SupervisorVerificationScreenState
    extends State<SupervisorVerificationScreen> {
  late VerificationListStatus _status = widget.initialStatus;
  int _selectedFilter = 0;
  // Every waiting slip, whatever its day (the docs' pending list has no
  // date limit): opening on Today hid yesterday evening's slips, and one
  // older than 7 days could not be reached at all.
  _VerificationDateFilter _dateFilter = _VerificationDateFilter.all;
  String _query = '';
  late final LocalQueryController<List<CollectionModel>> _controller;
  int _bootstrapRevision = -1;

  // Select (SUP-M02, the docs of 18 Dec 2026): tick several waiting
  // collections and decide them together. Each had to be opened, approved
  // and closed.
  bool _selecting = false;
  final Set<String> _selected = {};
  bool _deciding = false;

  /// How many Select all left out for their "Weight gap" / "Photo away" mark.
  int _leftOut = 0;

  void _stopSelecting() {
    _selecting = false;
    _selected.clear();
    _leftOut = 0;
  }

  void _toggle(String id) => setState(() {
    if (!_selected.remove(id)) _selected.add(id);
    _leftOut = 0;
  });

  /// Every waiting collection shown, except one with a mark: that one is
  /// opened and looked at, and may then be ticked by hand.
  void _selectAll(List<CollectionModel> shown) => setState(() {
    final clean = shown.where((entry) => !entry.needsALook);
    _selected
      ..clear()
      ..addAll(clean.map((entry) => entry.id));
    _leftOut = shown.length - _selected.length;
  });

  Future<void> _approveSelected(List<CollectionModel> ticked) async {
    if (_deciding || ticked.isEmpty) return;
    final l10n = context.l10n;
    final confirmed = await AppConfirmationDialog.show(
      context: context,
      title: l10n.verificationApproveManyTitle(ticked.length),
      message: l10n.verificationApproveManyMessage,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.verificationApproveCount(ticked.length),
      confirmColor: AppColors.primary500,
    );
    if (!confirmed || !mounted) return;
    await _decide(
      () =>
          (widget.approveCollections ??
          EerlLocalRepository.instance.approveCollections)(
            ticked.map((entry) => entry.id).toList(growable: false),
          ),
      approved: true,
    );
  }

  Future<void> _rejectSelected(List<CollectionModel> ticked) async {
    if (_deciding || ticked.isEmpty) return;
    final label = ticked.length == 1
        ? ticked.single.slipNumber ?? ticked.single.id
        : context.l10n.verificationSelectedCount(ticked.length);
    final decision = widget.askRejection != null
        ? await widget.askRejection!(context, label)
        : await context.push<CollectionRejectionDecision>(
            AppRoutes.rejectCollection,
            extra: label,
          );
    if (decision == null || !mounted) return;
    await _decide(
      () =>
          (widget.rejectCollections ??
          EerlLocalRepository.instance.rejectCollections)(
            ticked.map((entry) => entry.id).toList(growable: false),
            decision.reason,
            remarks: decision.remarks,
          ),
      approved: false,
    );
  }

  Future<void> _decide(
    Future<int> Function() save, {
    required bool approved,
  }) async {
    setState(() => _deciding = true);
    try {
      final count = await save();
      if (!mounted) return;
      final l10n = context.l10n;
      AppTopNotification.show(
        context,
        key: Key(
          approved
              ? 'collections-approved-notification'
              : 'collections-rejected-notification',
        ),
        title: approved
            ? l10n.toastCollectionsApproved
            : l10n.toastCollectionsRejected,
        subtitle: approved
            ? l10n.toastCollectionsApprovedMessage(count)
            : l10n.toastCollectionsRejectedMessage(count),
        tone: approved
            ? AppTopNotificationTone.success
            : AppTopNotificationTone.error,
      );
      setState(_stopSelecting);
      if (widget.loadCollections == null) {
        unawaited(BootstrapSyncService.instance.triggerAfterLocalMutation());
      }
      await _controller.load();
    } on Object catch (error) {
      if (!mounted) return;
      AppSnackbar.error(
        context,
        title: context.l10n.toastReviewNotSaved,
        message: AppTopNotification.readableError('$error'),
      );
    } finally {
      if (mounted) setState(() => _deciding = false);
    }
  }

  String? get _channel => switch (_selectedFilter) {
    1 => 'D2D',
    2 => 'MRF',
    3 => 'RAMP',
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _controller = LocalQueryController(
      () =>
          widget.loadCollections?.call() ??
          EerlLocalRepository.instance.getVerificationCollections(
            pending: _status == VerificationListStatus.pending,
            channel: _channel,
            search: _query,
          ),
      // The list belongs to the chosen centre: read again when it changes
      // (it kept the other centre's slips until pulled down).
      reloadOn: EerlLocalRepository.instance.activeCenterNotifier,
    )..load();
  }

  /// Pull down: send what waits and download, then read again. It only
  /// re-read the phone before, so nothing new could arrive.
  Future<void> _refresh() async {
    if (widget.loadCollections == null) {
      try {
        await BootstrapSyncService.instance.triggerBootstrap(
          trigger: BootstrapTrigger.pullToRefresh,
        );
      } catch (_) {
        // Offline or refused: the list still re-reads the phone below.
      }
    }
    if (mounted) await _controller.load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final revision = BootstrapSyncService.instance.revision;
    if (_bootstrapRevision >= 0 && revision != _bootstrapRevision) {
      _controller.load();
    }
    _bootstrapRevision = revision;
  }

  @override
  void didUpdateWidget(covariant SupervisorVerificationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialStatus != widget.initialStatus) {
      _status = widget.initialStatus;
      _selectedFilter = 0;
      _controller.load();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    key: ValueKey('verification-status-${_status.name}'),
    color: AppColors.backgroundColor,
    child: SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          // The side margins are inside the list, so the page itself is as
          // wide as on the other tabs.
          constraints: const BoxConstraints(
            maxWidth:
                AppLayout.pageMaxWidth +
                2 * AppScreenHeaderMetrics.horizontalInset,
          ),
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final entries = (_controller.data ?? const <CollectionModel>[])
                  .where(_matchesDate)
                  .toList(growable: false);
              final pending = _status == VerificationListStatus.pending;
              final selecting = _selecting && pending && entries.isNotEmpty;
              // Only what is on screen is decided.
              final ticked = entries
                  .where((entry) => _selected.contains(entry.id))
                  .toList(growable: false);
              final list = RefreshIndicator(
                key: const Key('verification-pull-to-refresh'),
                color: AppColors.primary500,
                onRefresh: _refresh,
                child: CustomScrollView(
                  key: const PageStorageKey('supervisor-verification-scroll'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppScreenHeaderMetrics.horizontalInset,
                        AppScreenHeaderMetrics.tabTopInset,
                        AppScreenHeaderMetrics.horizontalInset,
                        0,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _VerificationHeader(
                              title: context.l10n.verificationCollectionHistory,
                              subtitle: context.l10n.verificationSubtitle,
                              onFilter: _showDateFilter,
                              selecting: selecting,
                              // Only where there is something to tick.
                              onSelect: pending && entries.isNotEmpty
                                  ? () => setState(() {
                                      if (selecting) {
                                        _stopSelecting();
                                      } else {
                                        _selecting = true;
                                      }
                                    })
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            _VerificationSearchField(
                              hint: context.l10n.verificationSearchHint,
                              onChanged: (value) {
                                _query = value;
                                _controller.load();
                              },
                            ),
                            const SizedBox(height: 12),
                            VerificationSegmentedControl(
                              value: _status,
                              pendingLabel: context.l10n.verificationPending,
                              processedLabel:
                                  context.l10n.verificationProcessed,
                              onChanged: (value) {
                                setState(() {
                                  _status = value;
                                  _selectedFilter = 0;
                                  _stopSelecting();
                                });
                                _controller.load();
                              },
                            ),
                            const SizedBox(height: 12),
                            VerificationFilterChips(
                              labels: [
                                context.l10n.verificationFilterAll,
                                context.l10n.verificationFilterD2d,
                                context.l10n.verificationFilterMrf,
                                context.l10n.verificationFilterRamp,
                              ],
                              selectedIndex: _selectedFilter,
                              onSelected: (index) {
                                setState(() => _selectedFilter = index);
                                _controller.load();
                              },
                            ),
                            if (selecting) ...[
                              const SizedBox(height: 12),
                              _SelectionBar(
                                count: ticked.length,
                                allTicked:
                                    ticked.isNotEmpty &&
                                    ticked.length ==
                                        entries
                                            .where((e) => !e.needsALook)
                                            .length,
                                leftOut: _leftOut,
                                onSelectAll: () => _selectAll(entries),
                                onCancel: () => setState(_stopSelecting),
                              ),
                              const SizedBox(height: 12),
                            ] else
                              const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    if (_controller.isLoading && !_controller.hasData)
                      const SliverFillRemaining(
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_controller.error != null)
                      SliverFillRemaining(
                        child: AppLoadErrorView(onRetry: _controller.load),
                      )
                    else if (entries.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _VerificationEmptyState(
                          label: context.l10n.verificationEmpty,
                        ),
                      )
                    else
                      SliverPadding(
                        // Room for the bottom bar, and for the two buttons
                        // over it while ticking.
                        padding: EdgeInsets.fromLTRB(
                          20,
                          0,
                          20,
                          selecting ? 204 : 112,
                        ),
                        sliver: SliverList.separated(
                          itemCount: entries.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) =>
                              VerificationEntryCard(
                                key: ValueKey(entries[index].id),
                                entry: entries[index],
                                selecting: selecting,
                                selected:
                                    selecting &&
                                    _selected.contains(entries[index].id),
                                // A long press starts ticking with this one.
                                onLongPress: pending && !selecting
                                    ? () => setState(() {
                                        _selecting = true;
                                        _selected.add(entries[index].id);
                                      })
                                    : null,
                                onTap: selecting
                                    ? () => _toggle(entries[index].id)
                                    : () async {
                                        await context.push<void>(
                                          AppRoutes.verificationDetail,
                                          extra: entries[index].id,
                                        );
                                        if (mounted) _controller.load();
                                      },
                              ),
                        ),
                      ),
                  ],
                ),
              );
              if (!selecting) return list;
              return Stack(
                children: [
                  list,
                  Positioned(
                    left: AppScreenHeaderMetrics.horizontalInset,
                    right: AppScreenHeaderMetrics.horizontalInset,
                    // Above the bottom bar of the tabs.
                    bottom: MediaQuery.paddingOf(context).bottom + 12,
                    child: _SelectionActions(
                      count: ticked.length,
                      busy: _deciding,
                      onReject: () => _rejectSelected(ticked),
                      onApprove: () => _approveSelected(ticked),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );

  bool _matchesDate(CollectionModel item) {
    final value = DateTime.tryParse(
      item.collectedAt ?? item.updatedAt,
    )?.toLocal();
    if (value == null) return true;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(value.year, value.month, value.day);
    return switch (_dateFilter) {
      _VerificationDateFilter.all => true,
      _VerificationDateFilter.today => day == today,
      _VerificationDateFilter.yesterday =>
        day == today.subtract(const Duration(days: 1)),
      _VerificationDateFilter.lastSevenDays =>
        !day.isBefore(today.subtract(const Duration(days: 6))) &&
            !day.isAfter(today),
    };
  }

  Future<void> _showDateFilter() async {
    final selected = await showModalBottomSheet<_VerificationDateFilter>(
      context: context,
      backgroundColor: Colors.transparent,
      // The sheet draws its own rounded panel with a close button; the
      // theme's drag handle would float above it on the dark barrier.
      showDragHandle: false,
      barrierColor: Colors.black.withValues(alpha: 0.56),
      builder: (context) => _VerificationDateFilterSheet(selected: _dateFilter),
    );
    if (selected != null && mounted) {
      setState(() => _dateFilter = selected);
    }
  }
}

/// While ticking: Select all, how many are ticked, and Cancel, in one light
/// green bar, with one line under it that says what to do next.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.count,
    required this.allTicked,
    required this.leftOut,
    required this.onSelectAll,
    required this.onCancel,
  });

  final int count;
  final bool allTicked;
  final int leftOut;
  final VoidCallback onSelectAll;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // On a narrow phone, or in a language with longer words, the count
          // and Cancel go under Select all.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                InkWell(
                  key: const Key('verification-select-all'),
                  onTap: onSelectAll,
                  borderRadius: BorderRadius.circular(8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _TickBox(on: allTicked),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              l10n.verificationSelectAll,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.semiboldH9_14.copyWith(
                                color: AppColors.primary800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          l10n.verificationSelectedCount(count),
                          key: const Key('verification-selected-count'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.semiboldH9_14.copyWith(
                            color: AppColors.neutral950,
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      key: const Key('verification-select-cancel'),
                      onPressed: onCancel,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.neutral600,
                        textStyle: AppTextStyles.semiboldH9_14,
                        minimumSize: const Size(44, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: Text(l10n.cancel),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: leftOut > 0
                ? Text(
                    l10n.verificationSelectAllLeftOut(leftOut),
                    key: const Key('verification-select-left-out'),
                    style: AppTextStyles.mediumSH9_12.copyWith(
                      color: AppStatusColors.pendingText,
                    ),
                  )
                : Text(
                    l10n.verificationSelectHint,
                    style: AppTextStyles.mediumSH9_12.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// The round tick of a selectable row: green with a tick when on.
class _TickBox extends StatelessWidget {
  const _TickBox({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) => Container(
    width: 22,
    height: 22,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: on ? AppColors.primary500 : AppColors.neutral50,
      border: Border.all(
        color: on ? AppColors.primary500 : AppColors.cool400,
        width: 1.5,
      ),
    ),
    child: on
        ? const Icon(Icons.check_rounded, size: 15, color: AppColors.neutral50)
        : null,
  );
}

/// Reject and Approve for the ticked collections, with their number.
class _SelectionActions extends StatelessWidget {
  const _SelectionActions({
    required this.count,
    required this.busy,
    required this.onReject,
    required this.onApprove,
  });

  final int count;
  final bool busy;
  final VoidCallback onReject;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enabled = count > 0 && !busy;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    return Container(
      key: const Key('verification-selection-actions'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cool200),
        boxShadow: [HomeStyles.cardShadow],
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 52,
              child: OutlinedButton(
                key: const Key('verification-reject-selected'),
                onPressed: enabled ? onReject : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.red600,
                  side: BorderSide(
                    color: enabled ? AppColors.red600 : AppColors.cool300,
                  ),
                  textStyle: AppTextStyles.boldH8_14,
                  shape: shape,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(l10n.verificationRejectCount(count)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 52,
              child: ElevatedButton(
                key: const Key('verification-approve-selected'),
                onPressed: enabled ? onApprove : null,
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: AppColors.primary500,
                  foregroundColor: AppColors.neutral50,
                  textStyle: AppTextStyles.boldH8_14,
                  shape: shape,
                ),
                child: busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.neutral50,
                        ),
                      )
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l10n.verificationApproveCount(count)),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationEmptyState extends StatelessWidget {
  const _VerificationEmptyState({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      key: const Key('verification-empty-state'),
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          'assets/images/verification/empty_history.svg',
          key: const Key('verification-empty-illustration'),
        ),
        const SizedBox(height: 16),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.semiboldH8_16.copyWith(
            color: AppColors.neutral400,
          ),
        ),
      ],
    ),
  );
}

class _VerificationHeader extends StatelessWidget {
  const _VerificationHeader({
    required this.title,
    required this.subtitle,
    required this.onFilter,
    required this.selecting,
    this.onSelect,
  });
  final String title;
  final String subtitle;
  final VoidCallback onFilter;

  /// Ticking is on: the Select button is green, and a tap ends it.
  final bool selecting;

  /// Null where nothing can be ticked (the processed tab, an empty list).
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    final onSelect = this.onSelect;
    return AppScreenHeader(
      title: title,
      subtitle: subtitle,
      actions: [
        IconButton(
          key: const Key('verification-date-filter'),
          onPressed: onFilter,
          icon: SvgPicture.asset(
            'assets/icons/records/filter.svg',
            width: 28,
            height: 28,
          ),
        ),
        // Select, where the bell was. Its place is kept when there is
        // nothing to tick, so the filter beside it does not move.
        SizedBox.square(
          dimension: AppScreenHeaderMetrics.actionSize,
          child: onSelect == null
              ? null
              : Tooltip(
                  message: context.l10n.verificationSelect,
                  child: Material(
                    color: selecting ? AppColors.primary500 : AppColors.cool200,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: const Key('verification-select'),
                      onTap: onSelect,
                      child: Icon(
                        selecting
                            ? Icons.close_rounded
                            : Icons.checklist_rounded,
                        size: 24,
                        color: selecting
                            ? AppColors.neutral50
                            : AppColors.primary950,
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

enum _VerificationDateFilter { all, today, yesterday, lastSevenDays }

class _VerificationDateFilterSheet extends StatelessWidget {
  const _VerificationDateFilterSheet({required this.selected});

  final _VerificationDateFilter selected;

  @override
  Widget build(BuildContext context) {
    final labels = <_VerificationDateFilter, String>{
      _VerificationDateFilter.all: context.l10n.verificationFilterAll,
      _VerificationDateFilter.today: context.l10n.recordsFilterToday,
      _VerificationDateFilter.yesterday: context.l10n.recordsFilterYesterday,
      _VerificationDateFilter.lastSevenDays:
          context.l10n.recordsFilterLastSevenDays,
    };
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
        decoration: const BoxDecoration(
          color: AppColors.neutral50,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.recordsFilterByDate,
                    style: AppTextStyles.semiboldH6_20.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('verification-filter-close'),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 32,
                    height: 32,
                  ),
                  icon: const Icon(Icons.close, size: 28),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final value in _VerificationDateFilter.values)
              InkWell(
                key: Key('verification-date-${value.name}'),
                onTap: () => Navigator.pop(context, value),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: value == selected
                        ? AppColors.primary50
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      _VerificationRadio(selected: value == selected),
                      const SizedBox(width: 12),
                      Text(labels[value]!, style: AppTextStyles.regularB7_14),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _VerificationRadio extends StatelessWidget {
  const _VerificationRadio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 18,
    height: 18,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: selected ? AppColors.primary500 : AppColors.cool500,
        width: selected ? 5 : 1.5,
      ),
    ),
  );
}

class _VerificationSearchField extends StatelessWidget {
  const _VerificationSearchField({required this.hint, required this.onChanged});
  final String hint;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 55,
    child: TextField(
      textInputAction: TextInputAction.search,
      key: const Key('verification-search-field'),
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Padding(
          padding: const EdgeInsets.all(16),
          child: SvgPicture.asset('assets/icons/wallet/search.svg'),
        ),
        filled: true,
        fillColor: AppColors.neutral50,
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.cool400),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.primary500),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );
}
