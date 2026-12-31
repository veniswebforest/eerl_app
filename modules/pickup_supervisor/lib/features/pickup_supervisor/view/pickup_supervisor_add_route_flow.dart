import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'dart:async';
import 'dart:io';

import 'package:pickup_supervisor/features/driver_labour/data/driver_labour_live_data.dart';
import 'package:pickup_supervisor/features/driver_labour/model/alt_phone.dart';
import 'package:pickup_supervisor/features/driver_labour/model/driver_labour_person.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/alt_phone_fields.dart';
import 'package:eerl_app/shared/widgets/app_photo_capture.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/features/outbound/data/outbound_queries.dart'
    show OutboundRow;
import 'package:eerl_app/features/outbound/data/outbound_writes.dart'
    show RentedVehicle;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';
import 'package:pickup_supervisor/core/widgets/module_text_fields.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart'
    show formatClock, formatKg;
import 'package:pickup_supervisor/core/forms/module_input_rules.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/features/driver/service/driver_photo_capture.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_pickup_form_widgets.dart'
    show DriverPhotoPreviewDialog;
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:pickup_supervisor/core/layout/driver_layout.dart';

const _iconRoot = 'assets/icons/supervisor/add_route';
const _assetPackage = 'pickup_supervisor';
const _fieldBorder = DriverColors.cool400;

class PickupSupervisorAddRouteScreen extends StatefulWidget {
  const PickupSupervisorAddRouteScreen({super.key});

  @override
  State<PickupSupervisorAddRouteScreen> createState() =>
      _PickupSupervisorAddRouteScreenState();
}

