import 'dart:io';

import 'package:flutter/material.dart';

import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/shared/widgets/app_photo_capture.dart';

class ReceiptUploadSection extends StatelessWidget {
  const ReceiptUploadSection({
    super.key,
    required this.captureLabel,
    required this.helperText,
    required this.receiptPaths,
    required this.onCapture,
    required this.onRemove,
  });

  final String captureLabel;
  final String helperText;
  final List<String> receiptPaths;
  final VoidCallback onCapture;
  final ValueChanged<int> onRemove;

  bool get hasReceipts => receiptPaths.isNotEmpty;

  @override
  Widget build(BuildContext context) => AppPhotoCapture(
    label: captureLabel,
    hint: helperText,
    captureKey: const Key('capture-receipt-button'),
    // Up to two receipts.
    onCapture: receiptPaths.length < 2 ? onCapture : null,
    photos: [
      for (final (index, path) in receiptPaths.indexed)
        AppCapturedPhoto(
          key: ValueKey('preview-expense-receipt-$index'),
          image: FileImage(File(path)),
          onTap: () => AppImagePreviewDialog.showSource(context, path),
          onRemove: () => onRemove(index),
          removeKey: ValueKey('remove-expense-receipt-$index'),
        ),
    ],
  );
}
