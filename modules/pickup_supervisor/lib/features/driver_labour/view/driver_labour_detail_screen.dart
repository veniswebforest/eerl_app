import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver_labour/data/driver_labour_live_data.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:pickup_supervisor/core/widgets/module_call_row.dart';
import 'package:pickup_supervisor/core/widgets/module_detail_page.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_dashboard_widgets.dart';
import 'package:pickup_supervisor/features/driver_labour/model/alt_phone.dart';
import 'package:pickup_supervisor/features/driver_labour/model/driver_labour_person.dart';
import 'package:pickup_supervisor/features/driver_labour/view/driver_labour_form_screen.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_assets.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_common_widgets.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_detail_widgets.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_feedback.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// Driver / labour information, in its active or deactivated state.
class DriverLabourDetailScreen extends StatelessWidget {
  const DriverLabourDetailScreen({super.key, required this.person});

  final DriverLabourPerson person;

  @override
  Widget build(BuildContext context) =>
      DriverLocalizationScope(child: _DetailView(person: person));
}

class _DetailView extends StatefulWidget {
  const _DetailView({required this.person});

  final DriverLabourPerson person;

  @override
  State<_DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<_DetailView> {
  late bool _active = widget.person.active;

  /// The person; after an edit, as saved.
  late DriverLabourPerson _person = widget.person;

  bool get _isDriver => _person.kind == DriverLabourKind.driver;

  String get _warehouse => _person.warehouse ?? '';

  /// Live: the online deactivate / activate; the list refreshes on the next
  /// sync. False (the server's message shown) when it was refused.
  Future<bool> _online({required bool active}) async {
    final person = _person;
    final session = OutboundLiveSession.of(context);
    final id = person.id;
    final warehouseId = person.warehouseId;
    // The design preview only changes the screen.
    if (session == null || person.id == null) return true;
    final overlay = AppTopNotification.overlayOf(context);
    final l10n = DriverLocalizations.of(context);
    if (id == null || warehouseId == null) {
      ModuleToast.showOn(
        overlay,
        kind: ModuleToastKind.error,
        title: _isDriver ? l10n.toastDriverNotSaved : l10n.toastLabourNotSaved,
        message: l10n.liveSaveFailedTryAgain,
      );
      return false;
    }
    try {
      await WarehousePersonApi.create().setActive(
        kind: person.kind,
        id: id,
        warehouseId: warehouseId,
        active: active,
      );
    } on WarehousePersonException catch (error) {
      if (!mounted) return false;
      if (error.code == 'IN_USE') {
        // On an active route or a coming trip: "Can't deactivate yet".
        final routes = error.details.isEmpty
            ? (person.inUseRoute ?? '—')
            : error.details.join(', ');
        await showDriverLabourConfirmDialog(
          context,
          title: l10n.dlInUseTitle,
          message: _isDriver
              ? l10n.dlInUseDriverBody(person.name, routes)
              : l10n.dlInUseLabourBody(person.name, routes),
          confirmLabel: l10n.dlOk,
          confirmColor: DriverColors.primary500,
          confirmRadius: 12,
        );
      } else {
        ModuleToast.showOn(
          overlay,
          kind: ModuleToastKind.error,
          title: _isDriver
              ? l10n.toastDriverNotSaved
              : l10n.toastLabourNotSaved,
          message: error.message,
        );
      }
      return false;
    } catch (_) {
      ModuleToast.showOn(
        overlay,
        kind: ModuleToastKind.error,
        title: _isDriver ? l10n.toastDriverNotSaved : l10n.toastLabourNotSaved,
        message: l10n.liveSaveFailedTryAgain,
      );
      return false;
    }
    unawaited(session.syncNow().catchError((_) {}));
    return true;
  }

  Future<void> _deactivate(DriverLocalizations l10n) async {
    final person = _person;
    final route = person.inUseRoute;
    if (route != null) {
      // On a route or coming trip: the server refuses (IN_USE).
      await showDriverLabourConfirmDialog(
        context,
        title: l10n.dlInUseTitle,
        message: _isDriver
            ? l10n.dlInUseDriverBody(person.name, route)
            : l10n.dlInUseLabourBody(person.name, route),
        confirmLabel: l10n.dlOk,
        confirmColor: DriverColors.primary500,
        confirmRadius: 12,
      );
      return;
    }
    final confirmed = await showDriverLabourConfirmDialog(
      context,
      title: _isDriver
          ? l10n.dlDeactivateDriverTitle
          : l10n.dlDeactivateLabourTitle,
      message: l10n.dlDeactivateBody(person.name, _warehouse),
      cancelLabel: l10n.dlCancel,
      confirmLabel: l10n.dlDeactivate,
      confirmColor: DriverColors.red500,
    );
    if (!mounted || !confirmed) return;
    if (!await _online(active: false)) return;
    if (!mounted) return;
    setState(() => _active = false);
    ModuleToast.show(
      context,
      kind: ModuleToastKind.error,
      title: _isDriver ? l10n.dlDriverDeactivated : l10n.dlLabourDeactivated,
      message: l10n.dlOffWarehouse(person.name, _warehouse),
    );
  }

  Future<void> _edit() async {
    final saved = await Navigator.of(context).push(
      MaterialPageRoute<DriverLabourPerson>(
        builder: (_) =>
            DriverLabourFormScreen(kind: _person.kind, person: _person),
      ),
    );
    if (saved != null && mounted) setState(() => _person = saved);
  }

  Future<void> _reactivate(DriverLocalizations l10n) async {
    final person = _person;
    final confirmed = await showDriverLabourConfirmDialog(
      context,
      title: _isDriver
          ? l10n.dlReactivateDriverTitle
          : l10n.dlReactivateLabourTitle,
      message: l10n.dlReactivateBody(person.name, _warehouse),
      cancelLabel: l10n.dlCancel,
      confirmLabel: l10n.dlReactivate,
      confirmColor: DriverColors.primary500,
      confirmRadius: 12,
    );
    if (!mounted || !confirmed) return;
    if (!await _online(active: true)) return;
    if (!mounted) return;
    setState(() => _active = true);
    ModuleToast.show(
      context,
      kind: ModuleToastKind.success,
      title: _isDriver ? l10n.dlDriverReactivated : l10n.dlLabourReactivated,
      message: l10n.dlBackAtWarehouse(person.name, _warehouse),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final person = _person;
    final alt = altPhoneLine(l10n, person.altPhone, person.altPhoneRelation);

    return ModuleDetailPage(
      title: _isDriver ? l10n.uxDriverDetailsTitle : l10n.uxLabourDetailsTitle,
      actions: _active
          ? [
              DriverLabourDangerOutlineButton(
                key: const Key('driver-labour-deactivate'),
                label: l10n.dlDeactivate,
                iconAsset: DriverLabourAssets.deactivate,
                onPressed: () => _deactivate(l10n),
              ),
              DriverPrimaryButton(
                key: const Key('driver-labour-edit'),
                radius: 12,
                label: l10n.dlEdit,
                icon: SvgPicture.asset(
                  DriverLabourAssets.edit,
                  package: DriverLabourAssets.package,
                  width: 20,
                  height: 20,
                ),
                onPressed: _edit,
              ),
            ]
          : [
              DriverPrimaryButton(
                key: const Key('driver-labour-reactive'),
                radius: 12,
                label: l10n.dlReactivate,
                icon: SvgPicture.asset(
                  DriverLabourAssets.reactivate,
                  package: DriverLabourAssets.package,
                  width: 20,
                  height: 20,
                ),
                onPressed: () => _reactivate(l10n),
              ),
            ],
      children: [
        // Active (green) or deactivated (grey).
        AppDetailStatusBanner(
          tone: _active ? AppDetailTone.done : AppDetailTone.inactive,
          title: _active ? l10n.dlFilterActive : l10n.dlFilterInactive,
        ),
        AppDetailHero(
          icon: Icons.person_outline_rounded,
          label: l10n.dlFullNameLower,
          value: person.name,
          chips: [
            if (person.code.trim().isNotEmpty)
              AppDetailChip(icon: Icons.badge_outlined, label: person.code),
            if (person.warehouse?.trim().isNotEmpty ?? false)
              AppDetailChip(
                icon: Icons.warehouse_outlined,
                label: person.warehouse!,
              ),
          ],
        ),
        DetailSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // A labourer's numbers, each a row to call: their own, and the
              // one of someone who reaches them.
              if (!_isDriver) ...[
                if (person.phone case final own?)
                  ModuleCallRow(
                    key: const Key('labour-call-mobile'),
                    label: l10n.dlMobileLower,
                    value: own,
                    phone: own,
                  )
                else
                  ModuleDetailFact(label: l10n.dlMobileLower, value: '—'),
                const SizedBox(height: 12),
                if (alt != null) ...[
                  ModuleCallRow(
                    key: const Key('labour-call-alternative'),
                    label: l10n.dlAltNumber,
                    value: alt,
                    phone: person.altPhone!,
                  ),
                  const SizedBox(height: 12),
                ],
              ],
              DetailInfoGrid(
                entries: moduleDetailFacts([
                  if (_isDriver)
                    (l10n.dlMobileLower, person.phone ?? l10n.liveNoPhone),
                  (l10n.dlIdNumber, person.idNumber),
                  // The server sends no such date: left out, not a dash.
                  if (person.id == null) (l10n.dlAddedOn, person.dateTime),
                ]),
              ),
            ],
          ),
        ),
        if (person.id == null ||
            (person.photoUrl?.trim().isNotEmpty ?? false) ||
            (person.idProofUrl?.trim().isNotEmpty ?? false))
          DetailSection(
            title: l10n.dlProfilePhoto,
            child: DriverLabourProofPhotos(
              live: person.id != null,
              photoUrl: person.photoUrl,
              idProofUrl: person.idProofUrl,
            ),
          ),
      ],
    );
  }
}
