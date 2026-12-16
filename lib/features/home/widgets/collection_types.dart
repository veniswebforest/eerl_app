import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/features/collection/model/collection_entry_state.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'home_assets.dart';
import 'home_styles.dart';

/// List of available collection types: D2D, MRF Station, Ramp.
class CollectionTypes extends StatefulWidget {
  const CollectionTypes({super.key, this.onTypeTap, this.channelLoader});

  final ValueChanged<CollectionType>? onTypeTap;
  final Future<List<CenterChannelModel>> Function()? channelLoader;

  @override
  State<CollectionTypes> createState() => _CollectionTypesState();
}

class _CollectionTypesState extends State<CollectionTypes> {
  List<CollectionType>? _types;
  int _bootstrapRevision = -1;

  @override
  void initState() {
    super.initState();
    _bootstrapRevision = BootstrapSyncService.instance.revision;
    BootstrapSyncService.instance.addListener(_reloadAfterBootstrap);
    EerlLocalRepository.instance.activeCenterNotifier.addListener(_load);
    unawaited(_load());
  }

  @override
  void dispose() {
    BootstrapSyncService.instance.removeListener(_reloadAfterBootstrap);
    EerlLocalRepository.instance.activeCenterNotifier.removeListener(_load);
    super.dispose();
  }

  void _reloadAfterBootstrap() {
    final revision = BootstrapSyncService.instance.revision;
    if (revision == _bootstrapRevision) return;
    _bootstrapRevision = revision;
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final channels =
          await (widget.channelLoader?.call() ??
              EerlLocalRepository.instance.getChannels());
      if (!mounted) return;
      final types = channels
          .map((channel) => _typeFromChannel(channel.channel))
          .whereType<CollectionType>()
          .toList(growable: false);
      setState(() => _types = types);
    } catch (_) {
      if (mounted) setState(() => _types = const []);
    }
  }

  CollectionType? _typeFromChannel(String channel) =>
      switch (channel.trim().toUpperCase()) {
        'D2D' => CollectionType.d2d,
        'MRF' => CollectionType.mrfStation,
        'RAMP' => CollectionType.ramp,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final types = _types;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.collectionTypes, style: HomeStyles.sectionTitle),
        const SizedBox(height: 4),
        Text(
          context.l10n.collectionTypesAssignedHint,
          style: AppTextStyles.mediumSH9_12.copyWith(
            fontSize: 13,
            color: AppColors.neutral500,
          ),
        ),
        const SizedBox(height: 10),
        if (types == null)
          const Center(child: CircularProgressIndicator())
        else if (types.isNotEmpty)
          // The assigned types side by side; IntrinsicHeight evens them.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < types.length; index++) ...[
                  if (index > 0) const SizedBox(width: 8),
                  Expanded(child: _item(context, types[index])),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _item(BuildContext context, CollectionType type) => switch (type) {
    CollectionType.d2d => CollectionTypeItem(
      key: const Key('home-collection-type-d2d'),
      iconAsset: HomeAssets.collectionD2d,
      iconColor: AppColors.secondary500,
      iconBg: AppColors.secondary100,
      title: context.l10n.d2d,
      subtitle: context.l10n.smcVehicle,
      onTap: () => widget.onTypeTap?.call(type),
    ),
    CollectionType.mrfStation => CollectionTypeItem(
      key: const Key('home-collection-type-mrf'),
      iconAsset: HomeAssets.collectionMrf,
      iconColor: AppColors.orchid,
      iconBg: AppColors.orchidLight,
      title: context.l10n.mrfStation,
      subtitle: context.l10n.materialRecoveryFacility,
      onTap: () => widget.onTypeTap?.call(type),
    ),
    CollectionType.ramp => CollectionTypeItem(
      key: const Key('home-collection-type-ramp'),
      iconAsset: HomeAssets.collectionRamp,
      iconColor: AppColors.purple,
      iconBg: AppColors.purpleLight,
      title: context.l10n.ramp,
      subtitle: context.l10n.retailDealer,
      onTap: () => widget.onTypeTap?.call(type),
    ),
  };
}

/// Single tappable row inside [CollectionTypes].
class CollectionTypeItem extends StatelessWidget {
  const CollectionTypeItem({
    super.key,
    required this.iconAsset,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String iconAsset;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // A tile: icon and a green go-arrow, then the type and who it is for.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [HomeStyles.cardShadow],
      ),
      child: Material(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        // A light tint of the icon's own colour.
                        color: iconColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SvgPicture.asset(
                        iconAsset,
                        colorFilter: ColorFilter.mode(
                          iconColor,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 28,
                      height: 28,
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.primary500,
                        shape: BoxShape.circle,
                      ),
                      child: SvgPicture.asset(HomeAssets.chevronRight),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.semiboldH9_14.copyWith(color: iconColor),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: AppColors.neutral600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
