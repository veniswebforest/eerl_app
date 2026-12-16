import 'dart:async';
import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';

import 'package:eerl_app/core/utils/input_formatters.dart';
import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:eerl_app/core/location/device_location_service.dart';
import 'package:eerl_app/core/logging/app_logger.dart';
import 'package:eerl_app/core/providers/bluetooth_weight_provider.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/utils/image_compressor.dart';
import 'package:eerl_app/core/utils/uuid_generator.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_data_source.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/ragpicker_directory/widgets/ragpicker_status_confirmation_dialog.dart';
import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/shared/widgets/in_app_camera_screen.dart';
import '../model/collection_entry_state.dart';
import '../widgets/collection_step_indicator.dart';
import '../widgets/collection_success_dialog.dart';
import '../widgets/d2d_collection_photos_step.dart';
import '../widgets/d2d_vehicle_details_form.dart';
import '../widgets/d2d_waste_items_step.dart';
import '../widgets/add_new_ragpicker_bottom_sheet.dart';
import '../widgets/mrf_details_form.dart';
import '../widgets/ramp_details_form.dart';
import 'package:go_router/go_router.dart';
import 'package:eerl_app/core/theme/app_layout.dart';

class AddCollectionScreen extends StatefulWidget {
  const AddCollectionScreen({
    super.key,
    this.initialStep = CollectionEntryStep.items,
    this.initialType,
    this.initialSelectedItems = const <int>{},
    this.initialD2dReview = false,
    this.initialCollectionId,
  });

  final CollectionEntryStep initialStep;
  final CollectionType? initialType;
  final Set<int> initialSelectedItems;
  final bool initialD2dReview;
  final String? initialCollectionId;

  @override
  State<AddCollectionScreen> createState() => _AddCollectionScreenState();
}

class _AddCollectionScreenState extends State<AddCollectionScreen> {
  static const int _vehiclePhotoKey = -1;
  static const int _rampHandoverPhotoKey = -2;

  late CollectionEntryStep _step;
  CollectionType? _type;
  bool _typeOpen = false, _itemsOpen = false;
  bool _conditionalFieldOpen = false;
  bool _showPlasticItems = true;
  late bool _d2dReview;
  final Set<int> _selected = {};
  final Map<int, List<XFile>> _photos = {};
  final Map<int, String> _collectionWeights = {};
  final Map<int, String> _verifiedWeights = {};
  final Map<int, D2dMeasureUnit> _d2dUnits = {};
  final ImagePicker _imagePicker = ImagePicker();
  String? _vehicleNumber;
  String _givenBy = '';
  String? _personName;
  String? _ragpickerId;
  String? _mrfAgentName;
  String? _mrfLabor;
  String? _mrfLaborId;
  D2dPaymentMode _d2dPaymentMode = D2dPaymentMode.cash;
  List<VehicleModel> _vehicles = const [];
  List<MrfPersonModel> _mrfPeople = const [];
  List<RagpickerModel> _ragpickers = const [];
  List<ItemModel> _materials = const [];
  List<CollectionType> _availableTypes = const [];
  String? _zoneHint;
  bool _showPrice = false;
  ProfileModel? _profile;
  String? _centerId;
  String? _userId;
  String? _draftId;
  bool _saving = false;
  late int _bootstrapRevision;
  late final Future<DeviceCoordinates?> _submissionCoordinatesPrefetch;
  BluetoothWeightProvider _weightProvider = BluetoothWeightProvider.instance;
  int _lastWeightRevision = -1;
  bool _weightProviderAttached = false;

  List<String> get _vehicleNumbers =>
      _vehicles.map((item) => item.plateNumber).toList(growable: false);

  List<String> get _personNamesList =>
      _ragpickers.map((item) => item.name).toList(growable: false);

  List<MrfPersonModel> get _mrfLabours {
    final supervisor = _mrfSupervisor;
    if (supervisor == null) return const [];
    return _mrfPeople
        .where(
          (item) =>
              item.isActive &&
              item.centerId == supervisor.centerId &&
              item.role.toUpperCase() == 'LABOUR',
        )
        .toList(growable: false);
  }