class _PickupSupervisorAddRouteScreenState
    extends State<PickupSupervisorAddRouteScreen> {
  final _routeNameController = TextEditingController();
  String? _warehouse;
  String? _shift;
  var _warehouseOpen = false;
  var _shiftOpen = false;

  /// Live: the warehouses on this phone and the chosen one's shifts.
  OutboundLiveSession? _session;
  List<_Choice>? _liveWarehouses;
  List<_Choice>? _liveShifts;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = OutboundLiveSession.of(context);
    if (session == null || session == _session) return;
    _session = session;
    session.queries.warehousePicker().then((rows) {
      if (!mounted) return;
      setState(
        () => _liveWarehouses = [
          for (final r in rows)
            _Choice(r['id']! as String, r['name'] as String? ?? ''),
        ],
      );
    });
  }

  Future<void> _loadShifts(String? warehouseId) async {
    final session = _session;
    if (session == null || warehouseId == null) return;
    final rows = await session.queries.warehouseShiftOptions(warehouseId);
    if (!mounted) return;
    setState(
      () => _liveShifts = [
        for (final r in rows)
          _Choice(
            r['id']! as String,
            '${r['name'] ?? ''} · '
            '${formatClock(r['start_time'] as String? ?? '')} – '
            '${formatClock(r['end_time'] as String? ?? '')}',
          ),
      ],
    );
  }

  @override
  void dispose() {
    _routeNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DriverLocalizationScope(
      child: Builder(
        builder: (context) {
          final l10n = DriverLocalizations.of(context);
          final live = _session != null;
          final warehouses = live
              ? [for (final w in _liveWarehouses ?? const <_Choice>[]) w.label]
              : [
                  l10n.addRouteWarehouseAdajan,
                  l10n.addRouteWarehouseVesu,
                  l10n.addRouteWarehouseKatargam,
                  l10n.addRouteWarehousePal,
                  l10n.addRouteWarehouseUdhna,
                ];
          final shifts = live
              ? [for (final s in _liveShifts ?? const <_Choice>[]) s.label]
              : [
                  l10n.addRouteShiftMorningEarly,
                  l10n.addRouteShiftMorningLate,
                  l10n.addRouteShiftFullDay,
                ];
          final enabled =
              _routeNameController.text.trim().isNotEmpty &&
              _warehouse != null &&
              _shift != null;
          return _FlowScaffold(
            screenKey: const Key('supervisor-add-route-step-1'),
            bottom: _PrimaryButton(
              key: const Key('add-route-step1-continue'),
              label: l10n.addRouteContinue,
              enabled: enabled,
              showArrow: true,
              onPressed: () => _openStep2(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FlowBackButton(),
                const SizedBox(height: 24),
                _StepProgress(label: l10n.addRouteStep1, step: 1),
                const SizedBox(height: 24),
                _FieldLabel(label: l10n.addRouteRouteName, required: true),
                const SizedBox(height: 8),
                _TextEntry(
                  key: const Key('add-route-name'),
                  controller: _routeNameController,
                  hint: l10n.addRouteRouteNameHint,
                  // The only typed field here; warehouse and shift are lists.
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 24),
                _FieldLabel(label: l10n.addRouteWarehouse, required: true),
                const SizedBox(height: 8),
                RouteSelectionField(
                  key: const Key('add-route-warehouse'),
                  value: _warehouse,
                  hint: l10n.addRouteSelectWarehouse,
                  expanded: _warehouseOpen,
                  onTap: () => setState(() {
                    _warehouseOpen = !_warehouseOpen;
                    _shiftOpen = false;
                  }),
                ),
                if (_warehouseOpen)
                  RouteRadioOptions(
                    keyPrefix: 'warehouse-option',
                    items: warehouses,
                    selected: _warehouse,
                    onSelected: (value) {
                      setState(() {
                        // A new warehouse has its own shifts.
                        if (value != _warehouse) {
                          _shift = null;
                          _liveShifts = null;
                        }
                        _warehouse = value;
                        _warehouseOpen = false;
                      });
                      _loadShifts(_idOf(_liveWarehouses, value));
                    },
                  ),
                const SizedBox(height: 24),
                _FieldLabel(label: l10n.addRouteShift, required: true),
                const SizedBox(height: 8),
                RouteSelectionField(
                  key: const Key('add-route-shift'),
                  value: _shift,
                  hint: l10n.addRouteSelectShift,
                  expanded: _shiftOpen,
                  onTap: () => setState(() {
                    _shiftOpen = !_shiftOpen;
                    _warehouseOpen = false;
                  }),
                ),
                if (_shiftOpen)
                  RouteRadioOptions(
                    keyPrefix: 'shift-option',
                    items: shifts,
                    selected: _shift,
                    onSelected: (value) => setState(() {
                      _shift = value;
                      _shiftOpen = false;
                    }),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openStep2(BuildContext context) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => PickupSupervisorAddRouteAssignmentScreen(
          routeName: _routeNameController.text.trim(),
          warehouse: _warehouse!,
          shift: _shift!,
          warehouseId: _idOf(_liveWarehouses, _warehouse),
          shiftId: _idOf(_liveShifts, _shift),
        ),
      ),
    );
    if (saved == true && context.mounted) Navigator.pop(context, true);
  }
}

class PickupSupervisorAddRouteAssignmentScreen extends StatefulWidget {
  const PickupSupervisorAddRouteAssignmentScreen({
    super.key,
    required this.routeName,
    required this.warehouse,
    required this.shift,
    this.warehouseId,
    this.shiftId,
  });

  final String routeName;
  final String warehouse;
  final String shift;

  /// Live: the chosen warehouse and shift; null in the design preview.
  final String? warehouseId;
  final String? shiftId;

  @override
  State<PickupSupervisorAddRouteAssignmentScreen> createState() =>
      _PickupSupervisorAddRouteAssignmentScreenState();
}

class _PickupSupervisorAddRouteAssignmentScreenState
    extends State<PickupSupervisorAddRouteAssignmentScreen> {
  final _driverController = TextEditingController();
  final _labourController = TextEditingController();
  // Hired truck: typed details instead of an app driver.
  final _truckNumber = TextEditingController();
  final _transporter = TextEditingController();
  final _hiredDriver = TextEditingController();
  final _hiredPhone = TextEditingController();
  final _capacity = TextEditingController();
  _VehicleOption? _vehicle;
  String? _driver;
  String? _labour;
  var _driverOpen = false;
  var _labourOpen = false;
  var _driverSearch = '';
  var _labourSearch = '';
  final _deactivatedDrivers = <String>{};
  final _deactivatedLabours = <String>{};

  /// Live: the warehouse's vans, drivers and labour from SQLite.
  OutboundLiveSession? _session;
  List<_VehicleOption>? _liveVans;
  List<_Choice>? _liveDrivers;
  List<_Choice>? _liveLabour;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = OutboundLiveSession.of(context);
    final warehouseId = widget.warehouseId;
    if (session == null || session == _session || warehouseId == null) return;
    _session = session;
    _loadLive(session, warehouseId);
  }

  Future<void> _loadLive(OutboundLiveSession session, String id) async {
    final q = session.queries;
    final vans = await q.warehouseVanOptions(id);
    final drivers = await q.warehouseDriverOptions(id);
    final labour = await q.warehouseLabourOptions(id);
    if (!mounted) return;
    setState(() {
      // An empty type shows as "Company truck" (in the picker).
      _liveVans = [
        for (final v in vans)
          _VehicleOption(
            id: v['id']! as String,
            number: v['plate_number'] as String? ?? '',
            type: v['type_name'] as String? ?? '',
            shortType: v['type_name'] as String? ?? '',
            capacityKg: (v['capacity_kg'] as num?)?.toDouble(),
          ),
      ];
      _liveDrivers = _people(drivers, 'user_id');
      _liveLabour = _people(labour, 'id');
    });
  }

  /// Two people with the same name show their number too, so the one tapped is
  /// the one saved.
  static List<_Choice> _people(List<OutboundRow> rows, String idColumn) {
    String text(OutboundRow row, String key) =>
        (row[key] as String?)?.trim() ?? '';
    final names = [for (final row in rows) text(row, 'name')];
    return [
      for (final row in rows)
        _Choice(
          row[idColumn]! as String,
          names.where((n) => n == text(row, 'name')).length > 1
              ? [
                  text(row, 'name'),
                  if (text(row, 'phone').isNotEmpty) '(${text(row, 'phone')})',
                  if (text(row, 'phone').isEmpty) text(row, 'number'),
                ].join(' ').trim()
              : text(row, 'name'),
          altPhone: row['alt_phone'] as String?,
          altPhoneRelation: row['alt_phone_relation'] as String?,
        ),
    ];
  }

  bool get _live => _session != null;

  /// The new route's id: one for this form, however often Save is tapped.
  late final String _routeId = _session!.newId();

  /// Text typed in a search box without choosing anyone is dropped, so a box
  /// never shows a person the route will not have.
  void _dropUnchosen() {
    if (_driver == null) _driverController.clear();
    if (_labour == null) _labourController.clear();
    _driverSearch = '';
    _labourSearch = '';
  }

  @override
  void dispose() {
    _driverController.dispose();
    _labourController.dispose();
    for (final c in [
      _truckNumber,
      _transporter,
      _hiredDriver,
      _hiredPhone,
      _capacity,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DriverLocalizationScope(
      child: Builder(
        builder: (context) {
          final l10n = DriverLocalizations.of(context);
          final drivers = _live
              ? [for (final d in _liveDrivers ?? const <_Choice>[]) d.label]
              : <String>[
                  l10n.addRouteDriverVikram,
                  l10n.addRouteDriverSuresh,
                  l10n.addRouteDriverMahesh,
                  l10n.addRouteDriverRakesh,
                  l10n.addRouteDriverAmit,
                ].where((name) => !_deactivatedDrivers.contains(name)).toList();
          final labours = _live
              ? [for (final l in _liveLabour ?? const <_Choice>[]) l.label]
              : <String>[
                  l10n.addRouteLabourRavi,
                  l10n.addRouteLabourRam,
                  l10n.addRouteLabourRamesh,
                  l10n.addRouteLabourArjun,
                ].where((name) => !_deactivatedLabours.contains(name)).toList();
          final hired = _vehicle?.hired ?? false;
          // Labour is optional; a hired truck needs its number, not a driver.
          final hiredValid =
              ModuleValidators.vehicleNumber(
                    l10n,
                    _truckNumber.text,
                    required: true,
                  ) ==
                  null &&
              ModuleValidators.phone(l10n, _hiredPhone.text) == null &&
              ModuleValidators.positiveInteger(l10n, _capacity.text) == null;
          final enabled =
              _vehicle != null && (hired ? hiredValid : _driver != null);
          return _FlowScaffold(
            screenKey: const Key('supervisor-add-route-step-2'),
            bottom: _PrimaryButton(
              key: const Key('add-route-step2-continue'),
              label: l10n.addRouteContinue,
              enabled: enabled,
              showArrow: true,
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                setState(() {
                  _dropUnchosen();
                  _driverOpen = false;
                  _labourOpen = false;
                });
                _openReview(context);
              },
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FlowBackButton(),
                const SizedBox(height: 24),
                _StepProgress(label: l10n.addRouteStep2, step: 2),
                const SizedBox(height: 24),
                _FieldLabel(label: l10n.addRouteSelectVehicle, required: true),
                const SizedBox(height: 8),
                RouteSelectionField(
                  key: const Key('add-route-vehicle'),
                  value: _vehicle == null
                      ? null
                      : hired
                      ? _vehicle!.number
                      : '${_vehicle!.number}  •  ',
                  valueSuffix: _vehicle == null || hired
                      ? null
                      : _vehicle!.shortType,
                  hint: l10n.addRouteVehicleHint,
                  onTap: () => _showVehiclePicker(context, l10n),
                ),
                if (hired) ..._hiredDetails(l10n),
                if (_vehicle != null &&
                    !hired &&
                    (!_live || _vehicle!.capacityKg != null)) ...[
                  const SizedBox(height: 7),
                  Text(
                    _live
                        ? l10n.arCapacityValue(formatKg(_vehicle!.capacityKg!))
                        : l10n.addRouteCapacity,
                    style: DriverTextStyles.medium14.copyWith(
                      color: DriverColors.primary500,
                    ),
                  ),
                ],
                if (!hired) ...[
                  const SizedBox(height: 24),
                  _FieldLabel(label: l10n.addRouteSelectDriver, required: true),
                  const SizedBox(height: 8),
                  _SearchSelectionField(
                    key: const Key('add-route-driver'),
                    controller: _driverController,
                    hint: l10n.addRouteDriverHint,
                    onTap: () => setState(() {
                      if (_labourOpen) _dropUnchosen();
                      _driverOpen = true;
                      _labourOpen = false;
                    }),
                    onChanged: (value) => setState(() {
                      // Changed text is a new search: nobody is chosen yet.
                      if (value != _driver) _driver = null;
                      _driverSearch = value;
                      _driverOpen = true;
                    }),
                  ),
                  if (_driverOpen)
                    _PersonOptions(
                      keyPrefix: 'driver-option',
                      items: _filtered(drivers, _driverSearch),
                      selected: _driver,
                      emptyTitle: l10n.addRouteDriverNotFound,
                      emptyMessage: _live
                          ? l10n.liveNoDataFound
                          : l10n.addRouteDriverNotFoundHint,
                      addLabel: l10n.addRouteAdd,
                      deactivateLabel: l10n.addRouteDeactivate,
                      onSelected: (value) => setState(() {
                        FocusManager.instance.primaryFocus?.unfocus();
                        _driver = value;
                        _driverController.text = value;
                        _driverOpen = false;
                        _driverSearch = '';
                      }),
                      onAdd: () => _showAddPerson(context, driver: true),
                      onDeactivate: _live
                          ? null
                          : (value) => _showDeactivateDialog(
                              context,
                              person: value,
                              driver: true,
                            ),
                    ),
                ],
                const SizedBox(height: 24),
                _FieldLabel(label: l10n.addRouteSelectLabour),
                const SizedBox(height: 8),
                _SearchSelectionField(
                  key: const Key('add-route-labour'),
                  controller: _labourController,
                  hint: l10n.addRouteLabourHint,
                  onTap: () => setState(() {
                    if (_driverOpen) _dropUnchosen();
                    _labourOpen = true;
                    _driverOpen = false;
                  }),
                  onChanged: (value) => setState(() {
                    // Emptying the box takes the labourer off the route.
                    if (value != _labour) _labour = null;
                    _labourSearch = value;
                    _labourOpen = true;
                  }),
                ),
                if (_labourOpen)
                  _PersonOptions(
                    keyPrefix: 'labour-option',
                    items: _filtered(labours, _labourSearch),
                    // Their second number and whose it is, under the name.
                    detailOf: (label) {
                      final person = _liveLabour
                          ?.where((c) => c.label == label)
                          .firstOrNull;
                      return altPhoneLine(
                        l10n,
                        person?.altPhone,
                        person?.altPhoneRelation,
                      );
                    },
                    selected: _labour,
                    emptyTitle: l10n.addRouteLabourNotFound,
                    emptyMessage: _live
                        ? l10n.liveNoDataFound
                        : l10n.addRouteLabourNotFoundHint,
                    addLabel: l10n.addRouteAdd,
                    deactivateLabel: l10n.addRouteDeactivate,
                    onSelected: (value) => setState(() {
                      FocusManager.instance.primaryFocus?.unfocus();
                      _labour = value;
                      _labourController.text = value;
                      _labourOpen = false;
                      _labourSearch = '';
                    }),
                    onAdd: () => _showAddPerson(context, driver: false),
                    onDeactivate: _live
                        ? null
                        : (value) => _showDeactivateDialog(
                            context,
                            person: value,
                            driver: false,
                          ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// "Hired truck details": typed number, transporter, driver and capacity.
  List<Widget> _hiredDetails(DriverLocalizations l10n) {
    Widget field(
      String label,
      String hint,
      TextEditingController controller,
      String key, {
      bool required = false,
      ModuleInputKind kind = ModuleInputKind.text,
      TextInputAction action = TextInputAction.next,
      String? error,
    }) => Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel(label: label, required: required),
          const SizedBox(height: 8),
          _TextEntry(
            key: Key(key),
            controller: controller,
            hint: hint,
            kind: kind,
            textInputAction: action,
            errorText: error,
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
    return [
      const SizedBox(height: 24),
      Text(
        l10n.arHiredDetails,
        style: DriverTextStyles.semibold16.copyWith(
          color: DriverColors.neutral950,
        ),
      ),
      field(
        l10n.arTruckNumber,
        l10n.arTruckNumberHint,
        _truckNumber,
        'add-route-truck-number',
        required: true,
        kind: ModuleInputKind.vehicle,
        error: _truckNumber.text.trim().isEmpty
            ? null
            : ModuleValidators.vehicleNumber(l10n, _truckNumber.text),
      ),
      field(
        l10n.arTransporter,
        l10n.arTransporterHint,
        _transporter,
        'add-route-transporter',
      ),
      field(
        l10n.arDriverName,
        l10n.arDriverNameHint,
        _hiredDriver,
        'add-route-hired-driver',
        kind: ModuleInputKind.name,
      ),
      field(
        l10n.arDriverPhone,
        l10n.arDriverPhoneHint,
        _hiredPhone,
        'add-route-hired-phone',
        kind: ModuleInputKind.phone,
        error: ModuleValidators.phone(l10n, _hiredPhone.text),
      ),
      field(
        l10n.arCapacityKg,
        l10n.arCapacityHint,
        _capacity,
        'add-route-capacity',
        kind: ModuleInputKind.integer,
        // Last typed field before the labour search.
        action: TextInputAction.done,
        error: ModuleValidators.positiveInteger(
          l10n,
          _capacity.text,
          positiveMessage: l10n.vlCapacityPositive,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        l10n.arHiredNote,
        style: DriverTextStyles.medium12.copyWith(
          color: DriverColors.neutral600,
        ),
      ),
    ];
  }

  List<String> _filtered(List<String> values, String query) {
    if (query.trim().isEmpty) return values;
    return values
        .where((value) => value.toLowerCase().contains(query.toLowerCase()))
        .toList(growable: false);
  }

  Future<void> _showVehiclePicker(
    BuildContext context,
    DriverLocalizations l10n,
  ) async {
    final options = [
      if (_live)
        for (final van in _liveVans ?? const <_VehicleOption>[])
          van.type.isNotEmpty
              ? van
              : _VehicleOption(
                  id: van.id,
                  number: van.number,
                  type: l10n.addRouteCompanyTruck,
                  shortType: l10n.addRouteCompanyTruck,
                  capacityKg: van.capacityKg,
                )
      else ...[
        _VehicleOption(
          number: l10n.addRouteVehicleCompany1001,
          type: l10n.addRouteCompanyTruck,
          shortType: l10n.addRouteCompanyTruck,
        ),
        _VehicleOption(
          number: l10n.addRouteVehicleCompany1234,
          type: l10n.addRouteCompanyTruck,
          shortType: l10n.addRouteCompanyTruck,
        ),
      ],
      _VehicleOption(
        number: l10n.arHiredTruck,
        type: l10n.arHiredTruckHint,
        shortType: l10n.arHiredTruck,
        hired: true,
      ),
    ];
    final result = await showModuleSheet<_VehicleOption>(
      context,
      builder: (_) => DriverLocalizationScope(
        child: _VehiclePicker(
          options: options,
          noVans: _live && (_liveVans?.isEmpty ?? true),
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        // The crew belongs to the warehouse, not to the van: it stays.
        _dropUnchosen();
        _vehicle = result;
        _driverOpen = false;
        _labourOpen = false;
      });
    }
  }

  Future<void> _showAddPerson(
    BuildContext context, {
    required bool driver,
  }) async {
    final session = _session;
    final warehouseId = widget.warehouseId;
    final added = await showDialog<Object>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .6),
      builder: (_) => DriverLocalizationScope(
        child: _AddPersonDialog(
          driver: driver,
          // Live: added to the warehouse chosen in Step 1.
          session: session,
          warehouseId: warehouseId,
          warehouse: widget.warehouse,
        ),
      ),
    );
    if (added is _Choice && session != null && warehouseId != null) {
      await _loadLive(session, warehouseId);
      if (!mounted) return;
      setState(() {
        // Listed at once, even before the sync brings the row.
        final list = [...?(driver ? _liveDrivers : _liveLabour)];
        if (!list.any((c) => c.id == added.id)) list.add(added);
        if (driver) {
          _liveDrivers = list;
          _driver = added.label;
          _driverController.text = added.label;
          _driverSearch = '';
          _driverOpen = false;
        } else {
          _liveLabour = list;
          _labour = added.label;
          _labourController.text = added.label;
          _labourSearch = '';
          _labourOpen = false;
        }
      });
      return;
    }
    if (added == true && context.mounted) {
      final l10n = DriverLocalizations.of(context);
      setState(() {
        if (driver) {
          _driver = l10n.addRouteDriverVikram;
          _driverController.text = _driver!;
          _driverSearch = '';
          _driverOpen = false;
        } else {
          _labour = l10n.addRouteLabourRavi;
          _labourController.text = _labour!;
          _labourSearch = '';
          _labourOpen = false;
        }
      });
    }
  }

  Future<void> _showDeactivateDialog(
    BuildContext context, {
    required String person,
    required bool driver,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .6),
      builder: (_) => const DriverLocalizationScope(child: _DeactivateDialog()),
    );
    if (confirmed == true && context.mounted) {
      setState(() {
        if (driver) {
          _deactivatedDrivers.add(person);
          if (_driver == person) {
            _driver = null;
            _driverController.clear();
          }
          _driverSearch = '';
          _driverOpen = true;
        } else {
          _deactivatedLabours.add(person);
          if (_labour == person) {
            _labour = null;
            _labourController.clear();
          }
          _labourSearch = '';
          _labourOpen = true;
        }
      });
    }
  }

  Future<void> _openReview(BuildContext context) async {
    final l10n = DriverLocalizations.of(context);
    final hired = _vehicle!.hired;
    String typed(TextEditingController c) => c.text.trim();
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => _PickupSupervisorAddRouteReviewScreen(
          routeName: widget.routeName,
          warehouse: widget.warehouse,
          shift: widget.shift,
          vehicle: hired
              ? _VehicleOption(
                  number: typed(_truckNumber),
                  type: typed(_transporter),
                  shortType: typed(_transporter).isEmpty
                      ? l10n.arHiredTruck
                      : typed(_transporter),
                  hired: true,
                )
              : _vehicle!,
          capacity: hired
              ? (typed(_capacity).isEmpty
                    ? null
                    : l10n.arCapacityValue(typed(_capacity)))
              : !_live
              ? l10n.addRouteCapacity
              : _vehicle!.capacityKg == null
              ? null
              : l10n.arCapacityValue(formatKg(_vehicle!.capacityKg!)),
          driver: hired
              ? (typed(_hiredDriver).isEmpty
                    ? l10n.rdLabourNone
                    : typed(_hiredPhone).isEmpty
                    ? typed(_hiredDriver)
                    : '${typed(_hiredDriver)} (${typed(_hiredPhone)})')
              : _driver!,
          labour: _labour ?? l10n.rdLabourNone,
          save: _session == null
              ? null
              : (session) => session.change(
                  () => session.writes.saveRoute(
                    id: _routeId,
                    name: widget.routeName,
                    warehouseId: widget.warehouseId!,
                    shiftId: widget.shiftId!,
                    // Pickup points are added from Unassigned.
                    sourceIds: const [],
                    vehicleId: hired ? null : _vehicle!.id,
                    driverId: hired ? null : _idOf(_liveDrivers, _driver),
                    labourId: _idOf(_liveLabour, _labour),
                    rented: hired
                        ? RentedVehicle(
                            vehicleNumber: typed(_truckNumber),
                            transporterName: _orNull(typed(_transporter)),
                            driverName: _orNull(typed(_hiredDriver)),
                            driverPhone: _orNull(typed(_hiredPhone)),
                            capacityKg: double.tryParse(typed(_capacity)),
                          )
                        : null,
                  ),
                ),
        ),
      ),
    );
    if (saved == true && context.mounted) Navigator.pop(context, true);
  }

  static String? _orNull(String value) => value.isEmpty ? null : value;
}

class _PickupSupervisorAddRouteReviewScreen extends StatefulWidget {
  const _PickupSupervisorAddRouteReviewScreen({
    required this.routeName,
    required this.warehouse,
    required this.shift,
    required this.vehicle,
    required this.driver,
    required this.labour,
    this.capacity,
    this.save,
  });

  /// Live: queues the route (`PUT /pickup-routes/{id}`); null: the design.
  final Future<void> Function(OutboundLiveSession session)? save;

  final String routeName;
  final String warehouse;
  final String shift;
  final _VehicleOption vehicle;

  /// "Capacity 3000 KG"; null hides the line (hired truck left blank).
  final String? capacity;
  final String driver;
  final String labour;

  @override
  State<_PickupSupervisorAddRouteReviewScreen> createState() =>
      _PickupSupervisorAddRouteReviewScreenState();
}

class _PickupSupervisorAddRouteReviewScreenState
    extends State<_PickupSupervisorAddRouteReviewScreen> {
  /// Saving, or saved and closing: a second tap does nothing.
  var _saving = false;

  @override
  Widget build(BuildContext context) {
    return DriverLocalizationScope(
      child: Builder(
        builder: (context) {
          final l10n = DriverLocalizations.of(context);
          return _FlowScaffold(
            screenKey: const Key('supervisor-add-route-review'),
            bottom: _PrimaryButton(
              key: const Key('add-route-save'),
              label: l10n.addRouteAddToRoute,
              enabled: !_saving,
              onPressed: () => _save(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FlowBackButton(),
                const SizedBox(height: 24),
                _ReviewCard(
                  rows: [
                    (l10n.addRouteRouteName, widget.routeName),
                    (l10n.addRouteShift, widget.shift),
                    (l10n.addRouteWarehouse, widget.warehouse),
                    (
                      l10n.addRouteVehicleLabel,
                      [
                        '${widget.vehicle.number}  (${widget.vehicle.shortType})',
                        ?widget.capacity,
                      ].join('\n'),
                    ),
                    (l10n.addRouteDriverWord, widget.driver),
                    (l10n.addRouteLabourWord, widget.labour),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _save(BuildContext context) async {
    final session = OutboundLiveSession.of(context);
    final save = widget.save;
    if (_saving) return;
    setState(() => _saving = true);
    if (save == null || session == null) {
      _saved(context);
      return;
    }
    try {
      await save(session);
    } on LocalWriteValidationException catch (error) {
      if (!context.mounted) return;
      setState(() => _saving = false);
      ModuleToast.show(
        context,
        kind: ModuleToastKind.error,
        title: DriverLocalizations.of(context).toastRouteNotSaved,
        message: error.message,
      );
      return;
    }
    if (context.mounted) _saved(context);
  }

  /// Back to Your Routes, with the toast over it.
  void _saved(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    ModuleToast.show(
      context,
      kind: ModuleToastKind.success,
      title: l10n.addRouteSavedTitle,
      message: l10n.addRouteSavedSubtitle(widget.routeName),
    );
    Navigator.pop(context, true);
  }
}

class _FlowScaffold extends StatelessWidget {
  const _FlowScaffold({
    required this.screenKey,
    required this.child,
    required this.bottom,
  });

  final Key screenKey;
  final Widget child;
  final Widget bottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: screenKey,
      backgroundColor: DriverColors.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: DriverLayout.page(
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            child: child,
          ),
        ),
      ),
      bottomNavigationBar: DriverLayout.centered(
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 10),
          child: bottom,
        ),
      ),
    );
  }
}

class _FlowBackButton extends StatelessWidget {
  const _FlowBackButton();

  @override
  Widget build(BuildContext context) {
    // The flow's title beside the button, as on the module's other screens.
    return Row(
      children: [
        _button(context),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            DriverLocalizations.of(context).uxAddRouteTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DriverTextStyles.semibold20.copyWith(
              color: DriverColors.neutral950,
            ),
          ),
        ),
      ],
    );
  }

  Widget _button(BuildContext context) {
    return Material(
      color: DriverColors.primary500,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: const Key('add-route-back'),
        onTap: () => Navigator.maybePop(context),
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: SvgPicture.asset(
              'assets/icons/driver_labour/back.svg',
              package: _assetPackage,
              width: 20,
              height: 20,
            ),
          ),
        ),
      ),
    );
  }
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.label, required this.step});

  final String label;
  final int step;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: DriverTextStyles.medium12.copyWith(
            color: DriverColors.neutral600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _ProgressSegment(active: true)),
            const SizedBox(width: 4),
            Expanded(child: _ProgressSegment(active: step == 2)),
          ],
        ),
      ],
    );
  }
}

