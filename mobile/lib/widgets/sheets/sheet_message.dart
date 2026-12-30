import 'package:flutter/widgets.dart';

import 'option_row.dart';

/// İçeriği gelmemiş pencerede ortada duran yükleniyor işareti veya yazı.
class SheetMessage extends StatelessWidget {
  const SheetMessage(this.child, {super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: OptionRow.height),
    child: Center(heightFactor: 1, child: child),
  );
}
