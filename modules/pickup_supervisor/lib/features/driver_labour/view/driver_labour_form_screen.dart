import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'dart:async';

import 'package:eerl_app/shared/widgets/app_photo_capture.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/widgets/module_header.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver/service/driver_photo_capture.dart';
import 'package:pickup_supervisor/features/driver_labour/data/driver_labour_live_data.dart';
import 'package:pickup_supervisor/core/forms/module_input_rules.dart';
import 'package:pickup_supervisor/core/widgets/module_page.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_dashboard_widgets.dart';
import 'package:pickup_supervisor/features/driver_labour/model/driver_labour_person.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_assets.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_common_widgets.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_form_widgets.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_add_route_flow.dart'
    show RouteRadioOptions, RouteSelectionField;
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// Add New Driver / Add New Labour, and Edit when [person] is given.
class DriverLabourFormScreen extends StatelessWidget {
  const DriverLabourFormScreen({super.key, required this.kind, this.person});

  final DriverLabourKind kind;
  final DriverLabourPerson? person;

  @override
  Widget build(BuildContext context) => DriverLocalizationScope(
    child: _FormView(kind: kind, person: person),
  );
}

class _FormView extends StatefulWidget {
  const _FormView({required this.kind, required this.person});

  final DriverLabourKind kind;
  final DriverLabourPerson? person;

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  late final _name = TextEditingController(text: widget.person?.name ?? '');
  late final _mobile = TextEditingController(
    // Keep the "98250 12458" grouping; drop the +91 shown in its own box.
    text: widget.person?.phone?.replaceFirst(RegExp(r'^\+91\s*'), '') ?? '',
  );
  late final _aadhaar = TextEditingController(
    text: widget.person?.idNumber ?? '',
  );
  final _removedPhotos = <String>{};

  /// Live: each photo as a URL (on file) or a local path (just taken);
  /// keyed 'profile' / 'id-proof'.
  late final Map<String, String?> _livePhotos = {
    'profile': widget.person?.photoUrl,
    'id-proof': widget.person?.idProofUrl,
  };
  OutboundLiveSession? _session;
  String? _warehouseId;

  /// Add: the warehouses to choose from (name by id order); live from the
  /// phone's `warehouses`, else the design samples.
  List<(String, String)>? _warehouses;
  String? _warehouse;
  var _warehouseOpen = false;
  bool _saving = false;

