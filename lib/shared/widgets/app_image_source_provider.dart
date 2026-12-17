import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:eerl_app/features/bootstrap/service/item_image_cache_service.dart';

/// The image of a photo source as an [ImageProvider], read the same way as
/// [CachedAppImage]: a bundled asset, a file on the phone, or a URL served
/// from the offline image cache. Used where a widget needs a provider rather
/// than a widget, such as the squares of `AppPhotoCapture`.
ImageProvider appImageSourceProvider(String source) {
  final path = source.trim();
  if (path.startsWith('assets/') || path.startsWith('packages/')) {
    return AssetImage(path);
  }
  final uri = Uri.tryParse(path);
  final remote = uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  if (!remote) return FileImage(File(path));
  return _CachedUrlImage(path);
}

/// A URL read through [ItemImageCacheService]: the cached copy when there is
/// one, otherwise downloaded into the cache first. When neither works (no
/// network, nothing cached) it draws a clear square instead of failing.
@immutable
class _CachedUrlImage extends ImageProvider<_CachedUrlImage> {
  const _CachedUrlImage(this.url);

  final String url;

  static final Uint8List _clearPixel = Uint8List.fromList(const [
    0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d, //
    0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, //
    0x08, 0x04, 0x00, 0x00, 0x00, 0xb5, 0x1c, 0x0c, 0x02, 0x00, 0x00, 0x00, //
    0x0b, 0x49, 0x44, 0x41, 0x54, 0x78, 0xda, 0x63, 0x64, 0x60, 0x00, 0x00, //
    0x00, 0x06, 0x00, 0x02, 0x30, 0x81, 0xd0, 0x2f, 0x00, 0x00, 0x00, 0x00, //
    0x49, 0x45, 0x4e, 0x44, 0xae, 0x42, 0x60, 0x82,
  ]);

  @override
  Future<_CachedUrlImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_CachedUrlImage>(this);

  @override
  ImageStreamCompleter loadImage(
    _CachedUrlImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(
    codec: _load(decode),
    scale: 1,
    debugLabel: url,
  );

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    Uint8List? bytes;
    try {
      final cache = ItemImageCacheService.instance;
      final file =
          await cache.localFileForUrl(url) ?? await cache.cacheFileForUrl(url);
      if (file != null) bytes = await file.readAsBytes();
    } catch (_) {
      bytes = null;
    }
    if (bytes != null && bytes.isNotEmpty) {
      try {
        return await decode(await ui.ImmutableBuffer.fromUint8List(bytes));
      } catch (_) {
        // A broken file shows as the clear square below.
      }
    }
    return decode(await ui.ImmutableBuffer.fromUint8List(_clearPixel));
  }

  @override
  bool operator ==(Object other) =>
      other is _CachedUrlImage && other.url == url;

  @override
  int get hashCode => url.hashCode;
}
