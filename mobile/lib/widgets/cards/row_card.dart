import 'package:flutter/widgets.dart';

import '../layout/lined_column.dart';
import 'app_card.dart';

/// Satırları bir arada tutan kart; yan boşluğu satırlar kendileri bırakır.
class RowCard extends StatelessWidget {
  const RowCard(this.rows, {super.key});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) =>
      AppCard(LinedColumn(rows, indent: AppCard.side), padding: EdgeInsets.zero);
}
