import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:eerl_app/core/logging/app_logger.dart';
import 'package:eerl_app/core/services/thermal_printer_settings.dart';
import 'package:eerl_app/core/services/thermal_slip_raster.dart';
import 'package:eerl_app/core/services/thermal_slip_text.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_thermal_printer/flutter_thermal_printer.dart';
import 'package:flutter_thermal_printer/network/network_print_result.dart';
import 'package:flutter_thermal_printer/utils/printer.dart';
import 'package:image/image.dart' as img;
import 'package:multicast_dns/multicast_dns.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ThermalPrinterTransport { bluetooth, wifi, usb }

class ThermalPrinterPreferences {
  ThermalPrinterPreferences._();

  static const _transportKey = 'thermal_printer_transport';
  static const _labelKey = 'thermal_printer_label';

  static Future<void> remember(
    ThermalPrinterTransport transport,
    String label,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_transportKey, transport.name);
    await preferences.setString(_labelKey, label);
  }

  static Future<({ThermalPrinterTransport transport, String label})?>
  get lastPrinter async {
    final preferences = await SharedPreferences.getInstance();
    final transportName = preferences.getString(_transportKey);
    final label = preferences.getString(_labelKey)?.trim();
    if (transportName == null || label == null || label.isEmpty) return null;
    for (final transport in ThermalPrinterTransport.values) {
      if (transport.name == transportName) {
        return (transport: transport, label: label);
      }
    }
    return null;
  }
}

/// The slip as ESC/POS bytes: reset, the picture as raster bands, a feed and
/// the cut the printer was set up for. Plain bytes with no printer profile, so
/// it works the same for printers of any company and runs off the main thread.
class ThermalPrinterBytes {
  ThermalPrinterBytes._();

  static const printWidthPixels = 384;

  /// Rows sent in one raster command. Small bands keep a printer with a small
  /// buffer from dropping data and let it start printing sooner.
  static const bandRows = 128;

  /// A dot is black when its brightness is below this (0-255).
  static const blackBelow = 160;

  static Future<Uint8List?> fromPng(
    Uint8List pngBytes, {
    ThermalPrinterSettings settings = ThermalPrinterSettings.defaults,
  }) async {
    try {
      return await compute(_buildJob, _Job(pngBytes, settings));
    } on Object catch (error) {
      AppLogger.diagnostic('THERMAL_PRINTER_BYTES', error.toString());
      return null;
    }
  }

  /// Synchronous form, for tests and callers already off the main thread.
  static Uint8List? build(
    Uint8List pngBytes, {
    ThermalPrinterSettings settings = ThermalPrinterSettings.defaults,
  }) => _buildJob(_Job(pngBytes, settings));

  static const _esc = 0x1B;
  static const _gs = 0x1D;

  static Uint8List? _buildJob(_Job job) {
    final decoded = img.decodeImage(job.png);
    if (decoded == null) return null;
    final width = job.settings.widthDots;
    final resized = img.copyResize(
      decoded,
      width: width,
      interpolation: img.Interpolation.average,
    );
    final bytesPerRow = (width + 7) ~/ 8;
    final rows = <Uint8List>[];
    for (var y = 0; y < resized.height; y++) {
      final row = Uint8List(bytesPerRow);
      var any = false;
      for (var x = 0; x < width; x++) {
        final pixel = resized.getPixel(x, y);
        // Transparent areas are paper (white).
        final alpha = pixel.a / pixel.maxChannelValue;
        final luminance =
            (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b) /
            pixel.maxChannelValue *
            255;
        final brightness = luminance * alpha + 255 * (1 - alpha);
        if (brightness < blackBelow) {
          row[x >> 3] |= 0x80 >> (x & 7);
          any = true;
        }
      }
      rows.add(any ? row : Uint8List(0));
    }
    return fromRows(rows, bytesPerRow, job.settings);
  }

