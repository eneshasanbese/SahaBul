import 'package:flutter/widgets.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../../models/report.dart';
import '../cards/app_card.dart';

/// Gün ve saate göre doluluk yüzdeleri; altında renklerin ölçeği.
class OccupancyTable extends StatelessWidget {
  const OccupancyTable(this.rows, {super.key});

  static const _hourWidth = 36.0;
  static const _gap = 2.0;

  final List<OccupancyRow> rows;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(fontSize: 11, color: context.colors.textMuted);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(AppCard.side, 12, AppCard.side, 14),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          _line(context, null, [
            for (final weekday in Formats.weekdays)
              // En dar ekranda büyük yazıyla "Cum" sütununa sığmaz; kesilmesin diye küçülür.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(weekday, style: muted.copyWith(fontWeight: FontWeight.w600)),
              ),
          ]),
          for (final row in rows)
            _line(context, Text(Formats.hour(row.hour), softWrap: false, style: muted), [
              for (final percent in row.percents) OccupancyCell(percent),
            ]),
          const Padding(
            padding: EdgeInsets.only(top: 10 - _gap),
            child: _Scale(),
          ),
        ],
      ),
    );
  }

  /// Saat sütunu ve yedi gün. Saat, büyük yazıda da sığsın diye yazıyla genişler.
  Widget _line(BuildContext context, Widget? hour, List<Widget> days) => Row(
    children: [
      SizedBox(width: MediaQuery.textScalerOf(context).scale(_hourWidth), child: hour),
      Expanded(
        child: Row(
          spacing: _gap,
          children: [for (final day in days) Expanded(child: day)],
        ),
      ),
    ],
  );
}

/// Tablonun hücresi; o gün o saatte hiç açık olunmadıysa [percent] `null`'dır.
class OccupancyCell extends StatelessWidget {
  const OccupancyCell(this.percent, {super.key});

  final int? percent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (text, color, weight, background) = switch (percent) {
      null => ('–', colors.hint, FontWeight.w400, null),
      final percent => (
        '$percent',
        percent > 60 ? colors.onOccupancyHigh : colors.text,
        FontWeight.w600,
        _occupancyColors(colors)[_levelOf(percent)],
      ),
    };
    return Container(
      height: 24,
      alignment: Alignment.center,
      decoration: background == null
          ? null
          : BoxDecoration(color: background, borderRadius: BorderRadius.circular(4)),
      child: Text(
        text,
        softWrap: false,
        style: TextStyle(fontSize: 11, fontWeight: weight, color: color),
      ),
    );
  }

  /// 0–20 → 0, 21–40 → 1, …, 81–100 → 4.
  static int _levelOf(int percent) => percent <= 20 ? 0 : (percent - 1) ~/ 20;
}

/// "%0", beş renk kutusu, "%100".
class _Scale extends StatelessWidget {
  const _Scale();

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: 12, color: context.colors.textMuted);
    return Row(
      spacing: 8,
      children: [
        Text(Formats.percent(0), style: style),
        Row(
          spacing: 2,
          children: [
            for (final color in _occupancyColors(context.colors))
              Container(
                width: 22,
                height: 10,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
              ),
          ],
        ),
        Text(Formats.percent(100), style: style),
      ],
    );
  }
}

/// Doluluk 1–5.
List<Color> _occupancyColors(AppColors colors) => [
  colors.occupancy1,
  colors.occupancy2,
  colors.occupancy3,
  colors.occupancy4,
  colors.occupancy5,
];
