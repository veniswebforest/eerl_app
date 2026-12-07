import 'package:flutter/material.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

import 'dashboard_button.dart';
import 'dashboard_card.dart';

/// A person to call: caption, name, phone and the Call button.
class DashboardContactCard extends StatelessWidget {
  const DashboardContactCard({
    super.key,
    required this.caption,
    required this.name,
    required this.phone,
    required this.callIcon,
    required this.callLabel,
    required this.onCall,
  });

  final String caption;
  final String name;
  final String phone;

  /// SVG asset key.
  final String callIcon;
  final String callLabel;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      radius: 12,
      padding: const EdgeInsets.all(14),
      child: DashboardContactRow(
        caption: caption,
        name: name,
        phone: phone,
        callIcon: callIcon,
        callLabel: callLabel,
        onCall: onCall,
      ),
    );
  }
}

/// Caption, name and phone with a Call button, for use inside a card.
class DashboardContactRow extends StatelessWidget {
  const DashboardContactRow({
    super.key,
    required this.caption,
    required this.name,
    required this.phone,
    required this.callIcon,
    required this.callLabel,
    required this.onCall,
    this.callKey = const Key('dashboard-call-button'),
  });

  final String caption;
  final String name;
  final String phone;
  final String callIcon;
  final String callLabel;
  final VoidCallback onCall;
  final Key callKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _line(caption, AppTextStyles.mediumSH9_12, AppColors.captionGrey),
              const SizedBox(height: 2),
              _line(name, AppTextStyles.semiboldH9_14, AppColors.neutral950),
              const SizedBox(height: 2),
              _line(phone, AppTextStyles.mediumSH9_12, AppColors.neutral700),
            ],
          ),
        ),
        const SizedBox(width: 10),
        DashboardButton(
          key: callKey,
          label: callLabel,
          icon: callIcon,
          onPressed: onCall,
          height: 28,
          radius: 8,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          textStyle: AppTextStyles.boldH9_12,
          expand: false,
        ),
      ],
    );
  }

  Widget _line(String text, TextStyle style, Color color) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: style.copyWith(color: color),
  );
}
