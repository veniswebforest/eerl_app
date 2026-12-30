import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_thermal_printer/utils/printer.dart';

import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import 'package:eerl_app/core/services/thermal_printer_service.dart';
import 'package:eerl_app/core/services/thermal_printer_settings.dart';
import 'package:eerl_app/core/services/thermal_slip_table.dart';
import 'package:eerl_app/core/services/thermal_slip_text.dart';
import 'package:eerl_app/core/services/thermal_test_print.dart';
import 'package:eerl_app/features/collection/widgets/slip_preview.dart';
import 'package:eerl_app/features/collection/widgets/table_slip_preview.dart';
import 'package:eerl_app/features/collection/widgets/printer_transport_sheet.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/shared/widgets/app_top_notification.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/shared/widgets/app_load_error_view.dart';

class CollectionReceiptScreen extends StatefulWidget {
  const CollectionReceiptScreen({super.key, required this.collectionId});

  final String collectionId;

  @override
  State<CollectionReceiptScreen> createState() =>
      _CollectionReceiptScreenState();
}

class _CollectionReceiptScreenState extends State<CollectionReceiptScreen> {
  final GlobalKey _receiptBoundaryKey = GlobalKey();
  _ReceiptAction? _activeAction;
  bool _printerConnected = false;

  /// Next print is the five test strips, not the slip.
  bool _testPrint = false;

  /// How this phone's printer prints: the paper size sets the slip's width.
  ThermalPrinterSettings _settings = ThermalPrinterSettings.defaults;
  String? _printerName;

