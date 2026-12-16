import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_bell_scope.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:iec_executive/core/iec_layout.dart';

/// Frame of a list tab: title with the bell, the content, and the pale green
/// rising behind the bottom bar.
class IecTabPage extends StatelessWidget {
  const IecTabPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: AppColors.backgroundColor,
      child: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 140,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.backgroundColor,
                      AppColors.headerGradientMiddle,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: IecLayout.pageMaxWidth,
              ),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  padding.top + 18,
                  20,
                  padding.bottom + 24,
                ),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: AppTextStyles.semiboldH6_20.copyWith(
                                color: AppColors.neutral950,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: AppTextStyles.mediumSH8_14.copyWith(
                                color: AppColors.neutral600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Semantics(
                        button: true,
                        label: IecLocalizations.of(context).notifications,
                        child: InkResponse(
                          onTap: () => IecBellScope.ring(context),
                          child: SvgPicture.asset(
                            IecAssets.visitsNotification,
                            width: 45,
                            height: 45,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ...children,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Illustration, title and message of a tab with nothing in it.
class IecEmptyBlock extends StatelessWidget {
  const IecEmptyBlock({
    super.key,
    required this.illustration,
    required this.title,
    this.message,
  });

  final Widget illustration;
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const SizedBox(height: 16),
      illustration,
      const SizedBox(height: 32),
      Text(
        title,
        textAlign: TextAlign.center,
        style: AppTextStyles.boldH5_24.copyWith(color: AppColors.neutral950),
      ),
      if (message != null) ...[
        const SizedBox(height: 12),
        Text(
          message!,
          textAlign: TextAlign.center,
          style: AppTextStyles.mediumSH8_14.copyWith(
            color: AppColors.neutral700,
          ),
        ),
      ],
    ],
  );
}
