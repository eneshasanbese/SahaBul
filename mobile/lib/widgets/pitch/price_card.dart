import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../../models/pitch_detail.dart';
import '../cards/app_card.dart';
import '../layout/lined_column.dart';

/// Sahanın dört fiyatı, 2 × 2 hücrede (FR-17).
class PriceCard extends StatelessWidget {
  const PriceCard(this.prices, {super.key});

  final PitchPrices prices;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    LinedColumn([
      _row(
        context,
        _cell(context, 'Hafta içi gündüz', prices.weekdayDay),
        _cell(context, 'Hafta içi akşam', prices.weekdayEvening),
      ),
      _row(
        context,
        _cell(context, 'Hafta sonu gündüz', prices.weekendDay),
        _cell(context, 'Hafta sonu akşam', prices.weekendEvening),
      ),
    ]),
  );

  static Widget _row(BuildContext context, Widget left, Widget right) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: left),
        SizedBox(width: 1, child: ColoredBox(color: context.colors.border)),
        Expanded(child: right),
      ],
    ),
  );

  static Widget _cell(BuildContext context, String label, num price) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
        Text(
          Formats.money(price),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
