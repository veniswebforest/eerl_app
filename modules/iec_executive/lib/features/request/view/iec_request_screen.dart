import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_page_header.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_coming_soon.dart';
import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/inbox/widgets/iec_request_kind_title.dart';
import 'package:iec_executive/features/request/model/iec_request_outcome.dart';
import 'package:iec_executive/features/request/model/iec_request_review.dart';
import 'package:iec_executive/features/request/widgets/iec_approved_popup.dart';
import 'package:iec_executive/features/request/widgets/iec_decline_sheet.dart';
import 'package:iec_executive/features/request/widgets/iec_location_change_view.dart';
import 'package:iec_executive/features/request/widgets/iec_request_widgets.dart';
import 'package:iec_executive/features/request/widgets/iec_value_change_view.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:iec_executive/core/iec_layout.dart';

/// IEC-M05 Request: schedule change, location change or the person at the
/// pickup point. Opens from Inbox › To approve; back returns to the Inbox.
class IecRequestScreen extends StatelessWidget {
  const IecRequestScreen({super.key, required this.request});

  final IecInboxRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final review = request.review;
    final change = review.change;
    final padding = MediaQuery.paddingOf(context);
    // "View on map" will open the map app once data is live.
    void comingSoon() => showIecComingSoon(context);

    return Scaffold(
      key: const Key('iec-request-screen'),
      backgroundColor: AppColors.backgroundColor,
      // Decline and Approve stay in reach at the bottom.
      bottomNavigationBar: AppDetailActionBar(
        children: [
          DashboardButton(
            key: const Key('iec-request-decline'),
            label: l10n.decline,
            variant: DashboardButtonVariant.outlinedDanger,
            radius: 12,
            onPressed: () => _decline(context),
          ),
          DashboardButton(
            key: const Key('iec-request-approve'),
            label: l10n.approve,
            radius: 12,
            onPressed: () => _approve(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, padding.top + 18, 20, 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: IecLayout.pageMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DashboardPageHeader(
                  title: iecRequestKindTitle(l10n, request.kind),
                  subtitle: request.sourceName,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(height: 16),
                // 1. It waits for you: amber, as in the inbox; who asked and
                // when in the same card.
                AppDetailStatusBanner(
                  tone: AppDetailTone.pending,
                  title: l10n.waitingForYou,
                  subtitle: _sentAt(context, review.sentAt),
                  detailLabel: l10n.askedBy,
                  detail: review.askedBy,
                ),
                const SizedBox(height: 12),
                // 2. The change itself: now and asked for.
                DetailSection(
                  title: l10n.whatChanges,
                  child: switch (change) {
                    IecValueChange() => IecValueChangeView(change: change),
                    IecLocationChange() => IecLocationChangeView(
                      change: change,
                      onViewOnMap: comingSoon,
                    ),
                  },
                ),
                // 3. What approving sets off, or what to check first.
                ..._note(l10n, change),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Approve: the popup over the request, then back to the Inbox.
  Future<void> _approve(BuildContext context) async {
    await showIecApprovedPopup(context, request);
    if (context.mounted) {
      Navigator.of(context).pop(IecRequestOutcome.approved);
    }
  }

  /// Decline: a reply is required; then the Inbox with a toast.
  Future<void> _decline(BuildContext context) async {
    final reply = await showIecDeclineSheet(context, request.sourceName);
    if (reply == null || !context.mounted) return;
    final l10n = IecLocalizations.of(context);
    ModuleToast.show(
      context,
      kind: ModuleToastKind.success,
      title: l10n.declinedToastTitle,
      message: l10n.declinedToastMessage(request.sourceName),
    );
    Navigator.of(context).pop(IecRequestOutcome.declined);
  }

  List<Widget> _note(IecLocalizations l10n, IecRequestChange change) {
    final note = switch (change) {
      IecValueChange(:final supervisorName?, :final routeName?) =>
        IecRequestNote(
          text: l10n.scheduleApproveInfo(supervisorName, routeName),
          background: AppColors.secondary100,
          foreground: AppColors.infoNavy,
        ),
      IecValueChange() => null,
      IecLocationChange() => IecRequestNote(
        text: l10n.checkNewPin,
        background: AppColors.warnBackground,
        border: AppColors.warnBorder,
        foreground: AppColors.warnText,
      ),
    };
    return note == null ? const [] : [const SizedBox(height: 12), note];
  }

  /// "Wed 21 Oct 2026, 6:10 pm".
  String _sentAt(BuildContext context, DateTime at) {
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat('EEE d MMM yyyy', locale).format(at);
    final time = DateFormat('h:mm a', locale).format(at);
    return '$day, ${time.replaceAll('AM', 'am').replaceAll('PM', 'pm')}';
  }
}
