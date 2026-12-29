import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../states/small_spinner.dart';
import 'app_card.dart';

enum AppRowKind {
  /// Sağında ok olan satır.
  normal,
  noArrow,

  /// Oksuz, bağlantı renginde.
  link,

  /// Oksuz, hata renginde.
  danger,

  /// Telefonun başka bir uygulamasını açar.
  external,
}

/// Kartın içindeki dokunulan satır.
class AppRow extends StatelessWidget {
  const AppRow(
    this.icon,
    this.text, {
    super.key,
    this.onTap,
    this.value,
    this.tag,
    this.kind = AppRowKind.normal,
    this.busy = false,
  });

  static const _maxValueWidth = 140.0;

  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  /// Okun solundaki seçili değer.
  final String? value;

  /// Okun yerinde duran durum etiketi.
  final Widget? tag;
  final AppRowKind kind;

  /// Sağda yükleniyor işareti döner, satıra dokunulmaz.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (iconColor, textColor) = switch (kind) {
      AppRowKind.link => (colors.link, colors.link),
      AppRowKind.danger => (colors.danger, colors.danger),
      _ => (colors.textSecondary, colors.text),
    };
    return Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: busy ? null : onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 8),
            child: Row(
              children: [
                Icon(icon, color: iconColor),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(fontWeight: FontWeight.w500, color: textColor),
                  ),
                ),
                if (value != null)
                  Container(
                    constraints: const BoxConstraints(maxWidth: _maxValueWidth),
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      value!,
                      textAlign: TextAlign.end,
                      style: TextStyle(fontSize: 13, color: colors.textMuted),
                    ),
                  ),
                if (_trailing(colors) case final trailing?)
                  Padding(padding: const EdgeInsets.only(left: 8), child: trailing),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _trailing(AppColors colors) {
    if (busy) return const SmallSpinner();
    if (tag != null) return tag;
    final icon = switch (kind) {
      AppRowKind.normal => LucideIcons.chevronRight,
      AppRowKind.external => LucideIcons.externalLink,
      AppRowKind.noArrow || AppRowKind.link || AppRowKind.danger => null,
    };
    return icon == null ? null : Icon(icon, size: 16, color: colors.textMuted);
  }
}
