import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/request/model/iec_request_review.dart';
import 'package:iec_executive/features/request/widgets/iec_request_widgets.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

/// "Now" → "Asked for", then the reason, note and start date when given.
class IecValueChangeView extends StatelessWidget {
  const IecValueChangeView({super.key, required this.change});

  final IecValueChange change;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final from = change.from;
    String? category(IecScheduleCategory? c) => switch (c) {
      null => null,
      IecScheduleCategory.weekly => l10n.categoryWeekly,
      IecScheduleCategory.daily => l10n.categoryDaily,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Box(
          label: l10n.changeNow,
          value: change.now,
          chip: category(change.nowCategory),
          asked: false,
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: SvgPicture.asset(IecAssets.changeArrow, width: 18, height: 18),
        ),
        const SizedBox(height: 8),
        _Box(
          label: l10n.changeAskedFor,
          value: change.askedFor,
          chip: category(change.askedCategory),
          asked: true,
        ),
        if (change.reason != null) ...[
          const SizedBox(height: 8),
          IecRequestField(label: l10n.reasonLabel, value: change.reason!),
        ],
        if (change.note != null) ...[
          const SizedBox(height: 8),
          IecRequestField(label: l10n.noteLabel, value: change.note!),
        ],
        if (from != null) ...[
          const SizedBox(height: 8),
          IecRequestField(
            label: l10n.fromLabel,
            value: DateFormat('EEE d MMM yyyy', locale).format(from),
          ),
        ],
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.label,
    required this.value,
    required this.chip,
    required this.asked,
  });

  final String label;
  final String value;
  final String? chip;

  /// The green "Asked for" box rather than the grey "Now" one.
  final bool asked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: asked ? AppColors.primary50 : AppColors.panelGrey,
        borderRadius: BorderRadius.circular(10),
        border: asked ? Border.all(color: AppColors.askedBorder) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: asked ? AppColors.primary500 : AppColors.captionGrey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.semiboldH9_14.copyWith(
              color: AppColors.neutral950,
            ),
          ),
          if (chip != null) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: asked ? AppColors.askedTag : AppColors.tagGreyLight,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                chip!,
                style: AppTextStyles.semiboldH10_12.copyWith(
                  color: asked ? AppColors.askedTagDeep : AppColors.tagGreyDeep,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
