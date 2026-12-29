import 'package:flutter/widgets.dart';

import '../core/errors/app_error.dart';
import '../core/form_provider.dart';
import '../widgets/bars/app_strip.dart';

/// Formu gönderen sayfalar için: alanlarda gösterilmeyen hatayı şeritte yazar.
mixin FormSender<T extends StatefulWidget> on State<T> {
  /// Klavyeyi kapatır ve [request]'i çalıştırır; şeritteki "Yeniden dene" onu
  /// yineler. [errorText] koda özel yazıyı verir, `null` ise genel yazı çıkar.
  Future<bool> send(
    FormProvider form,
    Future<bool> Function() request, {
    String? Function(ApiError error)? errorText,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final done = await request();
    if (!mounted) return false;
    if (form.failure case final error?) {
      AppStrip.error(
        context,
        error,
        text: error is ApiError ? errorText?.call(error) : null,
        onRetry: () {
          if (mounted) send(form, request, errorText: errorText);
        },
      );
    }
    return done;
  }
}
