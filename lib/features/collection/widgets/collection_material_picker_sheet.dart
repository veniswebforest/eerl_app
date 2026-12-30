import 'package:flutter/material.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_layout.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/collection/widgets/d2d_collection_photos_step.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';

/// The centre's materials for "Add collection item": search, Plastic and
/// Non-plastic tabs, one tap picks a material. Materials already on the
/// collection carry a tick and cannot be picked again.
class CollectionMaterialPickerSheet extends StatefulWidget {
  const CollectionMaterialPickerSheet({
    super.key,
    required this.items,
    required this.added,
  });

  final List<ItemModel> items;
  final Set<int> added;

  /// The index in [items] of the picked material, or null when closed.
  static Future<int?> show(
    BuildContext context, {
    required List<ItemModel> items,
    required Set<int> added,
  }) => showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // The sheet draws its own handle; the theme's would be a second one.
    showDragHandle: false,
    backgroundColor: AppColors.neutral50,
    constraints: const BoxConstraints(maxWidth: AppLayout.sheetMaxWidth),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) =>
        CollectionMaterialPickerSheet(items: items, added: Set.of(added)),
  );

  @override
  State<CollectionMaterialPickerSheet> createState() =>
      _CollectionMaterialPickerSheetState();
}

class _CollectionMaterialPickerSheetState
    extends State<CollectionMaterialPickerSheet> {
  late bool _plastic = widget.items.any(_isPlastic) || widget.items.isEmpty;
  String _query = '';

  /// The 3 Dec doc: the tab comes from the material's group, PLASTIC or
  /// anything else.
  static bool _isPlastic(ItemModel item) =>
      item.materialType.trim().toUpperCase() == 'PLASTIC';

  bool _matches(ItemModel item) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return true;
    // The centre's own name or the standard one.
    return item.displayName.toLowerCase().contains(query) ||
        item.name.toLowerCase().contains(query);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final plasticCount = widget.items.where(_isPlastic).length;
    final otherCount = widget.items.length - plasticCount;
    final shown = <int>[
      for (var i = 0; i < widget.items.length; i++)
        if (_isPlastic(widget.items[i]) == _plastic &&
            _matches(widget.items[i]))
          i,
    ];
    final screen = MediaQuery.sizeOf(context).height;
    // As tall as the list needs, from half to 80% of the screen.
    return ConstrainedBox(
      key: const Key('collection-material-sheet'),
      constraints: BoxConstraints(
        minHeight: screen * .5,
        maxHeight: screen * .8,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 10, bottom: 6),
                decoration: BoxDecoration(
                  color: AppColors.cool300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.collectionSelectWasteItem,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.semiboldH7_18,
                    ),
                  ),
                  IconButton(
                    key: const Key('collection-material-sheet-close'),
                    tooltip: l10n.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.neutral600,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: TextField(
                key: const Key('collection-material-search'),
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                style: AppTextStyles.mediumSH8_14,
                decoration: InputDecoration(
                  hintText: l10n.collectionSearchMaterial,
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.neutral500,
                  ),
                  isDense: true,
                  filled: true,
                  fillColor: AppColors.neutral50,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.cool300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppColors.primary500,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _TabPill(
                      key: const Key('collection-material-tab-plastic'),
                      label: l10n.configurePlasticCount(plasticCount),
                      selected: _plastic,
                      onTap: () => setState(() => _plastic = true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TabPill(
                      key: const Key('collection-material-tab-other'),
                      label: l10n.configureNonPlasticCount(otherCount),
                      selected: !_plastic,
                      onTap: () => setState(() => _plastic = false),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: shown.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.collectionNoMaterialFound,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.mediumSH8_14.copyWith(
                            color: AppColors.neutral600,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      itemCount: shown.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, position) {
                        final index = shown[position];
                        return _MaterialRow(
                          key: Key('collection-material-$index'),
                          item: widget.items[index],
                          added: widget.added.contains(index),
                          onTap: () => Navigator.of(context).pop(index),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.primary500 : AppColors.cool100,
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: 44,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.semiboldH9_14.copyWith(
                color: selected ? AppColors.neutral50 : AppColors.neutral900,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _MaterialRow extends StatelessWidget {
  const _MaterialRow({
    super.key,
    required this.item,
    required this.added,
    required this.onTap,
  });

  final ItemModel item;
  final bool added;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final standardName = item.localName?.trim().isNotEmpty == true
        ? item.name
        : null;
    return Material(
      color: added ? AppColors.primary50 : AppColors.neutral50,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: added ? AppColors.primary500 : AppColors.cool200,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        onTap: added ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                CollectionMaterialThumbnail(
                  name: item.displayName,
                  imageUrl: item.imageUrl,
                  colour: item.colour,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.displayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.semiboldH9_14,
                      ),
                      if (standardName != null)
                        Text(
                          standardName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.mediumSH9_12.copyWith(
                            color: AppColors.neutral600,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (added)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.collectionItemAdded,
                        style: AppTextStyles.mediumSH9_12.copyWith(
                          color: AppColors.primary600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.primary500,
                        size: 22,
                      ),
                    ],
                  )
                else
                  Text(
                    _unitLabel(context),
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

  String _unitLabel(BuildContext context) {
    final centreUnit = item.centreUnitName?.trim();
    if (centreUnit != null && centreUnit.isNotEmpty) return centreUnit;
    final code = item.unitCode.trim().toUpperCase();
    if (code == 'KG') return context.l10n.collectionUnitKg;
    if (code == 'PCS' || code == 'PC' || code == 'PIECE') {
      return context.l10n.collectionUnitPcs;
    }
    return item.unitName.isNotEmpty ? item.unitName : item.unitCode;
  }
}
