import 'package:eerl_app/core/utils/phone_dialer.dart';
import 'package:pickup_supervisor/core/utils/contact_launcher.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/visits/widgets/iec_lead_page.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

/// IEC-M04 Help & Support.
class IecHelpScreen extends StatefulWidget {
  const IecHelpScreen({super.key, this.supportPhone, this.supportWhatsapp});

  /// The office's support numbers, as the server sends them.
  final String? supportPhone;
  final String? supportWhatsapp;

  @override
  State<IecHelpScreen> createState() => _IecHelpScreenState();
}

class _IecHelpScreenState extends State<IecHelpScreen> {
  /// The open question; the first at the start.
  int? _open = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final questions = [
      (l10n.faqNotSentQ, l10n.faqNotSentA),
      (l10n.faqRejectedQ, l10n.faqRejectedA),
      (l10n.faqNeedsQ, l10n.faqNeedsA),
      (l10n.faqRequestsQ, l10n.faqRequestsA),
      (l10n.faqGpsQ, l10n.faqGpsA),
    ];
    return IecLeadPage(
      key: const Key('iec-help-screen'),
      title: l10n.drawerHelpSupport,
      bottom: const [],
      children: [
        _Support(
          icon: IecAssets.helpCall,
          arrow: IecAssets.helpArrowBlue,
          color: AppColors.secondary500,
          background: AppColors.secondary100,
          title: l10n.callSupport,
          subtitle: l10n.callSupportHelp,
          onTap: () => PhoneDialer.call(context, widget.supportPhone),
        ),
        const SizedBox(height: 12),
        _Support(
          icon: IecAssets.helpWhatsapp,
          arrow: IecAssets.openArrowGreen,
          color: AppColors.primary500,
          background: AppColors.primary50,
          title: l10n.instantHelp,
          subtitle: l10n.instantHelpHelp,
          onTap: () =>
              ContactLauncher.whatsapp(context, widget.supportWhatsapp),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.commonQuestions,
          style: AppTextStyles.semiboldH7_18.copyWith(
            color: AppColors.neutral950,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cool400),
          ),
          child: Column(
            children: [
              for (final (i, (question, answer)) in questions.indexed) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.cool400),
                InkWell(
                  key: Key('iec-faq-$i'),
                  onTap: () => setState(() => _open = _open == i ? null : i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                question,
                                style: AppTextStyles.semiboldH9_14.copyWith(
                                  color: AppColors.neutral950,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SvgPicture.asset(
                              _open == i
                                  ? IecAssets.helpRemove
                                  : IecAssets.helpAdd,
                              width: 18,
                              height: 18,
                            ),
                          ],
                        ),
                        if (_open == i) ...[
                          const SizedBox(height: 8),
                          Text(
                            answer,
                            style: AppTextStyles.mediumSH8_14.copyWith(
                              color: AppColors.neutral600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Support extends StatelessWidget {
  const _Support({
    required this.icon,
    required this.arrow,
    required this.color,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String icon;
  final String arrow;
  final Color color;
  final Color background;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.neutral50,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: color),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: SvgPicture.asset(icon),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.semiboldH8_16.copyWith(
                      color: AppColors.neutral900,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.mediumSH8_14.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topRight,
              widthFactor: 1,
              heightFactor: 1,
              child: SvgPicture.asset(arrow, width: 14, height: 14),
            ),
          ],
        ),
      ),
    ),
  );
}
