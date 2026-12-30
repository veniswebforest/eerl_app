import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/utils/input_formatters.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/logging/app_logger.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_required_text.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_data_source.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import '../model/create_transfer_request_view.dart';
import '../widgets/transfer_material_card.dart';
import '../widgets/transfer_request_success_dialog.dart';
import 'package:eerl_app/shared/widgets/app_load_error_view.dart';

class CreateTransferRequestScreen extends StatefulWidget {
  const CreateTransferRequestScreen({
    super.key,
    this.initialView = CreateTransferRequestView.items,
    this.stockLoader,
  });

  final CreateTransferRequestView initialView;
  final Future<List<StockModel>> Function()? stockLoader;

  @override
  State<CreateTransferRequestScreen> createState() =>
      _CreateTransferRequestScreenState();
}

class _CreateTransferRequestScreenState
    extends State<CreateTransferRequestScreen> {
  late final LocalQueryController<List<StockModel>> _controller;
  final Map<String, TextEditingController> _quantityControllers = {};
  final TextEditingController _estimatedExpenseController =
      TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _selectedItemId;
  String _query = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = LocalQueryController(
      widget.stockLoader ?? EerlLocalRepository.instance.getTransferStockInHand,
    )..load();
    _estimatedExpenseController.addListener(_quantityChanged);
  }

  @override
  void dispose() {
    _controller.dispose();
    _estimatedExpenseController.dispose();
    _noteController.dispose();
    for (final controller in _quantityControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _quantityController(String itemId) =>
      _quantityControllers.putIfAbsent(itemId, () {
        final controller = TextEditingController();
        controller.addListener(_quantityChanged);
        return controller;
      });

  void _quantityChanged() {
    if (mounted) setState(() {});
  }

  bool get _hasValidQuantities {
    final itemId = _selectedItemId;
    if (itemId == null) return false;
    final stockByItem = {
      for (final stock in _controller.data ?? const <StockModel>[])
        stock.itemId: stock.qty,
    };
    final quantity = double.tryParse(_quantityControllers[itemId]?.text ?? '');
    final available = stockByItem[itemId];
    return quantity != null &&
        quantity > 0 &&
        available != null &&
        quantity <= available;
  }

  double? get _estimatedExpense =>
      double.tryParse(_estimatedExpenseController.text.trim());

  /// PUT /transfers: estimatedExpense is optional, 0 to 9,999,999.
  bool get _hasValidExpense =>
      _estimatedExpenseController.text.trim().isEmpty ||
      (_estimatedExpense != null &&
          _estimatedExpense!.isFinite &&
          _estimatedExpense! >= 0 &&
          _estimatedExpense! <= AppInputLimits.maxWalletAmount);

  Map<String, double> get _selectedQuantities {
    final itemId = _selectedItemId;
    if (itemId == null) return const {};
    return {itemId: double.parse(_quantityControllers[itemId]!.text)};
  }

  void _toggleItem(String itemId) {
    setState(() {
      _selectedItemId = _selectedItemId == itemId ? null : itemId;
    });
  }

  Future<void> _continue() async {
    if (!_hasValidQuantities || !_hasValidExpense || _saving) return;
    setState(() => _saving = true);
    try {
      await EerlLocalRepository.instance.saveTransferRequest(
        itemQuantities: _selectedQuantities,
        estimatedExpense: _estimatedExpense,
        note: _noteController.text,
      );
      unawaited(BootstrapSyncService.instance.triggerAfterLocalMutation());
      if (!mounted) return;
      final submitted = await showDialog<bool>(
        context: context,
        barrierColor: Colors.black.withValues(alpha: .58),
        builder: (_) => const TransferRequestSuccessDialog(),
      );
      if (submitted == true && mounted) Navigator.of(context).pop();
    } on TransferStockUnavailableException catch (error) {
      if (!mounted) return;
      AppLogger.diagnostic('TRANSFER_VALIDATION', error.toString());
      await _controller.load();
      if (!mounted) return;
      AppSnackbar.error(
        context,
        title: context.l10n.toastTransferNotSaved,
        message: context.l10n.transferStockValidation,
      );
    } catch (error) {
      if (!mounted) return;
      AppLogger.error('TRANSFER_SAVE', error.toString());
      AppSnackbar.error(
        context,
        title: context.l10n.toastTransferNotSaved,
        message: context.l10n.uiTransferNotSaved,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.backgroundColor,
    body: SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          // The same header, spacing and pinned button as the other
          // redesigned screens (Select Role, the detail screens).
          final header = AppDetailHeader(
            title: context.l10n.transferSelectItemsTitle,
            backKey: const Key('create-transfer-back'),
          );
          final action = AppDetailActionBar(
            children: [
              _ContinueButton(
                onPressed: _hasValidQuantities && _hasValidExpense && !_saving
                    ? _continue
                    : null,
                busy: _saving,
              ),
            ],
          );
          if (_controller.isLoading && !_controller.hasData) {
            return AppDetailBody(
              header: header,
              actions: action,
              children: const [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            );
          }
          if (_controller.error != null) {
            return AppDetailBody(
              header: header,
              children: [AppLoadErrorView(onRetry: _controller.load)],
            );
          }
          return AppDetailBody(
            scrollKey: const Key('create-transfer-scroll'),
            onRefresh: _controller.load,
            header: header,
            actions: action,
            children: _content(
              context,
              _controller.data ?? const <StockModel>[],
            ),
          );
        },
      ),
    ),
  );

  List<Widget> _content(BuildContext context, List<StockModel> stocks) {
    final normalizedQuery = _query.trim().toLowerCase();
    final visibleStocks = stocks
        .where(
          (stock) =>
              normalizedQuery.isEmpty ||
              (stock.displayName ?? stock.itemId).toLowerCase().contains(
                normalizedQuery,
              ) ||
              (stock.name ?? '').toLowerCase().contains(normalizedQuery),
        )
        .toList(growable: false);

    Widget card(StockModel stock) {
      final selected = _selectedItemId == stock.itemId;
      final enteredQuantity = double.tryParse(
        _quantityControllers[stock.itemId]?.text ?? '',
      );
      // The material's own unit: KG or PCS.
      final code = stock.unitCode?.trim().toUpperCase() ?? '';
      final unit = code.isEmpty ? 'KG' : code;
      return TransferMaterialCard(
        key: Key('transfer-material-${stock.itemId}'),
        name: stock.displayName ?? stock.itemId,
        standardName: stock.standardNameBeneathAlias,
        capacity: context.l10n.transferAvailableStock(
          '${stock.qty.toStringAsFixed(2)} $unit',
        ),
        selected: selected,
        onTap: () => _toggleItem(stock.itemId),
        child: _QuantityField(
          itemId: stock.itemId,
          unit: unit,
          controller: _quantityController(stock.itemId),
          errorText: enteredQuantity != null && enteredQuantity > stock.qty
              ? context.l10n.transferStockValidation
              : null,
        ),
      );
    }

    return [
      // What to do, in full (the header keeps one line).
      Text(
        context.l10n.transferSelectItemsSubtitle,
        style: AppTextStyles.mediumSH8_14.copyWith(color: AppColors.neutral600),
      ),
      if (stocks.length > 3)
        _SearchField(
          hint: context.l10n.transferSearchHint,
          onChanged: (value) => setState(() => _query = value),
        ),
      if (visibleStocks.isEmpty)
        DetailSectionCardShell(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
          child: Text(
            context.l10n.transferEmptyMessage,
            textAlign: TextAlign.center,
            style: AppTextStyles.mediumSH8_14.copyWith(
              color: AppColors.neutral600,
            ),
          ),
        )
      else
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, stock) in visibleStocks.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              card(stock),
            ],
          ],
        ),
      DetailSectionCardShell(
        child: _TransferRequestFields(
          estimatedExpenseController: _estimatedExpenseController,
          noteController: _noteController,
        ),
      ),
    ];
  }
}

