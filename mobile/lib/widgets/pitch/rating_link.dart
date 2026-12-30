import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../filled_icon.dart';
import '../text/note_text.dart';

/// Sahanın ortalama puanı ve yorumlarına giden bağlantı; [average] `null` ise
/// henüz puan yoktur (FR-46).
class RatingLink extends StatelessWidget {
  const RatingLink(this.average, this.count, this.onTap, {super.key});

  final num? average;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (average == null) return const NoteText('Henüz puan yok');
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            FilledIcon(FilledIconType.star, size: 16, color: colors.ratingStar),
            Text(Formats.rating(average!), style: const TextStyle(fontWeight: FontWeight.w700)),
            Text('·', style: TextStyle(color: colors.textMuted)),
            Flexible(
              child: Text(
                '${Formats.count(count)} yorum',
                style: TextStyle(fontWeight: FontWeight.w600, color: colors.link),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
