import 'package:flutter/foundation.dart';

import 'errors/app_error.dart';
import 'view_state.dart';

/// Backend'den veri okuyan provider'ların atası (FR-64).
///
/// Yalnız son isteğin cevabını kullanır; geç gelen eski cevap yok sayılır.
abstract class LoadProvider<T> extends ChangeNotifier {
  ViewState<T> _state = LoadingState<T>();
  int _lastRequest = 0;
  bool _disposed = false;

  ViewState<T> get state => _state;

  @protected
  Future<T> fetch();

  @protected
  bool isEmpty(T data) => data is Iterable && data.isEmpty;

  /// `true` dönen hatada [refresh] de ekrandaki veriyi bırakıp hatayı gösterir.
  @protected
  bool replacesData(AppError error) => false;

  Future<void> load() {
    _setState(LoadingState<T>());
    return _request(keepOnError: false);
  }

  /// Ekrandaki veri dururken yeniden ister; başarısız olursa eski veri kalır.
  Future<void> refresh() => switch (_state) {
    DataState<T>() || EmptyState<T>() => _request(keepOnError: true),
    LoadingState<T>() || ErrorState<T>() => load(),
  };

  /// İşlem cevabıyla gelen veriyi yazar.
  void setData(T data) {
    _ignorePendingRequest();
    _setState(_stateOf(data));
  }

  void setError(AppError error) {
    _ignorePendingRequest();
    _setState(ErrorState<T>(error));
  }

  Future<void> _request({required bool keepOnError}) async {
    final request = ++_lastRequest;
    try {
      final data = await fetch();
      if (request == _lastRequest) _setState(_stateOf(data));
    } on AppError catch (error) {
      if (request != _lastRequest) return;
      if (!keepOnError || replacesData(error)) _setState(ErrorState<T>(error));
    }
  }

  ViewState<T> _stateOf(T data) => isEmpty(data) ? EmptyState<T>() : DataState<T>(data);

  void _ignorePendingRequest() => _lastRequest++;

  void _setState(ViewState<T> state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