  /// The slip's rows of dots (an empty row is blank paper) as ESC/POS: reset,
  /// `GS v 0` bands for the printed rows, and a plain paper feed (`ESC J`)
  /// for each run of blank rows, so blank paper is not sent dot by dot. Then
  /// the feed and the cut the printer was set up for.
  static Uint8List fromRows(
    List<Uint8List> rows,
    int bytesPerRow,
    ThermalPrinterSettings settings,
  ) {
    // Blank paper after the last printed line is not sent: it only costs time.
    var printedRows = rows.length;
    while (printedRows > 0 && rows[printedRows - 1].isEmpty) {
      printedRows--;
    }

    final out = BytesBuilder(copy: false)..add(const [_esc, 0x40]);
    var y = 0;
    while (y < printedRows) {
      if (rows[y].isEmpty) {
        var blank = 0;
        while (y < printedRows && rows[y].isEmpty) {
          blank++;
          y++;
        }
        // ESC J feeds up to 255 dots at a time.
        for (; blank > 0; blank -= 255) {
          out.add([_esc, 0x4A, blank > 255 ? 255 : blank]);
        }
        continue;
      }
      final start = y;
      while (y < printedRows && rows[y].isNotEmpty && y - start < bandRows) {
        y++;
      }
      final height = y - start;
      out
        ..add([
          _gs,
          0x76,
          0x30,
          0x00,
          bytesPerRow & 0xFF,
          bytesPerRow >> 8,
          height & 0xFF,
          height >> 8,
        ])
        ..add(_bandData(rows, start, y, bytesPerRow));
    }
    final feed = settings.feedBeforeCut;
    if (feed > 0) out.add([_esc, 0x64, feed]);
    out.add(settings.cutMode.command);
    return out.takeBytes();
  }

  static Uint8List _bandData(
    List<Uint8List> rows,
    int start,
    int end,
    int bytesPerRow,
  ) {
    final data = Uint8List((end - start) * bytesPerRow);
    for (var y = start; y < end; y++) {
      final row = rows[y];
      if (row.isNotEmpty) {
        data.setRange(
          (y - start) * bytesPerRow,
          (y - start + 1) * bytesPerRow,
          row,
        );
      }
    }
    return data;
  }
}

class _Job {
  const _Job(this.png, this.settings);

  final Uint8List png;
  final ThermalPrinterSettings settings;
}

/// Bluetooth and USB discovery/printing backed entirely by
/// flutter_thermal_printer. The plugin owns all native communication.
class ThermalPrinterService {
  ThermalPrinterService._();

  static final instance = ThermalPrinterService._();
  final FlutterThermalPrinter _plugin = FlutterThermalPrinter.instance;