  MrfPersonModel? get _mrfSupervisor {
    for (final person in _mrfPeople) {
      if (person.isActive && person.role.toUpperCase() == 'SUPERVISOR') {
        return person;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _bootstrapRevision = BootstrapSyncService.instance.revision;
    BootstrapSyncService.instance.addListener(_reloadVehiclesAfterBootstrap);
    // Start a location fix while the user fills the form. Saving can then use
    // the already-completed fix instead of making the success UI wait for GPS.
    _submissionCoordinatesPrefetch = DeviceLocationService.instance
        .bestAvailableCoordinates();
    _step = widget.initialStep;
    _d2dReview = widget.initialD2dReview;
    _type = widget.initialType;
    _draftId = widget.initialCollectionId;
    if (_type == CollectionType.mrfStation) {
      _mrfAgentName = null;
    }
    _selected.addAll(widget.initialSelectedItems);
    _loadReferenceData();
    _restoreCameraResult();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provided = Provider.of<BluetoothWeightProvider?>(
      context,
      listen: false,
    );
    final next = provided ?? BluetoothWeightProvider.instance;
    if (_weightProviderAttached && identical(next, _weightProvider)) return;
    if (_weightProviderAttached) {
      _weightProvider.removeListener(_applyBluetoothWeight);
    }
    _weightProvider = next;
    _lastWeightRevision = next.measurementRevision;
    _weightProvider.addListener(_applyBluetoothWeight);
    _weightProviderAttached = true;
  }

  void _applyBluetoothWeight() {
    if (!mounted ||
        _lastWeightRevision == _weightProvider.measurementRevision) {
      return;
    }
    _lastWeightRevision = _weightProvider.measurementRevision;
    final item = _weightProvider.targetItem;
    final weight = _weightProvider.weightKg;
    if (item == null || weight == null || !_selected.contains(item)) return;
    final unit = _d2dUnits[item] ?? defaultCollectionUnit(_materials[item]);
    if (unit != D2dMeasureUnit.kg) return;
    setState(() => _verifiedWeights[item] = weight.toStringAsFixed(3));
  }

  Future<void> _restoreCameraResult() async {
    final recoveryId = await ImageCompressor.recoveredImageId();
    const itemPrefix = 'collection.item.';
    int? photoKey;
    if (recoveryId == 'collection.vehicle') {
      photoKey = _vehiclePhotoKey;
    } else if (recoveryId == 'collection.ramp.handover') {
      photoKey = _rampHandoverPhotoKey;
    } else if (recoveryId?.startsWith(itemPrefix) == true) {
      photoKey = int.tryParse(recoveryId!.substring(itemPrefix.length));
    }
    if (recoveryId == null || photoKey == null) return;
    final image = await ImageCompressor.claimRecoveredImage(recoveryId);
    if (image == null || !mounted) return;
    setState(() => (_photos[photoKey!] ??= []).add(image));
  }

  @override
  void dispose() {
    BootstrapSyncService.instance.removeListener(_reloadVehiclesAfterBootstrap);
    if (_weightProviderAttached) {
      _weightProvider.removeListener(_applyBluetoothWeight);
      unawaited(_weightProvider.disconnect());
    }
    super.dispose();
  }

  List<String> _itemNames(BuildContext c) =>
      _materials.map((item) => item.displayName).toList(growable: false);

  String get _channel => switch (_type) {
    CollectionType.d2d => 'D2D',
    CollectionType.mrfStation => 'MRF',
    CollectionType.ramp => 'RAMP',
    null => 'D2D',
  };

  Future<void> _loadReferenceData() async {
    final repository = EerlLocalRepository.instance;
    final centerId = await repository.activeCenterId;
    // Vehicles are loaded independently from the rest of the form references.
    // A failure in an unrelated MRF/ragpicker query must not hide valid D2D
    // vehicles already stored in SQLite.
    final vehicles = await repository.getVehicles(
      centerId: centerId,
      activeOnly: true,
    );
    if (!mounted) return;
    setState(() {
      _centerId = centerId;
      _vehicles = vehicles;
      if (_vehicleNumber != null &&
          !_vehicles.any((vehicle) => vehicle.plateNumber == _vehicleNumber)) {
        _vehicleNumber = null;
      }
    });

    final values = await Future.wait([
      repository.getMrfPeople(centerId: centerId),
      repository.getMrfPeople(centerId: centerId, role: 'LABOUR'),
      repository.getRagpickers(centerId: centerId, activeOnly: true),
      repository.getCollectionMaterials(centerId: centerId, channel: _channel),
      repository.getChannels(centerId: centerId),
      repository.getAssignedZoneNames(centerId: centerId, channel: _channel),
      repository.getProfile(),
      repository.currentUserId,
      if (widget.initialCollectionId != null)
        repository.getCollection(widget.initialCollectionId!),
      if (widget.initialCollectionId != null)
        repository.getCollectionItems(widget.initialCollectionId!),
    ]);
    if (!mounted) return;
    setState(() {
      _centerId = centerId;
      _vehicles = vehicles;
      final allMrfPeople = values[0] as List<MrfPersonModel>;
      final assignedLabourers = values[1] as List<MrfPersonModel>;
      _mrfPeople = [
        ...allMrfPeople.where(
          (person) => person.role.toUpperCase() != 'LABOUR',
        ),
        ...assignedLabourers,
      ];
      _ragpickers = values[2] as List<RagpickerModel>;
      _materials = values[3] as List<ItemModel>;
      final channels = values[4] as List<CenterChannelModel>;
      _showPrice = channels.any(
        (entry) => entry.channel.toUpperCase() == _channel && entry.showPrice,
      );
      final availableTypes = channels
          .map((entry) => _collectionTypeForChannel(entry.channel))
          .whereType<CollectionType>()
          .toList(growable: false);
      _availableTypes = availableTypes.isEmpty
          ? CollectionType.values
          : availableTypes;
      final zoneNames = values[5] as List<String>;
      _zoneHint = zoneNames.isEmpty
          ? null
          : switch (_type) {
              CollectionType.d2d =>
                'Vehicles of your zones: ${zoneNames.join(', ')}',
              CollectionType.mrfStation =>
                'Labourers of your zones: ${zoneNames.join(', ')}',
              CollectionType.ramp =>
                'Ragpickers of your zone: ${zoneNames.join(', ')}',
              null => 'Givers of your zones: ${zoneNames.join(', ')}',
            };
      _profile = values[6] as ProfileModel;
      _userId = values[7] as String?;
      _mrfAgentName = _mrfSupervisor?.name;
      _selected.removeWhere((index) => index >= _materials.length);
      if (widget.initialCollectionId != null) {
        _restoreDraft(
          values[8] as CollectionModel?,
          values[9] as List<CollectionItemModel>,
        );
      }
    });
    _weightProvider.selectTarget(_firstSelectedKgItem());
  }

  CollectionType? _collectionTypeForChannel(String channel) =>
      switch (channel.trim().toUpperCase()) {
        'D2D' => CollectionType.d2d,
        'MRF' => CollectionType.mrfStation,
        'RAMP' => CollectionType.ramp,
        _ => null,
      };

  int? _firstSelectedKgItem() {
    for (final item in _selected) {
      if (item < 0 || item >= _materials.length) continue;
      final unit = _d2dUnits[item] ?? defaultCollectionUnit(_materials[item]);
      if (unit == D2dMeasureUnit.kg) return item;
    }
    return null;
  }

  void _reloadVehiclesAfterBootstrap() {
    final revision = BootstrapSyncService.instance.revision;
    if (revision == _bootstrapRevision) return;
    _bootstrapRevision = revision;
    unawaited(_reloadVehiclesFromTable());
  }

  Future<void> _reloadVehiclesFromTable() async {
    final repository = EerlLocalRepository.instance;
    final centerId = await repository.activeCenterId;
    final vehicles = await repository.getVehicles(
      centerId: centerId,
      activeOnly: true,
    );
    if (!mounted) return;
    setState(() {
      _centerId = centerId;
      _vehicles = vehicles;
      if (_vehicleNumber != null &&
          !_vehicles.any((vehicle) => vehicle.plateNumber == _vehicleNumber)) {
        _vehicleNumber = null;
      }
    });
  }

  void _restoreDraft(
    CollectionModel? collection,
    List<CollectionItemModel> items,
  ) {
    if (collection == null || collection.status != 'DRAFT') return;
    _vehicleNumber = _vehicles
        .where((vehicle) => vehicle.id == collection.vehicleId)
        .map((vehicle) => vehicle.plateNumber)
        .firstOrNull;
    _givenBy = collection.givenByName ?? '';
    _mrfLaborId = collection.mrfPersonId;
    _mrfLabor = _mrfPeople
        .where((person) => person.id == collection.mrfPersonId)
        .map((person) => person.name)
        .firstOrNull;
    _ragpickerId = collection.ragpickerId;
    _personName = _ragpickers
        .where((person) => person.id == collection.ragpickerId)
        .map((person) => person.name)
        .firstOrNull;
    _d2dPaymentMode = collection.paidBy?.toUpperCase() == 'UPI'
        ? D2dPaymentMode.upi
        : D2dPaymentMode.cash;

    _selected.clear();
    _collectionWeights.clear();
    _verifiedWeights.clear();
    _photos.clear();
    for (final item in items) {
      final index = _materials.indexWhere(
        (material) => material.id == item.itemId,
      );
      if (index < 0) continue;
      _selected.add(index);
      _collectionWeights[index] = _numberText(item.unitQty ?? item.qty);
      if (item.unitVerifiedQty != null || item.verifiedQty != null) {
        _verifiedWeights[index] = _numberText(
          item.unitVerifiedQty ?? item.verifiedQty!,
        );
      }
      _photos[index] = item.photoUrls.map(XFile.new).toList(growable: true);
      _d2dUnits[index] = item.unitCode?.toUpperCase() == 'KG'
          ? D2dMeasureUnit.kg
          : D2dMeasureUnit.pcs;
    }
    if (_type == CollectionType.d2d &&
        collection.handoverPhotoUrls.isNotEmpty) {
      _photos[_vehiclePhotoKey] = collection.handoverPhotoUrls
          .map(XFile.new)
          .toList(growable: true);
    } else if (_type == CollectionType.ramp &&
        collection.handoverPhotoUrls.isNotEmpty) {
      _photos[_rampHandoverPhotoKey] = collection.handoverPhotoUrls
          .map(XFile.new)
          .toList(growable: true);
    }
  }

  String _numberText(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();

  int get _stepNumber => _step.index + 1;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _step == CollectionEntryStep.items && !_d2dReview,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _goBack();
    },
    child: _buildContent(context),
  );

  Widget _buildContent(BuildContext context) => Scaffold(
    backgroundColor: AppColors.backgroundColor,
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppLayout.pageMaxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _BackButton(onTap: _goBack),
                      if (!_d2dReview) ...[
                        const SizedBox(height: 24),
                        CollectionStepIndicator(currentStep: _stepNumber),
                        const SizedBox(height: 24),
                      ] else
                        const SizedBox(height: 20),
                      if (_d2dReview)
                        _reviewStep(context)
                      else if (_step == CollectionEntryStep.items)
                        _itemsStep(context)
                      else if (_step == CollectionEntryStep.photos)
                        _type == CollectionType.d2d ||
                                _type == CollectionType.mrfStation ||
                                _type == CollectionType.ramp
                            ? _d2dWasteItemsStep(context)
                            : _photosStep(context)
                      else if (_type == CollectionType.d2d ||
                          _type == CollectionType.mrfStation ||
                          _type == CollectionType.ramp)
                        _d2dCollectionPhotosStep(context)
                      else
                        _reviewStep(context),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AppLayout.centered(
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              child: _bottomButtons(context),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _itemsStep(BuildContext context) {
    if (_type == CollectionType.d2d) {
      return D2dVehicleDetailsForm(
        vehicleNumbers: _vehicleNumbers,
        selectedVehicle: _vehicleNumber,
        givenBy: _givenBy,
        vehiclePhoto: (_photos[_vehiclePhotoKey]?.isNotEmpty ?? false)
            ? _photos[_vehiclePhotoKey]!.first
            : null,
        onVehicleSelected: (vehicle) => setState(() {
          _vehicleNumber = vehicle;
        }),
        onGivenByChanged: (value) => setState(() => _givenBy = value),
        onCapturePhoto: _pickVehicleImage,
        onRemovePhoto: () => setState(() => _photos.remove(_vehiclePhotoKey)),
        supervisorName: _profile?.supervisorName ?? _mrfSupervisor?.name,
        supervisorPhone: _profile?.supervisorPhone ?? _mrfSupervisor?.phone,
        supervisorPhotoUrl:
            _profile?.supervisorPhotoUrl ?? _mrfSupervisor?.photoUrl,
        zoneHint: _zoneHint,
        onPreviewPhoto: () {
          final image = (_photos[_vehiclePhotoKey]?.isNotEmpty ?? false)
              ? _photos[_vehiclePhotoKey]!.first
              : null;
          if (image != null) _showImagePreview(image);
        },
      );
    }
    if (_type == CollectionType.mrfStation) {
      return MrfDetailsForm(
        people: _mrfLabours,
        selectedLaborId: _mrfLaborId,
        onLaborSelected: (person) => setState(() {
          _mrfLaborId = person.id;
          _mrfLabor = person.name;
        }),
        supervisorName: _mrfSupervisor?.name ?? _profile?.supervisorName,
        supervisorPhone: _mrfSupervisor?.phone ?? _profile?.supervisorPhone,
        supervisorPhotoUrl:
            _mrfSupervisor?.photoUrl ?? _profile?.supervisorPhotoUrl,
        zoneHint: _zoneHint,
      );
    }
    if (_type == CollectionType.ramp) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(context.l10n.collectionTypeLabel),
          const SizedBox(height: 8),
          Container(
            key: const Key('ramp-collection-type'),
            height: 55,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.cool200,
              border: Border.all(color: AppColors.cool400),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  _typeIcon,
                  width: 20,
                  height: 20,
                  colorFilter: const ColorFilter.mode(
                    AppColors.neutral900,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 8),
                Text(_typeLabel(context), style: AppTextStyles.regularB7_14),
              ],
            ),
          ),
          const SizedBox(height: 24),
          RampDetailsForm(
            people: _ragpickers,
            selectedPersonId: _ragpickerId,
            onPersonSelected: (person) => setState(() {
              _ragpickerId = person.id;
              _personName = person.name;
            }),
            onAddNewPerson: _addRampRagpicker,
            onDeactivatePerson: (person) {
              unawaited(_deactivateRampRagpicker(person));
            },
            handoverPhoto: (_photos[_rampHandoverPhotoKey]?.isNotEmpty ?? false)
                ? _photos[_rampHandoverPhotoKey]!.first
                : null,
            onCaptureHandoverPhoto: _pickRampHandoverImage,
            onRemoveHandoverPhoto: () =>
                setState(() => _photos.remove(_rampHandoverPhotoKey)),
            onPreviewHandoverPhoto: () {
              final image = _photos[_rampHandoverPhotoKey]?.firstOrNull;
              if (image != null) _showImagePreview(image);
            },
            zoneHint: _zoneHint,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.collectionItemsReceived,
          style: AppTextStyles.semiboldH7_18,
        ),
        const SizedBox(height: 6),
        Text(
          context.l10n.collectionItemsReceivedSubtitle,
          style: AppTextStyles.mediumSH8_14.copyWith(
            color: AppColors.neutral600,
          ),
        ),
        const SizedBox(height: 24),
        _label(context.l10n.collectionTypeLabel),
        const SizedBox(height: 8),
        _Selector(
          key: const Key('collection-type-selector'),
          text: _typeLabel(context),
          open: _typeOpen,
          leadingIcon: _type == null ? null : _typeIcon,
          onTap: () => setState(() => _typeOpen = !_typeOpen),
        ),
        if (_typeOpen) _typeDropdown(context),
        if (_type != null) ...[
          const SizedBox(height: 24),
          ..._conditionalField(context),
        ],
        const SizedBox(height: 24),
        _label(context.l10n.collectionAddItemLabel),
        const SizedBox(height: 8),
        _Selector(
          key: const Key('collection-item-selector'),
          text: _selected.isEmpty
              ? context.l10n.collectionSelectWasteItem
              : context.l10n.collectionItemsSelected(_selected.length),
          open: _itemsOpen,
          onTap: () => setState(() => _itemsOpen = !_itemsOpen),
        ),
        if (_itemsOpen) _itemDropdown(context),
      ],
    );
  }

  List<Widget> _conditionalField(BuildContext context) {
    if (_type == CollectionType.mrfStation) {
      return [
        _label(context.l10n.collectionMrfAgentName),
        const SizedBox(height: 8),
        Container(
          key: const Key('collection-mrf-agent-fixed-field'),
          width: double.infinity,
          height: 55,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.neutral50,
            border: Border.all(color: AppColors.cool400),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            _mrfAgentName ?? '',
            style: AppTextStyles.mediumSH8_14.copyWith(
              color: AppColors.cool950,
            ),
          ),
        ),
      ];
    }

    final (label, placeholder, value, options) = switch (_type!) {
      CollectionType.d2d => (
        context.l10n.collectionVehicleNumber,
        context.l10n.collectionSelectVehicle,
        _vehicleNumber,
        _vehicleNumbers,
      ),
      CollectionType.mrfStation => throw StateError('Handled above'),
      CollectionType.ramp => (
        context.l10n.collectionPersonName,
        context.l10n.collectionSelectPerson,
        _personName,
        _personNamesList,
      ),
    };
    return [
      _label(label),
      const SizedBox(height: 8),
      _Selector(
        key: const Key('collection-conditional-selector'),
        text: value ?? placeholder,
        open: _conditionalFieldOpen,
        onTap: () =>
            setState(() => _conditionalFieldOpen = !_conditionalFieldOpen),
      ),
      if (_conditionalFieldOpen)
        _DropdownBox(
          children: options
              .map(
                (option) => InkWell(
                  onTap: () => setState(() {
                    switch (_type!) {
                      case CollectionType.d2d:
                        _vehicleNumber = option;
                        break;
                      case CollectionType.mrfStation:
                        _mrfAgentName = option;
                        break;
                      case CollectionType.ramp:
                        _personName = option;
                        break;
                    }
                    _conditionalFieldOpen = false;
                  }),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        _Radio(selected: value == option),
                        const SizedBox(width: 10),
                        Text(option, style: AppTextStyles.regularB7_14),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        ),
    ];
  }

  Widget _typeDropdown(BuildContext context) => _DropdownBox(
    children: List.generate(_availableTypes.length, (i) {
      final type = _availableTypes[i];
      return InkWell(
        onTap: () {
          setState(() {
            _type = type;
            _selected.clear();
            _itemsOpen = false;
            _mrfAgentName = _mrfSupervisor?.name;
            _mrfLaborId = null;
            _mrfLabor = null;
            _ragpickerId = null;
            _personName = null;
            _typeOpen = false;
            _conditionalFieldOpen = false;
          });
          _loadReferenceData();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              _Radio(selected: _type == type),
              const SizedBox(width: 10),
              SvgPicture.asset(
                switch (type) {
                  CollectionType.d2d => 'assets/icons/home/collection_d2d.svg',
                  CollectionType.mrfStation =>
                    'assets/icons/home/collection_mrf.svg',
                  CollectionType.ramp =>
                    'assets/icons/home/collection_ramp.svg',
                },
                width: 20,
                height: 20,
                colorFilter: const ColorFilter.mode(
                  AppColors.neutral900,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 6),
              Text(switch (type) {
                CollectionType.d2d => context.l10n.d2d,
                CollectionType.mrfStation => context.l10n.mrfStation,
                CollectionType.ramp => context.l10n.ramp,
              }, style: AppTextStyles.regularB7_14),
            ],
          ),
        ),
      );
    }),
  );

  Widget _itemDropdown(BuildContext context) {
    final names = _itemNames(context);
    bool isPlastic(int index) =>
        _materials[index].materialType.trim().toUpperCase() == 'PLASTIC';
    final plasticCount = List.generate(
      _materials.length,
      (index) => index,
    ).where(isPlastic).length;
    final visibleIndices = <int>[
      for (var index = 0; index < _materials.length; index++)
        if (isPlastic(index) == _showPlasticItems) index,
    ];
    return _DropdownBox(
      children: [
        Row(
          children: [
            Expanded(
              child: _Tab(
                text: context.l10n.configurePlasticCount(plasticCount),
                active: _showPlasticItems,
                onTap: () => setState(() => _showPlasticItems = true),
              ),
            ),
            Expanded(
              child: _Tab(
                text: context.l10n.configureNonPlasticCount(
                  _materials.length - plasticCount,
                ),
                active: !_showPlasticItems,
                onTap: () => setState(() => _showPlasticItems = false),
              ),
            ),
          ],
        ),
        ...visibleIndices.map(
          (i) => InkWell(
            onTap: () => setState(() {
              if (!_selected.add(i)) _selected.remove(i);
            }),
            child: Container(
              height: 38,
              margin: EdgeInsets.symmetric(vertical: 2),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white,
                    [
                      const Color(0xFFAFB4F1),
                      const Color(0xFFFFF8D2),
                      const Color(0xFF96FFF4),
                      const Color(0xFFFF9FA1),
                      const Color(0xFFB5FFDF),
                      const Color(0xFFF9C7FE),
                    ][i % 6],
                  ],
                ),
              ),
              child: Row(
                children: [
                  _Check(selected: _selected.contains(i)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(names[i], style: AppTextStyles.regularB7_14),
                  ),
                ],
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8),
          color: AppColors.cool50,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.collectionItemsSelected(_selected.length),
                  style: AppTextStyles.semiboldH9_14,
                ),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.all(Radius.circular(8)),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => setState(() => _itemsOpen = false),
                child: Text(context.l10n.recordsContinue),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _photosStep(BuildContext context) {
    final selected = _selected.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.collectionCaptureInstruction,
          style: AppTextStyles.mediumSH8_14,
        ),
        const SizedBox(height: 16),
        ...selected.map(
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PhotoMaterialCard(
              name: _itemNames(context)[i],
              pickedImages: _photos[i] ?? const [],
              onCapture: () => _pickImage(i),
              onRemove: (index) => setState(() => _photos[i]!.removeAt(index)),
              onPreview: _showImagePreview,
              collectionWeight: _collectionWeights[i] ?? '',
              verifiedWeight: _verifiedWeights[i] ?? '',
              onCollectionWeightChanged: (value) =>
                  _collectionWeights[i] = value,
              onVerifiedWeightChanged: (value) => _verifiedWeights[i] = value,
            ),
          ),
        ),
      ],
    );
  }

  Widget _d2dWasteItemsStep(BuildContext context) => D2dWasteItemsStep(
    items: _materials,
    selectedItems: _selected,
    isOpen: _itemsOpen,
    showPlasticItems: _showPlasticItems,
    onSelectorTap: () => setState(() => _itemsOpen = !_itemsOpen),
    onCategoryChanged: (showPlastic) => setState(() {
      _showPlasticItems = showPlastic;
    }),
    onItemChanged: (item) => setState(() {
      if (!_selected.add(item)) _selected.remove(item);
    }),
    onDone: () => setState(() => _itemsOpen = false),
  );

  Widget _d2dCollectionPhotosStep(BuildContext context) =>
      D2dCollectionPhotosStep(
        weightProvider: _weightProvider,
        selectedItems: _selected.toList(),
        items: _materials,
        photos: _photos,
        collectionWeights: _collectionWeights,
        verifiedWeights: _verifiedWeights,
        units: _d2dUnits,
        paymentMode: _d2dPaymentMode,
        showPaymentMode: _type != CollectionType.mrfStation,
        onCollectionWeightChanged: (item, value) => setState(() {
          _collectionWeights[item] = value;
        }),
        onVerifiedWeightChanged: (item, value) => setState(() {
          _verifiedWeights[item] = value;
        }),
        onCapture: _pickD2dCollectionImage,
        onRemove: (item, index) => setState(() {
          _photos[item]?.removeAt(index);
        }),
        onPreview: _showImagePreview,
        onPaymentModeChanged: (mode) => setState(() {
          _d2dPaymentMode = mode;
        }),
      );

  Widget _reviewStep(BuildContext context) => Column(
    children: [
      _ReviewDetailCard(
        label: context.l10n.collectionDetailId,
        value: _draftId ?? '—',
      ),
      const SizedBox(height: 12),
      _ReviewDetailCard(
        label: context.l10n.collectionDetailDateTime,
        value: DateTime.now().toLocal().toString(),
      ),
      const SizedBox(height: 12),
      _ReviewDetailCard(
        label: context.l10n.collectionDetailType,
        value: _typeLabel(context),
        icon: _typeIcon,
      ),
      if (_type == CollectionType.mrfStation) ...[
        const SizedBox(height: 12),
        _ReviewDetailCard(
          label: context.l10n.collectionGivenBy,
          value: _mrfAgentName ?? '',
        ),
        const SizedBox(height: 12),
        _ReviewDetailCard(
          label: context.l10n.collectionMrfLabor,
          value: _mrfLabor ?? '',
        ),
      ],
      if (_type == CollectionType.d2d) ...[
        const SizedBox(height: 12),
        _ReviewDetailCard(
          label: context.l10n.collectionGivenBy,
          value: _givenBy,
        ),
        const SizedBox(height: 12),
        _ReviewDetailCard(
          label: context.l10n.collectionD2dVehicleNumber,
          value: _vehicleNumber ?? '',
        ),
      ],
      const SizedBox(height: 12),
      _ReviewDetailCard(
        label: context.l10n.collectionDetailAgent,
        value: _profile?.userName ?? '',
      ),
      if (_type == CollectionType.d2d || _type == CollectionType.ramp) ...[
        const SizedBox(height: 12),
        _ReviewDetailCard(
          label: context.l10n.collectionPaymentType,
          value: _d2dPaymentMode == D2dPaymentMode.cash
              ? context.l10n.collectionPaymentCash
              : context.l10n.collectionPaymentUpi,
        ),
        if (_type == CollectionType.d2d) ...[
          const SizedBox(height: 12),
          _ReviewPhotoCard(
            cardKey: const Key('d2d-review-vehicle-photo'),
            label: context.l10n.collectionCaptureVehiclePhoto,
            images: _photos[_vehiclePhotoKey] ?? const [],
            onPreview: _showImagePreview,
          ),
        ],
        if (_type == CollectionType.ramp) ...[
          const SizedBox(height: 12),
          _ReviewPhotoCard(
            cardKey: const Key('ramp-review-handover-photo'),
            label: context.l10n.collectionRampHandoverPhoto,
            images: _photos[_rampHandoverPhotoKey] ?? const [],
            onPreview: _showImagePreview,
          ),
        ],
      ],
      const SizedBox(height: 12),
      _ReviewItemsCard(
        title: context.l10n.collectionDetailReceivedItems,
        children: [
          ..._selected.indexed.map(
            (entry) => Column(
              children: [
                _ReviewMaterial(
                  name: _itemNames(context)[entry.$2],
                  rate: _materials[entry.$2].centreUnitName == null
                      ? _materials[entry.$2].rate
                      : _materials[entry.$2].ratePerCentreUnit,
                  collectionWeight: _collectionWeights[entry.$2] ?? '',
                  verifiedWeight: _verifiedWeights[entry.$2] ?? '',
                  pickedImages: _photos[entry.$2] ?? const [],
                  onPreview: _showImagePreview,
                  unit:
                      _d2dUnits[entry.$2] ??
                      defaultCollectionUnit(_materials[entry.$2]),
                  unitLabelOverride: _materials[entry.$2].centreUnitName,
                ),
                if (entry.$1 < _selected.length - 1)
                  const Divider(height: 49, color: AppColors.cool400),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _ReviewTotalsCard(
        collectionTotals: _quantityTotals(_collectionWeights),
        verifiedTotals: _quantityTotals(_verifiedWeights),
        totalAmount: _showPrice ? _totalAmount : null,
      ),
    ],
  );

  Widget _bottomButtons(BuildContext context) {
    if (_d2dReview) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              key: const Key('d2d-review-save-draft'),
              onPressed: _saving ? null : () => _saveCollection(submit: false),
              child: Text(context.l10n.collectionSaveDraft),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              key: const Key('d2d-review-submit'),
              onPressed: _saving ? null : _submit,
              child: Text(context.l10n.collectionSubmit),
            ),
          ),
        ],
      );
    }
    if (_step == CollectionEntryStep.review) {
      if (_type == CollectionType.d2d ||
          _type == CollectionType.mrfStation ||
          _type == CollectionType.ramp) {
        return SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            key: const Key('d2d-step-three-continue'),
            onPressed: _photosComplete
                ? () => setState(() => _d2dReview = true)
                : null,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.l10n.recordsContinue),
                const SizedBox(width: 8),
                SvgPicture.asset(
                  'packages/pickup_supervisor/assets/icons/supervisor/profile/arrow_right.svg',
                  width: 20,
                  height: 20,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ],
            ),
          ),
        );
      }
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              key: const Key('collection-save-draft'),
              onPressed: _saving ? null : () => _saveCollection(submit: false),
              child: Text(context.l10n.collectionSaveDraft),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: Text(context.l10n.collectionSubmit),
            ),
          ),
        ],
      );
    }
    final enabled = _step == CollectionEntryStep.photos
        ? _type == CollectionType.d2d ||
                  _type == CollectionType.mrfStation ||
                  _type == CollectionType.ramp
              ? _selected.isNotEmpty
              : _photosComplete
        : _type == CollectionType.d2d
        // D2D: vehicle and givenByName are required; the vehicle photo is
        // optional (handoverPhotoUrls, "D2D: optional (vehicle)").
        ? _vehicleNumber != null && _givenBy.trim().isNotEmpty
        : _type == CollectionType.mrfStation
        ? _mrfSupervisor != null && _mrfLaborId != null
        : _type == CollectionType.ramp
        ? _ragpickerId != null &&
              (_photos[_rampHandoverPhotoKey]?.isNotEmpty ?? false)
        : (_type != null && _hasConditionalSelection && _selected.isNotEmpty);
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        key: const Key('collection-continue'),
        onPressed: enabled
            ? () => setState(() {
                if (_step == CollectionEntryStep.photos) {
                  for (final item in _selected) {
                    if (_type == CollectionType.d2d ||
                        _type == CollectionType.mrfStation ||
                        _type == CollectionType.ramp) {
                      _d2dUnits.putIfAbsent(
                        item,
                        () => _materials[item].unitCode.toUpperCase() == 'KG'
                            ? D2dMeasureUnit.kg
                            : D2dMeasureUnit.pcs,
                      );
                    }
                  }
                  _weightProvider.selectTarget(_firstSelectedKgItem());
                }
                _step = CollectionEntryStep.values[_step.index + 1];
              })
            : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.recordsContinue),
            const SizedBox(width: 8),
            SvgPicture.asset(
              'packages/pickup_supervisor/assets/icons/supervisor/profile/arrow_right.svg',
              width: 20,
              height: 20,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() => _saveCollection(submit: true);

  Future<void> _deactivateRampRagpicker(RagpickerModel person) async {
    final confirmed = await RagpickerStatusConfirmationDialog.show(
      context: context,
      title: context.l10n.ragpickerConfirmationTitle,
      message: context.l10n.ragpickerDeactivateConfirmation,
      cancelLabel: context.l10n.cancel,
      confirmLabel: context.l10n.ragpickerYes,
      confirmColor: AppColors.red500,
    );
    if (!mounted || !confirmed) return;

    try {
      await EerlLocalRepository.instance.setRagpickerActive(person, false);
      unawaited(BootstrapSyncService.instance.triggerAfterLocalMutation());
      if (!mounted) return;
      setState(() {
        _ragpickers = _ragpickers
            .where((item) => item.id != person.id)
            .toList(growable: false);
        if (_ragpickerId == person.id) {
          _ragpickerId = null;
          _personName = null;
        }
      });
      AppTopNotification.show(
        context,
        key: const Key('ramp-ragpicker-status-notification'),
        title: context.l10n.ragpickerDeactivatedSuccess,
        subtitle: context.l10n.ragpickerDeactivatedSubtitle,
        tone: AppTopNotificationTone.error,
      );
    } on LocalWriteValidationException catch (error) {
      AppLogger.diagnostic(
        'RAMP_RAGPICKER_DEACTIVATE_BLOCKED',
        'ragpicker_id=${person.id} field=${error.field} reason=${error.message}',
      );
      if (!mounted) return;
      AppTopNotification.show(
        context,
        key: const Key('ramp-ragpicker-status-blocked-notification'),
        title: context.l10n.ragpickerDeactivateBlockedTitle,
        subtitle: context.l10n.ragpickerDeactivateBlockedSubtitle,
        tone: AppTopNotificationTone.error,
      );
    } catch (error) {
      AppLogger.error('RAMP_RAGPICKER_DEACTIVATE', error.toString());
      if (!mounted) return;
      AppTopNotification.show(
        context,
        key: const Key('ramp-ragpicker-status-error-notification'),
        title: context.l10n.error,
        subtitle: context.l10n.ragpickerStatusChangeFailed,
        tone: AppTopNotificationTone.error,
      );
    }
  }

  Future<void> _addRampRagpicker(NewRagpickerInput input) async {
    final centerId = _centerId;
    if (centerId == null) {
      _showSubmitError(context.l10n.collectionDetailsNotReady);
      throw StateError('Active center is not available.');
    }
    final person = RagpickerModel(
      id: UuidGenerator.v4(),
      centerId: centerId,
      name: input.name,
      phone: input.phone,
      idNumber: input.idNumber,
      isActive: true,
      syncState: 'pending',
    );
    try {
      await EerlLocalRepository.instance.saveRagpicker(
        person,
        localPhotoPath: input.localPhotoPath,
        localPhotoPaths: input.effectivePhotoPaths,
      );
      unawaited(BootstrapSyncService.instance.triggerAfterLocalMutation());
      if (!mounted) return;
      setState(() {
        _ragpickers = [..._ragpickers, person];
        _ragpickerId = person.id;
        _personName = person.name;
      });
    } catch (error) {
      AppLogger.error('RAMP_RAGPICKER_ADD', error.toString());
      if (mounted) {
        _showSubmitError(error.toString());
      }
      rethrow;
    }
  }

  void _showSubmitError(String message) {
    AppTopNotification.show(
      context,
      key: const Key('collection-submit-error-notification'),
      title: context.l10n.error,
      subtitle: message,
      tone: AppTopNotificationTone.error,
    );
  }

  void _startCollectionSyncAfterUiFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(BootstrapSyncService.instance.triggerAfterLocalMutation());
    });
  }

  void _showSubmitSuccessAfterClosingPage({
    required NavigatorState navigator,
    required String collectionId,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!navigator.mounted) return;
      unawaited(
        showDialog<void>(
          context: navigator.context,
          barrierColor: Colors.black54,
          builder: (dialogContext) => CollectionSuccessDialog(
            onPreview: () {
              Navigator.of(dialogContext).pop();
              navigator.context.push<void>(
                AppRoutes.collectionReceipt,
                extra: collectionId,
              );
            },
            onAddNew: () => Navigator.of(dialogContext).pop(),
          ),
        ),
      );
      _startCollectionSyncAfterUiFrame();
    });
  }

  Future<void> _saveCollection({required bool submit}) async {
    if (_saving) return;
    final centerId = _centerId;
    final userId = _userId;
    final profile = _profile;
    if (centerId == null ||
        userId == null ||
        profile == null ||
        _type == null) {
      if (submit) {
        _showSubmitError(context.l10n.collectionDetailsNotReady);
      }
      return;
    }
    if (submit &&
        _type == CollectionType.mrfStation &&
        _mrfSupervisor == null) {
      _showSubmitError(context.l10n.collectionSupervisorRequired);
      return;
    }
    setState(() => _saving = true);
    final submissionCoordinates =
        await _submissionCoordinatesPrefetch ??
        await DeviceLocationService.instance.bestAvailableCoordinates(
          requestPermission: true,
        );
    if (!mounted) return;
    if (submissionCoordinates == null) {
      setState(() => _saving = false);
      _showSubmitError(context.l10n.collectionLocationRequired);
      return;
    }
    final id = _draftId ?? UuidGenerator.v4();
    _draftId = id;
    VehicleModel? vehicle;
    for (final value in _vehicles) {
      if (value.plateNumber == _vehicleNumber) vehicle = value;
    }
    final now = DateTime.now().toUtc().toIso8601String();
    final items = <CollectionItemModel>[];
    for (final entry in _selected.indexed) {
      final index = entry.$2;
      if (index < 0 || index >= _materials.length) continue;
      final material = _materials[index];
      final enteredQty = double.tryParse(_collectionWeights[index] ?? '') ?? 0;
      final enteredVerified = double.tryParse(_verifiedWeights[index] ?? '');
      final factor = material.centreUnitName == null
          ? null
          : material.unitFactor;
      final qty = factor == null
          ? enteredQty
          : double.parse((enteredQty * factor).toStringAsFixed(3));
      final verified = enteredVerified == null
          ? null
          : factor == null
          ? enteredVerified
          : double.parse((enteredVerified * factor).toStringAsFixed(3));
      items.add(
        CollectionItemModel(
          id: UuidGenerator.v4(),
          collectionId: id,
          itemId: material.id,
          qty: qty,
          verifiedQty: verified,
          rate: material.rate,
          amount: material.rate == null || verified == null
              ? null
              : double.parse((material.rate! * verified).toStringAsFixed(2)),
          photoUrls: (_photos[index] ?? const [])
              .map((photo) => photo.path)
              .toList(growable: false),
          sortOrder: entry.$1,
          name: material.displayName,
          unitCode: material.unitCode,
          unitName: material.unitName,
          centreUnitName: factor == null ? null : material.centreUnitName,
          unitFactor: factor,
          unitQty: factor == null ? null : enteredQty,
          unitVerifiedQty: factor == null ? null : enteredVerified,
        ),
      );
    }
    final handoverPhotoKey = switch (_type) {
      CollectionType.d2d => _vehiclePhotoKey,
      CollectionType.ramp => _rampHandoverPhotoKey,
      _ => null,
    };
    final handoverPhotos = handoverPhotoKey == null
        ? const <String>[]
        : (_photos[handoverPhotoKey] ?? const <XFile>[])
              .map((photo) => photo.path)
              .toList(growable: false);
    try {
      await EerlLocalRepository.instance.saveCollection(
        collection: CollectionModel(
          id: id,
          centerId: centerId,
          agentId: userId,
          agentName: profile.userName ?? '',
          channel: _channel,
          status: submit ? 'SUBMITTED' : 'DRAFT',
          collectedAt: submit ? now : null,
          vehicleId: vehicle?.id,
          mrfPersonId: _type == CollectionType.mrfStation ? _mrfLaborId : null,
          ragpickerId: _type == CollectionType.ramp ? _ragpickerId : null,
          givenByName: switch (_type) {
            CollectionType.d2d => _givenBy,
            CollectionType.mrfStation || CollectionType.ramp || null => null,
          },
          handedOverBy: _type == CollectionType.ramp ? _personName : null,
          paidBy: _type == CollectionType.mrfStation
              ? null
              : _d2dPaymentMode.name.toUpperCase(),
          showPrice: _showPrice,
          totalAmount: items.fold<double>(
            0,
            (total, item) => total + (item.amount ?? 0),
          ),
          handoverPhotoUrls: handoverPhotos,
          gpsLat: submissionCoordinates.latitude,
          gpsLng: submissionCoordinates.longitude,
          updatedAt: now,
          syncState: 'pending',
        ),
        items: items,
        submit: submit,
      );
    } on CollectionAlreadySubmittedException catch (error) {
      if (!mounted) return;
      AppLogger.error('COLLECTION_SAVE', error.toString());
      setState(() => _saving = false);
      _showSubmitError(context.l10n.collectionAlreadySubmitted);
      return;
    } catch (error) {
      if (!mounted) return;
      AppLogger.error('COLLECTION_SAVE', error.toString());
      setState(() => _saving = false);
      _showSubmitError(error.toString());
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (!submit) {
      Navigator.of(context).pop(CollectionRouteResult.draftSaved);
      _startCollectionSyncAfterUiFrame();
      return;
    }
    final navigator = Navigator.of(context);
    navigator.pop(CollectionRouteResult.openCollections);
    _showSubmitSuccessAfterClosingPage(navigator: navigator, collectionId: id);
  }

  Future<void> _pickImage(int itemId) async {
    if ((_photos[itemId]?.length ?? 0) >= 2) return;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.collectionChoosePhotoSource,
                style: AppTextStyles.semiboldH8_16,
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.camera_alt_outlined),
                title: Text(context.l10n.collectionCamera),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(context.l10n.collectionGallery),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null || !mounted) return;
    final image = source == ImageSource.camera
        ? await InAppCameraScreen.capture(
            context,
            picker: _imagePicker,
            recoveryId: 'collection.item.$itemId',
            title: context.l10n.collectionCapturePhoto,
          )
        : await ImageCompressor.pickAndCompress(
            picker: _imagePicker,
            source: ImageSource.gallery,
            recoveryId: 'collection.item.$itemId',
          );
    if (image == null || !mounted) return;
    setState(() => (_photos[itemId] ??= []).add(image));
  }

  Future<void> _pickVehicleImage() async {
    final image = await InAppCameraScreen.capture(
      context,
      picker: _imagePicker,
      recoveryId: 'collection.vehicle',
      title: context.l10n.collectionCapturePhoto,
    );
    if (image == null || !mounted) return;
    setState(() => _photos[_vehiclePhotoKey] = [image]);
  }

  Future<void> _pickRampHandoverImage() async {
    final image = await InAppCameraScreen.capture(
      context,
      picker: _imagePicker,
      recoveryId: 'collection.ramp.handover',
      title: context.l10n.collectionCapturePhoto,
    );
    if (image == null || !mounted) return;
    setState(() => _photos[_rampHandoverPhotoKey] = [image]);
  }

  Future<void> _pickD2dCollectionImage(int itemId) async {
    if ((_photos[itemId]?.length ?? 0) >= 2) return;
    final image = await InAppCameraScreen.capture(
      context,
      picker: _imagePicker,
      recoveryId: 'collection.item.$itemId',
      title: context.l10n.collectionCapturePhoto,
    );
    if (image == null || !mounted) return;
    setState(() => (_photos[itemId] ??= []).add(image));
  }

  void _showImagePreview(XFile image) {
    AppImagePreviewDialog.show(
      context,
      imageProvider: FileImage(File(image.path)),
    );
  }

  void _goBack() {
    if (_d2dReview) {
      setState(() => _d2dReview = false);
      return;
    }
    if (_step == CollectionEntryStep.items) {
      Navigator.of(context).maybePop();
    } else {
      setState(() => _step = CollectionEntryStep.values[_step.index - 1]);
    }
  }

  String _typeLabel(BuildContext c) => switch (_type) {
    CollectionType.d2d => c.l10n.d2d,
    CollectionType.mrfStation => c.l10n.mrfStation,
    CollectionType.ramp => c.l10n.ramp,
    null => c.l10n.collectionSelectType,
  };

  bool get _hasConditionalSelection => switch (_type) {
    CollectionType.d2d => _vehicleNumber != null,
    CollectionType.mrfStation => _mrfSupervisor != null && _mrfLaborId != null,
    CollectionType.ramp => _ragpickerId != null,
    null => false,
  };

  String get _typeIcon => switch (_type) {
    CollectionType.d2d => 'assets/icons/home/collection_d2d.svg',
    CollectionType.mrfStation => 'assets/icons/home/collection_mrf.svg',
    CollectionType.ramp => 'assets/icons/home/collection_ramp.svg',
    null => 'assets/icons/home/collection_d2d.svg',
  };

  _CollectionQuantityTotals _quantityTotals(Map<int, String> values) {
    var kilograms = 0.0;
    var pieces = 0.0;
    var hasKilograms = false;
    var hasPieces = false;
    for (final item in _selected) {
      final quantity = double.tryParse(values[item]?.trim() ?? '') ?? 0;
      final material = _materials[item];
      final ownUnitQuantity = material.centreUnitName == null
          ? quantity
          : quantity * (material.unitFactor ?? 1);
      final unit = _d2dUnits[item] ?? defaultCollectionUnit(_materials[item]);
      if (unit == D2dMeasureUnit.pcs) {
        hasPieces = true;
        pieces += ownUnitQuantity;
      } else {
        hasKilograms = true;
        kilograms += ownUnitQuantity;
      }
    }
    return _CollectionQuantityTotals(
      kilograms: kilograms,
      pieces: pieces,
      hasKilograms: hasKilograms,
      hasPieces: hasPieces,
    );
  }

  double get _totalAmount => _selected.fold<double>(0, (total, item) {
    if (item < 0 || item >= _materials.length) return total;
    final rate = _materials[item].rate;
    final verifiedQuantity = double.tryParse(
      _verifiedWeights[item]?.trim() ?? '',
    );
    if (rate == null || verifiedQuantity == null) return total;
    final ownUnitQuantity = _materials[item].centreUnitName == null
        ? verifiedQuantity
        : verifiedQuantity * (_materials[item].unitFactor ?? 1);
    return total + (rate * ownUnitQuantity);
  });

  bool get _photosComplete =>
      _selected.isNotEmpty &&
      _selected.every(
        (item) =>
            (double.tryParse(_collectionWeights[item]?.trim() ?? '') ?? 0) >
                0 &&
            (double.tryParse(_verifiedWeights[item]?.trim() ?? '') ?? 0) > 0 &&
            (_photos[item]?.isNotEmpty ?? false),
      ) &&
      (_type != CollectionType.ramp ||
          (_photos[_rampHandoverPhotoKey]?.isNotEmpty ?? false));

  Widget _label(String text, {bool required = true}) => Text.rich(
    TextSpan(
      text: text,
      children: required
          ? const [
              TextSpan(
                text: ' *',
                style: TextStyle(color: AppColors.red600),
              ),
            ]
          : [],
    ),
    style: AppTextStyles.mediumSH8_14,
  );
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    key: const Key('add-collection-back'),
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.primary500,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SvgPicture.asset('assets/icons/records/back.svg'),
    ),
  );
}

