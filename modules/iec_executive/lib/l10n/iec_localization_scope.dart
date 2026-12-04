import 'package:flutter/widgets.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// Adds the module's strings, in the host app's language, below [child].
class IecLocalizationScope extends StatelessWidget {
  const IecLocalizationScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Localizations.override(
      context: context,
      delegates: const [IecLocalizations.delegate],
      child: child,
    );
  }
}
