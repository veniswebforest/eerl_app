import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_success_popup.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/request/model/iec_request_review.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';

/// IEC-M05 "Request approved", over the request it belongs to.
Future<void> showIecApprovedPopup(
  BuildContext context,
  IecInboxRequest request,
) => showModulePopup<void>(
  context,
  builder: (_) => IecLocalizationScope(child: _ApprovedPopup(request: request)),
);

class _ApprovedPopup extends StatelessWidget {
  const _ApprovedPopup({required this.request});

  final IecInboxRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final extra = switch (request.review.change) {
      IecValueChange(:final supervisorName?, :final routeName?) =>
        l10n.approvedScheduleExtra(supervisorName, routeName),
      IecValueChange() => null,
      IecLocationChange() => l10n.approvedLocationExtra,
      IecComplaintChange() => null,
    };
    return DashboardSuccessPopup(
      key: const Key('iec-approved-popup'),
      tick: IecAssets.successTick,
      title: l10n.approvedTitle,
      message: [l10n.approvedMessage(request.sourceName), ?extra].join(' '),
      actions: [
        DashboardButton(
          key: const Key('iec-back-to-inbox'),
          label: l10n.backToInbox,
          radius: 12,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