class _Selector extends StatelessWidget {
  const _Selector({
    super.key,
    required this.text,
    required this.open,
    required this.onTap,
    this.leadingIcon,
  });

  final String text;
  final String? leadingIcon;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      margin: EdgeInsets.only(bottom: 5),
      height: 55,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.cool400),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          if (leadingIcon != null) ...[
            SvgPicture.asset(
              leadingIcon!,
              width: 20,
              height: 20,
              colorFilter: const ColorFilter.mode(
                AppColors.neutral900,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(child: Text(text, style: AppTextStyles.regularB7_14)),
          AnimatedRotation(
            turns: open ? .5 : 0,
            duration: const Duration(milliseconds: 160),
            child: SvgPicture.asset(
              'assets/icons/home/chevron_down.svg',
              width: 20,
              height: 20,
            ),
          ),
        ],
      ),
    ),
  );
}

class _DropdownBox extends StatelessWidget {
  const _DropdownBox({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppColors.cool400),
      borderRadius: BorderRadius.circular(10),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(10),

      child: Column(children: children),
    ),
  );
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.neutral400),
      color: Colors.white,
    ),
    child: selected
        ? const DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary500,
            ),
          )
        : null,
  );
}

class _Check extends StatelessWidget {
  const _Check({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      color: selected ? AppColors.primary500 : Colors.white,
      border: Border.all(
        color: selected ? AppColors.primary500 : AppColors.neutral400,
      ),
      borderRadius: BorderRadius.circular(4),
    ),
    child: selected
        ? const Icon(Icons.check, color: Colors.white, size: 16)
        : null,
  );
}

