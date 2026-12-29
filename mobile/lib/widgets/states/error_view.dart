import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/errors/app_error.dart';
import '../buttons/primary_button.dart';
import 'status_view.dart';

/// Sayfa açılırken çıkan bağlantı veya sunucu hatası.
class ErrorView extends StatelessWidget {
  const ErrorView(this.error, this.onRetry, {super.key});

  final AppError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final button = PrimaryButton('Yeniden dene', onRetry);
    return switch (error) {
      ConnectionError() => StatusView(
        LucideIcons.wifiOff,
        'Bağlantı kurulamadı',
        'İnternetini kontrol edip yeniden dene.',
        button: button,
      ),
      ServerError() || ApiError() => StatusView(
        LucideIcons.triangleAlert,
        'Bir sorun oluştu',
        'Sorun bizden kaynaklanıyor. Biraz sonra yeniden dene.',
        button: button,
      ),
    };
  }
}
