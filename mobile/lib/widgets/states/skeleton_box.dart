import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// İçerik gelene kadar onun yerinde duran soluk kutu.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox(this.width, this.height, this.radius, {super.key});

  /// `double.infinity` bütün genişliği kaplar.
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: context.colors.surfaceSecondary,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
