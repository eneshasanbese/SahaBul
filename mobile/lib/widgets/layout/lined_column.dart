import 'package:flutter/widgets.dart';

import 'line.dart';

/// Aralarında çizgi olan satırlar.
class LinedColumn extends StatelessWidget {
  const LinedColumn(this.children, {super.key, this.indent = 0});

  final List<Widget> children;

  /// Çizginin iki yanındaki boşluk.
  final double indent;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, child) in children.indexed) ...[
        if (index > 0) Line(indent: indent),
        child,
      ],
    ],
  );
}
