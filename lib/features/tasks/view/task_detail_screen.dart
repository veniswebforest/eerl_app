import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import 'package:eerl_app/core/utils/input_validators.dart';
import 'package:eerl_app/core/utils/input_formatters.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/logging/app_logger.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/utils/image_compressor.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/shared/widgets/app_photo_capture.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/shared/widgets/in_app_camera_screen.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/tasks/model/task_list_item.dart';
import '../widgets/task_photo_grid.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';

typedef TaskDetailLoader = Future<TaskModel?> Function(String taskId);

class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({
    super.key,
    required this.task,
    this.initiallyFilled = false,
    this.taskLoader,
  });

  final TaskModel task;
  final bool initiallyFilled;
  final TaskDetailLoader? taskLoader;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late final TextEditingController _descriptionController;
  late List<String> _proofImages;
  late TaskModel _task;
  bool _isCompleting = false;

  // POST /tasks/{id}/complete: note and photos are optional (note up to 255,
  // photos up to 5).
  bool get _canComplete =>
      InputValidators.text(
        _descriptionController.text,
        context.l10n,
        maxLength: AppInputLimits.shortText,
      ) ==
      null;

  String get _cameraRecoveryId => 'task.resolve.${_task.id}';

  String? get _assignmentDescription {
    final description = _task.description?.trim();
    if (description?.isNotEmpty == true) return description;
    if (_isClosed) return null;
    final note = _task.note?.trim();
    return note?.isNotEmpty == true ? note : null;
  }

  @override
  void initState() {
    super.initState();
    _task = widget.task;
    _proofImages = _isClosed ? [..._task.referencePhotoUrls] : [];
    _descriptionController = TextEditingController(
      text: _isClosed ? _task.note ?? '' : '',
    );
    unawaited(_loadLatestTask());
    _restoreCameraResult();
  }

  Future<void> _loadLatestTask() async {
    try {
      final loader = widget.taskLoader;
      final task = loader != null
          ? await loader(_task.id)
          : await EerlLocalRepository.instance.getTask(_task.id);
      if (task == null || !mounted) return;
      final wasClosed = _isClosed;
      setState(() {
        _task = task;
        if (!wasClosed && _isClosed) {
          _proofImages = [...task.referencePhotoUrls];
          _descriptionController.text = task.note ?? '';
        }
      });
    } catch (error) {
      AppLogger.error('TASK_DETAIL_LOAD', error.toString());
    }
  }

  Future<void> _restoreCameraResult() async {
    final image = await ImageCompressor.claimRecoveredImage(_cameraRecoveryId);
    if (image == null || !mounted || _isClosed) return;
    setState(() => _proofImages.add(image.path));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Presentation formatting is initialized from the SQLite-backed model.
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _captureProof() async {
    final image = await InAppCameraScreen.capture(
      context,
      recoveryId: _cameraRecoveryId,
      title: context.l10n.uiCaptureTaskProof,
    );
    if (image != null && mounted) {
      setState(() => _proofImages.add(image.path));
    }
  }

  bool get _isClosed => isClosedTaskStatus(_task.status);

  Future<void> _completeTask() async {
    if (!_canComplete || _isCompleting) return;
    setState(() => _isCompleting = true);
    try {
      await EerlLocalRepository.instance.completeTask(
        taskId: _task.id,
        note: _descriptionController.text,
        photoPaths: _proofImages,
      );
      unawaited(BootstrapSyncService.instance.triggerAfterLocalMutation());
      if (!mounted) return;
      // The user-facing save is complete once the task and its outbox item are
      // committed locally. Do not keep the button loader running while the
      // background photo upload/API sync or the success dialog is active.
      setState(() => _isCompleting = false);
      await _showCompletedDialog();
    } catch (error) {
      AppLogger.error('TASK_COMPLETE', error.toString());
      if (mounted) {
        AppSnackbar.error(
          context,
          title: context.l10n.toastTaskNotSaved,
          message: error.toString(),
        );
      }
    } finally {
      if (mounted && _isCompleting) {
        setState(() => _isCompleting = false);
      }
    }
  }

  Future<void> _showCompletedDialog() async {
    final completed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _TaskCompletedDialog(),
    );
    if (completed == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: AppDetailBody(
          header: AppDetailHeader(
            title: _isClosed ? l10n.taskDetailsTitle : l10n.taskResolveTitle,
            subtitle: _task.number?.trim().isNotEmpty == true
                ? _task.number!.trim()
                : null,
          ),
          actions: _isClosed
              ? null
              : AppDetailActionBar(
                  children: [
                    ElevatedButton(
                      key: const Key('mark-task-completed-button'),
                      onPressed: _canComplete && !_isCompleting
                          ? _completeTask
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary500,
                        disabledBackgroundColor: AppColors.neutral400,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isCompleting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              l10n.taskMarkCompleted,
                              style: AppTextStyles.semiboldH8_16,
                            ),
                    ),
                  ],
                ),
          children: [
            _TaskStatusBanner(task: _task),
            if (_isClosed) ...[
              if (_proofImages.isNotEmpty)
                DetailSection(
                  title: l10n.taskCompletionProofPlain,
                  child: TaskPhotoGrid(images: _proofImages),
                ),
              _taskSection(context),
            ] else ...[
              _taskSection(context),
              DetailSection(
                title: l10n.taskCompletionProofPlain,
                child: AppPhotoCapture(
                  label: l10n.capturePhoto,
                  hint: l10n.taskProofSupported,
                  captureKey: const Key('capture-task-proof'),
                  // One proof photo: capture stops once it is taken.
                  onCapture: _proofImages.isEmpty ? _captureProof : null,
                  photos: [
                    for (final (index, path) in _proofImages.indexed)
                      AppCapturedPhoto(
                        key: ValueKey('preview-task-photo-$index'),
                        image: FileImage(File(path)),
                        onTap: () =>
                            AppImagePreviewDialog.showSource(context, path),
                        onRemove: () =>
                            setState(() => _proofImages.removeAt(index)),
                        removeKey: ValueKey('remove-task-proof-$index'),
                      ),
                  ],
                ),
              ),
              DetailSection(
                title: l10n.taskDescriptionPlain,
                child: TextField(
                  key: const Key('task-description-field'),
                  controller: _descriptionController,
                  minLines: 4,
                  maxLines: 5,
                  maxLength: 150,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  style: AppTextStyles.regularB7_14,
                  decoration: InputDecoration(
                    hintText: l10n.taskDescriptionHint,
                    hintStyle: AppTextStyles.regularB7_14.copyWith(
                      color: AppColors.neutral400,
                    ),
                    counterText: l10n.taskDescriptionMinimum,
                    counterStyle: AppTextStyles.regularB8_12.copyWith(
                      color: AppColors.neutral500,
                    ),
                    filled: true,
                    fillColor: AppColors.cool100,
                    contentPadding: const EdgeInsets.all(14),
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: AppColors.cool200),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: AppColors.primary500),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// What the supervisor asked: the task's title, its priority, the
  /// description with who sent it, and the supervisor's photos.
  Widget _taskSection(BuildContext context) {
    final l10n = context.l10n;
    final supervisor = _task.assignedByName?.trim().isNotEmpty == true
        ? _task.assignedByName!.trim()
        : _task.assignedBy;
    return DetailSection(
      title: _task.title,
      trailing: _PriorityPill(priority: _task.priority),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_assignmentDescription case final description?)
            AppDetailNote(
              label: l10n.taskDescriptionPlain,
              text: description,
              author: supervisor,
            )
          else
            _Author(name: supervisor),
          if (_task.photoUrls.isNotEmpty) ...[
            const Divider(height: 28, color: AppColors.cool200),
            Text(
              l10n.taskAttachmentTitle,
              style: AppTextStyles.mediumSH9_12.copyWith(
                color: AppColors.neutral500,
              ),
            ),
            const SizedBox(height: 8),
            TaskPhotoGrid(
              key: Key(
                _isClosed
                    ? 'closed-supervisor-task-attachments'
                    : 'supervisor-task-attachments',
              ),
              images: _task.photoUrls,
            ),
          ],
        ],
      ),
    );
  }
}

/// Where the task stands: due (amber), completed with the agent's note
/// (green) or cancelled (red).
class _TaskStatusBanner extends StatelessWidget {
  const _TaskStatusBanner({required this.task});

  final TaskModel task;

  @override
  Widget build(BuildContext context) {
    if (isCancelledTaskStatus(task.status)) {
      return AppDetailStatusBanner(
        tone: AppDetailTone.rejected,
        title: context.l10n.supervisorTaskCancelled,
      );
    }
    if (isClosedTaskStatus(task.status)) {
      return AppDetailStatusBanner(
        tone: AppDetailTone.done,
        title: _completedLabel(context),
        detail: task.note,
      );
    }
    return AppDetailStatusBanner(
      tone: AppDetailTone.pending,
      icon: Icons.event_outlined,
      title: _dueLabel(context),
    );
  }

  String _dueLabel(BuildContext context) {
    final due = DateTime.tryParse(task.dueAt ?? '')?.toLocal();
    if (due == null) return task.status;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(due.year, due.month, due.day);
    final time = DateFormat('h:mm a').format(due);
    if (dueDay == today) return context.l10n.taskDueTodayAt(time);
    if (dueDay == today.add(const Duration(days: 1))) {
      return context.l10n.taskDueTomorrowAt(time);
    }
    return context.l10n.taskDueAt(
      DateFormat('dd MMM yyyy, h:mm a').format(due),
    );
  }

  String _completedLabel(BuildContext context) {
    final completed = DateTime.tryParse(task.completedAt ?? '')?.toLocal();
    if (completed == null) return context.l10n.taskCompletedLabel;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final completedDay = DateTime(
      completed.year,
      completed.month,
      completed.day,
    );
    if (completedDay == today) {
      return context.l10n.taskCompletedTodayAt(
        DateFormat('h:mm a').format(completed),
      );
    }
    return context.l10n.taskCompletedAt(
      DateFormat('dd MMM yyyy, h:mm a').format(completed),
    );
  }
}

class _TaskCompletedDialog extends StatelessWidget {
  const _TaskCompletedDialog();

  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.symmetric(horizontal: 32),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 42, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.taskCompletedTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.boldH6_20.copyWith(
              color: AppColors.neutral950,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.l10n.taskCompletedMessage,
            textAlign: TextAlign.center,
            style: AppTextStyles.regularB7_14.copyWith(
              color: AppColors.neutral600,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              key: const Key('task-back-to-list-button'),
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColors.cool200,
                foregroundColor: AppColors.neutral950,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                context.l10n.taskBackToList,
                style: AppTextStyles.semiboldH9_14,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _PriorityPill extends StatelessWidget {
  const _PriorityPill({required this.priority});

  final String priority;

  @override
  Widget build(BuildContext context) {
    final (label, color, background) = switch (priority.toUpperCase()) {
      'HIGH' => (
        context.l10n.taskPriorityHigh,
        AppColors.red600,
        AppColors.red50,
      ),
      'NORMAL' || 'MEDIUM' => (
        context.l10n.taskPriorityNormal,
        AppColors.yellow600,
        const Color(0xFFFFFBEB),
      ),
      _ => (
        context.l10n.taskPriorityLow,
        AppColors.secondary500,
        AppColors.secondary50,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag_outlined, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.semiboldH10_12.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _Author extends StatelessWidget {
  const _Author({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(
        Icons.person_outline_rounded,
        size: 14,
        color: AppColors.neutral500,
      ),
      const SizedBox(width: 4),
      Expanded(
        child: Text(
          name,
          style: AppTextStyles.mediumSH9_12.copyWith(
            color: AppColors.neutral600,
          ),
        ),
      ),
    ],
  );
}
