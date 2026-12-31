import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/issues/data/issue_live_data.dart';
import 'package:pickup_supervisor/core/widgets/module_button.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';
import 'package:pickup_supervisor/core/widgets/module_detail_page.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:pickup_supervisor/features/issues/model/issue_mock_data.dart';
import 'package:pickup_supervisor/features/issues/model/issue_models.dart';
import 'package:pickup_supervisor/features/issues/widgets/issue_widgets.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// PS-M03 Issue overview in its Open, Escalated or Resolved state.
///
/// Open: Escalate (confirmation popup) and Mark resolved (sheet).
/// Escalated: Mark resolved. Resolved: no actions. Each action shows a toast
/// once and reports the updated issue through [onChanged].
class PickupSupervisorIssueDetailScreen extends StatelessWidget {
  const PickupSupervisorIssueDetailScreen({
    super.key,
    required this.issue,
    this.onChanged,
  });

  final SupervisorIssue issue;
  final ValueChanged<SupervisorIssue>? onChanged;

  @override
  Widget build(BuildContext context) => DriverLocalizationScope(
    child: _IssueDetailView(issue: issue, onChanged: onChanged),
  );
}

class _IssueDetailView extends StatefulWidget {
  const _IssueDetailView({required this.issue, required this.onChanged});

  final SupervisorIssue issue;
  final ValueChanged<SupervisorIssue>? onChanged;

  @override
  State<_IssueDetailView> createState() => _IssueDetailViewState();
}

class _IssueDetailViewState extends State<_IssueDetailView> {
  late SupervisorIssue _issue = widget.issue;

