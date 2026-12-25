import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// Name of a request kind, on its Inbox card and its screen.
String iecRequestKindTitle(IecLocalizations l10n, IecRequestKind kind) =>
    switch (kind) {
      IecRequestKind.scheduleChange => l10n.requestScheduleChange,
      IecRequestKind.locationChange => l10n.requestLocationChange,
      IecRequestKind.personAtPickupPoint => l10n.requestPersonAtPickupPoint,
      IecRequestKind.pausePickups => l10n.requestPausePickups,
      IecRequestKind.pointDetails => l10n.requestPointDetails,
      IecRequestKind.complaint => l10n.requestComplaint,
    };
