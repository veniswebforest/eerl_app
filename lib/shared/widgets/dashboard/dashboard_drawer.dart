import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

/// One row of a [DashboardDrawer].
class DashboardDrawerEntry {
  const DashboardDrawerEntry({
    required this.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.badge = 0,
    this.destructive = false,
  });

  final Key key;
  final String label;

  /// SVG asset key of the 24px icon.
  final String icon;
  final VoidCallback onTap;

  /// Count shown in a small badge; nothing is drawn for 0.
  final int badge;

  /// Red row (logout).
  final bool destructive;
}

/// Side drawer of a role dashboard: gradient header with the user, a list of
/// [entries] and a footer line. Open it from a [Scaffold.drawer]; tapping
/// outside closes it.
class DashboardDrawer extends StatelessWidget {
  const DashboardDrawer({
    super.key,
    required this.headerBackground,
    required this.avatar,
    required this.name,
    required this.role,
    required this.entries,
    required this.chevron,
    required this.destructiveChevron,
    required this.footer,
  });

  /// SVG asset key painted behind the user.
  final String headerBackground;
  final Widget avatar;
  final String name;
  final String role;
  final List<DashboardDrawerEntry> entries;

  /// Down-pointing chevron assets; the drawer turns them to point right.
  final String chevron;
  final String destructiveChevron;
  final String footer;

  static const double _figmaWidth = 310;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = math.min(_figmaWidth, media.size.width * 0.85);
    return Drawer(
      width: width,
      elevation: 0,
      shape: const RoundedRectangleBorder(),
      backgroundColor: AppColors.neutral50,
      child: Column(
        children: [
          _Header(
            background: headerBackground,
            avatar: avatar,
            name: name,
            role: role,
            top: media.padding.top + 18,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      itemCount: entries.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) => _Row(
                        entry: entries[i],
                        chevron: entries[i].destructive
                            ? destructiveChevron
                            : chevron,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: AppColors.cool200, width: 2),
                      ),
                    ),
                    child: Text(
                      footer,
                      style: AppTextStyles.semiboldH9_14.copyWith(
                        color: AppColors.neutral300,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.background,
    required this.avatar,
    required this.name,
    required this.role,
    required this.top,
  });

  final String background;
  final Widget avatar;
  final String name;
  final String role;
  final double top;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      // 48px avatar with 24px below it.
      height: top + 48 + 24,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SvgPicture.asset(background, fit: BoxFit.fill),
          Positioned(
            left: 24,
            right: 24,
            top: top,
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  clipBehavior: Clip.antiAlias,
                  decoration: const BoxDecoration(
                    color: AppColors.accentSand,
                    shape: BoxShape.circle,
                  ),
                  child: avatar,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.semiboldH7_18.copyWith(
                          color: AppColors.neutral50,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        role,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.semiboldH10_12.copyWith(
                          color: AppColors.primary400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.entry, required this.chevron});

  final DashboardDrawerEntry entry;
  final String chevron;

  @override
  Widget build(BuildContext context) {
    final color = entry.destructive ? AppColors.red600 : AppColors.neutral600;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: entry.key,
        onTap: entry.onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SvgPicture.asset(entry.icon, width: 24, height: 24),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    entry.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.semiboldH8_16.copyWith(color: color),
                  ),
                ),
                if (entry.badge > 0) ...[
                  const SizedBox(width: 6),
                  _Badge(entry.badge),
                ],
                const SizedBox(width: 6),
                RotatedBox(
                  quarterTurns: 3,
                  child: SvgPicture.asset(chevron, width: 24, height: 24),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.accentPeach,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: AppTextStyles.semiboldH10_12.copyWith(
          fontSize: 10,
          height: 1,
          color: Colors.black,
        ),
      ),
    );
  }
}
