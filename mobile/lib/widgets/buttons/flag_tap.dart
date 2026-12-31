import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../filled_icon.dart';

/// İki şikâyet bayrağının ortak çizimi ve dokunma alanı (FR-62).
class FlagTap extends StatelessWidget {
  const FlagTap({
    super.key,
    required this.complained,
    required this.label,
    required this.onTap,
    required this.size,
    required this.color,
    required this.alignment,
    this.padding = EdgeInsets.zero,
  });

  static const _area = 40.0;

  /// Kişi içeriği şikâyet etti; bayrak doludur ve dokunulmaz.
  final bool complained;

  /// Boş bayrakta ekran okuyucunun söylediği ad.
  final String label;
  final VoidCallback onTap;
  final double size;

  /// Boş bayrağın rengi.
  final Color color;

  /// Simgenin dokunma alanındaki yeri.
  final Alignment alignment;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Semantics(
    // Yoksa dolu bayrağın yazısı kartın yazısına karışır.
    container: true,
    button: !complained,
    label: complained ? 'Şikâyet ettin' : label,
    child: InkResponse(
      onTap: complained ? null : onTap,
      radius: _area / 2,
      child: Container(
        width: _area,
        height: _area,
        alignment: alignment,
        padding: padding,
        child: complained
            ? FilledIcon(FilledIconType.flag, size: size, color: context.colors.hint)
            : Icon(LucideIcons.flag, size: size, color: color),
      ),
    ),
  );
}
