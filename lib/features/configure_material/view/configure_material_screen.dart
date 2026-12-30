import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_empty_illustration.dart';
import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import '../widgets/configurable_material_tile.dart';
import '../widgets/material_segmented_control.dart';
import 'package:eerl_app/core/theme/app_layout.dart';
import 'package:eerl_app/shared/widgets/app_load_error_view.dart';

enum _MaterialCollectionType { d2d, mrfStation, ramp }

class ConfigureMaterialScreen extends StatefulWidget {
  const ConfigureMaterialScreen({super.key});

  @override
  State<ConfigureMaterialScreen> createState() =>
      _ConfigureMaterialScreenState();
}

class _ConfigureMaterialScreenState extends State<ConfigureMaterialScreen> {
  bool _showPlastic = true;
  bool _typeDropdownOpen = true;
  bool _hasChanges = false;
  bool _loading = true;
  bool _saving = false;
  Object? _error;
  _MaterialCollectionType _collectionType = _MaterialCollectionType.d2d;
  List<_MaterialCollectionType> _availableTypes = const [];
  List<ItemModel> _plasticItems = const [];
  List<ItemModel> _nonPlasticItems = const [];

  /// Not listed (no price), but saved with the tab.
  List<ItemModel> _hiddenPlasticItems = const [];
  List<ItemModel> _hiddenNonPlasticItems = const [];

  List<ItemModel> get _visibleItems =>
      _showPlastic ? _plasticItems : _nonPlasticItems;

