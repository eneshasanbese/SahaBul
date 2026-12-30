import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../cards/card_subtitle.dart';
import '../cards/card_title.dart';
import '../cards/pitch_card.dart';
import '../cards/rating_line.dart';
import '../filled_icon.dart';
import '../text/note_text.dart';

/// Kalbine dokununca favorilerden çıkan saha kartı (FR-24).
class FavoritePitchCard extends StatelessWidget {
  const FavoritePitchCard(
    this.photoUrl,
    this.businessName,
    this.subtitle, {
    super.key,
    required RatingLine this.rating,
    required this.price,
    required this.onRemove,
    required VoidCallback this.onTap,
  });

  /// Oyunculara görünmeyen saha: soluktur, açılmaz.
  const FavoritePitchCard.hidden(
    this.photoUrl,
    this.businessName,
    this.subtitle, {
    super.key,
    required this.onRemove,
  }) : rating = null,
       price = null,
       onTap = null;

  static const _heartArea = 36.0;

  final String? photoUrl;
  final String businessName;
  final String subtitle;
  final RatingLine? rating;
  final Widget? price;
  final VoidCallback onRemove;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => PitchCard(
    photoUrl,
    [
      CardTitle(businessName),
      CardSubtitle(subtitle),
      rating ?? const NoteText('Şu an yayında değil'),
    ],
    bottom: price,
    faded: onTap == null,
    onTap: onTap,
    corner: Semantics(
      // Yoksa dokunulmayan kartta kalbin adı kartın yazılarına karışır.
      container: true,
      button: true,
      label: 'Favorilerden çıkar',
      child: InkResponse(
        onTap: onRemove,
        radius: _heartArea / 2,
        child: SizedBox.square(
          dimension: _heartArea,
          child: Center(child: FilledIcon(FilledIconType.heart, color: context.colors.link)),
        ),
      ),
    ),
  );
}
