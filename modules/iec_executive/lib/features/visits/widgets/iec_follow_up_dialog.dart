import 'package:eerl_app/shared/widgets/dashboard/dashboard_date_picker.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// The calendar over the screen; answers the chosen follow-up day.
Future<DateTime?> showIecFollowUpDialog(
  BuildContext context, {
  required DateTime today,
  DateTime? lastDate,
}) {
  // Read here: the dialog is built above the module's localizations.
  final l10n = IecLocalizations.of(context);
  final locale = Localizations.localeOf(context);
  return showDialog<DateTime>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (dialog) => Dialog(
      insetPadding: const EdgeInsets.all(20),
      backgroundColor: Colors.transparent,
      child: Localizations.override(
        context: dialog,
        locale: locale,
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: DashboardDatePicker(
              today: today,
              lastDate: lastDate,
              selected: null,
              note: l10n.pastDaysNote,
              cancelLabel: l10n.cancel,
              doneLabel: l10n.done,
              previousIcon: IecAssets.monthPrev,
              nextIcon: IecAssets.monthNext,
              onCancel: () => Navigator.of(dialog).pop(),
              onDone: (day) => Navigator.of(dialog).pop(day),
            ),
          ),
        ),
      ),
    ),
  );
}
