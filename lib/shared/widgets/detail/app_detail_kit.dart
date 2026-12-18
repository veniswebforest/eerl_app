import 'package:flutter/material.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_layout.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:eerl_app/shared/widgets/app_screen_header.dart';
import 'package:eerl_app/shared/widgets/status_accent.dart';

export 'package:eerl_app/features/records/widgets/collection_detail_sections.dart'
    show DetailInfoGrid, DetailPhotoStrip, DetailSection;

/// The building blocks every detail screen of every role uses, so they all
/// read the same way, top to bottom:
///
/// 1. [AppDetailHeader]: back button, what this is, and its number.
/// 2. [AppDetailStatusBanner]: where it stands, in its status colour, with
///    the reason or the next step in the same card.
/// 3. [AppDetailHero]: the one fact that matters most (an amount, a weight,
///    a count) with a few chips of context.
/// 4. `DetailSection` cards: the facts in a `DetailInfoGrid`, notes in
///    [AppDetailNote], photos in a `DetailPhotoStrip`, history in
///    [AppDetailTimeline].
/// 5. [AppDetailActionBar]: the screen's buttons, pinned to the bottom.
///
/// [AppDetailBody] lays these out: the page scrolls, stops at the page width
/// on a tablet, and keeps the action bar in reach.

/// The tone of a status, matching the coloured strips on the lists.
/// [pending] is the common pending colour set, `AppStatusColors`.
enum AppDetailTone { pending, done, rejected, inactive, moving, info }

extension AppDetailToneColors on AppDetailTone {
  Color get color => switch (this) {
    AppDetailTone.pending => AppStatusColors.pendingText,
    AppDetailTone.done => AppColors.primary600,
    AppDetailTone.rejected => AppColors.red600,
    AppDetailTone.inactive => AppColors.neutral500,
    AppDetailTone.moving => StatusAccentColors.moving,
    AppDetailTone.info => AppColors.purple,
  };

  /// The strip colour, the same as the list cards'.
  Color get accent => switch (this) {
    AppDetailTone.pending => StatusAccentColors.pending,
    AppDetailTone.done => StatusAccentColors.done,
    AppDetailTone.rejected => StatusAccentColors.rejected,
    AppDetailTone.inactive => StatusAccentColors.inactive,
    AppDetailTone.moving => StatusAccentColors.moving,
    AppDetailTone.info => AppColors.purple,
  };

  Color get background => switch (this) {
    AppDetailTone.pending => AppStatusColors.pendingSurface,
    AppDetailTone.done => AppColors.primary50,
    AppDetailTone.rejected => AppColors.red50,
    AppDetailTone.inactive => AppColors.cool100,
    AppDetailTone.moving => StatusAccentColors.moving.withValues(alpha: 0.08),
    AppDetailTone.info => AppColors.purpleLight.withValues(alpha: 0.5),
  };

  IconData get icon => switch (this) {
    AppDetailTone.pending => Icons.schedule_rounded,
    AppDetailTone.done => Icons.check_circle_outline_rounded,
    AppDetailTone.rejected => Icons.cancel_outlined,
    AppDetailTone.inactive => Icons.remove_circle_outline_rounded,
    AppDetailTone.moving => Icons.local_shipping_outlined,
    AppDetailTone.info => Icons.info_outline_rounded,
  };
}

/// The page of a detail screen: a scrolling column of blocks, 12 px apart,
/// centred at the page width on a tablet, with [actions] pinned below.
class AppDetailBody extends StatelessWidget {
  const AppDetailBody({
    super.key,
    required this.header,
    required this.children,
    this.actions,
    this.scrollKey,
    this.onRefresh,
  });

  final Widget header;
  final List<Widget> children;

  /// An [AppDetailActionBar], or null for a screen with nothing to do.
  final Widget? actions;
  final Key? scrollKey;

  /// Pull down to reload, for a screen that reads a list.
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final refresh = onRefresh;
    Widget scroll = SingleChildScrollView(
      key: scrollKey,
      physics: refresh == null ? null : const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        20,
        AppScreenHeaderMetrics.topInset,
        20,
        24,
      ),
      child: AppLayout.centered(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            const SizedBox(height: 16),
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              children[i],
            ],
          ],
        ),
      ),
    );
    if (refresh != null) {
      scroll = RefreshIndicator(onRefresh: refresh, child: scroll);
    }
    final bar = actions;
    if (bar == null) return scroll;
    return Column(
      children: [
        Expanded(child: scroll),
        bar,
      ],
    );
  }
}

/// Back button, title and the item's number or date under it.
class AppDetailHeader extends StatelessWidget {
  const AppDetailHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.backKey,
    this.onBack,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Key? backKey;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => AppScreenHeader(
    title: title,
    subtitle: subtitle,
    leading: Material(
      color: AppColors.primary500,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: backKey,
        onTap: onBack ?? () => Navigator.of(context).maybePop(),
        borderRadius: BorderRadius.circular(12),
        child: const SizedBox.square(
          dimension: 40,
          child: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
        ),
      ),
    ),
    actions: [?trailing],
  );
}

/// Where the item stands: an icon and [title] in the tone's colour, an
/// optional [subtitle] (a date or who did it), and an optional labelled
/// [detail] (a rejection reason, a resolution note) in the same card.
class AppDetailStatusBanner extends StatelessWidget {
  const AppDetailStatusBanner({
    super.key,
    required this.tone,
    required this.title,
    this.subtitle,
    this.detailLabel,
    this.detail,
    this.extraLabel,
    this.extra,
    this.icon,
  });

  final AppDetailTone tone;
  final String title;
  final String? subtitle;
  final String? detailLabel;
  final String? detail;

