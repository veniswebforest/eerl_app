import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/profile/model/iec_profile.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';

/// "2 visits, 1 registration"
String _counts(IecLocalizations l10n, IecUnsent unsent) => [
  if (unsent.changes > 0) l10n.changesCount(unsent.changes),
  if (unsent.visits > 0) l10n.visitsCount(unsent.visits),
  if (unsent.registrations > 0) l10n.registrationsCount(unsent.registrations),
].join(', ');

Widget _title(String text) => Text(
  text,
  textAlign: TextAlign.center,
  style: AppTextStyles.boldH6_20.copyWith(color: AppColors.neutral950),
);

Widget _message(String text) => Text(
  text,
  textAlign: TextAlign.center,
  style: AppTextStyles.mediumSH8_14.copyWith(color: AppColors.neutral700),
);

Widget _closeRow(BuildContext context, String icon) => Stack(
  children: [
    Center(child: SvgPicture.asset(icon, height: 56)),
    Positioned(
      right: 0,
      top: 0,
      child: InkResponse(
        key: const Key('iec-popup-close'),
        onTap: () => Navigator.of(context).pop(),
        child: SvgPicture.asset(IecAssets.syncClose, width: 24, height: 24),
      ),
    ),
  ],
);

Future<T?> _popup<T>(
  BuildContext context,
  List<Widget> Function(BuildContext, IecLocalizations) children,
) => showModulePopup<T>(
  context,
  builder: (_) => IecLocalizationScope(
    child: Builder(
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children(context, IecLocalizations.of(context)),
      ),
    ),
  ),
);

/// The sync popup. Answers true when "Sync now" was pressed; with nothing
/// waiting it shows "Everything is sent".
Future<bool?> showIecSyncPopup(BuildContext context, IecUnsent unsent) =>
    _popup<bool>(
      context,
      (context, l10n) => [
        _closeRow(context, IecAssets.syncCloud),
        const SizedBox(height: 20),
        _title(unsent.nothing ? l10n.everythingSent : l10n.sendSaved),
        const SizedBox(height: 16),
        if (unsent.nothing) ...[
          _message(l10n.lastSyncedMinutes(2)),
          const SizedBox(height: 20),
          DashboardButton(
            key: const Key('iec-sync-back'),
            label: l10n.back,
            radius: 12,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ] else
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cool400),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.yellow50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: SvgPicture.asset(IecAssets.syncPending),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.notSent(_counts(l10n, unsent)),
                        style: AppTextStyles.semiboldH8_16.copyWith(
                          color: AppColors.neutral950,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DashboardButton(
                  key: const Key('iec-sync-now'),
                  label: l10n.syncNow,
                  radius: 12,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ],
            ),
          ),
      ],
    );

Widget _twoButtons(
  BuildContext context, {
  required String cancel,
  required String confirm,
}) => Row(
  children: [
    Expanded(
      child: DashboardButton(
        key: const Key('iec-popup-cancel'),
        label: cancel,
        variant: DashboardButtonVariant.neutral,
        radius: 12,
        onPressed: () => Navigator.of(context).pop(false),
      ),
    ),
    const SizedBox(width: 12),
    Expanded(
      child: DashboardButton(
        key: const Key('iec-popup-confirm'),
        label: confirm,
        variant: DashboardButtonVariant.filledDanger,
        radius: 12,
        onPressed: () => Navigator.of(context).pop(true),
      ),
    ),
  ],
);

/// "Log out?", warning first about what is not sent yet.
Future<bool?> showIecLogoutPopup(
  BuildContext context, {
  required IecUnsent unsent,
  required String headName,
}) => _popup<bool>(
  context,
  (context, l10n) => [
    Center(child: SvgPicture.asset(IecAssets.logoutDialog, height: 56)),
    const SizedBox(height: 20),
    _title(l10n.logoutQuestion),
    const SizedBox(height: 12),
    _message(
      unsent.nothing
          ? l10n.logoutAllSent(headName)
          : l10n.logoutNotSent(_counts(l10n, unsent)),
    ),
    if (!unsent.nothing) ...[
      const SizedBox(height: 16),
      Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.rejectedLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(IecAssets.logoutWarning, width: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  l10n.notSent(_counts(l10n, unsent)),
                  style: AppTextStyles.semiboldH9_14.copyWith(
                    color: AppColors.red600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
    const SizedBox(height: 20),
    _twoButtons(context, cancel: l10n.staySignedIn, confirm: l10n.logout),
  ],
);

/// "Are you sure?" before the code goes to the Collection Head.
Future<bool?> showIecDeleteAccountPopup(
  BuildContext context, {
  required String headName,
}) => _popup<bool>(
  context,
  (context, l10n) => [
    Center(child: SvgPicture.asset(IecAssets.deleteConfirm, height: 55)),
    const SizedBox(height: 20),
    _title(l10n.areYouSure),
    const SizedBox(height: 12),
    _message(l10n.headGetsCode(headName)),
    const SizedBox(height: 20),
    _twoButtons(context, cancel: l10n.cancel, confirm: l10n.delete),
  ],
);
