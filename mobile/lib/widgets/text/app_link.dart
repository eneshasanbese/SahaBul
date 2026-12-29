import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Tek başına duran bağlantı. [onTap] `null` ise pasiftir.
///
/// Yazının boyutu bulunduğu yerdeki yazınınkidir.
class AppLink extends StatelessWidget {
  const AppLink(this.text, this.onTap, {super.key, this.minHeight = 0});

  final String text;
  final VoidCallback? onTap;

  /// Dokunma alanının en küçük yüksekliği; yazı ortasında durur.
  final double minHeight;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: onTap == null ? context.colors.hint : context.colors.link,
            ),
          ),
        ),
      ),
    ),
  );
}
