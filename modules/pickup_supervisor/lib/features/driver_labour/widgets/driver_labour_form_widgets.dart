import 'dart:io';
import 'dart:ui' as ui;

import 'package:eerl_app/features/bootstrap/service/item_image_cache_service.dart';
import 'package:eerl_app/shared/widgets/cached_app_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pickup_supervisor/core/forms/module_input_rules.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/widgets/module_text_fields.dart';
import 'package:pickup_supervisor/features/driver/widgets/driver_pickup_form_widgets.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_assets.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_common_widgets.dart';

BoxDecoration _fieldDecoration({bool error = false}) => BoxDecoration(
  color: DriverColors.neutral50,
  border: Border.all(color: error ? DriverColors.red600 : DriverColors.cool400),
  borderRadius: BorderRadius.circular(10),
);

/// Label (optionally with a red asterisk) above a 55px text field.
class DriverLabourTextField extends StatelessWidget {
  const DriverLabourTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.required = false,
    this.keyboardType,
    this.inputFormatters,
    this.kind = ModuleInputKind.text,
    this.textInputAction = TextInputAction.next,
    this.errorText,
    this.fieldKey,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool required;

  /// Override [kind]'s keyboard / formatters when set.
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ModuleInputKind kind;
  final TextInputAction textInputAction;
  final String? errorText;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label: label, required: required),
        const SizedBox(height: 8),
        ModuleFieldError(
          errorText: errorText,
          child: _InputBox(
            fieldKey: fieldKey,
            controller: controller,
            hint: hint,
            kind: kind,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            textInputAction: textInputAction,
            error: errorText != null,
          ),
        ),
      ],
    );
  }
}

/// Country code box + mobile number field.
class DriverLabourMobileField extends StatelessWidget {
  const DriverLabourMobileField({
    super.key,
    required this.label,
    required this.countryCode,
    required this.hint,
    required this.controller,
    this.required = false,
    this.textInputAction = TextInputAction.next,
    this.errorText,
    this.fieldKey,
  });

  final String label;
  final String countryCode;
  final String hint;
  final TextEditingController controller;
  final bool required;
  final TextInputAction textInputAction;
  final String? errorText;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label: label, required: required),
        const SizedBox(height: 8),
        ModuleFieldError(
          errorText: errorText,
          child: Row(
            children: [
              Container(
                width: 55,
                height: 55,
                alignment: Alignment.center,
                decoration: _fieldDecoration(),
                child: Text(
                  countryCode,
                  style: DriverTextStyles.medium14.copyWith(
                    color: DriverColors.neutral900,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _InputBox(
                  fieldKey: fieldKey,
                  controller: controller,
                  hint: hint,
                  kind: ModuleInputKind.phone,
                  textInputAction: textInputAction,
                  error: errorText != null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.required});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) => required
      ? DriverRequiredLabel(label: label)
      : Text(
          label,
          style: DriverTextStyles.medium14.copyWith(
            color: DriverColors.neutral950,
          ),
        );
}

class _InputBox extends StatelessWidget {
  const _InputBox({
    required this.controller,
    required this.hint,
    required this.kind,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.error = false,
    this.fieldKey,
  });

  final TextEditingController controller;
  final String hint;
  final ModuleInputKind kind;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final bool error;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 55,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: _fieldDecoration(error: error),
      child: TextField(
        key: fieldKey,
        controller: controller,
        keyboardType: keyboardType ?? ModuleInputRules.keyboard(kind),
        textCapitalization: ModuleInputRules.capitalization(kind),
        textInputAction: textInputAction,
        inputFormatters: inputFormatters ?? ModuleInputRules.formatters(kind),
        style: DriverTextStyles.regular14.copyWith(
          color: DriverColors.neutral950,
        ),
        decoration: driverLabourBareInputDecoration(
          hint: hint,
          hintColor: DriverColors.cool500,
        ),
      ),
    );
  }
}

/// The image of a person's photo in the form's photo field: [source] (live,
/// a URL on file or a local path just taken), else the design sample [asset].
ImageProvider driverLabourPhotoImage(String asset, String? source) {
  final path = source?.trim() ?? '';
  if (path.isEmpty) {
    return AssetImage(asset, package: DriverLabourAssets.package);
  }
  final uri = Uri.tryParse(path);
  final remote = uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  return remote ? _CachedUrlImage(path) : FileImage(File(path));
}

/// A photo URL drawn from the app's persistent image cache (downloaded once,
/// then shown offline), as [CachedAppImage] does for a full widget.
class _CachedUrlImage extends ImageProvider<_CachedUrlImage> {
  const _CachedUrlImage(this.url);

  final String url;

  @override
  Future<_CachedUrlImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_CachedUrlImage>(this);

  @override
  ImageStreamCompleter loadImage(
    _CachedUrlImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(codec: _load(decode), scale: 1);

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    final cache = ItemImageCacheService.instance;
    final file =
        await cache.localFileForUrl(url) ?? await cache.cacheFileForUrl(url);
    if (file == null) throw StateError('Photo not available: $url');
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      await file.readAsBytes(),
    );
    return decode(buffer);
  }

  @override
  bool operator ==(Object other) =>
      other is _CachedUrlImage && other.url == url;

  @override
  int get hashCode => url.hashCode;
}
