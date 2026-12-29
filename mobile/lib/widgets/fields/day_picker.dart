import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/day_range.dart';
import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../layout/content_width.dart';

/// Yana kayan gün kutuları; seçili gün görünmüyorsa ortada açılır.
///
/// Kenar boşluğunu kendisi bırakır, kutular ekranın kenarına kadar uzanır.
class DayPicker extends StatefulWidget {
  const DayPicker(this.days, this.today, this.selected, this.onSelect, {super.key});

  final List<DateTime> days;
  final DateTime today;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  State<DayPicker> createState() => _DayPickerState();
}

class _DayPickerState extends State<DayPicker> {
  static const _side = 18.0;
  static const _gap = 8.0;

  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  bool _isSelected(DateTime day) => DayRange(day) == DayRange(widget.selected);

  double _initialOffset(double width) {
    const step = _DayBox.width + _gap;
    final left = _side + max(0, widget.days.indexWhere(_isSelected)) * step;
    if (left + _DayBox.width <= width) return 0;
    // Sondaki günlerde kaydırma alanı sınırda kendisi durur.
    return left + _DayBox.width / 2 - width / 2;
  }

  @override
  Widget build(BuildContext context) => ContentWidth(
    child: LayoutBuilder(
      builder: (_, constraints) => SingleChildScrollView(
        controller: _scroll ??= ScrollController(
          initialScrollOffset: _initialOffset(constraints.maxWidth),
        ),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: _side),
        child: Row(
          spacing: _gap,
          children: [
            for (final day in widget.days)
              _DayBox(
                day,
                today: widget.today,
                selected: _isSelected(day),
                onTap: () => widget.onSelect(day),
              ),
          ],
        ),
      ),
    ),
  );
}

class _DayBox extends StatelessWidget {
  const _DayBox(this.day, {required this.today, required this.selected, required this.onTap});

  static const width = 50.0;

  final DateTime day;
  final DateTime today;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isToday = DayRange(day) == DayRange(today);
    final isPast = !isToday && day.isBefore(today);
    final (background, border, nameColor, numberColor) = switch (null) {
      _ when selected => (colors.primary, colors.primary, colors.onPrimary, colors.onPrimary),
      _ when isPast => (Colors.transparent, colors.border, colors.hint, colors.hint),
      _ => (colors.surface, colors.fieldBorder, colors.textMuted, colors.text),
    };
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(width: 1.5, color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: width, maxWidth: width, minHeight: 58),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isToday ? 'Bugün' : Formats.weekday(day),
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: nameColor),
                ),
                Text(
                  '${day.day}',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: numberColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
