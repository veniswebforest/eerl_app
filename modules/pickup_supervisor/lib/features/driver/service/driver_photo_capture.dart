import 'dart:io';

import 'package:eerl_app/core/utils/image_compressor.dart';
import 'package:eerl_app/shared/widgets/in_app_camera_screen.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

typedef DriverCapturePhoto =
    Future<XFile?> Function(
      BuildContext context, {
      required String recoveryId,
      required String title,
    });

typedef DriverRecoverPhoto = Future<XFile?> Function(String recoveryId);

/// Shrinks a photo to the main app's limit before it is stored or uploaded.
typedef DriverCompressPhoto = Future<XFile?> Function(XFile photo);

/// Camera integration, the main app's: its in-app camera (preview, retake,
/// then [ImageCompressor.compressFile]: upright JPEG, at most 1080 × 1920,
/// under 5 MB) and its recovery of a photo taken while Android killed the
/// app ([ImageCompressor.claimRecoveredImage]).
///
/// Every photo the Driver and Pickup Supervisor screens take comes through
/// [capture] / [recover], which also make sure it is compressed: a file of
/// [ImageCompressor.maxFileSizeBytes] or more (the camera's own compression
/// failed, or a host adapter that does not compress) goes through
/// [ImageCompressor.compressFile]. One already small enough is kept as it
/// is, as [ImageCompressor.pickAndCompress] does, so it is not encoded twice.
class DriverPhotoCaptureAdapter {
  const DriverPhotoCaptureAdapter({
    required DriverCapturePhoto capture,
    DriverRecoverPhoto? recover,
    DriverCompressPhoto? compress,
  }) : _capture = capture, // ignore: prefer_initializing_formals
       _recover = recover, // ignore: prefer_initializing_formals
       _compress = compress; // ignore: prefer_initializing_formals

  /// The main app's camera, compression and recovery.
  static final DriverPhotoCaptureAdapter mainApp = DriverPhotoCaptureAdapter(
    capture: (context, {required recoveryId, required title}) =>
        InAppCameraScreen.capture(
          context,
          recoveryId: recoveryId,
          title: title,
        ),
    recover: ImageCompressor.claimRecoveredImage,
  );

  final DriverCapturePhoto _capture;
  final DriverRecoverPhoto? _recover;
  final DriverCompressPhoto? _compress;

  /// Takes a photo; null when the driver backs out.
  Future<XFile?> capture(
    BuildContext context, {
    required String recoveryId,
    required String title,
  }) async {
    final photo = await _capture(context, recoveryId: recoveryId, title: title);
    return photo == null ? null : ensureCompressed(photo);
  }

  /// The photo taken for [recoveryId] before Android killed the app, if
  /// any. Null when this host keeps no recovery.
  DriverRecoverPhoto? get recover {
    final recover = _recover;
    if (recover == null) return null;
    return (recoveryId) async {
      // Best effort: a failed recovery opens the screen without the photo.
      final XFile? photo;
      try {
        photo = await recover(recoveryId);
      } catch (_) {
        return null;
      }
      return photo == null ? null : ensureCompressed(photo);
    };
  }

  /// [photo] within the main app's limit: kept when already under it,
  /// otherwise compressed (the original when that fails, so the driver
  /// never loses the photo).
  Future<XFile> ensureCompressed(XFile photo) async {
    // A plain file stat (no read), so it costs nothing on the UI thread.
    final file = File(photo.path);
    if (!file.existsSync()) return photo;
    final size = file.lengthSync();
    if (size > 0 && size < ImageCompressor.maxFileSizeBytes) return photo;
    final compressed =
        await (_compress ?? (file) => ImageCompressor.compressFile(file))(
          photo,
        );
    return compressed ?? photo;
  }
}

class DriverPhotoCaptureScope extends InheritedWidget {
  const DriverPhotoCaptureScope({
    super.key,
    required this.adapter,
    required super.child,
  });

  final DriverPhotoCaptureAdapter adapter;

  /// The host's adapter; without one (the module on its own), the main
  /// app's camera and compression all the same.
  static DriverPhotoCaptureAdapter of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<DriverPhotoCaptureScope>()
            ?.adapter ??
        DriverPhotoCaptureAdapter.mainApp;
  }

  @override
  bool updateShouldNotify(DriverPhotoCaptureScope oldWidget) {
    return oldWidget.adapter != adapter;
  }
}
