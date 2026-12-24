import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:flutter/widgets.dart';

/// Answer of a button whose screen is not built yet.
void showCustomerComingSoon(BuildContext context) => AppSnackbar.show(
  context,
  title: CustomerLocalizations.of(context).comingSoonTitle,
  message: CustomerLocalizations.of(context).comingSoon,
);