  Future<bool> ensureBluetoothEnabled() async {
    if (await _plugin.isBleTurnedOn()) return true;
    await _plugin.turnOnBluetooth();
    for (var attempt = 0; attempt < 12; attempt++) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (await _plugin.isBleTurnedOn()) return true;
    }
    return false;
  }

  Future<List<Printer>> scanPrinters(ConnectionType type) async {
    var latest = <Printer>[];
    final subscription = _plugin.devicesStream.listen((devices) {
      latest = devices
          .where((printer) => printer.connectionType == type)
          .toList(growable: false);
    });
    try {
      await _plugin.getPrinters(
        refreshDuration: const Duration(seconds: 1),
        connectionTypes: [type],
        androidUsesFineLocation: false,
      );
      await Future<void>.delayed(const Duration(seconds: 4));
      return latest;
    } on Object {
      return const [];
    } finally {
      await _plugin.stopScan();
      await subscription.cancel();
    }
  }

  Future<bool> printPng(Printer printer, Uint8List pngBytes) async {
    final settings = await ThermalPrinterSettings.load();
    final bytes = await ThermalPrinterBytes.fromPng(
      pngBytes,
      settings: settings,
    );
    if (bytes == null) return false;
    return printBytes(printer, bytes, settings);
  }

  /// Prints the slip as text in the printer's own font: little data, so it is
  /// quick and sharp. [ThermalSlipText.canPrintAsText] says if it can.
  Future<bool> printSlip(Printer printer, ThermalSlipData data) async {
    final settings = await ThermalPrinterSettings.load();
    return printBytes(
      printer,
      await ThermalSlipText.buildWithPictures(
        data,
        settings: settings,
        drawLine: ThermalSlipRaster.line,
      ),
      settings,
    );
  }

  Future<bool> printBytes(
    Printer printer,
    Uint8List bytes,
    ThermalPrinterSettings settings,
  ) async {
    try {
      final connectedPrinter = printer.connectionType == ConnectionType.BLE
          ? await _connectBlePrinter(printer)
          : await _plugin.connect(printer)
          ? printer
          : null;
      if (connectedPrinter == null) return false;
      if (connectedPrinter.connectionType == ConnectionType.BLE) {
        await _sendBle(connectedPrinter, bytes, settings);
      } else {
        await _plugin.printData(connectedPrinter, bytes, longData: true);
      }
      final transport = connectedPrinter.connectionType == ConnectionType.USB
          ? ThermalPrinterTransport.usb
          : ThermalPrinterTransport.bluetooth;
      await ThermalPrinterPreferences.remember(
        transport,
        connectedPrinter.name?.trim().isNotEmpty == true
            ? connectedPrinter.name!.trim()
            : connectedPrinter.address ?? transport.name,
      );
      return true;
    } on Object catch (error) {
      AppLogger.diagnostic('THERMAL_PRINTER_PRINT', error.toString());
      return false;
    }
  }

  /// Where on a Bluetooth printer the slip is written: the characteristic that
  /// takes writes, preferring the known printer services and, unless Safe is
  /// chosen, one that needs no answer to every piece.
  static ({BleCharacteristic characteristic, bool withResponse})?
  pickWriteCharacteristic(
    List<BleService> services,
    ThermalPrinterSettings settings,
  ) {
    const printerServices = <String>[
      '49535343', // ISSC / many 58 mm printers
      '000018f0', // common ESC/POS printers
      'e7810a71', // Zjiang, Goojprt and similar
      '0000ff00',
      '0000ffe0',
    ];
    ({BleCharacteristic characteristic, bool withResponse})? best;
    var bestScore = -1;
    for (final service in services) {
      final known = printerServices.any(
        (prefix) => service.uuid.toLowerCase().startsWith(prefix),
      );
      for (final characteristic in service.characteristics) {
        final canWrite = characteristic.properties.contains(
          CharacteristicProperty.write,
        );
        final canWriteFast = characteristic.properties.contains(
          CharacteristicProperty.writeWithoutResponse,
        );
        if (!canWrite && !canWriteFast) continue;
        final withResponse =
            canWrite && !(settings.preferWithoutResponse && canWriteFast);
        final score =
            (known ? 10 : 0) +
            (withResponse == !settings.preferWithoutResponse ? 5 : 0);
        if (score > bestScore) {
          bestScore = score;
          best = (characteristic: characteristic, withResponse: withResponse);
        }
      }
    }
    return best;
  }

  /// The slip in pieces the connection and the printer can take.
  static List<Uint8List> chunks(Uint8List bytes, int size) => [
    for (var offset = 0; offset < bytes.length; offset += size)
      Uint8List.sublistView(
        bytes,
        offset,
        (offset + size).clamp(0, bytes.length),
      ),
  ];

  /// Writes the slip to a Bluetooth printer. The plugin's own writer answers
  /// every 20 to 240 byte piece before sending the next and looks the services
  /// up each time, which is why a slip took so long.
  ///
  /// A printer prints faster than Bluetooth brings the data, so a slow link
  /// makes it print what it has (about half a long slip), stop, and wait for
  /// the rest. To keep the data ahead of the print head, Android is asked for
  /// its fast connection (a piece every 7.5-15 ms instead of 30-50 ms) while
  /// the slip is sent, and pieces are sent back to back: Android waits for
  /// each piece to go out and iOS waits until the printer can take more, so
  /// an extra pause only slowed the slip down.
  Future<void> _sendBle(
    Printer printer,
    Uint8List bytes,
    ThermalPrinterSettings settings,
  ) async {
    final target = pickWriteCharacteristic(
      await printer.discoverServices(),
      settings,
    );
    if (target == null) {
      throw StateError('The printer has no writable characteristic');
    }
    var mtu = 23;
    try {
      // Ask for the most Android allows; the printer answers what it takes.
      mtu = await printer.requestMtu(512);
    } on Object {
      // Keep the default size.
    }
    final size = (mtu - 3).clamp(20, settings.bleMaxChunk);
    final fastLink = await _setFastLink(printer, fast: true);
    final delay = target.withResponse ? Duration.zero : settings.bleDelay;
    AppLogger.diagnostic(
      'THERMAL_PRINTER_BLE',
      'Sending ${bytes.length} bytes mtu=$mtu chunk=$size '
          'withResponse=${target.withResponse} speed=${settings.speed.name} '
          'fastLink=$fastLink',
    );
    final started = DateTime.now();
    try {
      for (final chunk in chunks(bytes, size)) {
        await target.characteristic.write(
          chunk,
          withResponse: target.withResponse,
        );
        // Only Safe pauses between pieces, for a printer that loses data
        // when it gets it as fast as the link allows.
        if (delay > Duration.zero) await Future<void>.delayed(delay);
      }
    } finally {
      if (fastLink) await _setFastLink(printer, fast: false);
      AppLogger.diagnostic(
        'THERMAL_PRINTER_BLE',
        'Sent in ${DateTime.now().difference(started).inMilliseconds} ms',
      );
    }
  }

  /// Asks Android for the fast Bluetooth connection while a slip is sent and
  /// for the normal one afterwards, to save battery. Other systems choose the
  /// speed themselves, so this is false there.
  static Future<bool> _setFastLink(
    Printer printer, {
    required bool fast,
  }) async {
    if (!Platform.isAndroid) return false;
    try {
      await UniversalBle.requestConnectionPriority(
        printer.deviceId,
        fast
            ? BleConnectionPriority.highPerformance
            : BleConnectionPriority.balanced,
      );
      return true;
    } on Object catch (error) {
      AppLogger.diagnostic('THERMAL_PRINTER_BLE', 'Priority: $error');
      return false;
    }
  }

  /// Android can report GATT_CONNECTION_TIMEOUT (147) even though a BLE
  /// advertisement was discovered. Close the failed GATT client, wait for the
  /// peripheral to advertise again, and retry once with a fresh scan result.
  Future<Printer?> _connectBlePrinter(Printer selectedPrinter) async {
    var printer = selectedPrinter;
    for (var attempt = 1; attempt <= 2; attempt++) {
      AppLogger.diagnostic(
        'THERMAL_PRINTER_BLE',
        'Connecting attempt=$attempt name=${printer.name} '
            'address=${printer.address} services=${printer.services.join(',')}',
      );
      final connected =
          printer.isConnected == true ||
          await _plugin.connect(
            printer,
            connectionStabilizationDelay: const Duration(seconds: 10),
          );
      if (connected) return printer;

      AppLogger.diagnostic(
        'THERMAL_PRINTER_BLE',
        'Connection failed attempt=$attempt address=${printer.address}',
      );
      if (attempt == 2) break;

      // flutter_thermal_printer catches the native GATT exception and returns
      // false. Explicit disconnect ensures Android does not reuse that failed
      // client on the retry.
      await _plugin.disconnect(printer);
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      final rescanned = await scanPrinters(ConnectionType.BLE);
      final address = selectedPrinter.address?.toLowerCase();
      for (final candidate in rescanned) {
        if (candidate.address?.toLowerCase() == address) {
          printer = candidate;
          break;
        }
      }
    }
    return null;
  }
}

