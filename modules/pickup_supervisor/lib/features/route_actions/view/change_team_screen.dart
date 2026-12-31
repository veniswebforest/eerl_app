import 'dart:async';

import 'package:pickup_supervisor/core/widgets/module_page.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/features/outbound/data/free_staff_service.dart';
import 'package:eerl_app/features/outbound/data/outbound_writes.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/widgets/module_status_accent.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart'
    show formatShiftRange;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/widgets/module_button.dart';
import 'package:pickup_supervisor/core/widgets/module_choice_chip.dart';
import 'package:pickup_supervisor/core/widgets/module_info_note.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';
import 'package:pickup_supervisor/core/widgets/module_tag.dart';
import 'package:pickup_supervisor/core/widgets/module_text_fields.dart';
import 'package:pickup_supervisor/features/route_actions/model/route_actions_mock_data.dart';
import 'package:pickup_supervisor/features/route_actions/model/route_actions_models.dart';
import 'package:pickup_supervisor/features/route_actions/widgets/route_actions_widgets.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_models.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// PS-M04 Change for this trip: swap the driver or labour on one planned
/// trip. The route keeps its own team. Pops with the [TripTeamChange].
class ChangeTeamScreen extends StatelessWidget {
  const ChangeTeamScreen({
    super.key,
    required this.routeName,
    this.tripDate = RouteActionsMockData.tripDate,
    this.tripId,
  });

  final String routeName;
  final String tripDate;
  final String? tripId;

  @override
  Widget build(BuildContext context) {
    final id = tripId;
    return DriverLocalizationScope(
      child: id == null
          ? _ChangeTeamView(screen: this)
          : OutboundLiveBuilder<_LiveTeam?>(
              load: (session) => _LiveTeam.load(session, id),
              fallback: _ChangeTeamView(screen: this),
              builder: (context, team, _) =>
                  _ChangeTeamView(screen: this, live: team),
            ),
    );
  }
}

/// A joined trip's shift (`<prefix>_start`, `<prefix>_end`) as "12–5 pm".
String _range(Map<String, Object?>? row, String prefix) => formatShiftRange(
  row?['${prefix}_start'] as String? ?? '',
  row?['${prefix}_end'] as String? ?? '',
);

String _tail(String? phone) {
  final digits = (phone ?? '').replaceAll(RegExp(r'\D'), '');
  return digits.length <= 4 ? digits : digits.substring(digits.length - 4);
}

/// The trip's team and who is free that day and shift, from SQLite
/// (outbound doc, Change Driver or Labour). Online, [FreeStaffService] adds
/// who is on another supervisor's trip.
class _LiveTeam {
  const _LiveTeam({
    required this.trip,
    required this.driver,
    required this.labour,
    required this.drivers,
    required this.labourers,
    required this.routeDriver,
    required this.routeLabour,
    required this.routeVehicle,
    required this.stopIds,
  });

  final Map<String, Object?> trip;
  final TeamPerson driver;
  final TeamPerson? labour;
  final List<TeamPerson> drivers;
  final List<TeamPerson> labourers;

  /// The route's own team ("On the route"); the trip may already differ.
  final TeamPerson routeDriver;
  final TeamPerson? routeLabour;
  final String? routeVehicle;

  /// The trip's stops in order: a team change keeps them.
  final List<String> stopIds;

