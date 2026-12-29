import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../layout/content_width.dart';

/// Geri simgeli başlık. [onBack] verilmezse telefonun geri tuşu gibi davranır.
class InnerHeader extends StatelessWidget {
  const InnerHeader(this.title, {super.key, this.step, this.trailing, this.onBack});

  final String title;

  /// Adımlı formda "1/2".
  final String? step;

  /// Sağdaki simge; 40'a kadar yükseklik başlığı yükseltmez.
  final Widget? trailing;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      child: SafeArea(
        bottom: false,
        child: ContentWidth(
          child: Padding(
            padding: const EdgeInsets.only(top: 4, right: 16),
            child: Row(
              children: [
                Semantics(
                  button: true,
                  label: 'Geri',
                  child: InkWell(
                    onTap: onBack ?? () => Navigator.maybePop(context),
                    child: const Padding(
                      padding: EdgeInsets.fromLTRB(16, 12, 10, 12),
                      child: Icon(LucideIcons.chevronLeft, size: 22),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
                if (step != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Text(step!, style: TextStyle(fontSize: 13, color: colors.textMuted)),
                  ),
                if (trailing != null)
                  IconTheme.merge(
                    data: IconThemeData(size: 22, color: colors.link),
                    child: Padding(padding: const EdgeInsets.only(left: 10), child: trailing),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
