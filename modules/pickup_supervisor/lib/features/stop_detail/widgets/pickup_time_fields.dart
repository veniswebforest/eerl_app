import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/widgets/module_text_fields.dart';
import 'package:pickup_supervisor/features/driver/data/driver_live_data.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// The pickup's time window: both ends, or neither (any time), as the docs
/// ask of an extra pickup.
class PickupTimeWindow {
  const PickupTimeWindow({this.from, this.to});

  final TimeOfDay? from;
  final TimeOfDay? to;

  bool get isEmpty => from == null && to == null;

  static String _hhmm(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}';

  static int _minutes(TimeOfDay t) => t.hour * 60 + t.minute;

  /// `HH:MM`; null for any time.
  String? get start => from == null ? null : _hhmm(from!);
  String? get end => to == null ? null : _hhmm(to!);

  /// What is wrong, in words; null when the window can be sent.
  String? error(DriverLocalizations l10n) {
    if (isEmpty) return null;
    if (from == null || to == null) return l10n.exTimeBoth;
    if (_minutes(to!) <= _minutes(from!)) return l10n.exTimeOrder;
    return null;
  }

  /// "11:00 am – 1:00 pm"; null for any time.
  String? get label => from == null || to == null
      ? null
      : '${formatClock(start!)} – ${formatClock(end!)}';
}

/// "Time (optional)": From and To side by side. Empty is any time; "Clear"
/// goes back to it.
class PickupTimeFields extends StatelessWidget {
  const PickupTimeFields({
    super.key,
    required this.value,
    required this.onChanged,
    this.showError = false,
  });

  final PickupTimeWindow value;
  final ValueChanged<PickupTimeWindow> onChanged;
  final bool showError;

  Future<void> _pick(BuildContext context, {required bool from}) async {
    FocusScope.of(context).unfocus();
    final start = value.from;
    final picked = await showTimePicker(
      context: context,
      initialTime:
          (from ? value.from : value.to) ??
          (from || start == null
              ? TimeOfDay(hour: from ? 10 : 12, minute: 0)
              : TimeOfDay(hour: (start.hour + 2).clamp(0, 23), minute: 0)),
    );
    if (picked == null) return;
    onChanged(
      from
          ? PickupTimeWindow(from: picked, to: value.to)
          : PickupTimeWindow(from: value.from, to: picked),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final error = showError ? value.error(l10n) : null;
    Widget box(String label, String? time, {required bool from}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: DriverTextStyles.medium12.copyWith(
              color: DriverColors.neutral600,
            ),
          ),
          const SizedBox(height: 4),
          ModuleInputBox(
            fieldKey: Key(from ? 'extra-pickup-from' : 'extra-pickup-to'),
            value: time == null ? l10n.liveAnyTime : formatClock(time),
            onTap: () => _pick(context, from: from),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: ModuleFieldLabel(l10n.exTimeLabel)),
            if (!value.isEmpty)
              InkWell(
                key: const Key('extra-pickup-time-clear'),
                onTap: () => onChanged(const PickupTimeWindow()),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Text(
                    l10n.calClear,
                    style: DriverTextStyles.semibold14.copyWith(
                      color: DriverColors.red600,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            box(l10n.exTimeFrom, value.start, from: true),
            const SizedBox(width: 12),
            box(l10n.exTimeTo, value.end, from: false),
          ],
        ),
        if (error != null) ...[
          const SizedBox(height: 6),
          Text(
            error,
            key: const Key('extra-pickup-time-error'),
            style: DriverTextStyles.medium12.copyWith(
              color: DriverColors.red600,
            ),
          ),
        ],
      ],
    );
  }
}