  String get _channel => switch (_collectionType) {
    _MaterialCollectionType.d2d => 'D2D',
    _MaterialCollectionType.mrfStation => 'MRF',
    _MaterialCollectionType.ramp => 'RAMP',
  };

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final channels = await EerlLocalRepository.instance.getChannels();
      final availableTypes = channels
          .map((entry) => _typeForChannel(entry.channel))
          .whereType<_MaterialCollectionType>()
          .toList(growable: false);
      if (availableTypes.isNotEmpty &&
          !availableTypes.contains(_collectionType)) {
        _collectionType = availableTypes.first;
      }
      final items = await EerlLocalRepository.instance.getItems(
        channel: _channel,
      );
      if (!mounted) return;
      setState(() {
        bool plastic(ItemModel item) =>
            item.materialType.toUpperCase() == 'PLASTIC';
        // A material without a price is not listed, but it stays part of
        // the tab that is saved.
        _plasticItems = items
            .where((item) => plastic(item) && !item.priceMissing)
            .toList();
        _nonPlasticItems = items
            .where((item) => !plastic(item) && !item.priceMissing)
            .toList();
        _hiddenPlasticItems = items
            .where((item) => plastic(item) && item.priceMissing)
            .toList(growable: false);
        _hiddenNonPlasticItems = items
            .where((item) => !plastic(item) && item.priceMissing)
            .toList(growable: false);
        _availableTypes = availableTypes.isEmpty
            ? _MaterialCollectionType.values
            : availableTypes;
        _hasChanges = false;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  _MaterialCollectionType? _typeForChannel(String channel) =>
      switch (channel.trim().toUpperCase()) {
        'D2D' => _MaterialCollectionType.d2d,
        'MRF' => _MaterialCollectionType.mrfStation,
        'RAMP' => _MaterialCollectionType.ramp,
        _ => null,
      };

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.backgroundColor,
    body: SafeArea(
      bottom: false,
      child: AppLayout.centered(
        Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                    sliver: SliverList.list(
                      children: [
                        _BackButton(
                          onTap: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          context.l10n.configureMaterialsTitle,
                          style: AppTextStyles.semiboldH6_20,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.l10n.configureMaterialsSubtitle,
                          style: AppTextStyles.mediumSH8_14.copyWith(
                            color: AppColors.neutral600,
                          ),
                        ),
                        const SizedBox(height: 24),
                        MaterialSegmentedControl(
                          plasticLabel: context.l10n.configurePlasticCount(
                            _plasticItems.length,
                          ),
                          nonPlasticLabel: context.l10n
                              .configureNonPlasticCount(
                                _nonPlasticItems.length,
                              ),
                          showPlastic: _showPlastic,
                          onChanged: (value) =>
                              setState(() => _showPlastic = value),
                        ),
                        const SizedBox(height: 24),
                        _requiredLabel(context.l10n.collectionTypeLabel),
                        const SizedBox(height: 8),
                        _TypeSelector(
                          open: _typeDropdownOpen,
                          label: _typeDropdownOpen
                              ? context.l10n.collectionSelectType
                              : _typeLabel,
                          icon: _typeDropdownOpen ? null : _typeIcon,
                          onTap: () => setState(
                            () => _typeDropdownOpen = !_typeDropdownOpen,
                          ),
                        ),
                        if (_typeDropdownOpen)
                          _TypeDropdown(
                            selected: _collectionType,
                            types: _availableTypes,
                            onSelected: (type) {
                              setState(() {
                                _collectionType = type;
                              });
                              _loadItems();
                            },
                          ),
                        SizedBox(height: _typeDropdownOpen ? 10 : 24),
                      ],
                    ),
                  ),
                  if (_loading)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_error != null)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppLoadErrorView(onRetry: _loadItems),
                    )
                  else if (_visibleItems.isEmpty)
                    // Nothing on this tab for the chosen type.
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        key: const Key('configure-material-empty'),
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const AppEmptyIllustration(opacity: .3),
                            const SizedBox(height: 16),
                            Text(
                              context.l10n.configureNoMaterials,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.semiboldH8_16.copyWith(
                                color: AppColors.neutral400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverReorderableList(
                        itemCount: _visibleItems.length,
                        onReorderItem: _reorder,
                        itemBuilder: (context, index) {
                          final item = _visibleItems[index];
                          return Padding(
                            key: ValueKey(
                              '${_showPlastic ? 'p' : 'n'}-${item.id}',
                            ),
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ConfigurableMaterialTile(
                              color: item.colour,
                              index: index,
                              // Local name first; the items-table name under it.
                              // Without a local name, the item name is the title.
                              label: item.displayName,
                              subtitle: _hasLocalName(item) ? item.name : null,
                              selected: item.isSelected == true,
                              onSelected: (selected) =>
                                  _toggleItem(index, selected),
                            ),
                          );
                        },
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  key: const Key('configure-material-save'),
                  onPressed: _hasChanges && !_saving ? _saveOrder : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary500,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.neutral400,
                    disabledForegroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    textStyle: AppTextStyles.semiboldH9_14,
                  ),
                  child: Text(context.l10n.configureSaveOrder),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _requiredLabel(String label) => Text.rich(
    TextSpan(
      text: label,
      children: const [
        TextSpan(
          text: ' *',
          style: TextStyle(color: AppColors.red600),
        ),
      ],
    ),
    style: AppTextStyles.mediumSH8_14,
  );

  String get _typeLabel => switch (_collectionType) {
    _MaterialCollectionType.d2d => context.l10n.d2d,
    _MaterialCollectionType.mrfStation => context.l10n.mrfStation,
    _MaterialCollectionType.ramp => context.l10n.ramp,
  };

  String get _typeIcon => switch (_collectionType) {
    _MaterialCollectionType.d2d => 'assets/icons/home/collection_d2d.svg',
    _MaterialCollectionType.mrfStation =>
      'assets/icons/home/collection_mrf.svg',
    _MaterialCollectionType.ramp => 'assets/icons/home/collection_ramp.svg',
  };

  void _toggleItem(int index, bool selected) {
    setState(() {
      final list = _visibleItems;
      final item = list[index];
      list[index] = ItemModel(
        id: item.id,
        name: item.name,
        categoryName: item.categoryName,
        materialType: item.materialType,
        colour: item.colour,
        hsnCode: item.hsnCode,
        unitCode: item.unitCode,
        unitName: item.unitName,
        rate: item.rate,
        isSelected: selected,
        sortOrder: item.sortOrder,
      );
      _hasChanges = true;
    });
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      final list = _visibleItems;
      final item = list.removeAt(oldIndex);
      list.insert(newIndex, item);
      _hasChanges = true;
    });
  }

  /// A local name that is set and differs from the item name.
  bool _hasLocalName(ItemModel item) {
    final local = item.localName?.trim() ?? '';
    return local.isNotEmpty && local != item.name.trim();
  }

  Future<void> _saveOrder() async {
    setState(() => _saving = true);
    try {
      await EerlLocalRepository.instance.saveItemConfiguration(
        channel: _channel,
        tab: _showPlastic ? 'PLASTIC' : 'NON_PLASTIC',
        // The server takes the whole tab: the materials not listed here
        // go after the listed ones, as they were.
        items: [
          ..._visibleItems,
          ...(_showPlastic ? _hiddenPlasticItems : _hiddenNonPlasticItems),
        ],
      );
      if (!mounted) return;
      setState(() {
        _typeDropdownOpen = false;
        _hasChanges = false;
        _saving = false;
      });
      AppTopNotification.show(
        context,
        key: const Key('configure-material-saved-notification'),
        title: context.l10n.toastSequenceSaved,
        subtitle: context.l10n.configureSequenceSaved,
        tone: AppTopNotificationTone.success,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _saving = false;
      });
      AppSnackbar.error(
        context,
        title: context.l10n.toastSequenceNotSaved,
        message: error.toString(),
      );
    }
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: InkWell(
      key: const Key('configure-material-back'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 40,
        height: 40,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.primary500,
          borderRadius: BorderRadius.circular(10),
        ),
        child: SvgPicture.asset('assets/icons/records/back.svg'),
      ),
    ),
  );
}

