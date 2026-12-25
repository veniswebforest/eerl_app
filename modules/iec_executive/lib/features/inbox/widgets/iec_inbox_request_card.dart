import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_list_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/inbox/widgets/iec_request_kind_title.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

/// A request waiting for approval, in the Inbox list.
class IecInboxRequestCard extends StatelessWidget {
  const IecInboxRequestCard({
    super.key,
    required this.request,
    required this.onTap,
  });

  final IecInboxRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    // Waiting amber, approved green, declined red, answered blue: the
    // same colours as My requests.
    final (label, accent, background, foreground) = switch (request.status) {
      IecInboxStatus.waiting => (
        l10n.statusWaiting,
        AppStatusColors.pending,
        AppStatusColors.pendingSoft,
        AppStatusColors.pendingText,
      ),
      IecInboxStatus.approved => (
        l10n.statusApproved,
        AppColors.primary500,
        AppColors.primary50,
        AppColors.primary600,
      ),
      IecInboxStatus.declined => (
        l10n.statusDeclined,
        AppColors.red600,
        AppColors.red50,
        AppColors.red600,
      ),
      IecInboxStatus.answered => (
        l10n.statusAnswered,
        AppColors.secondary500,
        AppColors.secondary100,
        AppColors.secondary500,
      ),
    };
    return DashboardListCard(
      accent: accent,
      title: iecRequestKindTitle(l10n, request.kind),
      status: DashboardStatusChip(
        label: label,
        background: background,
        foreground: foreground,
        icon: IecAssets.waiting,
        iconColor: foreground,
      ),
      chevron: IecAssets.listChevron,
      name: request.sourceName,
      detail: request.detail,
      footer: l10n.requestSentOn(
        DateFormat('d MMM', locale).format(request.sentOn),
      ),
      onTap: onTap,
    );
  }
}
