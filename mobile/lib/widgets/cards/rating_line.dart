import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../filled_icon.dart';

/// Sahanın ortalama puanı ve yorum sayısı; [average] `null` ise henüz puan yoktur.
class RatingLine extends StatelessWidget {
  const RatingLine(this.average, this.count, {super.key});

  final num? average;
  final int count;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(fontSize: 13, color: context.colors.textMuted);
    if (average == null) return Text('Henüz puan yok', style: muted);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        FilledIcon(FilledIconType.star, size: 14, color: context.colors.ratingStar),
        Text(
          Formats.rating(average!),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        Flexible(
          child: Text(
            '(${Formats.count(count)} yorum)',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        ),
      ],
    );
  }
}
