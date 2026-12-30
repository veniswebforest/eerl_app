import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:flutter/material.dart';

import 'package:eerl_app/core/bluetooth/bluetooth_scale_service.dart';
import 'package:eerl_app/core/providers/bluetooth_weight_provider.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';

/// The scale's state as one small button for the screen's header: grey
/// when off, green with the live weight when connected, red on an error.
/// A tap opens the nearby scales, where it can also be disconnected.
class BluetoothScaleButton extends StatelessWidget {
  const BluetoothScaleButton({super.key, required this.provider});

  final BluetoothWeightProvider provider;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: provider,
    builder: (context, _) {
      final connected = provider.isConnected;
      final busy = switch (provider.status) {
        BluetoothScaleStatus.scanning ||
        BluetoothScaleStatus.connecting ||
        BluetoothScaleStatus.reconnecting => true,
        _ => false,
      };
      final failed = switch (provider.status) {
        BluetoothScaleStatus.error ||
        BluetoothScaleStatus.unsupported ||
        BluetoothScaleStatus.permissionDenied ||
        BluetoothScaleStatus.adapterOff => true,
        _ => provider.errorMessage?.isNotEmpty == true,
      };
      final colour = connected
          ? AppColors.primary600
          : failed
          ? AppColors.red600
          : AppColors.neutral700;
      final weight = provider.weightKg;
      return Tooltip(
        message: '${context.l10n.uiBluetoothScale}: ${_statusText(provider)}',
        child: Material(
          color: connected ? AppColors.primary50 : Colors.white,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: connected
                  ? AppColors.primary500
                  : failed
                  ? AppColors.red600
                  : AppColors.cool300,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            key: const Key('bluetooth-scale-connect'),
            borderRadius: BorderRadius.circular(12),
            onTap: provider.canScan
                ? () => _showDevices(context)
                // iPhone and iPad: say so plainly, the weight is typed.
                : () => AppSnackbar.show(
                    context,
                    title: context.l10n.uiBluetoothScale,
                    message: context.l10n.collectionScaleIosMessage,
                  ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44, maxWidth: 136),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (busy)
                      SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colour,
                        ),
                      )
                    else
                      Icon(
                        connected
                            ? Icons.bluetooth_connected_rounded
                            : failed
                            ? Icons.bluetooth_disabled_rounded
                            : Icons.bluetooth_rounded,
                        color: colour,
                        size: 18,
                      ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: connected && weight != null
                          ? FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${weight.toStringAsFixed(3)} kg',
                                key: const Key('bluetooth-live-weight'),
                                style: AppTextStyles.semiboldH9_14.copyWith(
                                  color: colour,
                                ),
                              ),
                            )
                          : Text(
                              context.l10n.collectionScaleShort,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.semiboldH9_14.copyWith(
                                color: colour,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  String _statusText(BluetoothWeightProvider provider) =>
      switch (provider.status) {
        BluetoothScaleStatus.idle => 'Not connected',
        BluetoothScaleStatus.permissionDenied => 'Permission required',
        BluetoothScaleStatus.adapterOff => 'Bluetooth is off',
        BluetoothScaleStatus.scanning =>
          'Scanning nearby Bluetooth Classic devices…',
        BluetoothScaleStatus.connecting => 'Connecting…',
        BluetoothScaleStatus.connected =>
          'Connected to ${provider.connectedDevice?.name ?? 'scale'}',
        BluetoothScaleStatus.reconnecting => 'Reconnecting…',
        BluetoothScaleStatus.disconnected => 'Disconnected',
        BluetoothScaleStatus.unsupported => 'Bluetooth Classic unsupported',
        BluetoothScaleStatus.error => 'Connection error',
      };

  Future<void> _showDevices(BuildContext context) async {
    await provider.startScan();
    if (!context.mounted) return;
    final devicesScrollController = _NonRestoringScrollController();
    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        builder: (context) => SafeArea(
          child: AnimatedBuilder(
            animation: provider,
            builder: (context, _) => SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.65,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 12, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.l10n.uiNearbyBluetooth,
                            style: AppTextStyles.semiboldH7_18,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                  // What the header button stood for: state, error and a
                  // way to let go of the connected scale.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _statusText(provider),
                                style: AppTextStyles.mediumSH8_14.copyWith(
                                  color: provider.isConnected
                                      ? AppColors.primary600
                                      : AppColors.neutral600,
                                ),
                              ),
                              if (provider.errorMessage?.isNotEmpty ==
                                  true) ...[
                                const SizedBox(height: 4),
                                Text(
                                  provider.errorMessage!,
                                  key: const Key('bluetooth-scale-error'),
                                  style: AppTextStyles.mediumSH9_12.copyWith(
                                    color: AppColors.red600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (provider.connectedDevice != null)
                          TextButton.icon(
                            key: const Key('bluetooth-scale-disconnect'),
                            onPressed: provider.disconnect,
                            icon: const Icon(Icons.link_off_rounded, size: 18),
                            label: Text(context.l10n.collectionScaleDisconnect),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.red600,
                              minimumSize: const Size(44, 44),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (provider.isScanning)
                    const LinearProgressIndicator(minHeight: 2),
                  Expanded(
                    child: provider.devices.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              // An error is already said once, in red, above.
                              child: provider.errorMessage?.isNotEmpty == true
                                  ? const SizedBox.shrink()
                                  : Text(
                                      provider.isScanning
                                          ? 'Searching for nearby Bluetooth Classic devices…'
                                          : 'No Bluetooth Classic devices found. Make sure the scale is on and in pairing mode.',
                                      textAlign: TextAlign.center,
                                    ),
                            ),
                          )
                        : ListView.separated(
                            controller: devicesScrollController,
                            padding: const EdgeInsets.all(16),
                            itemCount: provider.devices.length,
                            separatorBuilder: (_, _) => const Divider(),
                            itemBuilder: (context, index) {
                              final device = provider.devices[index];
                              final connected =
                                  provider.connectedDevice?.id == device.id;
                              return ListTile(
                                key: ValueKey('classic-device-${device.id}'),
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  connected
                                      ? Icons.bluetooth_connected_rounded
                                      : Icons.bluetooth_rounded,
                                  color: connected
                                      ? AppColors.primary500
                                      : AppColors.neutral600,
                                ),
                                title: Text(device.name),
                                subtitle: Text(
                                  '${device.id}\n'
                                  '${device.isPaired ? 'Paired • ' : ''}'
                                  '${connected ? 'Connected' : 'Disconnected'}'
                                  '${device.rssi == null ? '' : ' • ${device.rssi} dBm'}',
                                ),
                                isThreeLine: true,
                                trailing: TextButton(
                                  onPressed: connected
                                      ? null
                                      : () async {
                                          await provider.connect(device);
                                          if (context.mounted &&
                                              provider.isConnected) {
                                            Navigator.of(context).pop();
                                          }
                                        },
                                  child: Text(
                                    connected ? 'Connected' : 'Connect',
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        if (provider.status ==
                            BluetoothScaleStatus.permissionDenied) ...[
                          Expanded(
                            child: OutlinedButton(
                              key: const Key('bluetooth-scale-ask-again'),
                              onPressed: provider.startScan,
                              child: Text(context.l10n.uiTryAgain),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              key: const Key('bluetooth-scale-open-settings'),
                              onPressed: provider.openSettings,
                              child: Text(context.l10n.uiOpenAppSettings),
                            ),
                          ),
                        ] else
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: provider.isScanning
                                  ? provider.stopScan
                                  : provider.startScan,
                              icon: Icon(
                                provider.isScanning
                                    ? Icons.stop_rounded
                                    : Icons.refresh_rounded,
                              ),
                              label: Text(
                                provider.isScanning
                                    ? 'Stop scan'
                                    : 'Scan again',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    } finally {
      devicesScrollController.dispose();
      await provider.stopScan();
    }
  }
}

/// The nearby-device picker is temporary and should not participate in app
/// state restoration. Avoiding restoration writes also prevents Flutter's
/// restoration manager from being flushed while scan updates change the list
/// during an active fling (a framework debug assertion after hot reload).
class _NonRestoringScrollController extends ScrollController {
  _NonRestoringScrollController() : super(keepScrollOffset: false);

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _NonRestoringScrollPosition(
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

class _NonRestoringScrollPosition extends ScrollPositionWithSingleContext {
  _NonRestoringScrollPosition({
    required super.physics,
    required super.context,
    super.oldPosition,
  }) : super(keepScrollOffset: false);

  @override
  void saveOffset() {
    // This ephemeral list intentionally has no restoration state to flush.
  }
}
