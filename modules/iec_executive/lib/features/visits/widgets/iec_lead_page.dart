import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:flutter/material.dart';
import 'package:iec_executive/core/iec_layout.dart';

/// Frame of the lead screens: back button and title, the content, then the
/// buttons.
class IecLeadPage extends StatelessWidget {
  const IecLeadPage({
    super.key,
    required this.title,
    required this.children,
    required this.bottom,
    this.pinBottom = false,
    this.subtitle,
    this.headerGap = 24,
  });

  final String title;

  /// One small line under the title.
  final String? subtitle;

  /// Space between the header and the content.
  final double headerGap;
  final List<Widget> children;
  final List<Widget> bottom;

  /// Keeps [bottom] in a bar along the bottom of the screen instead of after
  /// the content. For long read-only pages (lead, registration), so the next
  /// step is in reach without scrolling to the end.
  final bool pinBottom;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final pinned = pinBottom && bottom.isNotEmpty;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      bottomNavigationBar: pinned ? IecBottomBar(children: bottom) : null,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          padding.top + 18,
          20,
          pinned ? 20 : padding.bottom + 20,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: IecLayout.pageMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AppSquareBackButton(
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 16),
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
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.mediumSH9_12.copyWith(
                                color: AppColors.neutral600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: headerGap),
                ...children,
                if (!pinned) ...[const SizedBox(height: 32), ...bottom],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// White bar under a page's content holding its buttons, above the home
/// indicator, as wide as the page.
class IecBottomBar extends StatelessWidget {
  const IecBottomBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.neutral50,
        border: Border(top: BorderSide(color: AppColors.cool200)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: IecLayout.pageMaxWidth,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
