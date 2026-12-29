import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/day_range.dart';
import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../buttons/icon_tap.dart';

/// Ay takvimi. Seçimi [selection]'dan okur, kendisi yalnız açık ayı tutar.
class MonthCalendar extends StatefulWidget {
  const MonthCalendar(
    this.today,
    this.selection,
    this.isSelectable,
    this.onSelect, {
    super.key,
    this.range = false,
  });

  final DateTime today;
  final DayRange selection;
  final bool Function(DateTime day) isSelectable;
  final ValueChanged<DayRange> onSelect;

  /// Aralık seçilir; değilse her dokunuş tek gün seçer.
  final bool range;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  static const _rowGap = 4.0;

  /// Açık ayın ilk günü.
  late DateTime _month = DateTime.utc(widget.selection.end.year, widget.selection.end.month);

  DateTime _monthAfter(int months) => DateTime.utc(_month.year, _month.month + months);

  static int _dayCount(DateTime month) => DateTime.utc(month.year, month.month + 1, 0).day;

  bool _hasSelectableDay(DateTime month) => Iterable.generate(
    _dayCount(month),
    (index) => month.add(Duration(days: index)),
  ).any(widget.isSelectable);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          _arrow(LucideIcons.chevronLeft, 'Önceki ay', _monthAfter(-1)),
          Expanded(
            child: Text(
              Formats.monthYear(_month),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          _arrow(LucideIcons.chevronRight, 'Sonraki ay', _monthAfter(1)),
        ],
      ),
      Row(
        children: [
          for (final weekday in Formats.weekdays)
            Expanded(
              child: SizedBox(
                height: 24,
                child: Center(
                  child: Text(
                    weekday,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: context.colors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      for (final week in _weeks())
        Padding(
          padding: const EdgeInsets.only(top: _rowGap),
          child: Row(
            children: [
              for (final day in week)
                Expanded(child: day == null ? const SizedBox(height: _Day.height) : _day(day)),
            ],
          ),
        ),
    ],
  );

  Widget _arrow(IconData icon, String label, DateTime month) {
    final enabled = _hasSelectableDay(month);
    return IconTap(
      icon,
      label,
      enabled ? () => setState(() => _month = month) : null,
      size: 22,
      area: 44,
      color: enabled ? context.colors.link : context.colors.hint,
    );
  }

  Widget _day(DateTime day) {
    final DayRange(:first, :end) = widget.selection;
    return _Day(
      day,
      isToday: DayRange(day) == DayRange(widget.today),
      isSelected: day == first || day == end,
      isBetween: day.isAfter(first) && day.isBefore(end),
      onTap: widget.isSelectable(day)
          ? () => widget.onSelect(widget.range ? widget.selection.tap(day) : DayRange(day))
          : null,
    );
  }

  /// Pazartesiyle başlayan haftalar; ayın dışındaki yerler `null`.
  List<List<DateTime?>> _weeks() {
    final emptyDays = _month.weekday - 1;
    final cellCount = emptyDays + _dayCount(_month);
    return [
      for (var start = 0; start < cellCount; start += DateTime.daysPerWeek)
        [
          for (var cell = start; cell < start + DateTime.daysPerWeek; cell++)
            cell < emptyDays || cell >= cellCount
                ? null
                : _month.add(Duration(days: cell - emptyDays)),
        ],
    ];
  }
}

class _Day extends StatelessWidget {
  const _Day(
    this.day, {
    required this.isToday,
    required this.isSelected,
    required this.isBetween,
    required this.onTap,
  });

  static const height = 42.0;

  final DateTime day;
  final bool isToday;
  final bool isSelected;

  /// Aralığın iki ucunun arasında.
  final bool isBetween;

  /// Seçilemeyen günde `null`.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (color, weight) = switch (null) {
      _ when isSelected => (colors.onPrimary, FontWeight.w700),
      _ when onTap == null => (colors.hint, FontWeight.w500),
      _ when isToday => (colors.link, FontWeight.w700),
      _ => (colors.text, FontWeight.w500),
    };
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: isSelected || isBetween,
      label: Formats.dayDate(day),
      excludeSemantics: true,
      onTap: onTap,
      child: Ink(
        height: height,
        decoration: BoxDecoration(
          color: isSelected
              ? colors.primary
              : isBetween
              ? colors.infoBox
              : null,
          borderRadius: isSelected ? BorderRadius.circular(12) : null,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Center(
            child: Text(
              '${day.day}',
              style: TextStyle(fontWeight: weight, color: color),
            ),
          ),
        ),
      ),
    );
  }
}