class _TypeSelector extends StatelessWidget {
  const _TypeSelector({
    required this.open,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final bool open;
  final String label;
  final String? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      margin: EdgeInsets.only(bottom: 8),
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.cool400),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            SvgPicture.asset(
              icon!,
              width: 20,
              height: 20,
              colorFilter: const ColorFilter.mode(
                AppColors.neutral900,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(child: Text(label, style: AppTextStyles.regularB7_14)),
          AnimatedRotation(
            turns: open ? .5 : 0,
            duration: const Duration(milliseconds: 160),
            child: SvgPicture.asset(
              'assets/icons/home/chevron_down.svg',
              width: 20,
              height: 20,
            ),
          ),
        ],
      ),
    ),
  );
}

class _TypeDropdown extends StatelessWidget {
  const _TypeDropdown({
    required this.selected,
    required this.types,
    required this.onSelected,
  });

  final _MaterialCollectionType selected;
  final List<_MaterialCollectionType> types;
  final ValueChanged<_MaterialCollectionType> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.cool400),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: List.generate(types.length, (index) {
          final selectedType = selected == types[index];
          return InkWell(
            onTap: () => onSelected(types[index]),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: AppColors.neutral400),
                    ),
                    child: selectedType
                        ? const DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary500,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  SvgPicture.asset(
                    switch (types[index]) {
                      _MaterialCollectionType.d2d =>
                        'assets/icons/home/collection_d2d.svg',
                      _MaterialCollectionType.mrfStation =>
                        'assets/icons/home/collection_mrf.svg',
                      _MaterialCollectionType.ramp =>
                        'assets/icons/home/collection_ramp.svg',
                    },
                    width: 20,
                    height: 20,
                    colorFilter: const ColorFilter.mode(
                      AppColors.neutral900,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(switch (types[index]) {
                    _MaterialCollectionType.d2d => context.l10n.d2d,
                    _MaterialCollectionType.mrfStation =>
                      context.l10n.mrfStation,
                    _MaterialCollectionType.ramp => context.l10n.ramp,
                  }, style: AppTextStyles.regularB7_14),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