  bool get _live => _session != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = OutboundLiveSession.of(context);
    if (session == null || session == _session) return;
    _session = session;
    unawaited(_restorePhotos());
    _warehouseId = widget.person?.warehouseId;
    // Add: choose among the phone's warehouses; only one is filled in.
    if (widget.person == null) {
      session.queries.warehousePicker().then((rows) {
        if (!mounted) return;
        setState(() {
          _warehouses = [
            for (final r in rows)
              (r['id']! as String, r['name'] as String? ?? ''),
          ];
          if (rows.length == 1) {
            _warehouseId = _warehouses!.first.$1;
            _warehouse = _warehouses!.first.$2;
          }
        });
      });
    }
  }

  /// A photo taken just before Android killed the app comes back (the main
  /// app's camera recovery), as on the other photo screens.
  Future<void> _restorePhotos() async {
    final recover = DriverPhotoCaptureScope.of(context).recover;
    if (recover == null) return;
    for (final keyName in _livePhotos.keys.toList()) {
      final photo = await recover('supervisor.person.$keyName');
      if (photo != null && mounted) {
        setState(() => _livePhotos[keyName] = photo.path);
      }
    }
  }

  Future<void> _capture(String keyName, String title) async {
    final photo = await DriverPhotoCaptureScope.of(
      context,
    ).capture(context, recoveryId: 'supervisor.person.$keyName', title: title);
    if (photo != null && mounted) {
      setState(() => _livePhotos[keyName] = photo.path);
    }
  }

  /// Live save: uploads new photos, then `PUT /warehouse-drivers/{id}` or
  /// `/warehouse-labour/{id}` (online). The list refreshes on the next sync.
  Future<void> _saveLive(DriverLocalizations l10n) async {
    final session = _session!;
    final warehouseId = _warehouseId;
    final overlay = AppTopNotification.overlayOf(context);
    if (warehouseId == null) {
      // No warehouse on this phone at all (the field asks otherwise).
      ModuleToast.showOn(
        overlay,
        kind: ModuleToastKind.error,
        title: _isDriver ? l10n.toastDriverNotSaved : l10n.toastLabourNotSaved,
        message: l10n.liveNoWarehouse,
      );
      return;
    }
    setState(() => _saving = true);
    final api = WarehousePersonApi.create();
    try {
      Future<String?> url(String key) async {
        final value = _livePhotos[key];
        if (value == null || value.startsWith('http')) return value;
        return api.uploadPhoto(value);
      }

      final mobile = _mobile.text.replaceAll(RegExp(r'\s'), '');
      final idNumber = _aadhaar.text.trim();
      await api.save(
        kind: widget.kind,
        id: widget.person?.id ?? session.newId(),
        warehouseId: warehouseId,
        name: _name.text.trim(),
        phone: mobile.isEmpty ? null : mobile,
        idNumber: idNumber.isEmpty ? null : idNumber,
        photoUrl: await url('profile'),
        idProofUrl: await url('id-proof'),
      );
    } on WarehousePersonException catch (error) {
      if (mounted) setState(() => _saving = false);
      ModuleToast.showOn(
        overlay,
        kind: ModuleToastKind.error,
        title: _isDriver ? l10n.toastDriverNotSaved : l10n.toastLabourNotSaved,
        message: error.message,
      );
      return;
    } catch (_) {
      // Anything unexpected: say so, and let them try again.
      if (mounted) setState(() => _saving = false);
      ModuleToast.showOn(
        overlay,
        kind: ModuleToastKind.error,
        title: _isDriver ? l10n.toastDriverNotSaved : l10n.toastLabourNotSaved,
        message: l10n.liveSaveFailedTryAgain,
      );
      return;
    }
    unawaited(session.syncNow().catchError((_) {}));
    if (!mounted) return;
    setState(() => _saving = false);
    ModuleToast.show(
      context,
      kind: ModuleToastKind.success,
      title: _isDriver ? l10n.toastDriverSaved : l10n.toastLabourSaved,
      message: l10n.toastPersonSavedBody(_name.text.trim()),
    );
    Navigator.of(context).maybePop();
  }

  /// Errors show after the first Save, then update as the user types.
  var _submitted = false;

  bool get _isEdit => widget.person != null;
  bool get _isDriver => widget.kind == DriverLabourKind.driver;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _mobile, _aadhaar]) {
      c.addListener(_revalidate);
    }
  }

  void _revalidate() {
    if (_submitted) setState(() {});
  }

  /// Live Add: a warehouse must be chosen.
  String? _warehouseError(DriverLocalizations l10n) =>
      _live &&
          !_isEdit &&
          _warehouseId == null &&
          (_warehouses?.isNotEmpty ?? false)
      ? l10n.addRouteSelectWarehouse
      : null;

  /// Warehouse *: a dropdown on Add; plain text on Edit, or when there is
  /// only one to choose.
  Widget _warehouseField(DriverLocalizations l10n) {
    // The design opens with a warehouse chosen.
    if (!_live) _warehouse ??= l10n.addRouteWarehouseAdajan;
    final names = _live
        ? [for (final w in _warehouses ?? const <(String, String)>[]) w.$2]
        : [
            l10n.addRouteWarehouseAdajan,
            l10n.addRouteWarehouseVesu,
            l10n.addRouteWarehouseKatargam,
            l10n.addRouteWarehousePal,
            l10n.addRouteWarehouseUdhna,
          ];
    final fixed = _isEdit || (_live && names.length == 1);
    final error = _submitted ? _warehouseError(l10n) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: l10n.addRouteWarehouse,
            children: [
              if (!fixed)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: DriverColors.red600),
                ),
            ],
          ),
          style: DriverTextStyles.medium14.copyWith(
            color: DriverColors.neutral950,
          ),
        ),
        const SizedBox(height: 8),
        if (fixed)
          Text(
            (_isEdit ? widget.person!.warehouse : _warehouse) ?? '—',
            key: const Key('driver-labour-warehouse-text'),
            style: DriverTextStyles.semibold14.copyWith(
              color: DriverColors.neutral950,
            ),
          )
        else ...[
          RouteSelectionField(
            key: const Key('driver-labour-warehouse'),
            value: _warehouse,
            hint: l10n.addRouteSelectWarehouse,
            expanded: _warehouseOpen,
            onTap: () {
              FocusScope.of(context).unfocus();
              setState(() => _warehouseOpen = !_warehouseOpen);
            },
          ),
          if (_warehouseOpen)
            RouteRadioOptions(
              keyPrefix: 'driver-labour-warehouse-option',
              items: names,
              selected: _warehouse,
              onSelected: (value) => setState(() {
                _warehouse = value;
                _warehouseId = _warehouses
                    ?.where((w) => w.$2 == value)
                    .firstOrNull
                    ?.$1;
                _warehouseOpen = false;
              }),
            ),
          if (error != null) ...[
            const SizedBox(height: 6),
            Text(
              error,
              key: const Key('driver-labour-warehouse-error'),
              style: DriverTextStyles.medium12.copyWith(
                color: DriverColors.red600,
              ),
            ),
          ],
        ],
      ],
    );
  }

  String? _nameError(DriverLocalizations l10n) =>
      ModuleValidators.fullName(l10n, _name.text);

  /// Drivers sign in with their phone, so it is required for them only.
  String? _mobileError(DriverLocalizations l10n) =>
      ModuleValidators.phone(l10n, _mobile.text, required: _isDriver);

  String? _idError(DriverLocalizations l10n) =>
      ModuleValidators.idNumber(l10n, _aadhaar.text);

  void _save(DriverLocalizations l10n) {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    final valid =
        _warehouseError(l10n) == null &&
        _nameError(l10n) == null &&
        _mobileError(l10n) == null &&
        _idError(l10n) == null;
    if (!valid) return;
    if (_live) {
      _saveLive(l10n);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _aadhaar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final title = _isEdit
        ? (_isDriver ? l10n.dlEditDriver : l10n.dlEditLabour)
        : (_isDriver ? l10n.dlAddNewDriver : l10n.dlAddNewLabour);
    // Edit starts with both photos on file; Add starts with none. Live:
    // the person's own photos.
    bool has(String photo, String keyName) => _live
        ? _livePhotos[keyName] != null
        : _isEdit && !_removedPhotos.contains(photo);
    Widget photoSection(String label, String photo, String keyName) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: DriverTextStyles.medium14.copyWith(
            color: DriverColors.neutral950,
          ),
        ),
        const SizedBox(height: 8),
        // One photo each: once taken, only its square with the remove
        // button shows. The design preview (not live) has no camera.
        AppPhotoCapture(
          captureKey: Key('driver-labour-capture-$keyName'),
          label: l10n.dlCapturePhoto,
          onCapture: has(photo, keyName)
              ? null
              : _live
              ? () => _capture(keyName, label)
              : () {},
          photos: [
            if (has(photo, keyName))
              AppCapturedPhoto(
                image: driverLabourPhotoImage(
                  photo,
                  _live ? _livePhotos[keyName] : null,
                ),
                removeKey: Key('driver-labour-remove-$photo'),
                onRemove: () => setState(
                  () => _live
                      ? _livePhotos[keyName] = null
                      : _removedPhotos.add(photo),
                ),
              ),
          ],
        ),
      ],
    );

    return ModulePage(
      bottom: Row(
        children: [
          Expanded(
            child: DriverLabourSecondaryButton(
              key: const Key('driver-labour-form-cancel'),
              label: l10n.dlCancel,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DriverPrimaryButton(
              key: const Key('driver-labour-form-save'),
              radius: 12,
              label: l10n.dlSave,
              onPressed: _saving ? null : () => _save(l10n),
            ),
          ),
        ],
      ),
      child: ListView(
        clipBehavior: Clip.none,
        padding: EdgeInsets.zero,
        children: [
          ModuleHeader(title: title),
          const SizedBox(height: 20),
          if (!_isEdit || widget.person!.warehouse != null) ...[
            _warehouseField(l10n),
            const SizedBox(height: 16),
          ],
          DriverLabourTextField(
            label: l10n.dlFullName,
            hint: l10n.dlEnterFullName,
            controller: _name,
            required: true,
            kind: ModuleInputKind.name,
            fieldKey: const Key('driver-labour-name'),
            errorText: _submitted ? _nameError(l10n) : null,
          ),
          const SizedBox(height: 16),
          DriverLabourMobileField(
            label: l10n.dlMobileNumber,
            countryCode: l10n.dlCountryCode,
            hint: l10n.dlEnterMobileNumber,
            controller: _mobile,
            required: _isDriver,
            fieldKey: const Key('driver-labour-mobile'),
            errorText: _submitted ? _mobileError(l10n) : null,
          ),
          const SizedBox(height: 16),
          DriverLabourTextField(
            label: l10n.dlIdNumberLabel,
            hint: l10n.dlIdNumberHint,
            controller: _aadhaar,
            kind: ModuleInputKind.idNumber,
            // Last typed field: Done closes the keyboard.
            textInputAction: TextInputAction.done,
            fieldKey: const Key('driver-labour-id'),
            errorText: _submitted ? _idError(l10n) : null,
          ),
          const SizedBox(height: 16),
          photoSection(
            l10n.dlProfilePhotoLabel,
            DriverLabourAssets.profilePhoto,
            'profile',
          ),
          const SizedBox(height: 16),
          photoSection(
            l10n.dlIdProofPhoto,
            DriverLabourAssets.idCard,
            'id-proof',
          ),
          const SizedBox(height: 8),
          Text(
            l10n.dlBothOptional,
            style: DriverTextStyles.regular12.copyWith(
              color: DriverColors.neutral600,
            ),
          ),
        ],
      ),
    );
  }
}