  static Future<_LiveTeam?> load(OutboundLiveSession session, String id) async {
    final q = session.queries;
    final trip = await q.driverTrip(id);
    if (trip == null) return null;
    TeamPerson person(
      String? id,
      String? name,
      String? phone, [
      Map<String, Object?>? row,
    ]) {
      final busyRoute = row?['busy_route'] as String?;
      final laterRoute = row?['later_route'] as String?;
      return TeamPerson(
        id: id,
        phone: phone,
        name: name ?? '',
        phoneTail: _tail(phone),
        altPhone: row?['alt_phone'] as String?,
        altPhoneRelation: row?['alt_phone_relation'] as String?,
        // On another trip that day and shift: listed, but not selectable.
        busyWith: busyRoute == null ? null : (busyRoute, _range(row, 'busy')),
        freeUntil: busyRoute != null || laterRoute == null
            ? null
            : (laterRoute, _range(row, 'later')),
      );
    }

    final route = await q.tripRouteTeam(id);
    final routeLabourId = route?['labour_id'] as String?;
    return _LiveTeam(
      trip: trip,
      routeDriver: route == null
          ? person(
              trip['driver_id'] as String?,
              (trip['driver_name'] ?? trip['rented_driver_name']) as String?,
              (trip['driver_phone'] ?? trip['rented_driver_phone']) as String?,
            )
          : person(
              route['driver_id'] as String?,
              route['driver_name'] as String?,
              route['driver_phone'] as String?,
            ),
      routeLabour: routeLabourId == null
          ? null
          : person(
              routeLabourId,
              route?['labour_name'] as String?,
              route?['labour_phone'] as String?,
            ),
      routeVehicle: route?['vehicle'] as String?,
      driver: person(
        trip['driver_id'] as String?,
        trip['driver_name'] as String?,
        trip['driver_phone'] as String?,
      ),
      labour: trip['labour_id'] == null
          ? null
          : person(
              trip['labour_id'] as String?,
              trip['labour_name'] as String?,
              trip['labour_phone'] as String?,
            ),
      drivers: [
        for (final d in await q.teamDrivers(id))
          person(
            d['user_id'] as String?,
            d['name'] as String?,
            d['phone'] as String?,
            d,
          ),
      ],
      labourers: [
        for (final l in await q.teamLabour(id))
          person(
            l['id'] as String?,
            l['name'] as String?,
            l['phone'] as String?,
            l,
          ),
      ],
      stopIds: [
        for (final s in await q.tripStopsWithState(id)) s['id']! as String,
      ],
    );
  }
}

class _ChangeTeamView extends StatefulWidget {
  const _ChangeTeamView({required this.screen, this.live});

  final ChangeTeamScreen screen;
  final _LiveTeam? live;

  @override
  State<_ChangeTeamView> createState() => _ChangeTeamViewState();
}

class _ChangeTeamViewState extends State<_ChangeTeamView> {
  _LiveTeam? get _live => widget.live;

  TeamPerson get _driver => _live?.driver ?? RouteActionsMockData.routeDriver;

  TeamPerson get _labour =>
      _live?.labour ??
      (_live != null
          ? const TeamPerson(name: '—', phoneTail: '')
          : RouteActionsMockData.routeLabour);

  // Opens as in Figma: the absent driver already replaced. Live: no change.
  late TeamPerson? _newDriver = widget.live != null
      ? null
      : RouteActionsMockData.people.first;
  TeamPerson? _newLabour;
  TeamChangeReason? _reason = TeamChangeReason.absent;
  final _note = TextEditingController();
  bool _saving = false;

