import 'dart:async';

import 'dart:ui';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/utils/ist_date_time.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/supervisor_tasks/model/supervisor_task_detail_status.dart';
import 'package:eerl_app/features/supervisor_tasks/widgets/supervisor_task_assets.dart';
import 'package:eerl_app/features/supervisor_tasks/widgets/supervisor_task_detail_widgets.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:flutter/material.dart';

class SupervisorTaskDetailScreen extends StatefulWidget {
  const SupervisorTaskDetailScreen({
    super.key,
    this.status,
    this.task,
    this.taskLoader,
  });

  final SupervisorTaskDetailStatus? status;
  final TaskModel? task;
  final Future<TaskModel?> Function(String taskId)? taskLoader;

  @override
  State<SupervisorTaskDetailScreen> createState() =>
      _SupervisorTaskDetailScreenState();
}

class _SupervisorTaskDetailScreenState
    extends State<SupervisorTaskDetailScreen> {
  TaskModel? _task;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
    _reloadTask();
  }

  Future<void> _reloadTask() async {
    final taskId = widget.task?.id;
    if (taskId == null) return;
    final freshTask =
        await (widget.taskLoader?.call(taskId) ??
            EerlLocalRepository.instance.getTask(taskId));
    if (!mounted || freshTask == null) return;
    setState(() => _task = freshTask);
  }

  SupervisorTaskDetailStatus get _status {
    final normalized = _task?.status.toUpperCase();
    if (const {'PENDING', 'OPEN', 'IN_PROGRESS'}.contains(normalized)) {
      return SupervisorTaskDetailStatus.inProgress;
    }
    if (normalized == 'CANCELLED') return SupervisorTaskDetailStatus.cancelled;
    if (const {'COMPLETED', 'CLOSED', 'RESOLVED'}.contains(normalized)) {
      return SupervisorTaskDetailStatus.completed;
    }
    return widget.status ?? SupervisorTaskDetailStatus.completed;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final effectiveStatus = _status;
    final task = _task;
    final isInProgress =
        effectiveStatus == SupervisorTaskDetailStatus.inProgress;
    final isCompleted = effectiveStatus == SupervisorTaskDetailStatus.completed;
    final completionImages = _completionImages(task, isCompleted);
    final attachmentImages = _attachmentImages(task);
    final center = task?.centerName?.trim();
    final description =
        _text(task?.description) ??
        (task == null ? l.supervisorTaskDetailDescription : null);
    final followUp = task?.dueAt?.trim().isNotEmpty == true
        ? IstDateTime.formatUtc(task!.dueAt!, 'dd MMM yyyy, hh:mm a')
        : task == null
        ? l.supervisorTaskFilledDate
        : null;
    final completionNote = isCompleted
        ? _text(task?.note) ??
              (task == null ? l.supervisorTaskCompletionDescription : null)
        : null;

    return Scaffold(
      key: const Key('supervisor-task-detail-screen'),
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: AppDetailBody(
          header: AppDetailHeader(
            title: l.supervisorTaskDetailsTitle,
            subtitle: _text(task?.number),
            backKey: const Key('supervisor-task-back'),
          ),
          actions: isInProgress
              ? AppDetailActionBar(
                  children: [
                    ElevatedButton(
                      key: const Key('supervisor-task-cancel-button'),
                      onPressed: () => _showCancelDialog(context),
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: AppColors.red600,
                        foregroundColor: Colors.white,
                        textStyle: AppTextStyles.boldH7_16,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(l.supervisorTaskCancelButton),
                    ),
                  ],
                )
              : null,
          children: [
            AppDetailStatusBanner(
              key: const Key('supervisor-task-detail-status'),
              tone: switch (effectiveStatus) {
                SupervisorTaskDetailStatus.inProgress => AppDetailTone.pending,
                SupervisorTaskDetailStatus.completed => AppDetailTone.done,
                SupervisorTaskDetailStatus.cancelled => AppDetailTone.rejected,
              },
              title: _statusLabel(context, task, effectiveStatus),
              subtitle: isCompleted ? _completionOwner(context, task) : null,
              detailLabel: l.supervisorTaskDescriptionLabel,
              detail: completionNote,
            ),
            AppDetailHero(
              icon: Icons.person_outline_rounded,
              label: l.supervisorTaskAssignToLabel,
              value: _assigneeName(task) ?? l.supervisorTaskAgentRahul,
              chips: [
                if (center != null && center.isNotEmpty)
                  AppDetailChip(
                    icon: Icons.location_on_outlined,
                    label: center,
                  ),
              ],
            ),
            if (completionImages.isNotEmpty)
              DetailSection(
                title: l.supervisorTaskCompletionProof,
                child: DetailPhotoStrip(
                  paths: completionImages,
                  size: 96,
                  onPhotoTap: (path) =>
                      AppImagePreviewDialog.showSource(context, path),
                ),
              ),
            DetailSection(
              title: isCompleted ? l.supervisorTaskSentDetails : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DetailInfoGrid(
                    entries: [
                      (
                        l.supervisorTaskPriority,
                        _priorityLabel(context, task?.priority),
                      ),
                      if (followUp != null)
                        (l.supervisorTaskFollowupDateTime, followUp),
                    ],
                  ),
                  if (description != null) ...[
                    const SizedBox(height: 16),
                    AppDetailNote(
                      label: l.supervisorTaskDescriptionLabel,
                      text: description,
                    ),
                  ],
                ],
              ),
            ),
            if (attachmentImages.isNotEmpty)
              DetailSection(
                title: l.supervisorTaskAttachmentByYou,
                child: DetailPhotoStrip(
                  paths: attachmentImages,
                  size: 96,
                  onPhotoTap: (path) =>
                      AppImagePreviewDialog.showSource(context, path),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String? _text(String? value) =>
      value?.trim().isNotEmpty == true ? value!.trim() : null;

  String? _assigneeName(TaskModel? task) {
    if (task == null) return null;
    return _text(task.assignedToName) ?? task.assignedTo;
  }

  List<String> _completionImages(TaskModel? task, bool isCompleted) {
    if (!isCompleted) return const [];
    if (task != null) return task.referencePhotoUrls;
    return const [
      SupervisorTaskAssets.completionProofOne,
      SupervisorTaskAssets.completionProofTwo,
    ];
  }

  List<String> _attachmentImages(TaskModel? task) {
    if (task != null) return task.photoUrls;
    return const [
      SupervisorTaskAssets.referencePhoto,
      SupervisorTaskAssets.referencePhoto,
    ];
  }

  String _completionOwner(BuildContext context, TaskModel? task) =>
      task?.assignedToName?.trim().isNotEmpty == true
      ? task!.assignedToName!.trim()
      : task?.assignedTo.trim().isNotEmpty == true
      ? task!.assignedTo.trim()
      : context.l10n.supervisorTaskAgentName;

  String _priorityLabel(BuildContext context, String? priority) =>
      switch (priority?.trim().toUpperCase()) {
        'HIGH' => context.l10n.taskPriorityHigh,
        'NORMAL' => context.l10n.taskPriorityNormal,
        _ => context.l10n.taskPriorityLow,
      };

  String _statusLabel(
    BuildContext context,
    TaskModel? task,
    SupervisorTaskDetailStatus status,
  ) {
    if (status == SupervisorTaskDetailStatus.inProgress) {
      // The same words as the list's chip for an open task.
      return context.l10n.supervisorTaskPending;
    }
    if (status == SupervisorTaskDetailStatus.cancelled) {
      return context.l10n.supervisorTaskCancelled;
    }
    final completedAt = task?.completedAt;
    if (completedAt?.trim().isNotEmpty != true) {
      return context.l10n.supervisorTaskCompletedAt;
    }
    final parsed = DateTime.tryParse(completedAt!);
    if (parsed == null) {
      return context.l10n.supervisorTaskCompletedValue(completedAt);
    }
    final completed = IstDateTime.fromUtc(parsed);
    final today = IstDateTime.now();
    final isToday =
        completed.year == today.year &&
        completed.month == today.month &&
        completed.day == today.day;
    final value = isToday
        ? '${context.l10n.filterToday}, '
              '${IstDateTime.formatUtc(completedAt, 'hh:mm a')}'
        : IstDateTime.formatUtc(completedAt, 'dd MMM yyyy, hh:mm a');
    return context.l10n.supervisorTaskCompletedValue(value);
  }

  Future<void> _showCancelDialog(BuildContext context) =>
      showGeneralDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierLabel: context.l10n.supervisorTaskCancelDialogTitle,
        barrierColor: Colors.black.withValues(alpha: 0.6),
        pageBuilder: (dialogContext, _, _) => BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: SupervisorCancelTaskDialog(
            onNo: () => Navigator.of(dialogContext).pop(),
            onYes: () async {
              Navigator.of(dialogContext).pop();
              final taskId = _task?.id;
              if (taskId == null) {
                Navigator.of(context).pop(true);
                return;
              }
              try {
                await EerlLocalRepository.instance.cancelTask(taskId);
                unawaited(
                  BootstrapSyncService.instance.triggerAfterLocalMutation(),
                );
                if (context.mounted) Navigator.of(context).pop(true);
              } catch (_) {
                if (!context.mounted) return;
                await showDialog<void>(
                  context: context,
                  builder: (errorContext) => AlertDialog(
                    title: Text(context.l10n.error),
                    content: Text(context.l10n.supervisorTaskCancelError),
                    actions: [
                      FilledButton(
                        onPressed: () => Navigator.of(errorContext).pop(),
                        child: Text(context.l10n.confirm),
                      ),
                    ],
                  ),
                );
              }
            },
          ),
        ),
      );
}
