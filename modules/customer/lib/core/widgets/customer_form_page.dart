import 'package:customer/core/customer_layout.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_page_header.dart';
import 'package:flutter/material.dart';

/// A Customer form or select screen: the header, the fields in a page that
/// scrolls, and (when given) one main button pinned at the bottom.
class CustomerFormPage extends StatelessWidget {
  const CustomerFormPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.button,
    this.scrollKey,
    this.scrollable = true,
    this.trailing,
    this.afterHeader,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final Widget? button;
  final Key? scrollKey;

  /// False for a body that fills the page itself (an empty state, a list):
  /// [children] then holds that one widget.
  final bool scrollable;

  /// A button at the end of the header (the bell on Profile).
  final Widget? trailing;

  /// A fixed row under the header (the filters of a list).
  final Widget? afterHeader;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: CustomerLayout.pageMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  // With no second line the title sits level with the
                  // back button.
                  child: Row(
                    children: [
                      Expanded(child: _header(context)),
                      if (trailing != null) ...[
                        const SizedBox(width: 12),
                        trailing!,
                      ],
                    ],
                  ),
                ),
                ?afterHeader,
                Expanded(
                  child: scrollable
                      ? SingleChildScrollView(
                          key: scrollKey,
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: children,
                          ),
                        )
                      : children.single,
                ),
                if (button != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: button,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => subtitle.isEmpty
      ? Row(
          children: [
            AppSquareBackButton(onTap: () => Navigator.of(context).maybePop()),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.semiboldH6_20.copyWith(
                  color: AppColors.neutral950,
                ),
              ),
            ),
          ],
        )
      : DashboardPageHeader(
          title: title,
          subtitle: subtitle,
          onBack: () => Navigator.of(context).maybePop(),
        );
}
