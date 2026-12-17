import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/features/supervisor_requests/widgets/supervisor_request_detail_widgets.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:flutter/material.dart';

class SupervisorCompletedRequestScreen extends StatelessWidget {
  const SupervisorCompletedRequestScreen({super.key, required this.request});

  final RequestModel request;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final number = request.number?.trim();
    void preview(String path) =>
        AppImagePreviewDialog.showSource(context, path);
    return Scaffold(
      key: const Key('supervisor-completed-request-screen'),
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: AppDetailBody(
          header: AppDetailHeader(
            title: l.requestDetailsTitle,
            subtitle: number?.isNotEmpty == true ? number : null,
            backKey: const Key('supervisor-task-back'),
          ),
          children: [
            // The answer sits in the status banner, under who closed it when.
            SupervisorRequestStatusCard(
              completed: true,
              time: request.answeredAt,
              detailLabel: l.supervisorAgentRequestResolveDetails,
              detail: request.answer?.trim().isNotEmpty == true
                  ? request.answer!.trim()
                  : '—',
            ),
            FutureBuilder<List<String>>(
              future: EerlLocalRepository.instance.getRequestAnswerPhotoSources(
                request.id,
              ),
              initialData: request.answerPhotoUrls,
              builder: (context, snapshot) {
                final images = snapshot.data ?? const <String>[];
                if (images.isEmpty) return const SizedBox.shrink();
                return DetailSection(
                  title: l.requestCompletionProof,
                  child: DetailPhotoStrip(
                    paths: images,
                    size: 96,
                    onPhotoTap: preview,
                  ),
                );
              },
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
                    future: EerlLocalRepository.instance.getRequestPhotoSources(
                      request.id,
                    ),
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
          ],
        ),
      ),
    );
  }
}
