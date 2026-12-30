import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../filled_icon.dart';

/// Sahayı favorilere ekleyen ve çıkaran kalp; saha favorideyse doludur (FR-24).
class FavoriteButton extends StatelessWidget {
  const FavoriteButton(
    this.onTap, {
    super.key,
    required this.favorite,
    required this.size,
    required this.area,
  });

  final VoidCallback onTap;
  final bool favorite;

  /// Simgenin boyutu.
  final double size;

  /// Dokunma alanının kenarı.
  final double area;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.link;
    return Semantics(
      button: true,
      label: favorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
      child: InkResponse(
        onTap: onTap,
        radius: area / 2,
        child: SizedBox.square(
          dimension: area,
          child: Center(
            child: favorite
                ? FilledIcon(FilledIconType.heart, size: size, color: color)
                : Icon(LucideIcons.heart, size: size, color: color),
          ),
        ),
      ),
    );
  }
}
