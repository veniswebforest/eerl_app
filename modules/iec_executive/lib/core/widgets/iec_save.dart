import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:flutter/widgets.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';

/// Saves what a form or a button holds before anything says it is done.
/// While it runs [saving] is true: the button shows it and a second tap does
/// nothing. When the save fails its message is shown and the form stays.
mixin IecSaver<T extends StatefulWidget> on State<T> {
  bool saving = false;

  /// True when [save] went through, or there was nothing to call.
  Future<bool> saveFirst(
    Future<void> Function()? save, {
    required String failedTitle,
  }) async {
    if (save == null) return true;
    if (saving) return false;
    setState(() => saving = true);
    try {
      await save();
      return mounted;
    } catch (error) {
      if (mounted) {
        ModuleToast.show(
          context,
          kind: ModuleToastKind.error,
          title: failedTitle,
          message: error is LocalWriteValidationException
              ? error.message
              : IecLocalizations.of(context).requestNotSentMessage,
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}
