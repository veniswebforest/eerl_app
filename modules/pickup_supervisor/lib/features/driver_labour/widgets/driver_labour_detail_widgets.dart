import 'package:eerl_app/shared/widgets/cached_app_image.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_assets.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_common_widgets.dart';

Widget _photo(String? source, Key key) {
  final empty = ColoredBox(key: key, color: DriverColors.cool200);
  if (source == null || source.trim().isEmpty) return empty;
  return CachedAppImage(key: key, source: source, placeholder: empty);
}

/// Profile photo and ID proof side by side, for the detail's photo card.
class DriverLabourProofPhotos extends StatelessWidget {
  const DriverLabourProofPhotos({
    super.key,
    this.live = false,
    this.photoUrl,
    this.idProofUrl,
  });

  /// Live: the person's photos ([photoUrl], [idProofUrl]); left out when
  /// none. The design shows its samples.
  final bool live;
  final String? photoUrl;
  final String? idProofUrl;

  @override
  Widget build(BuildContext context) {
    Widget thumb(Widget image) => Flexible(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 140),
        child: AspectRatio(
          aspectRatio: 109 / 70,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: image,
          ),
        ),
      ),
    );
    return Row(
      spacing: 12,
      children: [
        // Live: only the photos there are, never an empty grey box.
        if (!live || (photoUrl?.trim().isNotEmpty ?? false))
          thumb(
            live
                ? _photo(photoUrl, const Key('driver-labour-photo'))
                : const DriverLabourProfilePhoto(),
          ),
        if (!live || (idProofUrl?.trim().isNotEmpty ?? false))
          thumb(
            live
                ? _photo(idProofUrl, const Key('driver-labour-id-proof'))
                : Image.asset(
                    DriverLabourAssets.idCard,
                    package: DriverLabourAssets.package,
                    fit: BoxFit.cover,
                  ),
          ),
      ],
    );
  }
}
