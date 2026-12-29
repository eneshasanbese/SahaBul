import 'package:flutter/widgets.dart';

import 'skeleton_box.dart';

/// İskeletin, yerini tuttuğu karta göre yüksekliği.
enum SkeletonCardKind {
  card(74),
  pitch(104),
  booking(86),
  playerAd(150),
  business(88),
  user(94),
  complaint(134);

  const SkeletonCardKind(this.height);

  final double height;
}

class SkeletonCard extends StatelessWidget {
  const SkeletonCard(this.kind, {super.key});

  final SkeletonCardKind kind;

  @override
  Widget build(BuildContext context) => SkeletonBox(double.infinity, kind.height, 14);
}