/// The outline every field on this screen uses: white, 10 px corners, grey
/// until focused, red on an error.
InputDecoration _fieldDecoration(String hint, {String? errorText}) =>
    InputDecoration(
      hintText: hint,
      errorText: errorText,
      hintStyle: AppTextStyles.regularB7_14.copyWith(
        color: AppColors.neutral400,
      ),
      isDense: true,
      filled: true,
      fillColor: AppColors.neutral50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.cool300),
        borderRadius: BorderRadius.circular(10),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.primary500, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.red500),
        borderRadius: BorderRadius.circular(10),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.red500, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
    );

TextStyle get _labelStyle =>
    AppTextStyles.mediumSH8_14.copyWith(color: AppColors.neutral950);

/// Estimated expense and note, in one white card under the materials.
class _TransferRequestFields extends StatelessWidget {
  const _TransferRequestFields({
    required this.estimatedExpenseController,
    required this.noteController,
  });

  final TextEditingController estimatedExpenseController;
  final TextEditingController noteController;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppRequiredText(
        context.l10n.transferDetailEstimatedExpense,
        style: _labelStyle,
      ),
      const SizedBox(height: 6),
      TextField(
        key: const Key('transfer-estimated-expense'),
        controller: estimatedExpenseController,
        keyboardType: AppKeyboards.decimal,
        textInputAction: TextInputAction.next,
        inputFormatters: AppInputFormatters.money(
          maxValue: AppInputLimits.maxWalletAmount,
        ),
        style: AppTextStyles.regularB7_14,
        decoration: _fieldDecoration(
          context.l10n.transferEstimatedExpenseHint,
        ).copyWith(prefixText: '₹ '),
      ),
      const SizedBox(height: 14),
      Text(context.l10n.transferNoteLabel, style: _labelStyle),
      const SizedBox(height: 6),
      TextField(
        key: const Key('transfer-note'),
        controller: noteController,
        minLines: 2,
        maxLines: 4,
        keyboardType: AppKeyboards.multiline,
        textInputAction: TextInputAction.newline,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [
          LengthLimitingTextInputFormatter(AppInputLimits.shortText),
        ],
        style: AppTextStyles.regularB7_14,
        decoration: _fieldDecoration(context.l10n.transferNoteHint),
      ),
    ],
  );
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.hint, required this.onChanged});
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    key: const Key('create-transfer-search'),
    textInputAction: TextInputAction.search,
    onChanged: onChanged,
    style: AppTextStyles.regularB7_14,
    decoration: _fieldDecoration(hint).copyWith(
      prefixIcon: Padding(
        padding: const EdgeInsets.all(12),
        child: SvgPicture.asset(
          'assets/icons/wallet/search.svg',
          width: 20,
          height: 20,
        ),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.cool200),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.primary500, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}