class WifiThermalPrinter {
  const WifiThermalPrinter({required this.host, this.port = 9100, this.name});

  final String host;
  final int port;
  final String? name;

  String get label {
    final configuredName = name?.trim();
    return configuredName == null || configuredName.isEmpty
        ? host
        : configuredName;
  }
}

/// Finds raw ESC/POS printers on the current local network. Version 2.3.0 of
/// flutter_thermal_printer does not discover Android network printers, so
/// discovery stays in Dart while connection and printing use its network API.
class WifiThermalPrinterService {
  WifiThermalPrinterService._();

  static final instance = WifiThermalPrinterService._();

  static bool isValidHost(String value) {
    final host = value.trim();
    if (host.isEmpty || host.contains(RegExp(r'\s'))) return false;
    final address = InternetAddress.tryParse(host);
    if (address != null) return true;
    return RegExp(
      r'^(?=.{1,253}$)([a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\.)*[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$',
    ).hasMatch(host);
  }

  static bool isValidPort(int? port) =>
      port != null && port >= 1 && port <= 65535;

  Future<List<WifiThermalPrinter>> discoverPrinters() async {
    final localAddress = await _localIpv4Address();
    if (localAddress == null) return const [];
    final parts = localAddress.split('.');
    if (parts.length != 4) return const [];
    final prefix = parts.take(3).join('.');
    final mdnsNamesFuture = _discoverMdnsNames();
    final printers = await _scanRawPrinters(
      localAddress: localAddress,
      prefix: prefix,
    );
    final mdnsNames = await mdnsNamesFuture;

    return Future.wait(
      printers.map((printer) async {
        final advertisedName = mdnsNames[printer.host];
        final name = advertisedName ?? await _reverseHostName(printer.host);
        return WifiThermalPrinter(
          host: printer.host,
          port: printer.port,
          name: name ?? _fallbackPrinterName(printer.host),
        );
      }),
    );
  }

