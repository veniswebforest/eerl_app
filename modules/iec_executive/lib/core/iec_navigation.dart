import 'package:flutter/material.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';

/// Pushes an IEC screen with the module's strings, so back returns to the
/// screen it was opened from.
Future<T?> pushIecScreen<T>(BuildContext context, WidgetBuilder builder) =>
    Navigator.of(context).push<T>(
      MaterialPageRoute<T>(
        builder: (_) => IecLocalizationScope(child: Builder(builder: builder)),
      ),
    );
