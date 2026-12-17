import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/approval/model/iec_approval_request.dart';
import 'package:iec_executive/features/my_requests/model/iec_my_request.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

/// Follow-ups needed before a request can go to the Collection Head.
const iecFollowUpsBeforeEscalation = 3;

/// One request: what was asked, where it stands, and for a waiting one the
/// follow-up buttons.
class IecMyRequestCard extends StatelessWidget {
  const IecMyRequestCard({
    super.key,
    required this.request,
    required this.today,
    required this.onFollowUp,
    required this.onEscalate,
  });

  final IecMyRequest request;
  final DateTime today;
  final VoidCallback onFollowUp;
  final VoidCallback onEscalate;

  static const _line = 1.366;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final waiting = request.status == IecRequestStatus.waiting;
    final reply = request.reply;
    final small = AppTextStyles.mediumSH9_12.copyWith(
      color: AppColors.neutral600,
    );
    final state = waiting
        ? (request.sentTo == IecSendTo.supervisor
              ? l10n.withSupervisor(request.receiverName, request.followUps)
              : l10n.withHead(request.receiverName, request.followUps))
        : reply == null
        ? null
        : l10n.requestReply(request.receiverName, reply);

    return DashboardCard(
      radius: 12,
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      // Waiting amber, approved green, declined red: as its chip.
      accent: switch (request.status) {
        IecRequestStatus.waiting => AppStatusColors.pending,
        IecRequestStatus.approved => AppColors.primary500,
        IecRequestStatus.declined => AppColors.rejectedDeep,
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_kind(l10n)} · ${request.pointName}',
                  style: AppTextStyles.semiboldH9_14.copyWith(
                    fontSize: 15,
                    height: _line,
                    color: AppColors.neutral950,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _status(l10n),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            request.summary,
            style: AppTextStyles.mediumSH9_12.copyWith(
              fontSize: 13,
              height: _line,
              color: AppColors.neutral900,
            ),
          ),
          if (state != null) ...[
            const SizedBox(height: 8),
            Text(state, style: small),
          ],
          const SizedBox(height: 8),
          Text(
            DateUtils.isSameDay(request.sentOn, today)
                ? l10n.sentToday
                : l10n.sentOn(
                    DateFormat('d MMM', locale).format(request.sentOn),
                  ),
            style: small.copyWith(color: AppColors.captionGrey),
          ),
          if (waiting) ...[const SizedBox(height: 8), _actions(l10n)],
        ],
      ),
    );
  }

  Widget _actions(IecLocalizations l10n) {
    // The Collection Head has nobody above to escalate to.
    final canGoUp = request.sentTo == IecSendTo.supervisor;
    final ready = request.followUps >= iecFollowUpsBeforeEscalation;
    return Row(
      children: [
        Expanded(
          child: DashboardButton(
            key: const Key('iec-follow-up'),
            label: l10n.followUp,
            variant: DashboardButtonVariant.outlined,
            height: 44,
            radius: 10,
            onPressed: request.followedUpToday ? null : onFollowUp,
          ),
        ),
        if (canGoUp) ...[
          const SizedBox(width: 12),
          Expanded(
            child: DashboardButton(
              key: const Key('iec-escalate'),
              label: ready
                  ? l10n.escalate
                  : l10n.escalateAfter(iecFollowUpsBeforeEscalation),
              variant: ready
                  ? DashboardButtonVariant.filled
                  : DashboardButtonVariant.muted,
              height: 44,
              radius: 10,
              onPressed: ready ? onEscalate : null,
            ),
          ),
        ],
      ],
    );
  }

  Widget _status(IecLocalizations l10n) => switch (request.status) {
    IecRequestStatus.waiting => DashboardStatusChip(
      label: l10n.statusWaiting,
      icon: IecAssets.waitingTag,
      background: AppStatusColors.pendingSoft,
      foreground: AppStatusColors.pendingText,
    ),
    IecRequestStatus.approved => DashboardStatusChip(
      label: l10n.statusApproved,
      icon: IecAssets.activeStatus,
      background: AppColors.primary50,
      foreground: AppColors.primary500,
    ),
    IecRequestStatus.declined => DashboardStatusChip(
      label: l10n.statusDeclined,
      icon: IecAssets.declinedStatus,
      background: AppColors.red100,
      foreground: AppColors.red600,
    ),
  };

  String _kind(IecLocalizations l10n) => switch (request.kind) {
    IecApprovalKind.startPickups => l10n.kindStartPickups,
    IecApprovalKind.scheduleChange => l10n.requestScheduleChange,
    IecApprovalKind.pausePickups => l10n.kindPausePickups,
    IecApprovalKind.routeOrVehicle => l10n.kindRouteOrVehicle,
    IecApprovalKind.other => l10n.kindOther,
  };
}
