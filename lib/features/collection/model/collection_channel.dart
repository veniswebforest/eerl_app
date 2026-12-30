import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/features/collection/model/collection_entry_state.dart';
import 'package:eerl_app/features/home/widgets/home_assets.dart';
import 'package:flutter/widgets.dart';

/// A stored channel code (`D2D`, `MRF`, `RAMP`) as the app shows it: the same
/// name, icon and colour as its tile under Collection types on Home.
extension CollectionChannel on CollectionType {
  /// The type of a `collections.channel` value.
  static CollectionType of(String channel) =>
      switch (channel.trim().toUpperCase()) {
        'D2D' => CollectionType.d2d,
        'RAMP' => CollectionType.ramp,
        _ => CollectionType.mrfStation,
      };

  String label(BuildContext context) => switch (this) {
    CollectionType.d2d => context.l10n.d2d,
    CollectionType.mrfStation => context.l10n.mrfStation,
    CollectionType.ramp => context.l10n.ramp,
  };

  String get iconAsset => switch (this) {
    CollectionType.d2d => HomeAssets.collectionD2d,
    CollectionType.mrfStation => HomeAssets.collectionMrf,
    CollectionType.ramp => HomeAssets.collectionRamp,
  };

  Color get color => switch (this) {
    CollectionType.d2d => AppColors.secondary500,
    CollectionType.mrfStation => AppColors.orchid,
    CollectionType.ramp => AppColors.purple,
  };
}
