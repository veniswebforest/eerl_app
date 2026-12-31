import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/widgets/module_header.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver_labour/data/driver_labour_live_data.dart';
import 'package:pickup_supervisor/core/widgets/module_segmented_switch.dart';
import 'package:pickup_supervisor/core/widgets/module_page.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_dashboard_widgets.dart';
import 'package:pickup_supervisor/features/driver_labour/model/driver_labour_mock_data.dart';
import 'package:pickup_supervisor/features/driver_labour/model/alt_phone.dart';
import 'package:pickup_supervisor/features/driver_labour/model/driver_labour_person.dart';
import 'package:pickup_supervisor/features/driver_labour/view/driver_labour_detail_screen.dart';
import 'package:pickup_supervisor/features/driver_labour/view/driver_labour_form_screen.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_common_widgets.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_directory_widgets.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// PS-M05 Driver & Labour Directory (drawer → Drivers & Labour).
class DriverLabourDirectoryScreen extends StatelessWidget {
  const DriverLabourDirectoryScreen({
    super.key,
    this.initialKind = DriverLabourKind.driver,
    this.initialShowActive = true,
  });

  final DriverLabourKind initialKind;
  final bool initialShowActive;

  @override
  Widget build(BuildContext context) => DriverLocalizationScope(
    child: OutboundLiveBuilder<LiveDriverLabour>(
      pullToRefresh: true,
      load: LiveDriverLabour.load,
      fallback: _DirectoryView(
        initialKind: initialKind,
        initialShowActive: initialShowActive,
      ),
      builder: (context, live, _) => _DirectoryView(
        initialKind: initialKind,
        initialShowActive: initialShowActive,
        live: live,
      ),
    ),
  );
}

class _DirectoryView extends StatefulWidget {
  const _DirectoryView({
    required this.initialKind,
    required this.initialShowActive,
    this.live,
  });

  final DriverLabourKind initialKind;
  final bool initialShowActive;

  /// Live people from SQLite; null shows the design samples.
  final LiveDriverLabour? live;

  @override
  State<_DirectoryView> createState() => _DirectoryViewState();
}

class _DirectoryViewState extends State<_DirectoryView> {
  late DriverLabourKind _kind = widget.initialKind;
  late bool _showActive = widget.initialShowActive;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final query = _search.text.trim().toLowerCase();
    final live = widget.live;
    final people =
        (live == null
                ? DriverLabourMockData.peopleFor(_kind, active: _showActive)
                : live.of(_kind).where((p) => p.active == _showActive))
            .where((p) => query.isEmpty || p.name.toLowerCase().contains(query))
            .toList(growable: false);
    int count(DriverLabourKind kind) => live == null
        ? (kind == DriverLabourKind.driver
              ? DriverLabourMockData.driverCount
              : DriverLabourMockData.labourCount)
        : live.of(kind).where((p) => p.active == _showActive).length;
    final isDriver = _kind == DriverLabourKind.driver;
    final showAdd = _showActive || people.isEmpty;

    return ModulePage(
      bottom: showAdd
          ? DriverPrimaryButton(
              key: const Key('driver-labour-add'),
              radius: 12,
              label: isDriver
                  ? l10n.dlAddDriver
                  : people.isEmpty
                  ? l10n.dlAddLabourer
                  : l10n.dlAddLabour,
              onPressed: () => _open(DriverLabourFormScreen(kind: _kind)),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Back and title in one row, as on the other screens.
          ModuleHeader(
            title: isDriver ? l10n.dlDriverDirectory : l10n.dlLabourDirectory,
          ),
          const SizedBox(height: 20),
          ModuleSegmentedSwitch(
            keyPrefix: 'driver-labour-tab',
            labels: [
              l10n.dlTabDrivers(count(DriverLabourKind.driver)),
              l10n.dlTabLabour(count(DriverLabourKind.labour)),
            ],
            selectedIndex: isDriver ? 0 : 1,
            onChanged: (index) => setState(
              () => _kind = index == 0
                  ? DriverLabourKind.driver
                  : DriverLabourKind.labour,
            ),
          ),
          const SizedBox(height: 16),
          // The Active / Inactive filter sits beside the search it narrows.
          Row(
            children: [
              Expanded(
                child: DriverLabourSearchField(
                  hint: l10n.dlSearchHint,
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              DriverLabourFilterDropdown(
                activeLabel: l10n.dlFilterActive,
                inactiveLabel: l10n.dlFilterInactive,
                showActive: _showActive,
                onChanged: (value) => setState(() => _showActive = value),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: people.isEmpty
                ? DriverLabourEmptyState(
                    // A search with no match keeps the generic message.
                    message: _showActive || query.isNotEmpty
                        ? l10n.dlNoDetailsFound
                        : isDriver
                        ? l10n.dlNoInactiveDrivers
                        : l10n.dlNoInactiveLabour,
                  )
                : ModuleSideBleed(
                    child: ListView.separated(
                      // Another tab or filter starts from its top.
                      key: ValueKey((_kind, _showActive)),
                      clipBehavior: Clip.none,
                      // Room for the first card's top shadow.
                      padding: const EdgeInsets.only(top: 4, bottom: 8),
                      itemCount: people.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, index) {
                        final person = people[index];
                        final alt = altPhoneLine(
                          l10n,
                          person.altPhone,
                          person.altPhoneRelation,
                        );
                        return DriverLabourPersonCard(
                          key: Key('driver-labour-person-$index'),
                          name: person.name,
                          // With no phone of their own, the second number
                          // takes its place.
                          phone:
                              person.phone ?? person.altPhone ?? l10n.dlNoPhone,
                          phoneText: person.phone == null ? alt : null,
                          altLine: person.phone == null ? null : alt,
                          // Live: one list across every warehouse.
                          code: person.id == null ? null : person.code,
                          warehouse: person.id == null
                              ? null
                              : person.warehouse,
                          inactive: !person.active,
                          onTap: () =>
                              _open(DriverLabourDetailScreen(person: person)),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
