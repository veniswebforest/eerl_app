import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_search_field.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_segment_chips.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/widgets/iec_action_row.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/widgets/iec_tab_page.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/features/visits/widgets/iec_lead_card.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

/// IEC-M02 My Visits, the second tab: leads met and their follow-ups.
class IecMyVisitsScreen extends StatefulWidget {
  const IecMyVisitsScreen({
    super.key,
    required this.data,
    required this.onLogVisit,
    required this.onOpenLead,
    this.filter = 0,
  });

  /// The filter it opens with: 0 All, 1 Follow-ups due, 2 New this week,
  /// 3 Closed. Home's counts open their own list.
  final int filter;

  final IecVisitsData data;
  final VoidCallback onLogVisit;
  final ValueChanged<IecLead> onOpenLead;

  @override
  State<IecMyVisitsScreen> createState() => _IecMyVisitsScreenState();
}

class _IecMyVisitsScreenState extends State<IecMyVisitsScreen> {
  late var _tab = widget.filter;
  var _query = '';

  List<IecLead> get _shown {
    final today = widget.data.today;
    final query = _query.trim().toLowerCase();
    return [
      for (final lead in widget.data.leads)
        if (switch (_tab) {
              1 => lead.dueBy(today),
              2 => lead.newThisWeek,
              3 => lead.closed,
              _ => true,
            } &&
            (query.isEmpty ||
                lead.name.toLowerCase().contains(query) ||
                lead.area.toLowerCase().contains(query)))
          lead,
    ];
  }

  /// Leads under "Today", "Yesterday" or the day. A lead due today counts as
  /// today's work, so it leads the list.
  List<(DateTime, List<IecLead>)> _groups(List<IecLead> leads) {
    final today = widget.data.today;
    final groups = <DateTime, List<IecLead>>{};
    for (final lead in leads) {
      final day = lead.dueBy(today) ? today : lead.visitedOn;
      groups.putIfAbsent(day, () => []).add(lead);
    }
    final days = groups.keys.toList()..sort((a, b) => b.compareTo(a));
    return [for (final day in days) (day, groups[day]!)];
  }

  String _dayTitle(IecLocalizations l10n, String locale, DateTime day) {
    final difference = DateUtils.dateOnly(
      widget.data.today,
    ).difference(DateUtils.dateOnly(day)).inDays;
    if (difference == 0) return l10n.today;
    if (difference == 1) return l10n.yesterday;
    return DateFormat('EEE d MMM', locale).format(day);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final data = widget.data;
    final shown = _shown;

    return IecTabPage(
      key: const Key('iec-my-visits-screen'),
      title: l10n.navMyVisits,
      subtitle: l10n.myVisitsSubtitle,
      children: [
        DashboardSearchField(
          key: const Key('iec-visit-search'),
          icon: IecAssets.search,
          hint: l10n.searchByNameOrArea,
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 16),
        DashboardSegmentChips(
          labels: [
            l10n.filterAll,
            l10n.followUpsDue,
            l10n.filterNewThisWeek,
            l10n.filterClosed,
          ],
          selectedIndex: _tab,
          onSelected: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: 12),
        IecActionRow(
          buttonKey: const Key('iec-visits-log'),
          icon: IecAssets.logVisit,
          color: AppColors.secondary500,
          title: l10n.logVisit,
          description: l10n.logVisitCardDescription,
          buttonLabel: l10n.logVisit,
          onPressed: widget.onLogVisit,
        ),
        const SizedBox(height: 16),
        // No data at all, or none under this filter or search.
        if (shown.isEmpty)
          _empty(l10n)
        else
          for (final (day, leads) in _groups(shown)) ...[
            Text(
              _dayTitle(l10n, locale, day),
              style: AppTextStyles.semiboldH9_14.copyWith(
                color: AppColors.neutral950,
              ),
            ),
            const SizedBox(height: 12),
            for (final lead in leads) ...[
              IecLeadCard(
                lead: lead,
                today: data.today,
                onTap: () => widget.onOpenLead(lead),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  /// The Figma "No visits yet" view (7717:2437).
  Widget _empty(IecLocalizations l10n) => IecEmptyBlock(
    key: const Key('iec-visits-empty'),
    illustration: SvgPicture.asset(IecAssets.noVisits, width: 217, height: 215),
    // Visits are there, only not under this filter or search.
    title: widget.data.leads.isEmpty ? l10n.noVisitsTitle : l10n.noMatchTitle,
    message: widget.data.leads.isEmpty
        ? l10n.noVisitsMessage
        : l10n.noVisitsMatch,
  );
}