  /// Who the server says is free; null while offline or not answered yet.
  FreeStaff? _free;
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tripId = _live?.trip['id'] as String?;
    if (_asked || tripId == null) return;
    _asked = true;
    unawaited(
      FreeStaffService.instance.fetch(tripId).then((free) {
        if (free != null && mounted) setState(() => _free = free);
      }),
    );
  }

  /// The phone's list with the server's word on it: someone it left out is on
  /// a trip this phone does not hold. A list naming nobody we know is not
  /// used, so a surprise in the answer never greys everyone.
  static List<TeamPerson>? _checked(
    List<TeamPerson>? people,
    Set<String>? free,
  ) {
    if (people == null || free == null) return people;
    if (!people.any((p) => free.contains(p.id))) return people;
    return [
      for (final p in people)
        p.busy || free.contains(p.id) ? p : p.asBusyElsewhere(),
    ];
  }

  List<TeamPerson>? get _drivers => _checked(_live?.drivers, _free?.driverIds);
  List<TeamPerson>? get _labourers =>
      _checked(_live?.labourers, _free?.labourIds);

  @override
  void initState() {
    super.initState();
    _note.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _canSave =>
      !_saving &&
      _reason != null &&
      (_newDriver != null || _newLabour != null) &&
      (_live == null ||
          _reason != TeamChangeReason.other ||
          _note.text.trim().isNotEmpty);

  /// Live: Change for today with the new driver or labourer
  /// (`POST /pickup-trips/{id}/change-for-today`), keeping the stops.
  Future<void> _save() async {
    final navigator = Navigator.of(context);
    final l10n = DriverLocalizations.of(context);
    final change = TripTeamChange(
      driver: (_newDriver ?? _driver).name,
      replaces: _driver.name,
      driverChanged: _newDriver != null,
      clash: _clashes(l10n).join(' ').isEmpty ? null : _clashes(l10n).join(' '),
    );
    final live = _live;
    final session = OutboundLiveSession.of(context);
    if (live != null && session != null) {
      final trip = live.trip;
      final driver = _newDriver ?? _driver;
      final labour = _newLabour ?? live.labour;
      final rented = trip['vehicle_kind'] == 'CONTRACT';
      setState(() => _saving = true);
      try {
        await session.change(
          () => session.writes.changeTripForToday(
            tripId: trip['id']! as String,
            team: TripTeam(
              vehicleId: rented ? null : trip['vehicle_id'] as String?,
              vehiclePlate: trip['vehicle_plate'] as String?,
              rented: rented
                  ? RentedVehicle(
                      vehicleNumber:
                          trip['rented_vehicle_number'] as String? ?? '',
                      transporterName: trip['transporter_name'] as String?,
                      driverName: trip['rented_driver_name'] as String?,
                      driverPhone: trip['rented_driver_phone'] as String?,
                      capacityKg: (trip['rented_capacity_kg'] as num?)
                          ?.toDouble(),
                    )
                  : null,
              driverId: driver.id,
              driverName: driver.name,
              driverPhone: driver.phone,
              labourId: labour?.id,
              labourName: labour?.name,
              labourPhone: labour?.phone,
            ),
            stopIds: live.stopIds,
            reason: switch (_reason) {
              TeamChangeReason.absent => 'ABSENT',
              TeamChangeReason.breakdown => 'BREAKDOWN',
              TeamChangeReason.vehicleUnavailable => 'VEHICLE_UNAVAILABLE',
              _ => 'OTHER',
            },
            note: _reason == TeamChangeReason.other ? _note.text.trim() : null,
          ),
        );
      } on LocalWriteValidationException catch (error) {
        if (mounted) {
          setState(() => _saving = false);
          ModuleToast.show(
            context,
            kind: ModuleToastKind.error,
            title: DriverLocalizations.of(context).toastTeamNotChanged,
            message: error.message,
          );
        }
        return;
      }
    }
    navigator.pop(change);
  }

  Future<void> _pick({required bool driver}) async {
    final l10n = DriverLocalizations.of(context);
    final chosen = await showModuleSheet<TeamPerson>(
      context,
      builder: (_) => DriverLocalizationScope(
        child: TeamPersonSheet(
          key: Key(driver ? 'driver-sheet' : 'labour-sheet'),
          title: driver ? l10n.ctDriverForTrip : l10n.ctLabourForTrip,
          freeOn: l10n.ctFreeOn(
            widget.screen.tripDate,
            _live == null
                ? RouteActionsMockData.shiftWindow
                : _range(_live!.trip, 'shift'),
          ),
          busyNote: driver ? l10n.ctBusyDriverNote : l10n.ctBusyLabourNote,
          people: _live == null
              ? RouteActionsMockData.people
              : (driver ? _drivers! : _labourers!),
          selected: driver
              ? _newDriver ?? _live?.driver
              : _newLabour ?? _live?.labour,
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    // Choosing the trip's own person again is no change.
    final current = driver ? _live?.driver.id : _live?.labour?.id;
    final change = _live != null && chosen.id == current ? null : chosen;
    setState(() => driver ? _newDriver = change : _newLabour = change);
  }

  /// The chosen busy people: a clash warns, it never refuses.
  List<String> _clashes(DriverLocalizations l10n) => [
    for (final p in [
      // As the lists know them now: the server may have answered since.
      if (_newDriver case final p?) _known(_drivers, p),
      if (_newLabour case final p?) _known(_labourers, p),
    ])
      if (p.busyWith case (final route, final time))
        l10n.ctClash(p.name, route, time)
      else if (p.busyElsewhere)
        l10n.ctClashElsewhere(p.name),
  ];

  /// The trip's own person as the lists know them (free, busy or later trip).
  TeamPerson _known(List<TeamPerson>? list, TeamPerson p) =>
      list?.where((o) => o.id != null && o.id == p.id).firstOrNull ?? p;

  String _personLine(DriverLocalizations l10n, TeamPerson p) {
    return l10n.ctPersonNote(
      teamPersonLabel(l10n, p),
      teamPersonState(l10n, p),
    );
  }

  /// "Replaces Vikram Singh (absent)" when someone other than the route's
  /// own person is on the trip (or is being put on it), else "No change".
  String _replaces(
    DriverLocalizations l10n, {
    required TeamPerson now,
    required TeamPerson? route,
    required bool changed,
    required TeamPerson trip,
  }) {
    final differs = _live == null
        ? changed
        : route != null && route.id != now.id;
    if (!differs && !changed) return l10n.ctNoChange;
    final before = differs && route != null ? route.name : trip.name;
    return _reason == TeamChangeReason.absent
        ? l10n.ctReplaces(before)
        : l10n.ctReplacesPlain(before);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final s = widget.screen;
    final chevron = routeActionsIcon(RouteActionsAssets.chevronDown, 20);
    return ModulePage(
      key: const Key('change-team-screen'),
      bottom: Opacity(
        opacity: _canSave ? 1 : .5,
        child: ModuleButton(
          key: const Key('change-team-save'),
          label: l10n.ctSave,
          height: 52,
          onPressed: _canSave ? _save : null,
        ),
      ),
      child: ListView(
        clipBehavior: Clip.none,
        key: const Key('change-team-scroll'),
        padding: EdgeInsets.zero,
        children: [
          RouteActionsHeader(
            title: l10n.ctTitle,
            subtitle: l10n.taSheetTitle(s.routeName, s.tripDate),
          ),
          const SizedBox(height: 20),
          ModuleInfoNote(message: l10n.ctInfo),
          const SizedBox(height: 20),
          _OnRouteCard(
            driver: _live?.routeDriver ?? _driver,
            labour: _live == null
                ? _labour
                : _live!.routeLabour ??
                      const TeamPerson(name: '—', phoneTail: ''),
            vehicle: _live?.routeVehicle,
            // Absent only when the driver is replaced for that reason.
            absent:
                _reason == TeamChangeReason.absent &&
                (_live == null
                    ? _newDriver != null
                    : (_newDriver ?? _driver).id != _live!.routeDriver.id),
          ),
          const SizedBox(height: 20),
          ModuleFieldLabel(l10n.ctDriverForTrip, required: true),
          const SizedBox(height: 8),
          ModuleSelectBox(
            key: const Key('change-team-driver'),
            caption: _replaces(
              l10n,
              now: _newDriver ?? _driver,
              route: _live?.routeDriver,
              changed: _newDriver != null,
              trip: _driver,
            ),
            value: _personLine(l10n, _known(_drivers, _newDriver ?? _driver)),
            trailing: chevron,
            onTap: () => _pick(driver: true),
          ),
          const SizedBox(height: 20),
          ModuleFieldLabel(l10n.ctLabourForTrip),
          const SizedBox(height: 8),
          ModuleSelectBox(
            key: const Key('change-team-labour'),
            caption: _replaces(
              l10n,
              now: _newLabour ?? _labour,
              route: _live?.routeLabour,
              changed: _newLabour != null,
              trip: _labour,
            ),
            value: _newLabour == null
                ? teamPersonLabel(l10n, _labour)
                : _personLine(l10n, _known(_labourers, _newLabour!)),
            trailing: chevron,
            onTap: () => _pick(driver: false),
          ),
          const SizedBox(height: 20),
          ModuleFieldLabel(l10n.ctReason, required: true),
          const SizedBox(height: 8),
          ModuleChoiceWrap<TeamChangeReason>(
            keyPrefix: 'change-team-reason',
            // The design shows Absent and Other; live adds the van's.
            values: _live == null
                ? const [TeamChangeReason.absent, TeamChangeReason.other]
                : TeamChangeReason.values,
            labelOf: (r) => switch (r) {
              TeamChangeReason.absent => l10n.ctAbsent,
              TeamChangeReason.breakdown => l10n.msBreakdown,
              TeamChangeReason.vehicleUnavailable => l10n.ctVehicleUnavailable,
              TeamChangeReason.other => l10n.ctOther,
            },
            isSelected: (r) => r == _reason,
            onTap: (r) => setState(() => _reason = r),
          ),
          if (_live != null && _reason == TeamChangeReason.other) ...[
            const SizedBox(height: 12),
            ModuleFieldLabel(l10n.skRemarks, required: true),
            const SizedBox(height: 8),
            ModuleRemarksField(
              fieldKey: const Key('change-team-note'),
              controller: _note,
            ),
          ],
          if (_clashes(l10n).isNotEmpty) ...[
            const SizedBox(height: 12),
            ModuleInfoNote(
              key: const Key('change-team-clash'),
              message: _clashes(l10n).join('\n'),
            ),
          ],
        ],
      ),
    );
  }
}

/// "On the route": the route's own driver (Absent) and labour.
class _OnRouteCard extends StatelessWidget {
  const _OnRouteCard({
    required this.driver,
    required this.labour,
    this.vehicle,
    this.absent = true,
  });

  final bool absent;

  /// Live: the trip's van or hired truck.
  final String? vehicle;

  final TeamPerson driver;
  final TeamPerson labour;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    Widget person(String label, TeamPerson p) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: DriverTextStyles.medium12.copyWith(
            color: DriverColors.neutral400,
          ),
        ),
        Text(
          teamPersonLabel(l10n, p),
          style: DriverTextStyles.semibold14.copyWith(
            color: DriverColors.neutral950,
          ),
        ),
      ],
    );
    return ModuleStatusStrip(
      // The route's driver is absent: red, as the tag.
      color: absent ? DriverColors.red600 : null,
      radius: 12,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: DriverColors.neutral50,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: DriverColors.shadow,
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.ctOnRoute,
              style: DriverTextStyles.semibold14.copyWith(
                color: DriverColors.neutral600,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: person(l10n.ctDriver, driver)),
                if (absent) ...[
                  const SizedBox(width: 8),
                  ModuleTag(label: l10n.ctAbsent, tone: ModuleTagTone.red),
                ],
              ],
            ),
            const SizedBox(height: 10),
            person(l10n.ctLabour, labour),
            if (vehicle != null) ...[
              const SizedBox(height: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.ctVehicle,
                    style: DriverTextStyles.medium12.copyWith(
                      color: DriverColors.neutral400,
                    ),
                  ),
                  Text(
                    vehicle!,
                    style: DriverTextStyles.semibold14.copyWith(
                      color: DriverColors.neutral950,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
