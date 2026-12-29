import 'package:flutter/foundation.dart';

import 'action_state.dart';
import 'errors/app_error.dart';
import 'form_errors.dart';

/// Bir formun gönderilmesi: telefondaki kontrol, istek ve alan hataları.
class FormProvider extends ChangeNotifier {
  FormProvider() {
    action.addListener(notifyListeners);
    errors.addListener(notifyListeners);
  }

  final action = ActionState();
  final errors = FormErrors();
  AppError? _failure;
  bool _disposed = false;

  bool get busy => action.busy;

  /// Alanlarda gösterilmeyen hata; sayfa şeritte, pencere düğmenin üstünde yazar.
  AppError? get failure => _failure;

  /// Form kapandı mı; süren isteğin cevabı artık kullanılmaz.
  @protected
  bool get disposed => _disposed;

  /// [checks], alan adı → hata yazısı veya `null`. Hatalı alan varsa [request]
  /// çalışmaz. İstek başarılıysa `true` döndürür.
  Future<bool> send(Map<String, String?> checks, Future<void> Function() request) async {
    if (busy) return false;
    final invalid = {
      for (final MapEntry(key: field, value: message) in checks.entries) field: ?message,
    };
    _failure = null;
    errors.replaceAll(invalid);
    if (invalid.isNotEmpty) return false;

    if (await action.run(request)) return true;
    if (!_disposed) _show(action.error);
    return false;
  }

  /// Backend'in reddettiği alanlar ve yazıları; boşsa hata [failure] olur.
  @protected
  Map<String, String> fieldErrorsOf(ApiError error) => error.fieldErrors;

  /// [fieldErrorsOf]'un verdiği yazıları alanlara koyar.
  @protected
  void showFieldErrors(Map<String, String> fieldErrors) => errors.addAll(fieldErrors);

  void _show(AppError? error) {
    final fieldErrors = error is ApiError ? fieldErrorsOf(error) : const <String, String>{};
    if (fieldErrors.isNotEmpty) return showFieldErrors(fieldErrors);
    _failure = error;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    action.dispose();
    errors.dispose();
    super.dispose();
  }
}
