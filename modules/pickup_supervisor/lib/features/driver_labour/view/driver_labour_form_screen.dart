import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver/service/driver_photo_capture.dart';
import 'package:pickup_supervisor/features/driver_labour/data/driver_labour_live_data.dart';
import 'package:pickup_supervisor/core/forms/module_input_rules.dart';
import 'package:pickup_supervisor/core/widgets/module_page.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_dashboard_widgets.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_pickup_form_widgets.dart';
import 'package:pickup_supervisor/features/driver_labour/model/driver_labour_person.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_assets.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_common_widgets.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_form_widgets.dart';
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
    // Add: the supervisor's first warehouse (the form has no picker).
    if (_warehouseId == null) {
      session.queries.warehousePicker().then((rows) {
        if (mounted && rows.isNotEmpty) {
          setState(() => _warehouseId = rows.first['id'] as String?);
        }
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
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (warehouseId == null) {
      messenger?.showSnackBar(SnackBar(content: Text(l10n.liveNoWarehouse)));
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
      messenger?.showSnackBar(SnackBar(content: Text(error.message)));
      return;
    } catch (_) {
      // Anything unexpected: say so, and let them try again.
      if (mounted) setState(() => _saving = false);
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.liveSaveFailedTryAgain)),
      );
      return;
    }
    unawaited(session.syncNow().catchError((_) {}));
    if (!mounted) return;
    setState(() => _saving = false);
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
        DriverCaptureArea(
          captureKey: Key('driver-labour-capture-$keyName'),
          label: l10n.dlCapturePhoto,
          icon: has(photo, keyName)
              ? DriverLabourAssets.cameraAddDisabled
              : DriverLabourAssets.cameraAdd,
          active: !has(photo, keyName),
          onTap: _live ? () => _capture(keyName, label) : null,
        ),
        if (has(photo, keyName)) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: 139,
            child: DriverLabourPhotoTile(
              asset: photo,
              source: _live ? _livePhotos[keyName] : null,
              onRemove: () => setState(
                () => _live
                    ? _livePhotos[keyName] = null
                    : _removedPhotos.add(photo),
              ),
            ),
          ),
        ],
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
          const ModuleBackButton(),
          const SizedBox(height: 24),
          Text(
            title,
            style: DriverTextStyles.semibold20.copyWith(
              color: DriverColors.neutral950,
            ),
          ),
          const SizedBox(height: 24),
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