  Future<List<WifiThermalPrinter>> _scanRawPrinters({
    required String localAddress,
    required String prefix,
  }) async {
    final printers = <WifiThermalPrinter>[];

    for (var start = 1; start <= 254; start += 32) {
      final end = (start + 31).clamp(1, 254);
      final batch = <Future<WifiThermalPrinter?>>[];
      for (var suffix = start; suffix <= end; suffix++) {
        final host = '$prefix.$suffix';
        if (host == localAddress) continue;
        batch.add(_probe(host));
      }
      final results = await Future.wait(batch);
      printers.addAll(results.whereType<WifiThermalPrinter>());
    }
    return printers;
  }

  Future<Map<String, String>> _discoverMdnsNames() async {
    const serviceTypes = <String>[
      '_pdl-datastream._tcp.local',
      '_printer._tcp.local',
      '_ipp._tcp.local',
      '_ipps._tcp.local',
    ];
    final client = MDnsClient();
    final names = <String, String>{};
    var started = false;
    try {
      await client.start();
      started = true;
      await Future.wait(
        serviceTypes.map(
          (serviceType) => _collectMdnsNames(
            client: client,
            serviceType: serviceType,
            names: names,
          ),
        ),
      );
    } on Object {
      // Subnet discovery remains available when multicast is blocked.
    } finally {
      if (started) client.stop();
    }
    return names;
  }

  Future<void> _collectMdnsNames({
    required MDnsClient client,
    required String serviceType,
    required Map<String, String> names,
  }) async {
    await for (final ptr in client.lookup<PtrResourceRecord>(
      ResourceRecordQuery.serverPointer(serviceType),
      timeout: const Duration(seconds: 2),
    )) {
      final displayName = mdnsDisplayName(ptr.domainName, serviceType);
      if (displayName == null) continue;
      await for (final srv in client.lookup<SrvResourceRecord>(
        ResourceRecordQuery.service(ptr.domainName),
        timeout: const Duration(seconds: 1),
      )) {
        await for (final address in client.lookup<IPAddressResourceRecord>(
          ResourceRecordQuery.addressIPv4(srv.target),
          timeout: const Duration(seconds: 1),
        )) {
          names[address.address.address] = displayName;
        }
      }
    }
  }

