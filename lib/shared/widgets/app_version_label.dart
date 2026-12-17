import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';

/// "Build 12", centred: the build number of the app that is installed, read
/// from the platform (Android versionCode, iOS CFBundleVersion: the number
/// after "+" in `version:` in pubspec.yaml, or `--build-number`).
///
/// TEMPORARY, for developers and testers: it lets them see which build is on
/// a device. Shown at the bottom of every role's profile screen; to remove
/// it, delete the `AppVersionLabel()` lines there and this file. Shows
/// nothing until the platform answers, or if it cannot.
class AppVersionLabel extends StatefulWidget {
  const AppVersionLabel({
    super.key,
    this.padding = const EdgeInsets.only(top: 20, bottom: 8),
  });

  final EdgeInsets padding;

  /// "Build 27": the build number only, so each new build can be told
  /// apart while the main version stays the same during development.
  /// English when the app's strings aren't loaded.
  @visibleForTesting
  static String text(BuildContext context, PackageInfo info) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final build = info.buildNumber.trim().isEmpty
        ? '-'
        : info.buildNumber.trim();
    return l10n?.appBuildNumber(build) ?? 'Build $build';
  }

  @override
  State<AppVersionLabel> createState() => _AppVersionLabelState();
}

class _AppVersionLabelState extends State<AppVersionLabel> {
  PackageInfo? _info;

  @override
  void initState() {
    super.initState();
    // The plugin reads the platform once per run and keeps the answer.
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _info = info);
    }, onError: (Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    if (info == null) return const SizedBox.shrink();
    return Padding(
      padding: widget.padding,
      child: Center(
        child: Text(
          AppVersionLabel.text(context, info),
          key: const Key('app-version-label'),
          textAlign: TextAlign.center,
          style: AppTextStyles.mediumSH9_12.copyWith(
            color: AppColors.neutral500,
          ),
        ),
      ),
    );
  }
}
