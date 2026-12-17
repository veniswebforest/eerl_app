import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/core/utils/ist_date_time.dart';
import 'package:flutter/material.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';

import 'package:intl/intl.dart';

/// Where an agent request stands, as the detail kit's status banner:
/// awaiting response in amber, completed in green with when it was done.
/// [subtitle] adds a line under the status (the follow-up time), and
/// [detail] the answer, under [detailLabel].
class SupervisorRequestStatusCard extends StatelessWidget {
  const SupervisorRequestStatusCard({
    super.key,
    required this.completed,
    this.time,
    this.subtitle,
    this.detailLabel,
    this.detail,
  });

  final bool completed;
  final String? time;
  final String? subtitle;
  final String? detailLabel;
  final String? detail;

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: ValueKey(
      completed
          ? 'supervisor-request-completed-icon'
          : 'supervisor-request-awaiting-icon',
    ),
    child: AppDetailStatusBanner(
      tone: completed ? AppDetailTone.done : AppDetailTone.pending,
      title: completed
          ? _completedLabel(context, time)
          : context.l10n.requestAwaitingResponse,
      subtitle: subtitle,
      detailLabel: detailLabel,
      detail: detail,
    ),
  );

  String _completedLabel(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) {
      return context.l10n.requestCompletedLabel;
    }
    final parsed = DateTime.tryParse(value);
    if (parsed == null) {
      return context.l10n.requestCompletedValue(value);
    }
    final completed = IstDateTime.fromUtc(parsed);
    final now = IstDateTime.now();
    final timeStr = DateFormat('hh:mm a').format(completed);
    final dateTime = DateUtils.isSameDay(completed, now)
        ? context.l10n.requestTodayTime(timeStr)
        : DateFormat(
            'dd MMM yyyy, hh:mm a',
            Localizations.localeOf(context).toLanguageTag(),
          ).format(completed);
    return context.l10n.requestCompletedValue(dateTime);
  }
}

/// The agent's photos under the request text, with a small label above.
class SupervisorRequestAttachments extends StatelessWidget {
  const SupervisorRequestAttachments({
    super.key,
    required this.label,
    required this.images,
  });

  final String label;
  final List<String> images;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.mediumSH9_12.copyWith(
            color: AppColors.neutral500,
          ),
        ),
        const SizedBox(height: 6),
        DetailPhotoStrip(
          paths: images,
          size: 96,
          onPhotoTap: (path) => AppImagePreviewDialog.showSource(context, path),
        ),
      ],
    ),
  );
}