class _Tab extends StatelessWidget {
  const _Tab({required this.text, required this.active, required this.onTap});

  final String text;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      height: 44,
      alignment: Alignment.center,
      color: active ? AppColors.primary500 : AppColors.cool50,
      child: Text(
        text,
        style: AppTextStyles.boldH8_14.copyWith(
          color: active ? Colors.white : AppColors.neutral900,
        ),
      ),
    ),
  );
}

class _PhotoMaterialCard extends StatelessWidget {
  const _PhotoMaterialCard({
    required this.name,
    required this.pickedImages,
    required this.onCapture,
    required this.onRemove,
    required this.onPreview,
    this.collectionWeight = '',
    this.verifiedWeight = '',
    this.onCollectionWeightChanged,
    this.onVerifiedWeightChanged,
  });

  final String name;
  final List<XFile> pickedImages;
  final VoidCallback onCapture;
  final ValueChanged<int> onRemove;
  final ValueChanged<XFile> onPreview;
  final String collectionWeight;
  final String verifiedWeight;
  final ValueChanged<String>? onCollectionWeightChanged;
  final ValueChanged<String>? onVerifiedWeightChanged;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppColors.cool400),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 56,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(12),
              topLeft: Radius.circular(12),
            ),
            color: AppColors.cool200,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.recycling,
                size: 40,
                color: AppColors.primary500,
              ),
              const SizedBox(width: 12),
              Text(
                name,
                style: AppTextStyles.semiboldH9_14.copyWith(
                  color: AppColors.cool950,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _WeightBox(
                      label: context.l10n.collectionWeight,
                      value: collectionWeight,
                      onChanged: onCollectionWeightChanged,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _WeightBox(
                      label: context.l10n.collectionVerifiedWeight,
                      value: verifiedWeight,
                      onChanged: onVerifiedWeightChanged,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.collectionDetailRate,
                    style: AppTextStyles.mediumSH8_14,
                  ),
                  Text(
                    context.l10n.collectionDetailMaterialTotal,
                    style: AppTextStyles.semiboldH9_14.copyWith(
                      color: AppColors.primary500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: pickedImages.length < 2 ? onCapture : null,
                child: DottedBorder(
                  options: const RoundedRectDottedBorderOptions(
                    radius: Radius.circular(10),
                    color: AppColors.primary500,
                    dashPattern: [4, 3],
                    strokeWidth: 1,
                    padding: EdgeInsets.zero,
                  ),
                  child: Container(
                    height: 82,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/icons/collection/capture_camera.svg',
                          width: 24,
                          height: 24,
                        ),
                        const SizedBox(height: 8),
                        Text.rich(
                          TextSpan(
                            text: context.l10n.collectionCapturePhoto,
                            children: const [
                              TextSpan(
                                text: ' *',
                                style: TextStyle(color: AppColors.red600),
                              ),
                            ],
                          ),
                          style: AppTextStyles.semiboldH9_14.copyWith(
                            color: AppColors.neutral900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (pickedImages.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: pickedImages.indexed
                      .map(
                        (entry) => Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: InkWell(
                                key: ValueKey('collection-image-${entry.$1}'),
                                onTap: () => onPreview(entry.$2),
                                child: Image.file(
                                  File(entry.$2.path),
                                  width: 109,
                                  height: 70,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 8,
                              top: 8,
                              child: InkWell(
                                onTap: () => onRemove(entry.$1),
                                child: SvgPicture.asset(
                                  'assets/icons/wallet/expense_remove.svg',
                                  width: 24,
                                  height: 24,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _WeightBox extends StatelessWidget {
  const _WeightBox({required this.label, required this.value, this.onChanged});

  final String label, value;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text.rich(
        TextSpan(
          text: label,
          children: label == context.l10n.collectionWeight
              ? const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: AppColors.red600),
                  ),
                ]
              : const [],
        ),
        style: AppTextStyles.mediumSH8_14,
      ),
      const SizedBox(height: 8),
      SizedBox(
        height: 44,
        child: TextFormField(
          key: ValueKey('$label-$value'),
          initialValue: value,
          onChanged: onChanged,
          keyboardType: AppKeyboards.decimal,
          textInputAction: label == context.l10n.collectionWeight
              ? TextInputAction.next
              : TextInputAction.done,
          inputFormatters: AppInputFormatters.quantity(),
          style: AppTextStyles.regularB7_14,
          decoration: InputDecoration(
            hintText: '---',
            hintStyle: AppTextStyles.regularB7_14.copyWith(
              color: AppColors.cool600,
            ),
            prefixIcon: Center(
              child: Text('KG', style: AppTextStyles.semiboldH8_16),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 42,
              maxWidth: 42,
            ),
            contentPadding: const EdgeInsets.only(right: 10),
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.cool400),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.primary500),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    ],
  );
}

class _ReviewDetailCard extends StatelessWidget {
  const _ReviewDetailCard({
    required this.label,
    required this.value,
    this.icon,
  });

  final String label, value;
  final String? icon;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [HomeStyles.cardShadow],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.semiboldH8_16.copyWith(color: AppColors.cool600),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            if (icon != null) ...[
              SvgPicture.asset(icon!, width: 20, height: 20),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.semiboldH9_14,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _ReviewItemsCard extends StatelessWidget {
  const _ReviewItemsCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [HomeStyles.cardShadow],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.semiboldH8_16.copyWith(
            color: AppColors.neutral600,
          ),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    ),
  );
}

class _ReviewPhotoCard extends StatelessWidget {
  const _ReviewPhotoCard({
    required this.cardKey,
    required this.label,
    required this.images,
    required this.onPreview,
  });

  final Key cardKey;
  final String label;
  final List<XFile> images;
  final ValueChanged<XFile> onPreview;

  @override
  Widget build(BuildContext context) => Container(
    key: cardKey,
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [HomeStyles.cardShadow],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.semiboldH8_16.copyWith(
            color: AppColors.neutral600,
          ),
        ),
        if (images.isNotEmpty) ...[
          const SizedBox(height: 12),
          _ReviewPhotos(images: images, onPreview: onPreview),
        ],
      ],
    ),
  );
}

class _ReviewMaterial extends StatelessWidget {
  const _ReviewMaterial({
    required this.name,
    required this.rate,
    required this.collectionWeight,
    required this.verifiedWeight,
    required this.pickedImages,
    required this.onPreview,
    this.unit = D2dMeasureUnit.kg,
    this.unitLabelOverride,
  });

  final String name;
  final double? rate;
  final String collectionWeight, verifiedWeight;
  final List<XFile> pickedImages;
  final ValueChanged<XFile> onPreview;
  final D2dMeasureUnit unit;
  final String? unitLabelOverride;

  @override
  Widget build(BuildContext context) {
    final isKg = unit == D2dMeasureUnit.kg;
    final unitLabel =
        unitLabelOverride ??
        (isKg ? context.l10n.collectionUnitKg : context.l10n.collectionUnitPcs);
    final verifiedQuantity = double.tryParse(verifiedWeight.trim());
    final materialTotal = rate == null || verifiedQuantity == null
        ? null
        : rate! * verifiedQuantity;
    final rateText = rate == null
        ? '${context.l10n.collectionDetailRate} -'
        : '${context.l10n.collectionDetailRate} '
              '₹${rate!.toStringAsFixed(2)}/$unitLabel';
    final totalText = materialTotal == null
        ? '${context.l10n.collectionDetailMaterialTotal} -'
        : '${context.l10n.collectionDetailMaterialTotal} '
              '₹${materialTotal.toStringAsFixed(2)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.recycling, size: 40, color: AppColors.primary500),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.boldH8_14.copyWith(
                  color: AppColors.cool950,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _ReviewWeightBox(
                label: isKg
                    ? context.l10n.collectionWeight
                    : context.l10n.collectionPieces,
                value: collectionWeight,
                color: AppColors.cool200,
                required: true,
                unit: unitLabel,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _ReviewWeightBox(
                label: isKg
                    ? context.l10n.collectionVerifiedWeight
                    : context.l10n.collectionVerifiedPieces,
                value: verifiedWeight,
                color: AppColors.primary100,
                unit: unitLabel,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Divider(height: 1, color: AppColors.cool400),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                rateText,
                maxLines: 2,
                style: AppTextStyles.mediumSH8_14,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                totalText,
                maxLines: 2,
                textAlign: TextAlign.end,
                style: AppTextStyles.semiboldH9_14.copyWith(
                  color: AppColors.primary500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _ReviewPhotos(images: pickedImages, onPreview: onPreview),
      ],
    );
  }
}

class _ReviewWeightBox extends StatelessWidget {
  const _ReviewWeightBox({
    required this.label,
    required this.value,
    required this.color,
    required this.unit,
    this.required = false,
  });

  final String label, value;
  final Color color;
  final String unit;
  final bool required;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text.rich(
        TextSpan(
          text: label,
          children: required
              ? const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: AppColors.red600),
                  ),
                ]
              : const [],
        ),
        style: AppTextStyles.mediumSH8_14,
      ),
      const SizedBox(height: 8),
      Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Flexible(
              flex: 2,
              child: Text(
                unit,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.semiboldH9_14,
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              flex: 3,
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.regularB7_14,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _ReviewPhotos extends StatelessWidget {
  const _ReviewPhotos({required this.images, required this.onPreview});

  final List<XFile> images;
  final ValueChanged<XFile> onPreview;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 12,
    children: images
        .map(
          (image) => InkWell(
            onTap: () => onPreview(image),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.file(
                File(image.path),
                width: 109,
                height: 70,
                fit: BoxFit.cover,
              ),
            ),
          ),
        )
        .toList(),
  );
}

class _ReviewTotalsCard extends StatelessWidget {
  const _ReviewTotalsCard({
    required this.collectionTotals,
    required this.verifiedTotals,
    required this.totalAmount,
  });

  final _CollectionQuantityTotals collectionTotals;
  final _CollectionQuantityTotals verifiedTotals;
  final double? totalAmount;

  @override
  Widget build(BuildContext context) {
    final hasKilograms =
        collectionTotals.hasKilograms || verifiedTotals.hasKilograms;
    final hasPieces = collectionTotals.hasPieces || verifiedTotals.hasPieces;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [HomeStyles.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasKilograms)
            _quantityBlock(
              context: context,
              title: context.l10n.collectionReceiptKgBlock,
              collected: collectionTotals.kilograms,
              verified: verifiedTotals.kilograms,
              unit: context.l10n.collectionUnitKg,
              wholeNumbers: false,
              keyPrefix: 'kg',
            ),
          if (hasKilograms && hasPieces) ...[
            const SizedBox(height: 16),
            _dashedDivider(),
            const SizedBox(height: 16),
          ],
          if (hasPieces)
            _quantityBlock(
              context: context,
              title: context.l10n.collectionReceiptPcsBlock,
              collected: collectionTotals.pieces,
              verified: verifiedTotals.pieces,
              unit: context.l10n.collectionUnitPcs,
              wholeNumbers: true,
              keyPrefix: 'pcs',
            ),
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 1, color: AppColors.primary500),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  context.l10n.collectionDetailTotalPrice,
                  maxLines: 2,
                  style: AppTextStyles.boldH6_20.copyWith(
                    color: AppColors.primary500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  totalAmount == null
                      ? '-'
                      : '₹${totalAmount!.toStringAsFixed(2)}',
                  textAlign: TextAlign.end,
                  style: AppTextStyles.boldH6_20.copyWith(
                    color: AppColors.primary500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quantityBlock({
    required BuildContext context,
    required String title,
    required double collected,
    required double verified,
    required String unit,
    required bool wholeNumbers,
    required String keyPrefix,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: AppTextStyles.semiboldH8_16.copyWith(
          color: AppColors.neutral950,
        ),
      ),
      const SizedBox(height: 12),
      _quantityRow(
        label: context.l10n.collectionReceiptCollectedTotal,
        value: _quantityText(collected, unit, wholeNumbers),
        valueKey: Key('collection-preview-$keyPrefix-collected'),
      ),
      const SizedBox(height: 8),
      _quantityRow(
        label: context.l10n.collectionReceiptVerifiedTotal,
        value: _quantityText(verified, unit, wholeNumbers),
        valueKey: Key('collection-preview-$keyPrefix-verified'),
      ),
      const SizedBox(height: 8),
      _quantityRow(
        label: context.l10n.collectionReceiptDifference,
        value: _quantityText(verified - collected, unit, wholeNumbers),
        valueKey: Key('collection-preview-$keyPrefix-difference'),
        muted: true,
      ),
    ],
  );

  Widget _quantityRow({
    required String label,
    required String value,
    required Key valueKey,
    bool muted = false,
  }) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: AppTextStyles.mediumSH8_14.copyWith(
            color: muted ? AppColors.neutral600 : AppColors.neutral950,
          ),
        ),
      ),
      const SizedBox(width: 12),
      Text(
        value,
        key: valueKey,
        textAlign: TextAlign.end,
        style: (muted ? AppTextStyles.mediumSH8_14 : AppTextStyles.boldH7_16)
            .copyWith(
              color: muted ? AppColors.neutral600 : AppColors.neutral950,
            ),
      ),
    ],
  );

  String _quantityText(double value, String unit, bool wholeNumbers) {
    final number = wholeNumbers && value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2);
    return '$number $unit';
  }

  Widget _dashedDivider() => DottedBorder(
    options: const RectDottedBorderOptions(
      color: AppColors.primary500,
      dashPattern: [6, 6],
      strokeWidth: 1,
      padding: EdgeInsets.zero,
    ),
    child: const SizedBox(width: double.infinity, height: 0),
  );
}

class _CollectionQuantityTotals {
  const _CollectionQuantityTotals({
    required this.kilograms,
    required this.pieces,
    required this.hasKilograms,
    required this.hasPieces,
  });

  final double kilograms;
  final double pieces;
  final bool hasKilograms;
  final bool hasPieces;
}
