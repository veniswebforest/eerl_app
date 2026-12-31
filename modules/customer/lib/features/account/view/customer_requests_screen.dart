import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/widgets/customer_form_page.dart';
import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_filter_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/widgets/module_empty_state.dart';

/// CS-M04 My requests: everything the customer asked for, the waiting ones
/// first, with who has it or the reply. A waiting one can be followed up and, after
/// three follow-ups, taken to the Collection Head.
class CustomerRequestsScreen extends StatefulWidget {
  const CustomerRequestsScreen({
    super.key,
    required this.requests,
    required this.onFollowUp,
    required this.onEscalate,
  });

  final List<CustomerRequest> requests;
  final ValueChanged<CustomerRequest> onFollowUp;
  final ValueChanged<CustomerRequest> onEscalate;

  @override
  State<CustomerRequestsScreen> createState() => _CustomerRequestsScreenState();
}

class _CustomerRequestsScreenState extends State<CustomerRequestsScreen> {
  /// Null = All.
  CustomerRequestStatus? _filter;

  static const _filters = <CustomerRequestStatus?>[
    null,
    CustomerRequestStatus.waiting,
    CustomerRequestStatus.approved,
    CustomerRequestStatus.declined,
    CustomerRequestStatus.answered,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    // Waiting first, the ones ready to escalate on top; then newest first.
    int rank(CustomerRequest r) => r.status != CustomerRequestStatus.waiting
        ? 2
        : r.canFollowUp && r.canEscalate
        ? 0
        : 1;
    final all = [...widget.requests]
      ..sort((a, b) {
        final byRank = rank(a).compareTo(rank(b));
        return byRank != 0 ? byRank : b.sentOn.compareTo(a.sentOn);
      });
    int count(CustomerRequestStatus? status) => status == null
        ? all.length
        : all.where((r) => r.status == status).length;
    String name(CustomerRequestStatus? status) => switch (status) {
      null => l10n.filterAll,
      CustomerRequestStatus.waiting => l10n.filterWaiting,
      CustomerRequestStatus.approved => l10n.filterApproved,
      CustomerRequestStatus.declined => l10n.filterDeclined,
      CustomerRequestStatus.answered => l10n.filterAnswered,
    };
    final shown = _filter == null
        ? all
        : all.where((r) => r.status == _filter).toList();
    return CustomerFormPage(
      title: l10n.myRequests,
      subtitle: l10n.myRequestsSubtitle,
      scrollable: false,
      afterHeader: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 0, 8),
        child: DashboardFilterChips(
          selectedIndex: _filters.indexOf(_filter),
          onSelected: (i) => setState(() => _filter = _filters[i]),
          chips: [
            for (final status in _filters)
              DashboardFilterChip(
                key: Key('customer-requests-filter-${status?.name ?? 'all'}'),
                label: name(status),
                count: count(status),
              ),
          ],
        ),
      ),
      children: [
        if (shown.isEmpty)
          ModuleEmptyState(
            expand: true,
            illustration: const RequestsEmptyIllustration(),
            title: l10n.noRequestsTitle,
            message: l10n.noRequestsBody,
          )
        else
          ListView.separated(
            key: const Key('customer-requests-list'),
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              MediaQuery.paddingOf(context).bottom + 24,
            ),
            itemCount: shown.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (_, i) => _RequestCard(
              request: shown[i],
              onFollowUp: () => widget.onFollowUp(shown[i]),
              onEscalate: () => widget.onEscalate(shown[i]),
            ),
          ),
      ],
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.onFollowUp,
    required this.onEscalate,
  });

  final CustomerRequest request;
  final VoidCallback onFollowUp;
  final VoidCallback onEscalate;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    String day(DateTime d) => DateFormat('d MMM', locale).format(d);
    final waiting = request.status == CustomerRequestStatus.waiting;
    final small = AppTextStyles.mediumSH9_12.copyWith(
      height: 17 / 12,
      color: AppColors.neutral600,
    );

    // While it waits: who has it and how often it was followed up. After:
    // the reply.
    String? state;
    if (waiting) {
      final name = request.withName, role = request.withRole;
      final since = request.noAnswerSince;
      final ups = request.followUps == 0
          ? null
          : since == null
          ? l10n.followUpsCount(request.followUps)
          : '${l10n.followUpsCount(request.followUps)}, '
                '${l10n.noAnswerSince(day(since))}';
      state = [
        name == null || name.isEmpty
            ? l10n.withOffice
            : l10n.withPerson(name, role ?? ''),
        ?ups,
      ].join(' · ');
    } else {
      state = request.reply;
    }

    final (label, icon, foreground, background) = request.notAnswered
        // An extra pickup whose day went by: nobody will answer it now.
        ? (
            l10n.statusNotAnswered,
            SharedIcons.clock,
            AppColors.red600,
            AppColors.red50,
          )
        : switch (request.status) {
            CustomerRequestStatus.waiting => (
              l10n.filterWaiting,
              SharedIcons.clock,
              AppStatusColors.pendingText,
              AppStatusColors.pendingSoft,
            ),
            CustomerRequestStatus.approved => (
              l10n.filterApproved,
              CustomerAssets.approved,
              AppColors.primary500,
              AppColors.primary50,
            ),
            CustomerRequestStatus.declined => (
              l10n.filterDeclined,
              CustomerAssets.declined,
              AppColors.red600,
              AppColors.red50,
            ),
            CustomerRequestStatus.answered => (
              l10n.filterAnswered,
              CustomerAssets.answered,
              AppColors.areaBlue,
              AppColors.secondary100,
            ),
          };
    final limit = CustomerRequest.followUpsBeforeEscalation;
    return DashboardCard(
      key: Key('customer-request-${request.id}'),
      radius: 14,
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      // Waiting amber, approved green, declined red, answered blue.
      accent: request.notAnswered
          ? AppColors.red600
          : switch (request.status) {
              CustomerRequestStatus.waiting => AppStatusColors.pending,
              CustomerRequestStatus.approved => AppColors.primary500,
              CustomerRequestStatus.declined => AppColors.red600,
              CustomerRequestStatus.answered => AppColors.secondary500,
            },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  request.title,
                  style: AppTextStyles.semiboldH9_14.copyWith(
                    fontSize: 15,
                    height: 1.366,
                    color: AppColors.neutral950,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              DashboardStatusChip(
                label: label,
                icon: icon,
                iconColor: foreground,
                background: background,
                foreground: foreground,
              ),
            ],
          ),
          if (request.summary.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              request.summary,
              style: AppTextStyles.mediumSH9_12.copyWith(
                fontSize: 13,
                height: 1.366,
                color: AppColors.neutral900,
              ),
            ),
          ],
          if (state != null && state.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(state, style: small),
          ],
          const SizedBox(height: 8),
          Text(
            l10n.sentOn(day(request.sentOn)),
            style: small.copyWith(color: AppColors.captionGrey),
          ),
          // Follow up works once a day; once used it stays in sight but
          // cannot be pressed, so Escalate (after 3) is never hidden with it.
          if (waiting &&
              (request.canFollowUp ||
                  request.followUpUsedToday ||
                  request.canEscalate)) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DashboardButton(
                    key: Key('customer-follow-up-${request.id}'),
                    label: l10n.followUp,
                    variant: request.canFollowUp
                        ? DashboardButtonVariant.outlined
                        : DashboardButtonVariant.muted,
                    height: 44,
                    radius: 10,
                    onPressed: request.canFollowUp ? onFollowUp : null,
                  ),
                ),
                // With the Collection Head already: nobody above, so no
                // Escalate at all (not a locked "after 3").
                if (request.canGoHigher) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: DashboardButton(
                      key: Key('customer-escalate-${request.id}'),
                      label: l10n.escalate,
                      variant: request.canEscalate
                          ? DashboardButtonVariant.filled
                          : DashboardButtonVariant.muted,
                      height: 44,
                      radius: 10,
                      // Locked, it still answers a tap: it says how many
                      // follow-ups are done and how many it takes.
                      onPressed: request.canEscalate
                          ? onEscalate
                          : () => AppSnackbar.show(
                              context,
                              title: l10n.escalateNotYet,
                              message: l10n.escalateHint(
                                limit,
                                request.followUps,
                              ),
                            ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
