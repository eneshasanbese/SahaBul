import 'package:flutter/material.dart';

import '../../core/formats.dart';
import '../../core/theme/app_colors.dart';
import '../../models/day_slots.dart';

/// Günün saatleri, dört sütunda ve altında açıklamasıyla; dolu saate dokunulmaz (FR-25).
class SlotGrid extends StatelessWidget {
  const SlotGrid(this.slots, this.selected, this.onTap, {super.key});

  static const _columns = 4;
  static const _gap = 8.0;

  final List<BookableSlot> slots;
  final BookableSlot? selected;
  final ValueChanged<BookableSlot> onTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: _gap,
    children: [
      for (var start = 0; start < slots.length; start += _columns)
        Row(
          spacing: _gap,
          children: [
            for (var index = start; index < start + _columns; index++)
              Expanded(
                child: index < slots.length ? _slotBox(slots[index]) : const SizedBox.shrink(),
              ),
          ],
        ),
      Padding(
        padding: const EdgeInsets.only(top: 10 - _gap),
        child: Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            const _LegendItem(_BoxStyle.free, 'Boş'),
            const _LegendItem(_BoxStyle.taken, 'Dolu'),
            if (selected != null) const _LegendItem(_BoxStyle.selected, 'Seçili'),
          ],
        ),
      ),
    ],
  );

  Widget _slotBox(BookableSlot slot) => _SlotBox(Formats.hour(slot.hour), switch (slot) {
    _ when slot.startsAt == selected?.startsAt => _BoxStyle.selected,
    BookableSlot(available: true) => _BoxStyle.free,
    _ => _BoxStyle.taken,
  }, slot.available ? () => onTap(slot) : null);
}

enum _BoxStyle {
  free,
  taken,
  selected;

  Color background(AppColors colors) => switch (this) {
    free => colors.surface,
    taken => colors.surfaceSecondary,
    selected => colors.primary,
  };

  BorderSide border(AppColors colors) =>
      this == free ? BorderSide(width: 1.5, color: colors.fieldBorder) : BorderSide.none;

  Color text(AppColors colors) => switch (this) {
    free => colors.text,
    taken => colors.hint,
    selected => colors.onPrimary,
  };
}

class _SlotBox extends StatelessWidget {
  const _SlotBox(this.hour, this.style, this.onTap);

  final String hour;
  final _BoxStyle style;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final taken = style == _BoxStyle.taken;
    return Semantics(
      button: true,
      enabled: !taken,
      selected: style == _BoxStyle.selected,
      // Üstü çizili yazıyı ekran okuyucu söylemez.
      value: taken ? 'Dolu' : null,
      child: Material(
        color: style.background(colors),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: style.border(colors),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Center(
              heightFactor: 1,
              child: Text(
                hour,
                style: TextStyle(
                  fontWeight: taken ? FontWeight.w500 : FontWeight.w600,
                  color: style.text(colors),
                  decoration: taken ? TextDecoration.lineThrough : null,
                  decorationColor: style.text(colors),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem(this.style, this.text);

  final _BoxStyle style;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: style.background(colors),
            border: Border.fromBorderSide(style.border(colors)),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Text(text, style: TextStyle(fontSize: 12, color: colors.textMuted)),
      ],
    );
  }
}