class _ProgressSegment extends StatelessWidget {
  const _ProgressSegment({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 5,
      decoration: BoxDecoration(
        color: active ? DriverColors.primary500 : DriverColors.cool300,
        borderRadius: BorderRadius.circular(25),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: label,
        children: required
            ? const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: DriverColors.red600),
                ),
              ]
            : const [],
      ),
      style: DriverTextStyles.medium14.copyWith(color: DriverColors.neutral950),
    );
  }
}

class _TextEntry extends StatelessWidget {
  const _TextEntry({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
    this.kind = ModuleInputKind.text,
    this.textInputAction = TextInputAction.next,
    this.errorText,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ModuleInputKind kind;
  final TextInputAction textInputAction;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return ModuleFieldError(
      errorText: errorText,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: ModuleInputRules.keyboard(kind),
        textCapitalization: ModuleInputRules.capitalization(kind),
        inputFormatters: ModuleInputRules.formatters(kind),
        textInputAction: textInputAction,
        style: DriverTextStyles.regular14.copyWith(
          color: DriverColors.neutral950,
        ),
        decoration: _inputDecoration(hint, error: errorText != null),
      ),
    );
  }
}

InputDecoration _inputDecoration(
  String hint, {
  Widget? suffixIcon,
  bool error = false,
}) => InputDecoration(
  hintText: hint,
  hintStyle: DriverTextStyles.regular14.copyWith(color: DriverColors.cool500),
  suffixIcon: suffixIcon,
  filled: true,
  fillColor: DriverColors.neutral50,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  constraints: const BoxConstraints(minHeight: 55),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: error ? DriverColors.red600 : _fieldBorder),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(
      color: error ? DriverColors.red600 : DriverColors.primary500,
    ),
  ),
);

