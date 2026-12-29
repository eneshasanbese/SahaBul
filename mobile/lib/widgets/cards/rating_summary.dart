import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import 'app_card.dart';
import 'stars.dart';

/// Büyük ortalama, yıldızlar ve yorum sayısı.
class RatingSummary extends StatelessWidget {
  const RatingSummary(this.average, this.count, {super.key, this.title});

  final num average;
  final int count;
  final String? title;

  /// Yıldız sayısı, ekranda yazan ortalamanın tam kısmıdır: "4,6" → 4.
  int get _filledStars => double.parse(average.toStringAsFixed(1)).floor();

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 12),
    Row(
      spacing: 14,
      children: [
        Text(
          Formats.rating(average),
          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) Text(title!, style: const TextStyle(fontWeight: FontWeight.w600)),
              Row(
                spacing: 6,
                children: [
                  Stars(_filledStars, 16),
                  Flexible(
                    child: Text(
                      '${Formats.count(count)} yorum',
                      style: TextStyle(fontSize: 13, color: context.colors.textMuted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
