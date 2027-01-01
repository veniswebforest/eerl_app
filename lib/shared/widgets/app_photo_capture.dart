import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';

import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';

/// One photo already taken, shown as a small square in [AppPhotoCapture].
class AppCapturedPhoto {
  const AppCapturedPhoto({
    required this.image,
    this.onTap,
    this.onRemove,
    this.key,
    this.removeKey,
  });

  final ImageProvider image;

  /// Opens the photo larger; null when it cannot be opened.
  final VoidCallback? onTap;

  /// Removes the photo; null hides the remove button.
  final VoidCallback? onRemove;

  final Key? key;
  final Key? removeKey;
}

/// The compact photo field used on every form of every role.
///
/// With no photo it is one row, 56 px tall: a camera icon, [label] and the
/// [hint] beside it, inside a dashed green box. Once photos are taken they
/// show as 64 px squares, each with a small remove button, followed by a
/// square of the same size to add another while [onCapture] is set. A form
/// that takes a single photo passes a null [onCapture] once it has one.
///
/// It only draws: taking, keeping and removing photos stay with the form.
class AppPhotoCapture extends StatelessWidget {
  const AppPhotoCapture({
    super.key,
    required this.label,
    this.hint,
    this.onCapture,
    this.photos = const [],
    this.captureKey,
    this.hasError = false,
    this.enabled = true,
    this.isRequired = false,
  });

  /// What the empty row says, e.g. "Capture Photo".
  final String label;

  /// One short line under [label] in the empty row, e.g. the file types.
  final String? hint;

  /// Opens the camera; null when no more photos can be added.
  final VoidCallback? onCapture;

  final List<AppCapturedPhoto> photos;

  /// Key of the tappable capture row or add square, for tests.
  final Key? captureKey;

  /// Draws the empty row in red, for a required photo that is missing.
  final bool hasError;

  /// A greyed, untappable field (e.g. before an earlier step is done).
  final bool enabled;

  /// Adds a red "*" after [label] for a photo the form needs.
  final bool isRequired;

  static const double tileSize = 64;
  static const double rowHeight = 56;

  /// Room above and to the right of a photo for its remove button, which
  /// takes a 44 px tap around the corner and leaves the middle of the photo
  /// to open it. It is also the gap between photos. The add square gets the
  /// same room, so every square lines up on one row.
  static const double badgeRoom = 16;

  @override
  Widget build(BuildContext context) {
    final canAdd = enabled && onCapture != null;
    if (photos.isEmpty) return _EmptyRow(field: this, canAdd: canAdd);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        for (final photo in photos) _PhotoTile(photo: photo),
        if (canAdd) _AddTile(field: this),
      ],
    );
  }
}

Color _lineColor(AppPhotoCapture field, bool canAdd) {
  if (field.hasError) return AppColors.red500;
  return canAdd ? AppColors.primary500 : AppColors.cool400;
}

class _Dashed extends StatelessWidget {
  const _Dashed({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => DottedBorder(
    options: RoundedRectDottedBorderOptions(
      radius: const Radius.circular(12),
      color: color,
      dashPattern: const [4, 3],
      strokeWidth: 1,
      padding: EdgeInsets.zero,
    ),
    child: child,
  );
}

class _EmptyRow extends StatelessWidget {
  const _EmptyRow({required this.field, required this.canAdd});

  final AppPhotoCapture field;
  final bool canAdd;

  @override
  Widget build(BuildContext context) {
    final error = field.hasError;
    final tint = error
        ? AppColors.red50
        : canAdd
        ? AppColors.primary50
        : AppColors.cool100;
    final accent = error
        ? AppColors.red500
        : canAdd
        ? AppColors.primary500
        : AppColors.neutral400;
    final hint = field.hint;
    return Semantics(
      button: true,
      enabled: canAdd,
      label: field.label,
      child: _Dashed(
        color: _lineColor(field, canAdd),
        child: Material(
          color: tint,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            key: field.captureKey,
            onTap: canAdd ? field.onCapture : null,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppPhotoCapture.rowHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accent.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Icon(
                        Icons.add_a_photo_outlined,
                        size: 18,
                        color: accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              text: field.label,
                              children: [
                                if (field.isRequired)
                                  const TextSpan(
                                    text: ' *',
                                    style: TextStyle(color: AppColors.red600),
                                  ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.semiboldH9_14.copyWith(
                              color: canAdd || error
                                  ? AppColors.neutral950
                                  : AppColors.neutral400,
                            ),
                          ),
                          if (hint != null && hint.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              hint,
                              // The hint says what to photograph: shown whole.
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.regularB8_12.copyWith(
                                color: error
                                    ? AppColors.red500
                                    : AppColors.neutral600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.field});

  final AppPhotoCapture field;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    // The same box as a photo, the square at the same place inside it.
    dimension: AppPhotoCapture.tileSize + AppPhotoCapture.badgeRoom,
    child: Align(
      alignment: Alignment.bottomLeft,
      child: Semantics(
        button: true,
        label: field.label,
        child: _Dashed(
          color: _lineColor(field, true),
          child: Material(
            color: AppColors.primary50,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: field.captureKey,
              onTap: field.onCapture,
              borderRadius: BorderRadius.circular(12),
              child: const SizedBox.square(
                dimension: AppPhotoCapture.tileSize,
                child: Icon(
                  Icons.add_a_photo_outlined,
                  size: 22,
                  color: AppColors.primary500,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.photo});

  final AppCapturedPhoto photo;

  @override
  Widget build(BuildContext context) {
    final remove = photo.onRemove;
    return SizedBox.square(
      // Room for the remove button to sit on the corner.
      dimension: AppPhotoCapture.tileSize + AppPhotoCapture.badgeRoom,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            child: ClipRRect(
              // The photo itself, without the room of its remove button.
              key: photo.key,
              borderRadius: BorderRadius.circular(10),
              child: Material(
                color: AppColors.cool100,
                child: InkWell(
                  onTap: photo.onTap,
                  child: Ink.image(
                    image: photo.image,
                    width: AppPhotoCapture.tileSize,
                    height: AppPhotoCapture.tileSize,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          if (remove != null)
            Positioned(
              top: 0,
              right: 0,
              child: Semantics(
                button: true,
                label: MaterialLocalizations.of(context).deleteButtonTooltip,
                child: GestureDetector(
                  key: photo.removeKey,
                  behavior: HitTestBehavior.opaque,
                  onTap: remove,
                  // 22 px to see, on the photo's corner; 44 px to tap.
                  child: SizedBox.square(
                    dimension: 44,
                    child: Center(
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: AppColors.neutral950.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
