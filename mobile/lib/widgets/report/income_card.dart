import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../cards/app_card.dart';

/// [IncomeCard]'daki gelir türü.
class IncomeItem {
  const IncomeItem(this.name, this.description, this.amount);

  final String name;
  final String description;
  final num amount;
}

/// Türlerine göre gelir ve toplamı.
class IncomeCard extends StatelessWidget {
  const IncomeCard(this.rows, this.total, {super.key});

  final List<IncomeItem> rows;
  final num total;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 4),
    Column(
      children: [
        for (final row in rows) _Row(row.name, row.amount, description: row.description),
        _Row('Toplam', total, isTotal: true),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row(this.name, this.amount, {this.description, this.isTotal = false});

  final String name;
  final num amount;
  final String? description;

  /// Son satır; kalın yazılır, altında çizgi yoktur.
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: isTotal
          ? null
          : BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.border)),
            ),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500),
                ),
                if (description != null)
                  Text(description!, style: TextStyle(fontSize: 12.5, color: colors.textMuted)),
              ],
            ),
          ),
          Text(
            Formats.money(amount),
            style: isTotal
                ? const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)
                : const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
