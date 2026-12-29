import 'package:flutter/material.dart';

/// Dokunma alanı simgeden büyük olan simge. [onTap] `null` ise dokunulmaz.
class IconTap extends StatelessWidget {
  const IconTap(
    this.icon,
    this.label,
    this.onTap, {
    super.key,
    required this.size,
    required this.area,
    required this.color,
  });

  final IconData icon;

  /// Ekran okuyucunun söylediği ad.
  final String label;
  final VoidCallback? onTap;
  final double size;

  /// Dokunma alanının kenarı.
  final double area;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label,
    child: InkResponse(
      onTap: onTap,
      radius: area / 2,
      child: SizedBox.square(
        dimension: area,
        child: Center(
          child: Icon(icon, size: size, color: color),
        ),
      ),
    ),
  );
}
