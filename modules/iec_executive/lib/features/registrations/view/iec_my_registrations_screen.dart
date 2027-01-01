import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_search_field.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_segment_chips.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/widgets/iec_action_row.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/widgets/iec_tab_page.dart';
import 'package:iec_executive/features/registrations/model/iec_registration.dart';
import 'package:iec_executive/features/registrations/widgets/iec_registration_status_chip.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/widgets/module_empty_state.dart';

/// IEC-M03 My Registrations, the third tab.
class IecMyRegistrationsScreen extends StatefulWidget {
  const IecMyRegistrationsScreen({
    super.key,
    required this.registrations,
    required this.onRegisterSource,
    required this.onOpen,
    this.filter = 0,
  });

  /// The filter it opens with: 0 All, then the statuses in order. Home's
  /// counts open their own list.
  final int filter;

  final List<IecRegistration> registrations;
  final VoidCallback onRegisterSource;
  final ValueChanged<IecRegistration> onOpen;

  @override
  State<IecMyRegistrationsScreen> createState() =>
      _IecMyRegistrationsScreenState();
}

class _IecMyRegistrationsScreenState extends State<IecMyRegistrationsScreen> {
  /// 0 is All; then the statuses in order.
  late var _tab = widget.filter;
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final query = _query.trim().toLowerCase();
    final shown = [
      for (final r in widget.registrations)
        if ((_tab == 0 || r.status.index == _tab - 1) &&
            (query.isEmpty ||
                r.name.toLowerCase().contains(query) ||
                (r.area ?? '').toLowerCase().contains(query)))
          r,
    ];

    return IecTabPage(
      key: const Key('iec-my-registrations-screen'),
      title: l10n.navMyRegistrations,
      subtitle: l10n.myRegistrationsSubtitle,
      children: [
        DashboardSearchField(
          icon: IecAssets.search,
          hint: l10n.searchByNameOrArea,
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 16),
        DashboardSegmentChips(
          labels: [
            l10n.filterAll,
            l10n.statusWaiting,
            l10n.statusApproved,
            l10n.rejected,
            l10n.statusDraft,
          ],
          selectedIndex: _tab,
          onSelected: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: 12),
        IecActionRow(
          buttonKey: const Key('iec-registrations-register'),
          // Same icon and colour as Register a source on Home.
          icon: IecAssets.registerSource,
          color: AppColors.purple,
          title: l10n.registerSourceButton,
          description: l10n.registerSourceDescription,
          buttonLabel: l10n.registerSourceButton,
          onPressed: widget.onRegisterSource,
        ),
        const SizedBox(height: 16),
        // No data at all, or none under this filter or search.
        if (shown.isEmpty)
          IecEmptyBlock(
            key: const Key('iec-registrations-empty'),
            illustration: const ApprovalsEmptyIllustration(),
            // They are there, only not under this filter or search.
            title: widget.registrations.isEmpty
                ? l10n.noRegistrationsTitle
                : l10n.noMatchTitle,
            message: widget.registrations.isEmpty
                ? l10n.noRegistrationsMessage
                : l10n.noRegistrationsMatch,
          )
        else
          for (final registration in shown) ...[
            _Card(
              registration: registration,
              onTap: () => widget.onOpen(registration),
            ),
            const SizedBox(height: 16),
          ],
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.registration, required this.onTap});

  final IecRegistration registration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final date = DateFormat('EEE d MMM', locale).format(registration.on);
    final when = switch (registration.status) {
      IecRegistrationStatus.waiting => l10n.sentOnDay(date),
      IecRegistrationStatus.approved => l10n.approvedOnDay(date),
      IecRegistrationStatus.rejected => l10n.rejectedOnDay(date),
      IecRegistrationStatus.draft => l10n.savedOnDay(date),
    };
    return DashboardCard(
      // Waiting amber, approved green, rejected red, draft grey.
      accent: iecRegistrationStatusColor(registration.status),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      radius: 12,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  registration.name,
                  style: AppTextStyles.semiboldH8_16.copyWith(
                    color: AppColors.neutral900,
                  ),
                ),
              ),
              SvgPicture.asset(IecAssets.openArrow, width: 12, height: 12),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.neutral100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        color: AppColors.neutral50,
                        shape: BoxShape.circle,
                      ),
                      child: SvgPicture.asset(IecAssets.visitLocation),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        [?registration.area, when].join(' · '),
                        style: AppTextStyles.mediumSH8_14.copyWith(
                          color: AppColors.neutral700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                IecRegistrationStatusChip(status: registration.status),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
