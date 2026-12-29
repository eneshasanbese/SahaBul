import 'package:flutter/widgets.dart';

/// İçeriği ortada, en çok 600 genişlikte tutar; zemin ve çizgi bunun dışında çizilir (FR-65).
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child});

  static const max = 600.0;

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: max),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}
