import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../filled_icon.dart';

/// İlk [filled] tanesi puan renginde 5 yıldız.
class Stars extends StatelessWidget {
  const Stars(this.filled, this.size, {super.key});

  static const _total = 5;

  final int filled;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$_total üzerinden $filled yıldız',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 1,
      children: [
        for (var star = 1; star <= _total; star++)
          FilledIcon(
            FilledIconType.star,
            size: size,
            color: star <= filled ? context.colors.ratingStar : context.colors.fieldBorder,
          ),
      ],
    ),
  );
}
