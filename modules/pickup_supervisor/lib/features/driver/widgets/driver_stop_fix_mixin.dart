import 'package:flutter/widgets.dart';
import 'package:pickup_supervisor/features/driver/data/driver_stop_entry.dart';
import 'package:pickup_supervisor/features/driver/service/driver_stop_location.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// The GPS check of a live stop form: started when the form opens, shown as
/// "Location matched / not matched", and saved with the entry.
mixin DriverStopFixMixin<T extends StatefulWidget> on State<T> {
  DriverStopFix? stopFix;
  bool checkingFix = false;

  /// Starts the check for a live [target]; the design preview skips it.
  void startStopFix(DriverStopTarget? target) {
    if (target == null) return;
    checkingFix = true;
    DriverStopLocation.check(stopLat: target.lat, stopLng: target.lng).then((
      fix,
    ) {
      if (!mounted) return;
      setState(() {
        stopFix = fix;
        checkingFix = false;
      });
    });
  }

  /// Green only when matched; the design preview is always matched.
  bool fixMatched(DriverStopTarget? target, {bool preview = true}) =>
      target == null ? preview : stopFix?.matched ?? false;

  /// The form's location line.
  String fixLabel(
    DriverLocalizations l10n,
    DriverStopTarget? target, {
    bool preview = true,
  }) {
    if (target == null) {
      return preview ? l10n.locationMatched : l10n.locationNotMatched;
    }
    if (checkingFix) return l10n.findingYourLocationStatus;
    return switch (stopFix?.matched) {
      true => l10n.liveLocationMatchedAt(
        (stopFix!.distanceM ?? 0).round().toString(),
      ),
      false => l10n.liveLocationNotMatchedAt(
        (stopFix!.distanceM ?? 0).round().toString(),
      ),
      null => l10n.liveLocationUnknown,
    };
  }

  /// The "not at the pickup point" warning shows only on a real mismatch.
  bool fixMismatch(DriverStopTarget? target, {bool preview = true}) =>
      target == null ? !preview : stopFix?.matched == false;
}
