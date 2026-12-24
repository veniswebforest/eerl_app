import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:flutter/widgets.dart';

/// Adds the module's strings, in the host app's language, below [child].
class CustomerLocalizationScope extends StatelessWidget {
  const CustomerLocalizationScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Localizations.override(
      context: context,
      delegates: const [CustomerLocalizations.delegate],
      child: child,
    );
  }
}