  @override
  void didUpdateWidget(covariant _IssueDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.issue != widget.issue) _issue = widget.issue;
  }

  void _update(SupervisorIssue updated) {
    setState(() => _issue = updated);
    widget.onChanged?.call(updated);
  }

  /// Live: queue the decision (outbound doc, Pickup Supervisor writes ·
  /// Decide an issue). False when the phone's checks refused it.
  Future<bool> _decide({required bool resolve, String? note}) async {
    final session = OutboundLiveSession.of(context);
    if (session == null) return true;
    try {
      await session.change(
        () => session.writes.decideIssue(
          issueId: _issue.id,
          resolve: resolve,
          note: note,
        ),
      );
      return true;
    } on LocalWriteValidationException catch (error) {
      if (mounted) {
        ModuleToast.show(
          context,
          kind: ModuleToastKind.error,
          title: DriverLocalizations.of(context).toastIssueNotUpdated,
          message: error.message,
        );
      }
      return false;
    }
  }

  String get _actor =>
      OutboundLiveSession.of(context)?.actor.name ??
      IssueMockData.supervisorName;

  String get _now {
    final session = OutboundLiveSession.of(context);
    return session == null
        ? IssueMockData.actionTime
        : issueTime(session.clock.now);
  }

  Future<void> _resolve() async {
    final done = await showModuleSheet<String>(
      context,
      showHandle: false,
      builder: (_) => const DriverLocalizationScope(child: ResolveIssueSheet()),
    );
    if (done == null || !mounted) return;
    if (!await _decide(resolve: true, note: done) || !mounted) return;
    _update(
      _issue.copyWith(
        status: IssueStatus.resolved,
        actedBy: _actor,
        actedAt: _now,
        resolution: done,
      ),
    );
    final l10n = DriverLocalizations.of(context);
    ModuleToast.show(
      context,
      kind: ModuleToastKind.success,
      title: l10n.isResolvedToastTitle,
      message: l10n.isResolvedToastBody(_issue.driverName),
    );
  }

  /// The issue is about a pickup point, so its IEC is told too.
  bool get _iecTold => _issue.iecName.trim().isNotEmpty;

  Future<void> _escalate() async {
    final ok = await showModulePopup<bool>(
      context,
      builder: (_) =>
          DriverLocalizationScope(child: EscalateIssuePopup(iecTold: _iecTold)),
    );
    if (ok != true || !mounted) return;
    if (!await _decide(resolve: false) || !mounted) return;
    _update(
      _issue.copyWith(
        status: IssueStatus.escalated,
        actedBy: _actor,
        actedAt: _now,
      ),
    );
    final l10n = DriverLocalizations.of(context);
    ModuleToast.show(
      context,
      kind: ModuleToastKind.success,
      title: l10n.isEscalatedToastTitle,
      message: _iecTold
          ? l10n.isEscalatedToastBody
          : l10n.isEscalatedToastBodyOffice,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final issue = _issue;
    final by = l10n.isByValue(issue.actedBy, issue.actedAt);
    final (tone, statusKey, detailLabel, detail) = switch (issue.status) {
      // Open: red until someone acts on it.
      IssueStatus.open => (AppDetailTone.rejected, null, null, null),
      // No IEC on the pickup point: only the office is told.
      IssueStatus.escalated => (
        AppDetailTone.pending,
        const Key('issue-escalated-card'),
        moduleDetailLabel(l10n.isTold),
        issue.iecName.trim().isEmpty
            ? l10n.liveToldOffice
            : l10n.isToldValue(issue.iecName),
      ),
      IssueStatus.resolved => (
        AppDetailTone.done,
        const Key('issue-resolved-card'),
        moduleDetailLabel(l10n.isWhatWasDone),
        issue.resolution,
      ),
    };
    return ModuleDetailPage(
      key: const Key('supervisor-issue-detail-screen'),
      title: l10n.uxIssueDetailTitle,
      actions: switch (issue.status) {
        IssueStatus.open => [
          ModuleButton(
            key: const Key('issue-escalate'),
            label: l10n.isEscalate,
            variant: ModuleButtonVariant.outline,
            height: 52,
            onPressed: _escalate,
          ),
          ModuleButton(
            key: const Key('issue-mark-resolved'),
            label: l10n.isMarkResolved,
            height: 52,
            onPressed: _resolve,
          ),
        ],
        IssueStatus.escalated => [
          ModuleButton(
            key: const Key('issue-mark-resolved'),
            label: l10n.isMarkResolved,
            height: 52,
            onPressed: _resolve,
          ),
        ],
        IssueStatus.resolved => const [],
      },
      children: [
        AppDetailStatusBanner(
          key: statusKey,
          tone: tone,
          icon: issue.status == IssueStatus.open
              ? Icons.error_outline_rounded
              : null,
          title: l10n.issueStatus(issue.status),
          // Who escalated / resolved it, and when.
          subtitle:
              issue.status == IssueStatus.open || issue.actedBy.trim().isEmpty
              ? null
              : '${moduleDetailLabel(l10n.isBy)}: $by',
          detailLabel: detailLabel,
          detail: detail,
        ),
        AppDetailHero(
          icon: Icons.local_shipping_outlined,
          label: l10n.addRouteVehicleLabel,
          value: issue.vehicle,
          chips: [
            if (issue.raisedAt.trim().isNotEmpty)
              AppDetailChip(
                icon: Icons.schedule_rounded,
                label: l10n.isRaised(issue.raisedAt),
              ),
          ],
        ),
        DetailSection(
          child: DetailInfoGrid(
            entries: moduleDetailFacts([
              (l10n.attentionDriver, issue.driverName),
              (l10n.attentionContactNumber, issue.phone),
              (l10n.attentionRoute, issue.route),
              (l10n.psPickupPoint, issue.sourceName),
              (l10n.sdIecExecutive, issue.iecName),
            ]),
          ),
        ),
        DetailSection(
          title: '${l10n.attentionReasonFor}${l10n.attentionIssueWord}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ModuleDetailFact(
                label: moduleDetailLabel(l10n.isTypeLabel),
                value: l10n.issueTypes(issue.types),
              ),
              if (issue.driverNote.trim().isNotEmpty) ...[
                const SizedBox(height: 14),
                AppDetailNote(
                  label: moduleDetailLabel(l10n.isDriverNote),
                  text: issue.driverNote,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
