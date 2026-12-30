import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/utils/input_validators.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/utils/uuid_generator.dart';
import 'package:eerl_app/core/utils/vehicle_registration_number.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/shared/widgets/app_confirmation_dialog.dart';
import 'package:eerl_app/shared/widgets/app_labeled_dropdown.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import '../model/d2d_vehicle_item.dart';
import '../widgets/d2d_vehicle_card.dart';
import '../widgets/d2d_vehicle_details_card.dart';
import '../widgets/d2d_vehicle_form.dart';
import '../widgets/d2d_vehicle_segmented_control.dart';
import 'package:eerl_app/core/theme/app_layout.dart';

class D2dVehicleManagementScreen extends StatefulWidget {
  const D2dVehicleManagementScreen({
    super.key,
    this.loadCenters,
    this.loadActiveCenterId,
    this.loadVehicles,
  });

  final Future<List<CenterModel>> Function()? loadCenters;
  final Future<String?> Function()? loadActiveCenterId;
  final Future<List<VehicleModel>> Function(String centerId)? loadVehicles;

  @override
  State<D2dVehicleManagementScreen> createState() =>
      _D2dVehicleManagementScreenState();
}

class _D2dVehicleManagementScreenState
    extends State<D2dVehicleManagementScreen> {
  final _searchController = TextEditingController();
  final _vehicleNumberController = TextEditingController();
  final _driverNameController = TextEditingController();
  List<VehicleModel> _vehicles = const [];
  List<CenterModel> _centers = const [];
  bool _loading = true;
  D2dVehicleStatus _status = D2dVehicleStatus.active;
  VehicleModel? _selectedVehicle;
  int _selectedCenter = -1;
  bool _centerExpanded = false;
  bool _showForm = false;
  bool _editingForm = false;
  int _formCenter = -1;
  bool _formCenterExpanded = false;
  String _query = '';

  List<VehicleModel> get _visibleVehicles {
    final query = _query.trim().toLowerCase();
    return _vehicles
        .where(
          (vehicle) => vehicle.isActive == (_status == D2dVehicleStatus.active),
        )
        .where(
          (vehicle) =>
              query.isEmpty ||
              vehicle.plateNumber.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({String? centerId}) async {
    setState(() => _loading = true);
    final repository = EerlLocalRepository.instance;
    final centers =
        await (widget.loadCenters?.call() ?? repository.getCenters());
    var selected = centerId;
    selected ??=
        await (widget.loadActiveCenterId?.call() ?? repository.activeCenterId);
    if (selected == null && centers.isNotEmpty) selected = centers.first.id;
    final vehicles = selected == null
        ? const <VehicleModel>[]
        : await (widget.loadVehicles?.call(selected) ??
              repository.getVehicles(centerId: selected, activeOnly: false));
    if (!mounted) return;
    setState(() {
      _centers = centers;
      _selectedCenter = centers.indexWhere((center) => center.id == selected);
      _vehicles = vehicles;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _vehicleNumberController.dispose();
    _driverNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _selectedVehicle == null && !_showForm,
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) return;
      setState(() {
        if (_showForm) {
          _showForm = false;
        } else {
          _selectedVehicle = null;
        }
      });
    },
    child: _showForm
        ? _buildForm()
        : _selectedVehicle == null
        ? _buildList()
        : _buildDetails(),
  );

  List<String> get _centerOptions =>
      _centers.map((center) => center.name).toList(growable: false);

  String _centerName(String? id) {
    for (final center in _centers) {
      if (center.id == id) return center.name;
    }
    return '';
  }

  void _openForm({required bool editing}) {
    final existing = editing ? _selectedVehicle : null;
    setState(() {
      _editingForm = editing;
      _showForm = true;
      _formCenter = existing == null
          ? _selectedCenter
          : _centers.indexWhere((center) => center.id == existing.centerId);
      _formCenterExpanded = false;
      _vehicleNumberController.text = existing?.plateNumber ?? '';
      _driverNameController.text = existing?.driverName ?? '';
      _plateChecked = false;
    });
  }

  /// Set once Save was pressed, so the plate error then follows typing.
  bool _plateChecked = false;

  Future<void> _saveForm() async {
    final plate = VehicleRegistrationNumber.normalize(
      _vehicleNumberController.text,
    );
    if (plate == null) {
      setState(() => _plateChecked = true);
      AppTopNotification.show(
        context,
        title: context.l10n.d2dInvalidVehicleNumberTitle,
        subtitle: context.l10n.d2dInvalidVehicleNumberMessage,
        tone: AppTopNotificationTone.error,
      );
      return;
    }
    _vehicleNumberController.value = TextEditingValue(
      text: plate,
      selection: TextSelection.collapsed(offset: plate.length),
    );
    if (_centers.isEmpty) return;
    final centerIndex = _formCenter >= 0 ? _formCenter : _selectedCenter;
    if (centerIndex < 0 || centerIndex >= _centers.length) return;
    final existing = _selectedVehicle;
    final centerId = existing?.centerId ?? _centers[centerIndex].id;
    final driverName = _driverNameController.text.trim();
    try {
      await EerlLocalRepository.instance.saveVehicle(
        VehicleModel(
          id: existing?.id ?? UuidGenerator.v4(),
          number: existing?.number,
          centerId: centerId,
          plateNumber: plate,
          driverName: driverName.isEmpty ? null : driverName,
          isActive: true,
          syncState: 'pending',
        ),
        isNew: !_editingForm,
      );
    } on DuplicateVehicleRegistrationException {
      if (!mounted) return;
      AppTopNotification.show(
        context,
        title: context.l10n.d2dDuplicateVehicleNumberTitle,
        subtitle: context.l10n.d2dDuplicateVehicleNumberMessage,
        tone: AppTopNotificationTone.error,
      );
      return;
    } catch (error) {
      if (!mounted) return;
      AppTopNotification.show(
        context,
        title: context.l10n.toastVehicleNotSaved,
        subtitle: error.toString(),
        tone: AppTopNotificationTone.error,
      );
      return;
    }
    unawaited(BootstrapSyncService.instance.triggerAfterLocalMutation());
    if (!mounted) return;
    setState(() {
      _showForm = false;
      _selectedVehicle = null;
      _status = D2dVehicleStatus.active;
    });
    AppTopNotification.show(
      context,
      key: const Key('d2d-vehicle-saved-banner'),
      title: context.l10n.d2dVehicleSaved,
      subtitle: existing == null
          ? context.l10n.d2dVehicleSavedSubtitle
          : context.l10n.d2dVehicleUpdatedSubtitle,
      tone: AppTopNotificationTone.success,
    );
    await _load(centerId: centerId);
  }

  Future<void> _confirmStatusChange(bool currentlyActive) async {
    final confirmed = await AppConfirmationDialog.show(
      context: context,
      title: context.l10n.ragpickerConfirmationTitle,
      message: currentlyActive
          ? context.l10n.d2dDeactivateConfirmation
          : context.l10n.d2dReactivateConfirmation,
      cancelLabel: context.l10n.cancel,
      confirmLabel: context.l10n.ragpickerYes,
      confirmColor: currentlyActive ? AppColors.red500 : AppColors.primary500,
      dialogKey: const Key('d2d-vehicle-status-dialog'),
      cancelButtonKey: const Key('d2d-dialog-cancel'),
      confirmButtonKey: const Key('d2d-dialog-confirm'),
    );
    if (!mounted || !confirmed) return;

    final vehicle = _selectedVehicle!;
    await EerlLocalRepository.instance.setVehicleActive(
      vehicle,
      !currentlyActive,
    );
    unawaited(BootstrapSyncService.instance.triggerAfterLocalMutation());
    if (!mounted) return;
    setState(() {
      _selectedVehicle = null;
      _status = currentlyActive
          ? D2dVehicleStatus.deactivated
          : D2dVehicleStatus.active;
    });
    AppTopNotification.show(
      context,
      key: const Key('d2d-vehicle-status-banner'),
      title: currentlyActive
          ? context.l10n.d2dVehicleDeactivatedSuccess
          : context.l10n.d2dVehicleReactivated,
      subtitle: currentlyActive
          ? context.l10n.d2dVehicleDeactivatedSubtitle
          : context.l10n.d2dVehicleReactivatedSubtitle,
      tone: currentlyActive
          ? AppTopNotificationTone.error
          : AppTopNotificationTone.success,
    );
    await _load(centerId: vehicle.centerId);
  }

  Widget _buildList() {
    final vehicles = _visibleVehicles;
    final centerOptions = _centerOptions;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.pageMaxWidth),
            child: Column(
              children: [
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverList.list(
                          children: [
                            const SizedBox(height: 18),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: AppSquareBackButton(
                                key: const Key('d2d-vehicle-back-button'),
                                onTap: () => Navigator.of(context).maybePop(),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              context.l10n.d2dVehicleManagementTitle,
                              style: AppTextStyles.semiboldH6_20.copyWith(
                                color: AppColors.neutral950,
                              ),
                            ),
                            const SizedBox(height: 16),
                            AppLabeledDropdown(
                              label: context.l10n.d2dSelectTargetCenter,
                              hint: context.l10n.d2dSelectCenter,
                              options: centerOptions,
                              selectedIndex: _selectedCenter,
                              expanded: _centerExpanded,
                              selectorKey: const Key(
                                'd2d-vehicle-center-selector',
                              ),
                              optionsKey: const Key(
                                'd2d-vehicle-center-options',
                              ),
                              optionKeyPrefix: 'd2d-vehicle-center',
                              borderRadius: 10,
                              iconSize: 24,
                              hintColor: AppColors.cool500,
                              onToggle: () => setState(
                                () => _centerExpanded = !_centerExpanded,
                              ),
                              onSelected: (index) {
                                setState(() {
                                  _selectedCenter = index;
                                  _centerExpanded = false;
                                });
                                _load(centerId: _centers[index].id);
                              },
                            ),
                            const SizedBox(height: 16),
                            D2dVehicleSegmentedControl(
                              status: _status,
                              activeLabel: context.l10n.d2dVehicleActiveCount(
                                _vehicles.where((item) => item.isActive).length,
                              ),
                              deactivatedLabel: context.l10n
                                  .d2dVehicleDeactivatedCount(
                                    _vehicles
                                        .where((item) => !item.isActive)
                                        .length,
                                  ),
                              onChanged: (status) => setState(() {
                                _status = status;
                                _centerExpanded = false;
                              }),
                            ),
                            const SizedBox(height: 16),
                            _SearchField(
                              controller: _searchController,
                              hint: context.l10n.ragpickerSearchHint,
                              onChanged: (value) =>
                                  setState(() => _query = value),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                      if (_loading)
                        const SliverFillRemaining(
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (vehicles.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _D2dVehicleEmptyState(
                            label: context.l10n.d2dNoVehicleAdded,
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                          sliver: SliverList.separated(
                            itemCount: vehicles.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 16),
                            itemBuilder: (context, index) => D2dVehicleCard(
                              item: vehicles[index],
                              activeLabel: context.l10n.ragpickerActive,
                              deactivatedLabel:
                                  context.l10n.ragpickerDeactivated,
                              onTap: () => setState(
                                () => _selectedVehicle = vehicles[index],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (_status == D2dVehicleStatus.active)
                  _PrimaryBottomButton(
                    label: context.l10n.d2dAddVehicle,
                    onPressed: () => _openForm(editing: false),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetails() {
    final vehicle = _selectedVehicle!;
    final active = vehicle.isActive;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.pageMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AppSquareBackButton(
                    key: const Key('d2d-vehicle-detail-back-button'),
                    onTap: () => setState(() => _selectedVehicle = null),
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      Text(
                        active
                            ? context.l10n.d2dActivatedVehicleTitle
                            : context.l10n.d2dDeactivatedVehicleTitle,
                        style: AppTextStyles.semiboldH6_20.copyWith(
                          color: AppColors.neutral950,
                        ),
                      ),
                      const SizedBox(height: 16),
                      D2dVehicleDetailsCard(
                        centerLabel: context.l10n.d2dCollectionCenter,
                        centerValue: _centerName(vehicle.centerId),
                        numberLabel: context.l10n.d2dVehicleNumber,
                        number: vehicle.plateNumber,
                      ),
                    ],
                  ),
                ),
                _DetailActions(
                  active: active,
                  deactivateLabel: context.l10n.deactivate,
                  reactivateLabel: context.l10n.ragpickerReactiveButton,
                  editLabel: context.l10n.edit,
                  onStatusTap: () => _confirmStatusChange(active),
                  onEdit: active ? () => _openForm(editing: true) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() => D2dVehicleForm(
    editing: _editingForm,
    numberController: _vehicleNumberController,
    numberErrorText: _plateChecked
        ? InputValidators.vehiclePlate(
            _vehicleNumberController.text,
            context.l10n,
          )
        : null,
    onNumberChanged: (_) {
      if (_plateChecked) setState(() {});
    },
    centerOptions: _centerOptions,
    selectedCenter: _formCenter,
    centerExpanded: _formCenterExpanded,
    driverNameController: _driverNameController,
    onCenterToggle: () =>
        setState(() => _formCenterExpanded = !_formCenterExpanded),
    onCenterSelected: (index) => setState(() {
      _formCenter = index;
      _formCenterExpanded = false;
    }),
    onBack: () => setState(() => _showForm = false),
    onCancel: () => setState(() => _showForm = false),
    onSave: _saveForm,
  );
}

class _D2dVehicleEmptyState extends StatelessWidget {
  const _D2dVehicleEmptyState({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: Padding(
      padding: const EdgeInsets.only(top: 86),
      child: Column(
        key: const Key('d2d-vehicle-empty-state'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/d2d_vehicle/empty_vehicle.png',
            key: const Key('d2d-vehicle-empty-illustration'),
            width: 285,
            height: 127,
          ),
          const SizedBox(height: 24),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.semiboldH8_16.copyWith(
              color: AppColors.neutral400,
            ),
          ),
        ],
      ),
    ),
  );
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 55,
    child: TextField(
      textInputAction: TextInputAction.search,
      key: const Key('d2d-vehicle-search'),
      controller: controller,
      onChanged: onChanged,
      style: AppTextStyles.regularB7_14,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.regularB7_14.copyWith(
          color: AppColors.neutral500,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(15),
          child: SvgPicture.asset(
            'assets/icons/tasks/search.svg',
            width: 24,
            height: 24,
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.zero,
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.cool400),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.primary500),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );
}

class _PrimaryBottomButton extends StatelessWidget {
  const _PrimaryBottomButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(20, 0, 20, 16),
    child: SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        key: const Key('d2d-add-vehicle-button'),
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.primary500,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: AppTextStyles.boldH7_16,
        ),
        child: Text(label),
      ),
    ),
  );
}

class _DetailActions extends StatelessWidget {
  const _DetailActions({
    required this.active,
    required this.deactivateLabel,
    required this.reactivateLabel,
    required this.editLabel,
    required this.onStatusTap,
    this.onEdit,
  });

  final bool active;
  final String deactivateLabel;
  final String reactivateLabel;
  final String editLabel;
  final VoidCallback onStatusTap;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(20, 10, 20, 16),
    child: Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              key: const Key('d2d-vehicle-status-button'),
              onPressed: onStatusTap,
              icon: SvgPicture.asset(
                active
                    ? 'assets/icons/ragpicker_deactivate.svg'
                    : 'packages/pickup_supervisor/assets/icons/supervisor/profile/sync_refresh.svg',
                width: 20,
                height: 20,
              ),
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: active
                    ? AppColors.red600
                    : AppColors.primary500,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: AppTextStyles.boldH7_16,
              ),
              label: Text(active ? deactivateLabel : reactivateLabel),
            ),
          ),
        ),
        if (onEdit != null) ...[
          const SizedBox(width: 16),
          Expanded(
            child: SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: onEdit,
                icon: SvgPicture.asset(
                  'assets/icons/ragpicker_edit.svg',
                  width: 20,
                  height: 20,
                ),
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: AppColors.primary500,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: AppTextStyles.boldH7_16,
                ),
                label: Text(editLabel),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
