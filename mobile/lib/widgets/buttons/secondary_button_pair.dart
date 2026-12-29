import 'package:flutter/widgets.dart';

import 'secondary_button.dart';

/// Yan yana iki eşit düğme; birinin yazısı alt satıra geçerse ikisi de yükselir.
class SecondaryButtonPair extends StatelessWidget {
  const SecondaryButtonPair(this.first, this.second, {super.key});

  final SecondaryButton first;
  final SecondaryButton second;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Expanded(child: first),
        Expanded(child: second),
      ],
    ),
  );
}
