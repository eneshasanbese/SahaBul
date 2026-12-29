import 'dart:math';

import 'package:flutter/foundation.dart';

import 'errors/app_error.dart';
import 'form_provider.dart';

/// E-posta koduyla ilerleyen adımlı form. Reddedilen alanın adımına döner.
abstract class StepFormProvider extends FormProvider {
  /// [fieldSteps], backend'deki alan adı → alanın bulunduğu adım.
  StepFormProvider(this._fieldSteps);

  final Map<String, int> _fieldSteps;
  int _step = 1;

  int get step => _step;

  @protected
  void openStep(int step) {
    _step = step;
    notifyListeners();
  }

  /// Önceki adım; istek sürerken dönülmez.
  void back() {
    if (busy || _step == 1) return;
    openStep(_step - 1);
  }

  @override
  Map<String, String> fieldErrorsOf(ApiError error) => error.code == 'INVALID_CODE'
      ? const {'code': 'Kod yanlış veya süresi dolmuş.'}
      : super.fieldErrorsOf(error);

  @override
  void showFieldErrors(Map<String, String> fieldErrors) {
    openStep(fieldErrors.keys.map((field) => _fieldSteps[field] ?? _step).reduce(min));
    super.showFieldErrors(fieldErrors);
  }
}
