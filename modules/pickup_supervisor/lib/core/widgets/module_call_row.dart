import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/utils/contact_launcher.dart';
import 'package:pickup_supervisor/core/widgets/module_detail_page.dart';

/// A number on a detail screen: the label over the words, and a phone button.
/// The whole row calls [phone].
class ModuleCallRow extends StatelessWidget {
  const ModuleCallRow({
    super.key,
    required this.label,
    required this.value,
    required this.phone,
  });

  final String label;
  final String value;
  final String phone;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => ContactLauncher.call(context, phone),
    child: Row(
      children: [
        Expanded(
          child: ModuleDetailFact(label: label, value: value),
        ),
        const SizedBox(width: 12),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: DriverColors.primary100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.call_outlined,
            size: 20,
            color: DriverColors.primary500,
          ),
        ),
      ],
    ),
  );
}
