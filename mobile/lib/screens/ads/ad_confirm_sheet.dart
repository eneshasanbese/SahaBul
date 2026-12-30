import 'package:flutter/widgets.dart';

import '../../core/errors/app_error.dart';
import '../../providers/ad_detail_provider.dart';
import '../../widgets/sheets/confirm_sheet.dart';

/// İlandaki işlemin onay penceresi. [errorTexts], hata koduna özel yazılardır.
///
/// Başarılı işlemi [provider] ekrana yazar. İstek hata alıp pencere işlem yapılmadan
/// kapandıysa ilan yenilenir; bağlantı koptuğunda işlem gerçekleşmiş olabilir.
Future<void> showAdConfirmSheet(
  BuildContext context,
  AdDetailProvider provider,
  String title,
  String text,
  String confirmLabel,
  Future<void> Function() onConfirm, {
  String cancelLabel = 'Vazgeç',
  Map<String, String> errorTexts = const {},
}) async {
  var failed = false;
  final done = await showConfirmSheet(context, title, text, confirmLabel, cancelLabel, () async {
    try {
      await onConfirm();
      return true;
    } on AppError {
      failed = true;
      rethrow;
    }
  }, errorText: (error) => errorTexts[error.code]);
  if (failed && !done) provider.refresh();
}
