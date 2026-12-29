import 'package:flutter/foundation.dart';

import 'errors/app_error.dart';

/// Kaydetme veya iptal gibi tek bir işlemin durumu.
class ActionState extends ChangeNotifier {
  bool _busy = false;
  bool _disposed = false;
  AppError? _error;

  bool get busy => _busy;
  AppError? get error => _error;

  /// [action] başarılıysa `true` döndürür; hatası [error]'a yazılır.
  ///
  /// İşlem sürerken veya ekran kapandıktan sonra yeni işlem başlamaz. Ekran işlem
  /// bitmeden kapandıysa sonuç yok sayılır ve `false` döner.
  Future<bool> run(Future<void> Function() action) async {
    if (_busy || _disposed) return false;
    _busy = true;
    _error = null;
    notifyListeners();

    AppError? failure;
    try {
      await action();
    } on AppError catch (error) {
      failure = error;
    } finally {
      _busy = false;
    }
    if (_disposed) return false;
    _error = failure;
    notifyListeners();
    return failure == null;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
