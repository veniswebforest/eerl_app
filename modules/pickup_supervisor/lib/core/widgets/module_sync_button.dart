import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';

/// The home cards' small "Sync now" button. While [onSync] runs (the outbox
/// going to the API) it shows a loader in place of its label and ignores
/// taps; a failure (offline, server down) is left for the card's count to
/// show.
class ModuleSyncButton extends StatefulWidget {
  const ModuleSyncButton({super.key, required this.label, this.onSync});

  final String label;

  /// Null: the design preview; the tap does nothing.
  final Future<void> Function()? onSync;

  @override
  State<ModuleSyncButton> createState() => _ModuleSyncButtonState();
}

class _ModuleSyncButtonState extends State<ModuleSyncButton> {
  bool _syncing = false;

  Future<void> _sync() async {
    final onSync = widget.onSync;
    if (onSync == null || _syncing) return;
    setState(() => _syncing = true);
    try {
      await onSync();
    } catch (_) {
      // Offline or the server is down: the entries stay in the outbox and
      // the card still counts them.
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: _sync,
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      backgroundColor: DriverColors.primary500,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        // The label keeps the button's width while the loader shows.
        Opacity(
          opacity: _syncing ? 0 : 1,
          child: Text(
            widget.label,
            style: DriverTextStyles.bold12.copyWith(color: Colors.white),
          ),
        ),
        if (_syncing)
          const SizedBox(
            key: Key('module-sync-busy'),
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          ),
      ],
    ),
  );
}