/// How much to send, under the picked material.
class _QuantityField extends StatelessWidget {
  const _QuantityField({
    required this.itemId,
    required this.unit,
    required this.controller,
    this.errorText,
  });
  final String itemId;

  /// `KG` or `PCS`, as the material is counted.
  final String unit;

  /// Pieces are whole; a weight takes decimals.
  bool get _whole => unit == 'PCS';
  final TextEditingController controller;
  final String? errorText;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Divider(height: 1, color: AppColors.primary100),
      const SizedBox(height: 12),
      AppRequiredText(
        context.l10n.transferTotalUnitLabel(unit),
        style: _labelStyle,
      ),
      const SizedBox(height: 6),
      TextField(
        key: Key('transfer-item-kg-$itemId'),
        controller: controller,
        autofocus: controller.text.isEmpty,
        keyboardType: _whole ? AppKeyboards.number : AppKeyboards.decimal,
        textInputAction: TextInputAction.next,
        inputFormatters: _whole
            ? AppInputFormatters.digits(maxLength: 6)
            : AppInputFormatters.quantity(),
        style: AppTextStyles.semiboldH8_16.copyWith(
          color: AppColors.neutral950,
        ),
        decoration:
            _fieldDecoration(
              context.l10n.transferTotalUnitHint(unit),
              errorText: errorText,
            ).copyWith(
              suffixText: unit,
              suffixStyle: AppTextStyles.semiboldH9_14.copyWith(
                color: AppColors.neutral600,
              ),
            ),
      ),
    ],
  );
}

class _ContinueButton extends StatelessWidget {
  const _ContinueButton({required this.onPressed, this.busy = false});
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => FilledButton(
    key: const Key('transfer-continue'),
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.primary500,
      foregroundColor: AppColors.neutral50,
      disabledBackgroundColor: AppColors.cool200,
      disabledForegroundColor: AppColors.neutral500,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    child: busy
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.transferContinuePlain,
                style: AppTextStyles.semiboldH9_14,
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_rounded, size: 20),
            ],
          ),
  );
}
