import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// Alanın kenarlı kutusu; içindeki yazı sığmazsa yükselir.
class FieldBox extends StatelessWidget {
  const FieldBox({
    super.key,
    required this.child,
    this.hasError = false,
    this.enabled = true,
    this.minHeight = 48,
    this.radius = 10,
    this.background,
  });

  final Widget child;
  final bool hasError;
  final bool enabled;
  final double minHeight;
  final double radius;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        color: enabled ? background : colors.surfaceSecondary,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          width: 1.5,
          color: hasError
              ? colors.danger
              : enabled
              ? colors.fieldBorder
              : colors.border,
        ),
      ),
      child: child,
    );
  }
}
