import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:flutter/widgets.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// Answer of a button whose screen is not built yet.
void showIecComingSoon(BuildContext context) => AppSnackbar.show(
  context,
  title: IecLocalizations.of(context).comingSoonTitle,
  message: IecLocalizations.of(context).comingSoon,
);