  /// A second note under [detail], e.g. the remarks after a rejection
  /// reason. Shown only when [detail] is shown.
  final String? extraLabel;
  final String? extra;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = tone.color;
    final text = detail?.trim();
    return StatusAccent(
      color: tone.accent,
      radius: 14,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
        decoration: BoxDecoration(
          color: tone.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: tone.accent.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon ?? tone.icon, size: 22, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.semiboldH9_14.copyWith(
                          color: color,
                        ),
                      ),
                      if (subtitle?.trim().isNotEmpty == true) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!.trim(),
                          style: AppTextStyles.mediumSH9_12.copyWith(
                            color: AppColors.neutral600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (text != null && text.isNotEmpty) ...[
              const SizedBox(height: 10),
              if (detailLabel != null) ...[
                Text(
                  detailLabel!,
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: AppColors.neutral600,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                text,
                style: AppTextStyles.semiboldH9_14.copyWith(
                  color: AppColors.neutral950,
                ),
              ),
              if (extra?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 8),
                if (extraLabel != null) ...[
                  Text(
                    extraLabel!,
                    style: AppTextStyles.mediumSH9_12.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  extra!.trim(),
                  style: AppTextStyles.regularB7_14.copyWith(
                    color: AppColors.neutral800,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// The fact that matters most, large, with its label above and small chips
/// of context (type, date, count) below.
class AppDetailHero extends StatelessWidget {
  const AppDetailHero({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.chips = const [],
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final List<AppDetailChip> chips;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => DetailCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary500.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary600, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.mediumSH9_12.copyWith(
                      color: AppColors.neutral500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      maxLines: 1,
                      style: AppTextStyles.semiboldH6_20.copyWith(
                        color: valueColor ?? AppColors.neutral950,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
        if (chips.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: chips),
        ],
      ],
    ),
  );
}

/// A small grey pill with an icon: one piece of context in [AppDetailHero].
class AppDetailChip extends StatelessWidget {
  const AppDetailChip({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.cool100,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.neutral600),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.neutral900,
            ),
          ),
        ),
      ],
    ),
  );
}

/// A white card, the same as `DetailSection` without a title.
class DetailCard extends StatelessWidget {
  const DetailCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DetailSectionCardShell(child: child);
}

/// The white card shared by the detail blocks.
class DetailSectionCardShell extends StatelessWidget {
  const DetailSectionCardShell({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.neutral50,
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [HomeStyles.cardShadow],
    ),
    child: child,
  );
}

/// A piece of free text (a description, an answer, remarks) under a small
/// label, read-only and as tall as the text, with who wrote it below.
class AppDetailNote extends StatelessWidget {
  const AppDetailNote({
    super.key,
    required this.label,
    required this.text,
    this.author,
    this.icon = Icons.notes_rounded,
  });

  final String label;
  final String text;
  final String? author;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(icon, size: 16, color: AppColors.neutral500),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.mediumSH9_12.copyWith(
                color: AppColors.neutral500,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cool100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          text.trim().isEmpty ? '—' : text.trim(),
          style: AppTextStyles.regularB7_14.copyWith(
            color: AppColors.neutral950,
            height: 1.45,
          ),
        ),
      ),
      if (author?.trim().isNotEmpty == true) ...[
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(
              Icons.person_outline_rounded,
              size: 14,
              color: AppColors.neutral500,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                author!.trim(),
                style: AppTextStyles.mediumSH9_12.copyWith(
                  color: AppColors.neutral600,
                ),
              ),
            ),
          ],
        ),
      ],
    ],
  );
}

/// One step of [AppDetailTimeline].
class AppDetailStep {
  const AppDetailStep({
    required this.title,
    this.subtitle,
    this.tone = AppDetailTone.done,
    this.reached = true,
  });

  final String title;
  final String? subtitle;
  final AppDetailTone tone;

  /// False for a step still to come: drawn as an empty grey dot.
  final bool reached;
}

/// What happened, in order: a dot per step joined by a line.
class AppDetailTimeline extends StatelessWidget {
  const AppDetailTimeline({super.key, required this.steps});

  final List<AppDetailStep> steps;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < steps.length; i++)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 20,
                child: Column(
                  children: [
                    const SizedBox(height: 3),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: steps[i].reached
                            ? steps[i].tone.accent
                            : Colors.white,
                        border: Border.all(
                          color: steps[i].reached
                              ? steps[i].tone.accent
                              : AppColors.cool400,
                          width: 2,
                        ),
                      ),
                    ),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          margin: const EdgeInsets.symmetric(vertical: 2),
                          color: AppColors.cool200,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: i < steps.length - 1 ? 14 : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        steps[i].title,
                        style: AppTextStyles.semiboldH9_14.copyWith(
                          color: steps[i].reached
                              ? AppColors.neutral950
                              : AppColors.neutral400,
                        ),
                      ),
                      if (steps[i].subtitle?.trim().isNotEmpty == true) ...[
                        const SizedBox(height: 2),
                        Text(
                          steps[i].subtitle!.trim(),
                          style: AppTextStyles.mediumSH9_12.copyWith(
                            color: AppColors.neutral500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// The screen's buttons pinned to the bottom: white, a soft line above,
/// centred at the page width on a tablet, above the home indicator. Put one
/// to three buttons in [children]; each takes an equal share, 52 px tall.
class AppDetailActionBar extends StatelessWidget {
  const AppDetailActionBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.neutral50,
      boxShadow: [
        BoxShadow(
          color: Color(0x14000000),
          blurRadius: 12,
          offset: Offset(0, -2),
        ),
      ],
    ),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: AppLayout.centered(
        Row(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(child: SizedBox(height: 52, child: children[i])),
            ],
          ],
        ),
      ),
    ),
  );
}
