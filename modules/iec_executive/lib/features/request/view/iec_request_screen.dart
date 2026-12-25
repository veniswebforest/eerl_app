import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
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
  const IecRequestScreen({super.key, required this.request, this.onDecide});

  final IecInboxRequest request;

  /// Saves the decision (the phone's database and outbox, in the main app)
  /// before anything says it is done. When it throws, its message is shown
  /// and the request stays open. Left out on sample data.
  final Future<void> Function(IecRequestOutcome outcome, String? reply)?
  onDecide;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final review = request.review;
    final change = review.change;
    final waiting = request.status == IecInboxStatus.waiting;
    final reply = request.reply?.trim() ?? '';
    final padding = MediaQuery.paddingOf(context);
    // "View on map" will open the map app once data is live.
    void comingSoon() => showIecComingSoon(context);

    return Scaffold(
      key: const Key('iec-request-screen'),
      backgroundColor: AppColors.backgroundColor,
      // Decline and Approve stay in reach at the bottom.
      // A decided request has nothing left to do; a complaint is answered,
      // not approved or declined.
      bottomNavigationBar: !waiting
          ? null
          : AppDetailActionBar(
              children: change is IecComplaintChange
                  ? [
                      DashboardButton(
                        key: const Key('iec-request-answer'),
                        label: l10n.answer,
                        radius: 12,
                        onPressed: () => _answer(context),
                      ),
                    ]
                  : [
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
                  tone: switch (request.status) {
                    IecInboxStatus.waiting => AppDetailTone.pending,
                    IecInboxStatus.approved => AppDetailTone.done,
                    IecInboxStatus.declined => AppDetailTone.rejected,
                    IecInboxStatus.answered => AppDetailTone.moving,
                  },
                  title: switch (request.status) {
                    IecInboxStatus.waiting => l10n.waitingForYou,
                    IecInboxStatus.approved => l10n.statusApproved,
                    IecInboxStatus.declined => l10n.statusDeclined,
                    IecInboxStatus.answered => l10n.statusAnswered,
                  },
                  subtitle: _sentAt(context, review.sentAt),
                  detailLabel: l10n.askedBy,
                  detail: review.askedBy,
                  // What was replied, once it is decided.
                  extraLabel: waiting || reply.isEmpty ? null : l10n.yourReply,
                  extra: waiting || reply.isEmpty ? null : reply,
                ),
                const SizedBox(height: 12),
                // 2. The change itself: now and asked for.
                DetailSection(
                  title: change is IecComplaintChange ? null : l10n.whatChanges,
                  child: switch (change) {
                    IecComplaintChange() => _ComplaintView(change: change),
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

  /// Saves the decision. False (with the reason shown) when it could not
  /// be saved: the request then stays open and nothing says it is done.
  Future<bool> _saved(
    BuildContext context,
    IecRequestOutcome outcome,
    String? reply,
  ) async {
    final save = onDecide;
    if (save == null) return true;
    try {
      await save(outcome, reply);
      return true;
    } catch (error) {
      if (context.mounted) {
        final l10n = IecLocalizations.of(context);
        ModuleToast.show(
          context,
          kind: ModuleToastKind.error,
          title: l10n.decisionNotSaved,
          message: error is LocalWriteValidationException
              ? error.message
              : l10n.requestNotSentMessage,
        );
      }
      return false;
    }
  }

  /// Answer a complaint: a reply is required; then the Inbox with a toast.
  Future<void> _answer(BuildContext context) async {
    final reply = await showIecDeclineSheet(
      context,
      request.sourceName,
      answer: true,
    );
    if (reply == null || !context.mounted) return;
    if (!await _saved(context, IecRequestOutcome.answered, reply)) return;
    if (!context.mounted) return;
    final l10n = IecLocalizations.of(context);
    ModuleToast.show(
      context,
      kind: ModuleToastKind.success,
      title: l10n.answeredToastTitle,
      message: l10n.answeredToastMessage(request.sourceName),
    );
    Navigator.of(context).pop(IecRequestOutcome.answered);
  }

  /// Approve: the popup over the request, then back to the Inbox.
  Future<void> _approve(BuildContext context) async {
    if (!await _saved(context, IecRequestOutcome.approved, null)) return;
    if (!context.mounted) return;
    await showIecApprovedPopup(context, request);
    if (context.mounted) {
      Navigator.of(context).pop(IecRequestOutcome.approved);
    }
  }

  /// Decline: a reply is required; then the Inbox with a toast.
  Future<void> _decline(BuildContext context) async {
    final reply = await showIecDeclineSheet(context, request.sourceName);
    if (reply == null || !context.mounted) return;
    if (!await _saved(context, IecRequestOutcome.declined, reply)) return;
    if (!context.mounted) return;
    final l10n = IecLocalizations.of(context);
    ModuleToast.show(
      context,
      kind: ModuleToastKind.error,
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
      IecComplaintChange() => null,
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

/// A complaint: what it is about, what happened and the pickup it concerns.
class _ComplaintView extends StatelessWidget {
  const _ComplaintView({required this.change});

  final IecComplaintChange change;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final pickup = change.pickup;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DetailInfoGrid(
          entries: [
            (l10n.complaintAbout, change.about),
            if (pickup != null && pickup.isNotEmpty)
              (l10n.complaintPickup, pickup),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.complaintWhat,
          style: AppTextStyles.mediumSH9_12.copyWith(
            color: AppColors.neutral500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          change.details,
          style: AppTextStyles.mediumSH8_14.copyWith(
            height: 20 / 14,
            color: AppColors.neutral950,
          ),
        ),
        if (change.hasPhoto) ...[
          const SizedBox(height: 8),
          Text(
            l10n.complaintPhoto,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.neutral600,
            ),
          ),
        ],
      ],
    );
  }
}
