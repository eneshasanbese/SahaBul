import 'dart:math';

import 'package:flutter/widgets.dart';

/// Listenin üstünde yerinde duran parçalar.
///
/// Kısa ekranda ve klavye açıkken [child]'a en az [minHeight] yükseklik kalır;
/// [top] kalan yere sığmazsa kendi içinde kayar (FR-65).
class PinnedTop extends StatelessWidget {
  const PinnedTop({super.key, required this.top, required this.minHeight, required this.child});

  final List<Widget> top;
  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, constraints) => Column(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: max(0, constraints.maxHeight - minHeight)),
          child: SingleChildScrollView(primary: false, child: Column(children: top)),
        ),
        Expanded(child: child),
      ],
    ),
  );
}
