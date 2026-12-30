import 'dart:async';

import 'dart:io';
import 'dart:ui';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/utils/image_compressor.dart';
import 'package:eerl_app/core/utils/ist_date_time.dart';
import 'package:eerl_app/features/bootstrap/service/bootstrap_sync_service.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/supervisor_requests/widgets/supervisor_request_assets.dart';
import 'package:eerl_app/features/supervisor_requests/widgets/supervisor_request_detail_widgets.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/shared/widgets/app_photo_capture.dart';
import 'package:eerl_app/shared/widgets/app_snackbar.dart';
import 'package:eerl_app/shared/widgets/in_app_camera_screen.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';

class SupervisorResolveRequestScreen extends StatefulWidget {
  const SupervisorResolveRequestScreen({
    super.key,
    required this.request,
    this.initialFilled = false,
  });

  final RequestModel request;
  final bool initialFilled;

  @override
  State<SupervisorResolveRequestScreen> createState() =>
      _SupervisorResolveRequestScreenState();
}

class _SupervisorResolveRequestScreenState
    extends State<SupervisorResolveRequestScreen> {
  late final TextEditingController _descriptionController;
  late final FocusNode _descriptionFocusNode;
  final ImagePicker _imagePicker = ImagePicker();
  final List<XFile> _capturedPhotos = [];
  final List<String> _capturedPhotoIds = [];
  bool _descriptionHasFocus = false;
  bool _isSubmitting = false;

  bool get _canResolve => _descriptionController.text.trim().length >= 3;

  String get _cameraRecoveryId =>
      'supervisor.request.resolve.${widget.request.id}';

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController();
    _descriptionFocusNode = FocusNode();
    _descriptionFocusNode.addListener(() {
      if (mounted) {
        setState(() {
          _descriptionHasFocus = _descriptionFocusNode.hasFocus;
        });
      }
    });
    _restoreCameraResult();
  }

  Future<void> _restoreCameraResult() async {
    final photo = await ImageCompressor.claimRecoveredImage(_cameraRecoveryId);
    if (photo == null || !mounted) return;
    await _addCapturedPhoto(photo);
  }

  Future<void> _addCapturedPhoto(XFile photo) async {
    final photoId = await EerlLocalRepository.instance.stageRequestAnswerPhoto(
      requestId: widget.request.id,
      path: photo.path,
    );
    if (!mounted) return;
    setState(() {
      _capturedPhotos.add(photo);
      _capturedPhotoIds.add(photoId);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.initialFilled && _descriptionController.text.isEmpty) {
      _descriptionController.text = context.l10n.requestFilledDescription;
    }
  }

  @override
  void dispose() {
    _descriptionFocusNode.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    try {
      final photo = await InAppCameraScreen.capture(
        context,
        picker: _imagePicker,
        recoveryId: _cameraRecoveryId,
        title: context.l10n.uiCaptureAnswerProof,
      );
      if (photo != null && mounted) {
        await _addCapturedPhoto(photo);
      }
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(
        context,
        title: context.l10n.toastPhotoNotTaken,
        message: context.l10n.supervisorRequestSaveError,
      );
    }
  }

  Future<void> _removePhoto(int index) async {
    if (index >= _capturedPhotoIds.length) return;
    await EerlLocalRepository.instance.removeRequestAnswerPhoto(
      requestId: widget.request.id,
      photoId: _capturedPhotoIds[index],
    );
    if (!mounted) return;
    setState(() {
      _capturedPhotos.removeAt(index);
      _capturedPhotoIds.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final request = widget.request;
    final number = request.number?.trim();
    final followUp = request.followUpAt == null
        ? null
        : [
            l.requestFollowupBy(
              IstDateTime.formatUtc(
                request.followUpAt ?? '',
                'dd MMM yyyy, h:mm a',
              ),
            ),
            if (request.overdue) l.requestOverdue,
          ].join('  ·  ');
    final label = AppTextStyles.mediumSH8_14.copyWith(
      color: AppColors.neutral950,
    );
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        key: const Key('supervisor-resolve-request-screen'),
        backgroundColor: AppColors.backgroundColor,
        body: SafeArea(
          bottom: false,
          child: AppDetailBody(
            scrollKey: const Key('supervisor-resolve-request-scroll'),
            header: AppDetailHeader(
              title: l.supervisorAgentRequestResolveTitle,
              subtitle: number?.isNotEmpty == true ? number : null,
              backKey: const Key('supervisor-task-back'),
            ),
            actions: AppDetailActionBar(
              children: [
                ElevatedButton(
                  key: const Key('supervisor-resolve-request-button'),
                  onPressed: _canResolve && !_isSubmitting
                      ? _resolveRequest
                      : null,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    disabledBackgroundColor: AppColors.neutral400,
                    disabledForegroundColor: Colors.white,
                    backgroundColor: AppColors.primary500,
                    foregroundColor: Colors.white,
                    textStyle: AppTextStyles.boldH7_16,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(l.supervisorAgentRequestResolveButton),
                ),
              ],
            ),
            children: [
              // Awaiting response, with the follow-up time (and whether it
              // is overdue) right under it.
              SupervisorRequestStatusCard(
                completed: false,
                time: request.answeredAt,
                subtitle: followUp,
              ),
              DetailSection(
                title: l.supervisorAgentRequestCollectionAgentDetails,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppDetailNote(
                      label: l.requestDescriptionPlain,
                      text: request.body,
                      author: request.createdByName ?? request.createdBy,
                    ),
                    FutureBuilder<List<String>>(
                      future: EerlLocalRepository.instance
                          .getRequestPhotoSources(request.id),
                      initialData: request.photoUrls,
                      builder: (context, snapshot) {
                        final images = snapshot.data ?? const <String>[];
                        if (images.isEmpty) return const SizedBox.shrink();
                        return SupervisorRequestAttachments(
                          label: l.supervisorAgentRequestAttachment,
                          images: images,
                        );
                      },
                    ),
                  ],
                ),
              ),
              DetailSection(
                title: l.supervisorAgentRequestResolveDetails,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.supervisorAgentRequestProof, style: label),
                    const SizedBox(height: 8),
                    AppPhotoCapture(
                      label: l.requestCapturePhoto,
                      hint: l.requestPhotoSupport,
                      captureKey: const Key('supervisor-request-capture-photo'),
                      onCapture: _capturePhoto,
                      photos: [
                        for (final (index, photo) in _capturedPhotos.indexed)
                          AppCapturedPhoto(
                            key: ValueKey(
                              'preview-supervisor-request-photo-$index',
                            ),
                            image: FileImage(File(photo.path)),
                            onTap: () => AppImagePreviewDialog.showSource(
                              context,
                              photo.path,
                            ),
                            onRemove: () => _removePhoto(index),
                            removeKey: ValueKey(
                              'remove-supervisor-request-photo-$index',
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: l.requestDescriptionPlain),
                          const TextSpan(
                            text: ' *',
                            style: TextStyle(color: AppColors.red600),
                          ),
                        ],
                      ),
                      style: label,
                    ),
                    const SizedBox(height: 8),
                    AnimatedContainer(
                      padding: const EdgeInsetsDirectional.only(bottom: 6),
                      duration: const Duration(milliseconds: 160),
                      height: 133,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _descriptionHasFocus
                              ? AppColors.primary500
                              : AppColors.cool400,
                          width: _descriptionHasFocus ? 1.5 : 1,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: TextField(
                        key: const Key('supervisor-request-description'),
                        controller: _descriptionController,
                        focusNode: _descriptionFocusNode,
                        expands: true,
                        maxLines: null,
                        maxLength: 150,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        textCapitalization: TextCapitalization.sentences,
                        textAlignVertical: TextAlignVertical.top,
                        onChanged: (_) => setState(() {}),
                        style: AppTextStyles.regularB7_14.copyWith(
                          color: AppColors.neutral950,
                        ),
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          hintText: l.requestDescriptionHint,
                          hintStyle: AppTextStyles.regularB7_14.copyWith(
                            color: AppColors.cool500,
                          ),
                          counterText: l.requestDescriptionCounter,
                          counterStyle: AppTextStyles.regularB8_12.copyWith(
                            color: AppColors.neutral400,
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(
                            14,
                            12,
                            14,
                            8,
                          ),
                        ),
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

  Future<void> _resolveRequest() async {
    setState(() => _isSubmitting = true);
    try {
      await EerlLocalRepository.instance.answerRequest(
        requestId: widget.request.id,
        notes: _descriptionController.text,
      );
      unawaited(BootstrapSyncService.instance.triggerAfterLocalMutation());
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      await _showSuccessDialog();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      AppSnackbar.error(
        context,
        title: context.l10n.toastAnswerNotSaved,
        message: error.toString(),
      );
    }
  }

  Future<void> _showSuccessDialog() => showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: context.l10n.supervisorAgentRequestSuccessTitle,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    pageBuilder: (dialogContext, _, _) => BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Dialog(
        key: const Key('supervisor-request-success-dialog'),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 335),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  SupervisorRequestAssets.success,
                  width: 122,
                  height: 122,
                  fit: BoxFit.cover,
                ),
                const SizedBox(height: 24),
                Text(
                  context.l10n.supervisorAgentRequestSuccessTitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.boldH5_24.copyWith(
                    color: AppColors.neutral950,
                  ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 231),
                  child: Text(
                    context.l10n.supervisorAgentRequestSuccessMessage,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.mediumSH8_14.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    key: const Key('supervisor-request-back-to-list'),
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      Navigator.of(context).pop(true);
                    },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: AppColors.cool200,
                      foregroundColor: AppColors.neutral950,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      context.l10n.requestBackToList,
                      style: AppTextStyles.semiboldH8_16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
