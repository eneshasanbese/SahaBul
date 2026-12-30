import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/formats.dart';
import '../../core/slot_text.dart';
import '../../core/theme/app_colors.dart';
import '../../models/calendar.dart';

/// Takvimin bir saati: solda saat, sağında türüne göre renklenen kutu.
class SlotRow extends StatelessWidget {
  const SlotRow(this.slot, {super.key, this.onTap});

  static const _timeWidth = 40.0;

  final CalendarSlot slot;

  /// Dokunulmayan satırda `null`; boş saatin artı simgesi de o zaman görünmez.
  final VoidCallback? onTap;

  bool get _isPastFree => slot.started && slot.type == SlotType.free;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      spacing: 10,
      children: [
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(_timeWidth),
          child: Text(
            Formats.hour(slot.hour),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: slot.started ? colors.hint : colors.textSecondary,
            ),
          ),
        ),
        Expanded(child: _box(colors)),
      ],
    );
  }

  Widget _box(AppColors colors) {
    final (background, border) = switch (slot.type) {
      SlotType.app => (colors.infoBox, BorderSide.none),
      SlotType.phone => (colors.surface, BorderSide(width: 1.5, color: colors.link)),
      SlotType.held || SlotType.closed => (colors.surfaceSecondary, BorderSide.none),
      SlotType.free => (
        slot.started ? Colors.transparent : colors.surface,
        BorderSide(color: colors.border),
      ),
    };
    return Semantics(
      button: onTap != null,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: border),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(child: _texts(colors)),
                  ?_mark(colors),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _texts(AppColors colors) {
    final (title, description) = switch (slot.type) {
      SlotType.app || SlotType.phone => (slot.customerName!, SlotText.price(slot)),
      SlotType.held => (
        'Ödeme bekliyor',
        'En geç ${Formats.timeAt(Formats.turkey(slot.holdExpiresAt!))} boşalır',
      ),
      SlotType.closed => ('Kapalı', '${slot.closedByName} kapattı'),
      SlotType.free => ('Boş', SlotText.price(slot)),
    };
    final titleColor = switch (slot.type) {
      SlotType.app || SlotType.phone => colors.text,
      SlotType.held || SlotType.closed => colors.textSecondary,
      SlotType.free => slot.started ? colors.hint : colors.textMuted,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: _isPastFree ? FontWeight.w500 : FontWeight.w600,
            color: titleColor,
          ),
        ),
        if (!_isPastFree)
          Text(
            description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              color: slot.type == SlotType.app ? colors.textSecondary : colors.textMuted,
            ),
          ),
      ],
    );
  }

  /// Sağdaki simge ve rezervasyonun türü.
  Widget? _mark(AppColors colors) => switch (slot.type) {
    SlotType.app => _source(LucideIcons.smartphone, 'Uygulama', colors),
    SlotType.phone => _source(LucideIcons.phone, 'Telefon', colors),
    SlotType.held => Icon(LucideIcons.timer, size: 16, color: colors.textMuted),
    SlotType.closed => Icon(LucideIcons.lock, size: 16, color: colors.textMuted),
    SlotType.free => onTap == null ? null : Icon(LucideIcons.plus, color: colors.link),
  };

  Widget _source(IconData icon, String label, AppColors colors) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 5,
    children: [
      Icon(icon, size: 16, color: colors.link),
      Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: colors.link),
      ),
    ],
  );
}
