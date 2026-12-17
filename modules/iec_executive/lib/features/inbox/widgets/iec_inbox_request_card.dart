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
    return DashboardListCard(
      // Every inbox request waits for you: amber, as its chip.
      accent: AppStatusColors.pending,
      title: iecRequestKindTitle(l10n, request.kind),
      status: DashboardStatusChip(
        label: l10n.statusWaiting,
        background: AppStatusColors.pendingSoft,
        foreground: AppStatusColors.pendingText,
        icon: IecAssets.waiting,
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
