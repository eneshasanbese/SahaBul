import 'package:flutter/foundation.dart';

import 'errors/app_error.dart';
import 'view_state.dart';

/// Backend'den veri okuyan provider'ların atası (FR-64).
///
/// Yalnız son isteğin cevabını kullanır; geç gelen eski cevap yok sayılır.
abstract class LoadProvider<T> extends ChangeNotifier {
  ViewState<T> _state = LoadingState<T>();
  int _lastRequest = 0;
  int _loadCount = 0;
  bool _refreshing = false;
  bool _disposed = false;

  ViewState<T> get state => _state;

  /// Kaç kez [load] çağrıldığı; listenin kaydırma yeri buna bağlıdır.
  int get loadCount => _loadCount;

  /// Son isteğin numarası; değiştiyse süren isteğin cevabı eskimiştir.
  @protected
  int get lastRequest => _lastRequest;

  @protected
  bool get refreshing => _refreshing;

  @protected
  Future<T> fetch();

  @protected
  bool isEmpty(T data) => data is Iterable && data.isEmpty;

  /// `true` dönen hatada [refresh] de ekrandaki veriyi bırakıp hatayı gösterir.
  @protected
  bool replacesData(AppError error) => false;

  Future<void> load() {
    _loadCount++;
    changeState(LoadingState<T>());
    return _request(refreshing: false);
  }

  /// Ekrandaki veri dururken yeniden ister; başarısız olursa eski veri kalır.
  Future<void> refresh() => switch (_state) {
    DataState<T>() || EmptyState<T>() => _request(refreshing: true),
    LoadingState<T>() || ErrorState<T>() => load(),
  };

  /// İşlem cevabıyla gelen veriyi yazar.
  void setData(T data) {
    ignorePendingRequest();
    changeState(_stateOf(data));
  }

  void setError(AppError error) {
    ignorePendingRequest();
    changeState(ErrorState<T>(error));
  }

  Future<void> _request({required bool refreshing}) async {
    final request = ++_lastRequest;
    _refreshing = refreshing;
    var result = _state;
    try {
      result = _stateOf(await fetch());
    } on AppError catch (error) {
      if (!refreshing || replacesData(error)) result = ErrorState<T>(error);
    }
    if (request != _lastRequest) return;
    _refreshing = false;
    changeState(result);
  }

  ViewState<T> _stateOf(T data) => isEmpty(data) ? EmptyState<T>() : DataState<T>(data);

  @protected
  void ignorePendingRequest() {
    _lastRequest++;
    _refreshing = false;
  }

  @protected
  void changeState(ViewState<T> state) {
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