/// The dropdown field of Add a new route (also the Warehouse field of Add
/// New Driver / Labour).
class RouteSelectionField extends StatelessWidget {
  const RouteSelectionField({
    super.key,
    required this.value,
    required this.hint,
    required this.onTap,
    this.expanded = false,
    this.valueSuffix,
    this.error = false,
  });

  /// Red border, as the text fields: the caller shows the words under it.
  final bool error;

  /// Grey text after [value] ("Company Truck").
  final String? valueSuffix;
  final String? value;
  final String hint;
  final VoidCallback onTap;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DriverColors.neutral50,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () {
          // Choosing from a list: the keyboard of the field before closes.
          FocusManager.instance.primaryFocus?.unfocus();
          onTap();
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 55,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(
              color: error ? DriverColors.red600 : _fieldBorder,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: value ?? hint,
                    children: [
                      if (valueSuffix != null)
                        TextSpan(
                          text: valueSuffix,
                          style: const TextStyle(color: DriverColors.cool500),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DriverTextStyles.regular14.copyWith(
                    color: value == null
                        ? DriverColors.cool500
                        : DriverColors.neutral950,
                  ),
                ),
              ),
              Transform.rotate(
                angle: expanded ? -1.5708 : 1.5708,
                child: SvgPicture.asset(
                  '$_iconRoot/dropdown.svg',
                  package: _assetPackage,
                  width: 24,
                  height: 24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchSelectionField extends StatelessWidget {
  const _SearchSelectionField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onTap,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final VoidCallback onTap;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onTap: onTap,
      onChanged: onChanged,
      // The names open under the field: scrolls them above the keyboard.
      scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 240),
      textInputAction: TextInputAction.search,
      textCapitalization: TextCapitalization.words,
      style: DriverTextStyles.regular14.copyWith(
        color: DriverColors.neutral950,
      ),
      decoration: _inputDecoration(
        hint,
        suffixIcon: Padding(
          padding: const EdgeInsets.all(15),
          child: SvgPicture.asset(
            'assets/icons/driver_labour/search.svg',
            package: _assetPackage,
            width: 24,
            height: 24,
          ),
        ),
      ),
    );
  }
}

/// The options opened under a [RouteSelectionField].
class RouteRadioOptions extends StatelessWidget {
  const RouteRadioOptions({
    super.key,
    required this.keyPrefix,
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final String keyPrefix;
  final List<String> items;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    // A small gap below the field so the list doesn't touch it.
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: DriverColors.neutral50,
        border: Border.all(color: _fieldBorder),
        borderRadius: BorderRadius.circular(10),
      ),
      child: items.isEmpty
          ? Padding(
              key: Key('$keyPrefix-empty'),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                l10n.liveNoDataFound,
                textAlign: TextAlign.center,
                style: DriverTextStyles.medium14.copyWith(
                  color: DriverColors.neutral600,
                ),
              ),
            )
          : Column(
              children: List.generate(
                items.length,
                (index) => InkWell(
                  key: Key('$keyPrefix-$index'),
                  onTap: () => onSelected(items[index]),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        _RadioMark(selected: selected == items[index]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            items[index],
                            style: DriverTextStyles.regular14.copyWith(
                              color: DriverColors.neutral950,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: DriverColors.neutral50,
        border: Border.all(color: DriverColors.neutral400),
        shape: BoxShape.circle,
      ),
      child: selected
          ? const DecoratedBox(
              decoration: BoxDecoration(
                color: DriverColors.primary500,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }
}

class _PersonOptions extends StatelessWidget {
  const _PersonOptions({
    required this.keyPrefix,
    required this.items,
    required this.selected,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.addLabel,
    required this.deactivateLabel,
    required this.onSelected,
    this.onAdd,
    this.onDeactivate,
    this.detailOf,
  });

  /// A second line under a name; null for none.
  final String? Function(String)? detailOf;

  final String keyPrefix;
  final List<String> items;
  final String? selected;
  final String emptyTitle;
  final String emptyMessage;
  final String addLabel;
  final String deactivateLabel;
  final ValueChanged<String> onSelected;

  /// Null hides Deactivate (live: that is made in Drivers & Labour).
  final VoidCallback? onAdd;
  final ValueChanged<String>? onDeactivate;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      // A small gap below the search field so the list doesn't touch it.
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: DriverColors.neutral50,
        border: Border.all(color: _fieldBorder),
        borderRadius: BorderRadius.circular(10),
      ),
      child: items.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    emptyTitle,
                    style: DriverTextStyles.semibold18.copyWith(
                      color: DriverColors.neutral950,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    emptyMessage,
                    textAlign: TextAlign.center,
                    style: DriverTextStyles.regular14.copyWith(
                      color: DriverColors.neutral600,
                    ),
                  ),
                  if (onAdd != null) ...[
                    const SizedBox(height: 16),
                    _PrimaryButton(
                      key: Key('$keyPrefix-add'),
                      label: addLabel,
                      enabled: true,
                      leadingAsset: '$_iconRoot/add.svg',
                      onPressed: onAdd!,
                    ),
                  ],
                ],
              ),
            )
          : ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 205),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                shrinkWrap: true,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final value = items[index];
                  return Container(
                    color: selected == value ? DriverColors.primary100 : null,
                    child: InkWell(
                      key: Key('$keyPrefix-$index'),
                      onTap: () => onSelected(value),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            _RadioMark(selected: selected == value),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    value,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: DriverTextStyles.regular14.copyWith(
                                      color: DriverColors.neutral950,
                                    ),
                                  ),
                                  if (detailOf?.call(value) case final detail?)
                                    Text(
                                      detail,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: DriverTextStyles.medium12.copyWith(
                                        color: DriverColors.neutral600,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (onDeactivate != null)
                              PopupMenuButton<_PersonAction>(
                                key: Key('$keyPrefix-edit-$index'),
                                padding: EdgeInsets.zero,
                                tooltip: '',
                                position: PopupMenuPosition.over,
                                constraints: const BoxConstraints(),
                                menuPadding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(color: _fieldBorder),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                onSelected: (action) {
                                  if (action == _PersonAction.deactivate) {
                                    onDeactivate!(value);
                                  }
                                },
                                itemBuilder: (_) => [
                                  PopupMenuItem<_PersonAction>(
                                    key: Key('$keyPrefix-deactivate-$index'),
                                    value: _PersonAction.deactivate,
                                    height: 44,
                                    child: Text(
                                      deactivateLabel,
                                      style: DriverTextStyles.medium14.copyWith(
                                        color: DriverColors.red600,
                                      ),
                                    ),
                                  ),
                                ],
                                child: SvgPicture.asset(
                                  '$_iconRoot/edit.svg',
                                  package: _assetPackage,
                                  width: 20,
                                  height: 20,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

enum _PersonAction { deactivate }

class _VehiclePicker extends StatelessWidget {
  const _VehiclePicker({required this.options, this.noVans = false});

  final List<_VehicleOption> options;

  /// Live: the warehouse has no vans on this phone ("No data found" above
  /// the hired truck).
  final bool noVans;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            DriverLocalizations.of(context).addRouteSelectVehicle,
            style: DriverTextStyles.semibold18.copyWith(
              color: DriverColors.neutral950,
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (noVans) ...[
          Text(
            DriverLocalizations.of(context).liveNoDataFound,
            key: const Key('vehicle-options-empty'),
            textAlign: TextAlign.center,
            style: DriverTextStyles.medium14.copyWith(
              color: DriverColors.neutral600,
            ),
          ),
          const SizedBox(height: 12),
        ],
        ...List.generate(
          options.length,
          (index) => Padding(
            padding: EdgeInsets.only(
              bottom: index == options.length - 1 ? 0 : 10,
            ),
            child: Material(
              color: DriverColors.neutral50,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                key: Key('vehicle-option-$index'),
                onTap: () => Navigator.pop(context, options[index]),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: _fieldBorder),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: options[index].hired
                              ? DriverColors.orangeLight
                              : DriverColors.primary100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: SvgPicture.asset(
                          options[index].hired
                              ? '$_iconRoot/truck_rental.svg'
                              : '$_iconRoot/truck_company.svg',
                          package: _assetPackage,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              options[index].number,
                              style: DriverTextStyles.semibold14.copyWith(
                                color: DriverColors.neutral950,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              options[index].type,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: DriverTextStyles.medium12.copyWith(
                                color: DriverColors.neutral600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddPersonDialog extends StatefulWidget {
  const _AddPersonDialog({
    required this.driver,
    this.session,
    this.warehouseId,
    this.warehouse = '',
  });

  final bool driver;

  /// Live: the person is saved online to this warehouse.
  final OutboundLiveSession? session;
  final String? warehouseId;
  final String warehouse;

  @override
  State<_AddPersonDialog> createState() => _AddPersonDialogState();
}

class _AddPersonDialogState extends State<_AddPersonDialog> {
  static const _driverPhotoRecoveryId = 'supervisor.route.add_driver';
  static const _idProofRecoveryId = 'supervisor.route.add_driver.id_proof';

  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _aadhaarController = TextEditingController();

  /// A labourer's second number and whose it is.
  final _alt = AltPhoneDraft();
  var _submitted = false;

  /// The server's refusal of the second number, under its field.
  String? _altRefused;
  XFile? _photo;
  XFile? _idProof;
  var _restoredPhoto = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.driver || _restoredPhoto) return;
    _restoredPhoto = true;
    unawaited(_restorePhoto());
  }

  Future<void> _restorePhoto() async {
    final recover = DriverPhotoCaptureScope.of(context).recover;
    if (recover == null) return;
    final photo = await recover(_driverPhotoRecoveryId);
    if (photo != null && mounted) setState(() => _photo = photo);
    final idProof = await recover(_idProofRecoveryId);
    if (idProof != null && mounted) setState(() => _idProof = idProof);
  }

  Future<void> _captureIdProof() async {
    final photo = await DriverPhotoCaptureScope.of(context).capture(
      context,
      recoveryId: _idProofRecoveryId,
      title: DriverLocalizations.of(context).dlIdProofPhoto,
    );
    if (photo != null && mounted) setState(() => _idProof = photo);
  }

  Future<void> _capturePhoto() async {
    final l10n = DriverLocalizations.of(context);
    final photo = await DriverPhotoCaptureScope.of(context).capture(
      context,
      recoveryId: _driverPhotoRecoveryId,
      title: l10n.addRouteCapturePhoto,
    );
    if (photo != null && mounted) setState(() => _photo = photo);
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (_saving) return;
    final l10n = DriverLocalizations.of(context);
    setState(() => _submitted = true);
    final altValid =
        widget.driver ||
        (_alt.numberError(l10n, own: _mobileController.text) == null &&
            _alt.relationError(l10n) == null);
    if (_formKey.currentState?.validate() != true || !altValid) return;
    if (widget.session == null || widget.warehouseId == null) {
      Navigator.pop(context, true);
      return;
    }
    unawaited(_saveLive());
  }

  bool _saving = false;

  /// The server's refusal, shown above the buttons.
  String? _error;

  /// `PUT /warehouse-drivers/{id}` or `/warehouse-labour/{id}` (online).
  Future<void> _saveLive() async {
    final session = widget.session!;
    final l10n = DriverLocalizations.of(context);
    setState(() {
      _saving = true;
      _error = null;
      _altRefused = null;
    });
    final api = WarehousePersonApi.create();
    final id = session.newId();
    final name = _fullNameController.text.trim();
    final mobile = _mobileController.text.trim();
    final idNumber = _aadhaarController.text.trim();
    try {
      final photo = _photo;
      final idProof = _idProof;
      await api.save(
        kind: widget.driver ? DriverLabourKind.driver : DriverLabourKind.labour,
        id: id,
        warehouseId: widget.warehouseId!,
        name: name,
        phone: mobile.isEmpty ? null : mobile,
        altPhone: widget.driver || _alt.isEmpty ? null : _alt.phone,
        altPhoneRelation: widget.driver ? null : _alt.relation,
        idNumber: idNumber.isEmpty ? null : idNumber,
        photoUrl: photo == null ? null : await api.uploadPhoto(photo.path),
        idProofUrl: idProof == null
            ? null
            : await api.uploadPhoto(idProof.path),
      );
    } on WarehousePersonException catch (error) {
      // Refused for the warehouse: the phone's list of them is old.
      if (error.field == 'warehouseId') {
        unawaited(session.syncNow().catchError((_) {}));
      }
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (error.field == 'altPhone') {
          _altRefused = error.message;
        } else {
          _error = error.message;
        }
      });
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = l10n.liveSaveFailedTryAgain;
      });
      return;
    }
    await session.syncNow().catchError((_) {});
    if (!mounted) return;
    Navigator.pop(
      context,
      _Choice(
        id,
        name,
        altPhone: _alt.isEmpty ? null : _alt.phone,
        altPhoneRelation: _alt.relation,
      ),
    );
  }

  String? _validateName(String? value, DriverLocalizations l10n) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return l10n.addRouteFullNameRequired;
    if (name.length < 2) return l10n.addRouteFullNameMinLength;
    return null;
  }

  String? _validateMobile(String? value, DriverLocalizations l10n) {
    final mobile = value?.trim() ?? '';
    if (mobile.isEmpty) {
      return widget.driver ? l10n.addRouteMobileRequired : null;
    }
    return RegExp(r'^[6-9][0-9]{9}$').hasMatch(mobile)
        ? null
        : l10n.addRouteMobileInvalid;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _mobileController.dispose();
    _aadhaarController.dispose();
    _alt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return Dialog(
      key: Key(widget.driver ? 'add-driver-dialog' : 'add-labour-dialog'),
      backgroundColor: DriverColors.neutral50,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 335,
          maxHeight: MediaQuery.sizeOf(context).height - 40,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16,
            24,
            16,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  // Live: the title names the warehouse; there is no field.
                  widget.session != null
                      ? TextSpan(
                          text: widget.driver
                              ? l10n.dlAddDriverTo(widget.warehouse)
                              : l10n.dlAddLabourTo(widget.warehouse),
                        )
                      : TextSpan(
                          text: l10n.addRouteAddNewDriverPrefix,
                          children: [
                            TextSpan(
                              text: widget.driver
                                  ? l10n.addRouteDriverWord
                                  : l10n.addRouteLabourWord,
                              style: const TextStyle(
                                color: DriverColors.primary500,
                              ),
                            ),
                          ],
                        ),
                  textAlign: TextAlign.center,
                  style: DriverTextStyles.bold20.copyWith(
                    color: DriverColors.neutral950,
                  ),
                ),
                const SizedBox(height: 24),
                Align(
                  alignment: Alignment.centerLeft,
                  child: _FieldLabel(
                    label: l10n.addRouteFullName,
                    required: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const Key('add-person-name'),
                  controller: _fullNameController,
                  textCapitalization: TextCapitalization.words,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  maxLength: 255,
                  buildCounter: _hideCounter,
                  validator: (value) => _validateName(value, l10n),
                  decoration: _inputDecoration(l10n.addRouteFullNameHint),
                ),
                const SizedBox(height: 24),
                Align(
                  alignment: Alignment.centerLeft,
                  child: _FieldLabel(
                    label: l10n.addRouteMobileNumber,
                    required: widget.driver,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 55,
                      width: 55,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(color: _fieldBorder),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        l10n.addRouteCountryCode,
                        style: DriverTextStyles.regular14,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextFormField(
                        key: const Key('add-person-mobile'),
                        controller: _mobileController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        validator: (value) => _validateMobile(value, l10n),
                        decoration: _inputDecoration(
                          l10n.addRouteMobileNumberHint,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!widget.driver) ...[
                  const SizedBox(height: 24),
                  // The mobile is part of the check (not the same number).
                  ListenableBuilder(
                    listenable: Listenable.merge([_mobileController, _alt]),
                    builder: (_, _) => AltPhoneFields(
                      draft: _alt,
                      numberError: _submitted
                          ? _alt.numberError(
                                  l10n,
                                  own: _mobileController.text,
                                ) ??
                                _altRefused
                          : null,
                      relationError: _submitted
                          ? _alt.relationError(l10n)
                          : null,
                    ),
                  ),
                ],
                if (widget.driver) ...[
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _FieldLabel(label: l10n.dlIdNumberLabel),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const Key('add-person-id-number'),
                    controller: _aadhaarController,
                    maxLength: 100,
                    buildCounter: _hideCounter,
                    keyboardType: ModuleInputRules.keyboard(
                      ModuleInputKind.idNumber,
                    ),
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.done,
                    validator: (value) =>
                        ModuleValidators.idNumber(l10n, value),
                    decoration: _inputDecoration(l10n.dlIdNumberHint),
                  ),
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _FieldLabel(label: l10n.dlProfilePhotoLabel),
                  ),
                  const SizedBox(height: 8),
                  // One photo: the add square beside it retakes (replaces)
                  // it, as tapping the old field did.
                  AppPhotoCapture(
                    captureKey: const Key('add-driver-capture-photo'),
                    label: l10n.addRouteCapturePhoto,
                    onCapture: _capturePhoto,
                    photos: [
                      if (_photo case final photo?)
                        AppCapturedPhoto(
                          image: FileImage(File(photo.path)),
                          onTap: () => DriverPhotoPreviewDialog.show(
                            context,
                            photo.path,
                          ),
                          removeKey: const Key('remove-driver-photo'),
                          onRemove: () => setState(() => _photo = null),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _FieldLabel(label: l10n.dlIdProofPhoto),
                  ),
                  const SizedBox(height: 8),
                  AppPhotoCapture(
                    captureKey: const Key('add-driver-capture-id-proof'),
                    label: l10n.addRouteCapturePhoto,
                    onCapture: _captureIdProof,
                    photos: [
                      if (_idProof case final photo?)
                        AppCapturedPhoto(
                          image: FileImage(File(photo.path)),
                          onTap: () => DriverPhotoPreviewDialog.show(
                            context,
                            photo.path,
                          ),
                          removeKey: const Key('remove-driver-id-proof'),
                          onRemove: () => setState(() => _idProof = null),
                        ),
                    ],
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    key: const Key('add-person-error'),
                    textAlign: TextAlign.center,
                    style: DriverTextStyles.medium12.copyWith(
                      color: DriverColors.red600,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                _DialogActions(
                  cancelLabel: l10n.addRouteCancel,
                  saveLabel: l10n.addRouteSaveSelect,
                  onCancel: () => Navigator.pop(context, false),
                  onSave: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _hideCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) => null;
}

class _DialogActions extends StatelessWidget {
  const _DialogActions({
    required this.cancelLabel,
    required this.saveLabel,
    required this.onCancel,
    required this.onSave,
  });

  final String cancelLabel;
  final String saveLabel;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 270;
        final cancel = _SecondaryButton(
          label: cancelLabel,
          onPressed: onCancel,
        );
        final save = _PrimaryButton(
          key: const Key('save-add-person'),
          label: saveLabel,
          enabled: true,
          onPressed: onSave,
        );
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [save, const SizedBox(height: 10), cancel],
          );
        }
        return Row(
          children: [
            Expanded(child: cancel),
            const SizedBox(width: 12),
            Expanded(child: save),
          ],
        );
      },
    );
  }
}

class _DeactivateDialog extends StatelessWidget {
  const _DeactivateDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return Dialog(
      key: const Key('deactivate-person-dialog'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.addRouteDeactivateTitle,
              style: DriverTextStyles.bold24.copyWith(
                color: DriverColors.neutral950,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.addRouteDeactivateMessage,
              textAlign: TextAlign.center,
              style: DriverTextStyles.medium14.copyWith(
                color: DriverColors.neutral600,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _SecondaryButton(
                    label: l10n.addRouteCancel,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: FilledButton(
                      key: const Key('confirm-deactivate'),
                      onPressed: () => Navigator.pop(context, true),
                      style: FilledButton.styleFrom(
                        backgroundColor: DriverColors.red500,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        l10n.addRouteYes,
                        style: DriverTextStyles.bold16.copyWith(
                          color: DriverColors.neutral50,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Everything about the new route in one card: a small label over each value.
class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: DriverColors.neutral50,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: DriverColors.shadow,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, (label, value)) in rows.indexed) ...[
            if (index > 0)
              const Divider(
                height: 1,
                thickness: 1,
                color: DriverColors.cool200,
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: DriverTextStyles.medium12.copyWith(
                      color: DriverColors.neutral600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: DriverTextStyles.semibold14.copyWith(
                      color: DriverColors.neutral950,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    super.key,
    required this.label,
    required this.enabled,
    required this.onPressed,
    this.showArrow = false,
    this.leadingAsset,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;
  final bool showArrow;
  final String? leadingAsset;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 2),
          backgroundColor: DriverColors.primary500,
          disabledBackgroundColor: DriverColors.neutral400,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingAsset != null) ...[
              SvgPicture.asset(
                leadingAsset!,
                package: _assetPackage,
                width: 24,
                height: 24,
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: DriverTextStyles.bold16.copyWith(
                  color: DriverColors.neutral50,
                ),
              ),
            ),
            if (showArrow) ...[
              const SizedBox(width: 8),
              SvgPicture.asset(
                '$_iconRoot/forward.svg',
                package: _assetPackage,
                width: 20,
                height: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: DriverColors.cool200,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: DriverTextStyles.semibold16.copyWith(
            color: DriverColors.neutral950,
          ),
        ),
      ),
    );
  }
}

class _VehicleOption {
  const _VehicleOption({
    required this.number,
    required this.type,
    required this.shortType,
    this.hired = false,
    this.id,
    this.capacityKg,
  });
  final String number;
  final String type;
  final String shortType;
  final bool hired;

  /// Live: `outbound_vehicles.id` and its capacity.
  final String? id;
  final double? capacityKg;
}

/// A live choice: the row's id and what the list shows.
class _Choice {
  const _Choice(this.id, this.label, {this.altPhone, this.altPhoneRelation});
  final String id;
  final String label;

  /// A labourer's second number and whose it is (a code).
  final String? altPhone;
  final String? altPhoneRelation;
}

String? _idOf(List<_Choice>? choices, String? label) {
  if (choices == null || label == null) return null;
  for (final c in choices) {
    if (c.label == label) return c.id;
  }
  return null;
}
