import 'package:flutter/material.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../option_ring.dart';
import 'app_card.dart';
import 'row_card.dart';

/// [WantedPlayersCard]'daki satır.
class WantedRow {
  const WantedRow(this.position, this.level, this.fee, this.spots, {required this.full});

  final String position;
  final String level;

  /// Kişi başı ücret.
  final num fee;

  /// "2 yer", "Doldu" veya "1/2".
  final String spots;
  final bool full;
}

/// İlanda aranan oyuncular. [onSelect] verilirse satırlar halkalıdır, dolmamış olan
/// seçilir; satırlar sıra numarasıyla anılır.
class WantedPlayersCard extends StatelessWidget {
  const WantedPlayersCard(this.rows, {super.key, this.selected, this.onSelect});

  final List<WantedRow> rows;
  final int? selected;
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) =>
      RowCard([for (final (index, row) in rows.indexed) _row(context, row, index)]);

  Widget _row(BuildContext context, WantedRow row, int index) {
    final colors = context.colors;
    final onSelect = this.onSelect;
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 58),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 8),
        child: Row(
          spacing: 12,
          children: [
            if (onSelect != null) OptionRing(selected: index == selected, enabled: !row.full),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.position,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: row.full ? colors.hint : null,
                    ),
                  ),
                  Text(
                    '${row.level} · ${Formats.feePerPerson(row.fee)}',
                    style: TextStyle(
                      fontSize: 13,
                      color: row.full ? colors.hint : colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              row.spots,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: row.full ? colors.hint : colors.link,
              ),
            ),
          ],
        ),
      ),
    );
    if (onSelect == null) return content;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: index == selected,
      enabled: !row.full,
      child: InkWell(onTap: row.full ? null : () => onSelect(index), child: content),
    );
  }
}
