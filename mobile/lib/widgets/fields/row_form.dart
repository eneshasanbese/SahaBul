import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../buttons/icon_tap.dart';
import '../cards/app_card.dart';
import '../layout/part_spacing.dart';

/// Çoğaltılabilen alan grubu: "1. satır". Tek satırken [onRemove] verilmez.
class RowForm extends StatelessWidget {
  const RowForm(this.title, this.children, {super.key, this.onRemove});

  static const _gap = 12.0;
  static const _removeArea = 40.0;

  final String title;
  final List<Widget> children;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppCard.side, 12, AppCard.side, 14),
          child: PartSpacing(
            gap: _gap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _gap,
              children: [
                Padding(
                  padding: EdgeInsets.only(right: onRemove == null ? 0 : _removeArea - 11),
                  child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                ...children,
              ],
            ),
          ),
        ),
        // Dokunma alanı başlığı yükseltmez; simge kartın iç kenarına hizalıdır.
        if (onRemove != null)
          Positioned(
            top: 2,
            right: AppCard.side - 11,
            child: IconTap(
              LucideIcons.x,
              '$title, sil',
              onRemove,
              size: 18,
              area: _removeArea,
              color: context.colors.textMuted,
            ),
          ),
      ],
    ),
  );
}
