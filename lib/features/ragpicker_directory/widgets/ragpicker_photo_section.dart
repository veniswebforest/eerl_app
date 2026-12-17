import 'package:flutter/material.dart';

import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/shared/widgets/app_image_source_provider.dart';
import 'package:eerl_app/shared/widgets/app_photo_capture.dart';
import 'package:eerl_app/shared/widgets/app_required_text.dart';

class RagpickerPhotoSection extends StatelessWidget {
  const RagpickerPhotoSection({
    super.key,
    required this.label,
    required this.captureLabel,
    required this.helperText,
    this.photoSource,
    this.photoSources = const <String>[],
    required this.onCapture,
    required this.onRemove,
  });

  final String label;
  final String captureLabel;
  final String helperText;
  final String? photoSource;
  final List<String> photoSources;
  final VoidCallback onCapture;
  final ValueChanged<int> onRemove;

  List<String> get effectivePhotoSources {
    if (photoSources.isNotEmpty) return photoSources;
    if (photoSource?.trim().isNotEmpty == true) return [photoSource!];
    return const <String>[];
  }

  bool get canCapture => effectivePhotoSources.length < 2;

  @override
  Widget build(BuildContext context) {
    final sources = effectivePhotoSources;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppRequiredText(label, style: AppTextStyles.mediumSH8_14),
        const SizedBox(height: 8),
        AppPhotoCapture(
          label: captureLabel,
          hint: helperText,
          captureKey: const Key('ragpicker-photo-capture'),
          // Up to two photos (front and back).
          onCapture: canCapture ? onCapture : null,
          photos: [
            for (final (index, path) in sources.indexed)
              AppCapturedPhoto(
                key: ValueKey('ragpicker-photo-$index'),
                image: appImageSourceProvider(path),
                onTap: () => AppImagePreviewDialog.showSource(context, path),
                onRemove: () => onRemove(index),
                removeKey: ValueKey('ragpicker-photo-remove-$index'),
              ),
          ],
        ),
      ],
    );
  }
}
