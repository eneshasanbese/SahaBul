import 'package:flutter/widgets.dart';

import 'app_card.dart';
import 'app_photo.dart';

/// Solunda fotoğraf olan saha kartı.
///
/// [corner] sağ üst köşede durur ve ilk satır onun altına girmez. [faded] kartta
/// [corner] dışındaki her şey soluktur.
class PitchCard extends StatelessWidget {
  const PitchCard(
    this.photoUrl,
    this.lines, {
    super.key,
    this.bottom,
    this.corner,
    this.faded = false,
    this.onTap,
  });

  static const _photoSize = 84.0;
  static const _spaceForCorner = 30.0;

  final String? photoUrl;
  final List<Widget> lines;

  /// Kartın altına yaslı fiyat veya etiket.
  final Widget? bottom;
  final Widget? corner;
  final bool faded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      AppCard(
        padding: const EdgeInsets.all(10),
        onTap: onTap,
        Opacity(
          opacity: faded ? 0.5 : 1,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox.square(dimension: _photoSize, child: AppPhoto(photoUrl)),
              ),
              Expanded(child: _content()),
            ],
          ),
        ),
      ),
      // Karttaki 1 kenarın içinden 6 uzaklıkta.
      if (corner != null) Positioned(top: 7, right: 7, child: corner!),
    ],
  );

  Widget _content() => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: _photoSize),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, line) in lines.indexed)
              Padding(
                padding: EdgeInsets.only(right: corner != null && index == 0 ? _spaceForCorner : 0),
                child: line,
              ),
          ],
        ),
        if (bottom != null)
          DefaultTextStyle.merge(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
            child: bottom!,
          ),
      ],
    ),
  );
}