  late final LocalQueryController<
    ({
      CollectionModel? collection,
      List<CollectionItemModel> items,
      String? supervisorName,
    })
  >
  _controller;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshPrinterStatus());
    unawaited(_loadSettings());
    _controller = LocalQueryController(() async {
      final repository = EerlLocalRepository.instance;
      final collection = await repository.getCollection(widget.collectionId);
      if (collection == null) {
        return (
          collection: null,
          items: const <CollectionItemModel>[],
          supervisorName: null,
        );
      }
      final items = await repository.getCollectionItems(collection.id);
      // The MRF supervisor printed on the slip is the centre's own (the
      // docs: `mrf_people` with role SUPERVISOR), not the labourer the
      // waste came from: the slip named the labourer as the supervisor.
      String? supervisorName;
      if (collection.channel.trim().toUpperCase() == 'MRF') {
        final people = await repository.getMrfPeople(
          centerId: collection.centerId,
          activeOnly: false,
        );
        final supervisors = people
            .where((person) => person.role.trim().toUpperCase() == 'SUPERVISOR')
            .toList();
        supervisorName =
            (supervisors.where((person) => person.isActive).firstOrNull ??
                    supervisors.firstOrNull)
                ?.name;
      }
      return (
        collection: collection,
        items: items,
        supervisorName: supervisorName,
      );
    })..load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<Uint8List> _captureReceiptImage() async {
    await WidgetsBinding.instance.endOfFrame;
    final boundary = _receiptBoundaryKey.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary) {
      throw StateError('The collection slip is not ready to capture.');
    }

    // Keep the shared image sharp without allowing unusually long receipts to
    // allocate an excessive bitmap.
    const maxPixels = 12000000.0;
    final maxRatioForSize = math.sqrt(
      maxPixels / (boundary.size.width * boundary.size.height),
    );
    final pixelRatio = math.min(3.0, math.max(1.0, maxRatioForSize));
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('The collection slip image could not be created.');
      }
      return byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );
    } finally {
      image.dispose();
    }
  }

  Future<void> _shareReceipt(
    BuildContext shareContext,
    CollectionModel collection,
  ) => _runReceiptAction(_ReceiptAction.share, () async {
    final imageBytes = await _captureReceiptImage();
    if (!mounted || !shareContext.mounted) return;
    final renderBox = shareContext.findRenderObject();
    final shareOrigin = renderBox is RenderBox && renderBox.hasSize
        ? renderBox.localToGlobal(Offset.zero) & renderBox.size
        : null;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(imageBytes, mimeType: 'image/png')],
        fileNameOverrides: ['${_receiptFileName(collection)}.png'],
        title: context.l10n.collectionShareSlip,
        subject: collection.slipNumber ?? collection.id,
        sharePositionOrigin: shareOrigin,
      ),
    );
  });

  Future<void> _printReceipt(
    CollectionModel collection,
  ) => _runReceiptAction(_ReceiptAction.print, () async {
    final transport = await _showPrinterTransportPicker();
    if (transport == null || !mounted) return;

    WifiThermalPrinter? wifiPrinter;
    Printer? directPrinter;
    switch (transport) {
      case ThermalPrinterTransport.bluetooth:
        directPrinter = await _selectBluetoothPrinter();
        if (directPrinter == null || !mounted) return;
        break;
      case ThermalPrinterTransport.wifi:
        wifiPrinter = await _selectWifiPrinter();
        if (wifiPrinter == null || !mounted) return;
        break;
      case ThermalPrinterTransport.usb:
        directPrinter = await _selectUsbPrinter();
        if (directPrinter == null || !mounted) return;
        break;
    }

    // The slip prints as text in the printer's own font, quick and sharp;
    // a line of Gujarati or Hindi is drawn in its place. The Picture
    // style sends the slip shown on screen instead.
    final settings = await ThermalPrinterSettings.load();
    final data = _controller.data;
    final slip = data == null
        ? null
        : _slipData(collection, data.items, data.supervisorName);
    final asText = settings.style == ThermalSlipStyle.text && slip != null;
    // Table: the slip drawn as boxed tables in an Arial-like font.
    final asTable = settings.style == ThermalSlipStyle.table && slip != null;
    final imageBytes = asText || asTable || _testPrint
        ? null
        : await _captureReceiptImage();
    // Five short strips instead of the slip, to find what leaves the gap
    // above the first line on this printer.
    // The test strips, or the Table slip drawn straight into printer bytes:
    // both are sent as they are.
    final test = _testPrint
        ? ThermalTestPrint.build(settings)
        : asTable
        ? await ThermalSlipTable.escPos(slip, settings)
        : null;
    _testPrint = false;
    final printed = test != null
        ? switch (transport) {
            ThermalPrinterTransport.wifi =>
              await WifiThermalPrinterService.instance.printBytes(
                wifiPrinter!,
                test,
              ),
            _ => await ThermalPrinterService.instance.printBytes(
              directPrinter!,
              test,
              settings,
            ),
          }
        : switch (transport) {
            ThermalPrinterTransport.bluetooth || ThermalPrinterTransport.usb =>
              asText
                  ? await ThermalPrinterService.instance.printSlip(
                      directPrinter!,
                      slip,
                    )
                  : await ThermalPrinterService.instance.printPng(
                      directPrinter!,
                      imageBytes!,
                    ),
            ThermalPrinterTransport.wifi =>
              asText
                  ? await WifiThermalPrinterService.instance.printSlip(
                      wifiPrinter!,
                      slip,
                    )
                  : await WifiThermalPrinterService.instance.printPng(
                      wifiPrinter!,
                      imageBytes!,
                    ),
          };
    if (!printed) {
      if (mounted) {
        _showError(
          title: context.l10n.collectionPrinterPrintFailedTitle,
          subtitle: context.l10n.collectionPrinterPrintFailed,
        );
      }
      return;
    }
    await _refreshPrinterStatus();
    if (mounted) {
      _showSuccess(
        title: context.l10n.collectionPrinterPrintSuccessTitle,
        subtitle: context.l10n.collectionPrinterPrintSuccess,
      );
    }
  });

  /// The slip as printer text: the same facts as the slip on screen, in plain
  /// English words and digits.
  ThermalSlipData _slipData(
    CollectionModel collection,
    List<CollectionItemModel> items,
    String? supervisorName,
  ) {
    final timestamp = collection.collectedAt ?? collection.updatedAt;
    final parsed = DateTime.tryParse(timestamp)?.toLocal();
    final isMrf = collection.channel.trim().toUpperCase() == 'MRF';
    final amounts = items.map(_itemAmount).whereType<double>();
    final calculated = amounts.fold<double>(0, (sum, amount) => sum + amount);
    String plain(String value) =>
        value.replaceAll(RegExp('[\u00A0\u202F]'), ' ');
    return ThermalSlipData(
      slipNumber: collection.slipNumber ?? collection.id,
      dateTime: parsed == null
          ? timestamp
          // 14-12-26 12:55PM
          : plain(DateFormat('dd-MM-yy hh:mma', 'en').format(parsed)),
      center: collection.centerName ?? collection.centerId,
      agent: collection.agentName,
      type: collection.channel,
      supervisor: isMrf && _hasText(supervisorName) ? supervisorName : null,
      givenBy:
          collection.givenByName ?? (!isMrf ? collection.handedOverBy : null),
      labour: isMrf
          ? (_hasText(collection.mrfPersonName)
                ? collection.mrfPersonName
                : collection.handedOverBy)
          : null,
      items: [
        for (final item in items)
          ThermalSlipItem(
            name: item.displayName ?? item.itemId,
            standardName: item.standardNameBeneathAlias,
            unit: _unitCode(item),
            collectedQty: item.qty,
            verifiedQty: item.verifiedQty ?? item.qty,
            rate: item.rate,
            amount: _itemAmount(item),
          ),
      ],
      // No payment recorded (MRF takes none): no "Payment by" line.
      paidBy: switch (collection.paidBy?.trim().toUpperCase()) {
        'UPI' => 'UPI',
        'PENDING' => 'PENDING',
        'CASH' => 'CASH',
        _ => '',
      },
      totalAmount: collection.showPrice
          ? collection.totalAmount ?? calculated
          : null,
    );
  }

  Future<void> _loadSettings() async {
    final settings = await ThermalPrinterSettings.load();
    if (mounted) setState(() => _settings = settings);
  }

  Future<void> _refreshPrinterStatus() async {
    try {
      final lastPrinter = await ThermalPrinterPreferences.lastPrinter;
      if (!mounted) return;
      setState(() {
        _printerConnected = lastPrinter != null;
        _printerName = lastPrinter?.label;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _printerConnected = false;
        _printerName = null;
      });
    }
  }

  Future<ThermalPrinterTransport?> _showPrinterTransportPicker() =>
      showModalBottomSheet<ThermalPrinterTransport>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => PrinterTransportSheet(
          testPrint: _testPrint,
          onTestPrintChanged: (value) => _testPrint = value,
          onSettingsClosed: _loadSettings,
          showUsb: !Platform.isIOS,
        ),
      );

  Future<WifiThermalPrinter?> _selectWifiPrinter() async {
    final printers = await WifiThermalPrinterService.instance
        .discoverPrinters();
    if (!mounted) return null;
    if (printers.isEmpty) {
      _showError(
        title: context.l10n.collectionNoWifiPrinterTitle,
        subtitle: context.l10n.collectionNoWifiPrinter,
      );
      return null;
    }
    return showModalBottomSheet<WifiThermalPrinter>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.collectionSelectWifiPrinter,
                style: AppTextStyles.semiboldH7_18,
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.collectionWifiDiscoveryHint,
                style: AppTextStyles.regularB8_12.copyWith(
                  color: AppColors.neutral600,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: printers.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final printer = printers[index];
                    return ListTile(
                      key: ValueKey(
                        'wifi-printer-${printer.host}-${printer.port}',
                      ),
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.primary50,
                        child: Icon(
                          Icons.wifi_rounded,
                          color: AppColors.primary500,
                        ),
                      ),
                      title: Text(printer.label),
                      subtitle: Text(printer.host),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(sheetContext).pop(printer),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<Printer?> _selectBluetoothPrinter() async {
    if (!await ThermalPrinterService.instance.ensureBluetoothEnabled()) {
      if (mounted) {
        _showError(
          title: context.l10n.collectionBluetoothDisabledTitle,
          subtitle: context.l10n.collectionBluetoothDisabled,
        );
      }
      return null;
    }
    return _selectPluginPrinter(ConnectionType.BLE);
  }

  Future<Printer?> _selectUsbPrinter() =>
      _selectPluginPrinter(ConnectionType.USB);

  Future<Printer?> _selectPluginPrinter(ConnectionType type) async {
    final printers = await ThermalPrinterService.instance.scanPrinters(type);
    if (!mounted) return null;
    if (printers.isEmpty) {
      _showError(
        title: type == ConnectionType.BLE
            ? context.l10n.collectionNoPairedPrintersTitle
            : context.l10n.collectionNoUsbPrinterTitle,
        subtitle: type == ConnectionType.BLE
            ? context.l10n.collectionNoPairedPrinters
            : context.l10n.collectionNoUsbPrinter,
      );
      return null;
    }
    return showModalBottomSheet<Printer>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                type == ConnectionType.BLE
                    ? context.l10n.collectionSelectBluetoothPrinter
                    : context.l10n.collectionSelectUsbPrinter,
                style: AppTextStyles.semiboldH7_18,
              ),
              const SizedBox(height: 6),
              Text(
                type == ConnectionType.BLE
                    ? context.l10n.collectionPairedPrintersHint
                    : context.l10n.collectionUsbPermissionHint,
                style: AppTextStyles.regularB8_12.copyWith(
                  color: AppColors.neutral600,
                ),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 300),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: printers.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final printer = printers[index];
                    return ListTile(
                      key: ValueKey(
                        '${type.name.toLowerCase()}-printer-${printer.uniqueId}',
                      ),
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary50,
                        child: Icon(
                          type == ConnectionType.BLE
                              ? Icons.bluetooth_rounded
                              : Icons.usb_rounded,
                          color: AppColors.primary500,
                        ),
                      ),
                      title: Text(
                        printer.name ?? context.l10n.collectionPrinterReady,
                      ),
                      subtitle: Text(
                        printer.address ??
                            '${printer.vendorId ?? ''}:${printer.productId ?? ''}',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(sheetContext).pop(printer),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _runReceiptAction(
    _ReceiptAction action,
    Future<void> Function() operation,
  ) async {
    if (_activeAction != null) return;
    setState(() => _activeAction = action);
    try {
      await operation();
    } catch (_) {
      if (mounted) {
        _showError(
          title: context.l10n.collectionSlipActionErrorTitle,
          subtitle: context.l10n.collectionSlipActionError,
        );
      }
    } finally {
      if (mounted) setState(() => _activeAction = null);
    }
  }

  void _showError({required String title, required String subtitle}) {
    AppTopNotification.show(
      context,
      key: const Key('collection-printer-error-notification'),
      title: title,
      subtitle: subtitle,
      tone: AppTopNotificationTone.error,
    );
  }

  void _showSuccess({required String title, required String subtitle}) {
    AppTopNotification.show(
      context,
      key: const Key('collection-printer-success-notification'),
      title: title,
      subtitle: subtitle,
      tone: AppTopNotificationTone.success,
    );
  }

  String _receiptFileName(CollectionModel collection) {
    final identifier = collection.slipNumber ?? collection.id;
    final safeIdentifier = identifier.replaceAll(
      RegExp(r'[^a-zA-Z0-9_-]+'),
      '-',
    );
    return 'collection-slip-$safeIdentifier';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.backgroundColor,
    body: SafeArea(
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (_controller.isLoading && !_controller.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = _controller.data;
          final collection = data?.collection;
          if (_controller.error != null || collection == null) {
            return AppLoadErrorView(onRetry: _controller.load);
          }
          return _content(
            context,
            collection,
            data!.items,
            data.supervisorName,
          );
        },
      ),
    ),
  );

  Widget _content(
    BuildContext context,
    CollectionModel collection,
    List<CollectionItemModel> items,
    String? supervisorName,
  ) {
    // The slip as it prints, for the paper size set for the printer.
    final slip = _slipData(collection, items, supervisorName);
    final columns = _settings.columns;
    final lines = ThermalSlipText.layoutFor(slip, _settings);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: Column(
            children: [
              Row(
                children: [
                  Material(
                    color: AppColors.primary500,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      key: const Key('collection-receipt-back'),
                      onTap: () => Navigator.of(context).maybePop(),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: SvgPicture.asset(
                          'assets/icons/records/back.svg',
                          width: 20,
                          height: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.l10n.collectionPreviewSlip,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.semiboldH6_20.copyWith(
                        color: AppColors.neutral950,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _printerStatus(context),
              const SizedBox(height: 8),
              RepaintBoundary(
                key: _receiptBoundaryKey,
                // The Table style shows the boxed slip it prints.
                child: _settings.style == ThermalSlipStyle.table
                    ? TableSlipPreview(slip: slip, settings: _settings)
                    : SlipPreview(
                        lines: lines,
                        columns: columns,
                        allBold: _settings.boldText,
                      ),
              ),
              // The slip sits right above the Share and Print buttons.
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Builder(
                      builder: (shareContext) => OutlinedButton(
                        key: const Key('collection-share-slip'),
                        onPressed: _activeAction == null
                            ? () => _shareReceipt(shareContext, collection)
                            : null,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _receiptActionIcon(
                              action: _ReceiptAction.share,
                              asset: 'assets/icons/collection/share_slip.svg',
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(context.l10n.collectionShareSlip),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      key: const Key('collection-print-slip'),
                      onPressed: _activeAction == null
                          ? () => _printReceipt(collection)
                          : null,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _receiptActionIcon(
                            action: _ReceiptAction.print,
                            asset: 'assets/icons/collection/print_slip.svg',
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(context.l10n.collectionPrintSlip),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                context.l10n.collectionPrinterHint,
                textAlign: TextAlign.center,
                style: AppTextStyles.mediumSH9_12.copyWith(
                  color: AppColors.cool600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _printerStatus(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(7),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppColors.cool300),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary50,
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Icon(
            Icons.print_rounded,
            size: 14,
            color: AppColors.primary500,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: _printerConnected
                  ? [
                      TextSpan(
                        text: '${context.l10n.collectionPrinterReady}: ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(
                        text:
                            _printerName ??
                            context.l10n.collectionPrinterConnected,
                      ),
                    ]
                  : [
                      TextSpan(
                        text: context.l10n.collectionPrinterDisconnected,
                      ),
                    ],
            ),
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.neutral950,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _receiptActionIcon({
    required _ReceiptAction action,
    required String asset,
  }) {
    if (_activeAction == action) {
      return const SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return SvgPicture.asset(asset, width: 24, height: 24);
  }

  String _unitCode(CollectionItemModel item) {
    final code = item.unitCode?.trim().toUpperCase();
    if (code != null && code.isNotEmpty) return code;
    final name = item.unitName?.trim();
    return name == null || name.isEmpty ? '-' : name;
  }

  double? _itemAmount(CollectionItemModel item) {
    if (item.amount != null) return item.amount;
    final rate = item.rate;
    return rate == null ? null : rate * (item.verifiedQty ?? item.qty);
  }

  bool _hasText(String? value) => value != null && value.trim().isNotEmpty;
}

enum _ReceiptAction { share, print }
