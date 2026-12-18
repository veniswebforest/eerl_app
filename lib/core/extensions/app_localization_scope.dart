import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// Gives a shared widget the main app's texts inside the two modules too,
/// also where only the module's own texts are loaded.
class AppLocalizationScope extends StatelessWidget {
  const AppLocalizationScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Localizations.override(
    context: context,
    delegates: const [AppLocalizations.delegate],
    child: child,
  );
}
