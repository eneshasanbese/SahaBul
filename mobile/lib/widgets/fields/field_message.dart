import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import 'error_text.dart';

/// Kutunun altındaki yardım yazısı; hata varsa onun yerine hata yazısı.
///
/// Boş [error] yalnız kutunun kenarını renklendirir, burada yok sayılır.
/// [trailing] sağdaki sayaçtır.
class FieldMessage extends StatelessWidget {
  const FieldMessage({super.key, this.helper, this.error, this.trailing, this.gap = 4});

  final String? helper;
  final String? error;
  final String? trailing;

  /// Kutuyla arasındaki boşluk.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: 12, color: context.colors.textMuted);
    final hasError = error != null && error!.isNotEmpty;
    if (!hasError && helper == null && trailing == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: gap),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Expanded(child: hasError ? ErrorText(error!) : Text(helper ?? '', style: style)),
          if (trailing != null) Text(trailing!, style: style),
        ],
      ),
    );
  }
}
