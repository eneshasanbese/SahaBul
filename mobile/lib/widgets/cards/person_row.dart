import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/turkish_text.dart';

/// Baş harfler, ad ve altındaki bilgiler. Üst ve alt boşluğu bulunduğu kart bırakır.
class PersonRow extends StatelessWidget {
  const PersonRow(this.name, {super.key, this.description, this.third, this.trailing});

  final String name;
  final String? description;

  /// Telefon gibi üçüncü satır.
  final Widget? third;

  /// Sağdaki simge düğmesi.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: colors.infoBox, shape: BoxShape.circle),
          child: Center(
            child: ExcludeSemantics(
              child: Text(
                TurkishText.initials(name),
                style: TextStyle(fontWeight: FontWeight.w700, color: colors.link),
              ),
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
              if (description != null)
                Text(description!, style: TextStyle(fontSize: 13, color: colors.textMuted)),
              if (third != null)
                DefaultTextStyle.merge(
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                  child: third!,
                ),
            ],
          ),
        ),
        if (trailing != null) Padding(padding: const EdgeInsets.only(left: 8), child: trailing),
      ],
    );
  }
}
