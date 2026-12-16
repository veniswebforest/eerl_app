import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_page_header.dart';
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
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          padding.top + 18,
          20,
          padding.bottom + 20,
        ),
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
                DashboardCard(
                  radius: 12,
                  padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                  // The request waits for you: amber, as in the inbox.
                  accent: AppColors.pendingDeep,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      IecRequestField(
                        label: l10n.askedBy,
                        value: review.askedBy,
                      ),
                      const SizedBox(height: 10),
                      IecRequestField(
                        label: l10n.sentLabel,
                        value: _sentAt(context, review.sentAt),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                DashboardCard(
                  radius: 12,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.whatChanges,
                        style: AppTextStyles.semiboldH8_16.copyWith(
                          color: AppColors.neutral600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      switch (change) {
                        IecValueChange() => IecValueChangeView(change: change),
                        IecLocationChange() => IecLocationChangeView(
                          change: change,
                          onViewOnMap: comingSoon,
                        ),
                      },
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ..._note(l10n, change),
                Row(
                  children: [
                    Expanded(
                      child: DashboardButton(
                        key: const Key('iec-request-decline'),
                        label: l10n.decline,
                        variant: DashboardButtonVariant.outlinedDanger,
                        height: 44,
                        radius: 12,
                        onPressed: () => _decline(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DashboardButton(
                        key: const Key('iec-request-approve'),
                        label: l10n.approve,
                        height: 44,
                        radius: 12,
                        onPressed: () => _approve(context),
                      ),
                    ),
                  ],
                ),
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
    return note == null ? const [] : [note, const SizedBox(height: 16)];
  }

  /// "Wed 21 Oct 2026, 6:10 pm".
  String _sentAt(BuildContext context, DateTime at) {
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat('EEE d MMM yyyy', locale).format(at);
    final time = DateFormat('h:mm a', locale).format(at);
    return '$day, ${time.replaceAll('AM', 'am').replaceAll('PM', 'pm')}';
  }
}
