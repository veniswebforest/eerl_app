import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';

export 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';

/// The page of a module detail screen, read the same way as the detail
/// screens of every other role (the main app's detail kit): the header,
/// the blocks in a scrolling column centred at the page width on a tablet,
/// and the screen's buttons pinned at the bottom in an
/// [AppDetailActionBar].
class ModuleDetailPage extends StatelessWidget {
  const ModuleDetailPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.actions = const [],
    this.scrollKey,
    this.backKey = const Key('module-back-button'),
  });

  /// The back button's key: the module's own by default.
  final Key backKey;

  final String title;
  final String? subtitle;
  final List<Widget> children;

  /// One to three buttons; none hides the bar.
  final List<Widget> actions;
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: DriverColors.backgroundColor,
    body: SafeArea(
      bottom: actions.isEmpty,
      child: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: AppDetailBody(
          scrollKey: scrollKey,
          header: AppDetailHeader(
            title: title,
            subtitle: subtitle,
            backKey: backKey,
          ),
          actions: actions.isEmpty
              ? null
              : AppDetailActionBar(children: actions),
          children: children,
        ),
      ),
    ),
  );
}

/// A label without its trailing colon ("Type :" → "Type"), for the labels
/// the module's strings write as "Label :" but a detail grid shows above
/// the value.
String moduleDetailLabel(String label) =>
    label.replaceFirst(RegExp(r'\s*:\s*$'), '');

/// The (label, value) pairs whose value is not empty, for a
/// `DetailInfoGrid`: an empty fact is left out instead of shown blank.
List<(String, String)> moduleDetailFacts(List<(String, String?)> facts) => [
  for (final (label, value) in facts)
    if (value != null && value.trim().isNotEmpty) (label, value.trim()),
];

/// One fact across the card's full width (a long address), styled as a
/// `DetailInfoGrid` cell: a small grey label over the value.
class ModuleDetailFact extends StatelessWidget {
  const ModuleDetailFact({
    super.key,
    required this.label,
    required this.value,
    this.action,
  });

  final String label;
  final String value;

  /// A link under the value (Open in Google Maps).
  final Widget? action;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppTextStyles.mediumSH9_12.copyWith(color: AppColors.neutral500),
      ),
      const SizedBox(height: 3),
      Text(
        value,
        style: AppTextStyles.semiboldH9_14.copyWith(
          color: AppColors.neutral950,
          height: 1.4,
        ),
      ),
      if (action != null) ...[const SizedBox(height: 8), action!],
    ],
  );
}
