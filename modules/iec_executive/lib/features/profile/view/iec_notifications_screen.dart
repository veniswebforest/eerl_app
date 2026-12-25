import 'dart:math' as math;

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_layout.dart';
import 'package:iec_executive/core/widgets/iec_tab_page.dart';
import 'package:iec_executive/features/profile/model/iec_profile.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:pickup_supervisor/core/widgets/module_empty_state.dart';

/// IEC-M04 Notifications. Pops where a tapped one leads.
class IecNotificationsScreen extends StatelessWidget {
  const IecNotificationsScreen({
    super.key,
    required this.notifications,
    this.onOpen,
  });

  final IecNotifications notifications;

  /// In the app: a tapped notification is marked read and opened by the
  /// host. Without it the screen pops where the note leads.
  final ValueChanged<IecNote>? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final padding = MediaQuery.paddingOf(context);
    // Centred at the page width on a tablet, like every IEC page; the list
    // still scrolls from the screen's edges.
    final side = math.max(
      20.0,
      (MediaQuery.sizeOf(context).width - IecLayout.pageMaxWidth) / 2,
    );
    return Scaffold(
      key: const Key('iec-notifications-screen'),
      backgroundColor: AppColors.backgroundColor,
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          side,
          padding.top + 18,
          side,
          padding.bottom + 20,
        ),
        children: [
          Row(
            children: [
              AppSquareBackButton(
                onTap: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  l10n.notifications,
                  style: AppTextStyles.semiboldH6_20.copyWith(
                    color: AppColors.neutral950,
                  ),
                ),
              ),
            ],
          ),
          if (notifications.isEmpty) ...[
            SizedBox(height: MediaQuery.sizeOf(context).height * 0.14),
            IecEmptyBlock(
              illustration: const RequestsEmptyIllustration(),
              title: l10n.noNotificationsTitle,
              message: l10n.noNotificationsMessage,
            ),
          ],
          for (final (title, notes) in [
            (l10n.today, notifications.today),
            (l10n.earlierThisWeek, notifications.earlier),
          ])
            if (notes.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                title,
                style: AppTextStyles.semiboldH7_18.copyWith(
                  color: AppColors.neutral950,
                ),
              ),
              const SizedBox(height: 16),
              DashboardCard(
                radius: 12,
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (i, note) in notes.indexed) ...[
                      if (i > 0)
                        const Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: AppColors.cool400,
                        ),
                      _Note(note: note, onOpen: onOpen),
                    ],
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.note, this.onOpen});

  final IecNote note;
  final ValueChanged<IecNote>? onOpen;

  @override
  Widget build(BuildContext context) {
    final (icon, background) = switch (note.kind) {
      IecNoteKind.offline => (IecAssets.noteOffline, AppColors.neutral100),
      IecNoteKind.done => (IecAssets.noteDone, AppColors.primary50),
      IecNoteKind.due => (IecAssets.noteDue, AppStatusColors.pendingSoft),
      IecNoteKind.rejected => (IecAssets.noteRejected, AppColors.rejectedLight),
    };
    // A slim bar in the note's colour: done green, due amber, rejected red,
    // offline grey.
    final bar = switch (note.kind) {
      IecNoteKind.offline => AppColors.neutral400,
      IecNoteKind.done => AppColors.primary500,
      IecNoteKind.due => AppStatusColors.pending,
      IecNoteKind.rejected => AppColors.rejectedDeep,
    };
    return InkWell(
      onTap: onOpen != null
          ? () => onOpen!(note)
          : note.target == IecNoteTarget.none
          ? null
          : () => Navigator.of(context).pop(note.target),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 3,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: bar,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: 40,
                  height: 40,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SvgPicture.asset(icon),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.title,
                      // Not opened yet reads heavier.
                      style:
                          (note.unread
                                  ? AppTextStyles.semiboldH8_16
                                  : AppTextStyles.mediumSH7_16)
                              .copyWith(color: AppColors.neutral950),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      note.message,
                      style: AppTextStyles.mediumSH8_14.copyWith(
                        color: AppColors.neutral600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      note.time,
                      style: AppTextStyles.semiboldH10_12.copyWith(
                        color: AppColors.primary500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