  static String? mdnsDisplayName(String domainName, String serviceType) {
    final marker = '.$serviceType';
    final markerIndex = domainName.toLowerCase().indexOf(marker.toLowerCase());
    if (markerIndex <= 0) return null;
    final name = domainName
        .substring(0, markerIndex)
        .replaceAll(r'\032', ' ')
        .replaceAll(r'\046', '&')
        .replaceAll(r'\.', '.')
        .trim();
    return name.isEmpty ? null : name;
  }

  Future<String?> _reverseHostName(String host) async {
    try {
      final reverse = await InternetAddress(
        host,
      ).reverse().timeout(const Duration(milliseconds: 700));
      final resolved = reverse.host
          .replaceFirst(RegExp(r'\.local\.?$', caseSensitive: false), '')
          .trim();
      if (resolved.isEmpty || resolved == host) return null;
      return resolved;
    } on Object {
      return null;
    }
  }

  String _fallbackPrinterName(String host) {
    final suffix = host.split('.').last;
    return 'Wi-Fi Printer $suffix';
  }

  Future<String?> _localIpv4Address() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final interface in interfaces) {
        for (final address in interface.addresses) {
          if (address.isLoopback || address.type != InternetAddressType.IPv4) {
            continue;
          }
          final value = address.address;
          if (value.startsWith('10.') ||
              value.startsWith('192.168.') ||
              RegExp(r'^172\.(1[6-9]|2\d|3[01])\.').hasMatch(value)) {
            return value;
          }
        }
      }
    } on Object {
      return null;
    }
    return null;
  }

  Future<WifiThermalPrinter?> _probe(String host) async {
    Socket? socket;
    try {
      socket = await Socket.connect(
        host,
        9100,
        timeout: const Duration(milliseconds: 350),
      );
      return WifiThermalPrinter(host: host);
    } on Object {
      return null;
    } finally {
      socket?.destroy();
    }
  }

  Future<bool> printPng(WifiThermalPrinter printer, Uint8List pngBytes) async {
    final bytes = await ThermalPrinterBytes.fromPng(
      pngBytes,
      settings: await ThermalPrinterSettings.load(),
    );
    if (bytes == null) return false;
    return printBytes(printer, bytes);
  }

  Future<bool> printSlip(
    WifiThermalPrinter printer,
    ThermalSlipData data,
  ) async => printBytes(
    printer,
    await ThermalSlipText.buildWithPictures(
      data,
      settings: await ThermalPrinterSettings.load(),
      drawLine: ThermalSlipRaster.line,
    ),
  );

  Future<bool> printBytes(WifiThermalPrinter printer, List<int> bytes) async {
    final networkPrinter = FlutterThermalPrinterNetwork(
      printer.host,
      port: printer.port,
    );
    try {
      final connectResult = await networkPrinter
          .connect(timeout: const Duration(seconds: 6))
          .timeout(const Duration(seconds: 8));
      if (connectResult != NetworkPrintResult.success) return false;

      // Long raster commands can overflow the small receive buffer used by
      // inexpensive ESC/POS printers. Keep one plugin-managed connection open
      // and pace the byte stream in printer-friendly chunks.
      const chunkSize = 2048;
      for (var offset = 0; offset < bytes.length; offset += chunkSize) {
        final end = (offset + chunkSize).clamp(0, bytes.length);
        final chunk = bytes.sublist(offset, end);
        final printResult = await networkPrinter
            .printTicket(chunk, isDisconnect: false)
            .timeout(const Duration(seconds: 6));
        if (printResult != NetworkPrintResult.success) return false;
        await Future<void>.delayed(const Duration(milliseconds: 12));
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await ThermalPrinterPreferences.remember(
        ThermalPrinterTransport.wifi,
        printer.label,
      );
      return true;
    } on Object {
      return false;
    } finally {
      await networkPrinter.disconnect().timeout(
        const Duration(seconds: 3),
        onTimeout: () => NetworkPrintResult.success,
      );
    }
  }
}
