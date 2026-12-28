import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum FilledIconType {
  star,
  heart,
  flag;

  String get asset => 'assets/icons/$name-filled.svg';
}

/// Lucide'nin içi dolu yıldız, kalp ve bayrak simgesi.
class FilledIcon extends StatelessWidget {
  const FilledIcon(this.type, {super.key, this.size = 20, required this.color});

  final FilledIconType type;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    type.asset,
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
}
