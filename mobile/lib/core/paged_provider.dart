import 'package:flutter/foundation.dart';

import '../models/page_result.dart';
import 'errors/app_error.dart';
import 'load_provider.dart';
import 'view_state.dart';

/// Listenin devamını isteme durumu.
enum MoreStatus { idle, loading, failed }

/// Şimdiye kadar yüklenen sayfaların toplamı.
class PagedData<T> {
  const PagedData._({
    required this.items,
    required this.totalItems,
    required this.hasNext,
    required this._loadedPages,
    required this._nextPage,
    this.more = MoreStatus.idle,
  });

  final List<T> items;
  final int totalItems;
  final bool hasNext;
  final MoreStatus more;

  /// Yenilemede baştan istenecek sayfa sayısı.
  final int _loadedPages;

  /// Devam için istenecek sayfa.
  final int _nextPage;

  PagedData<T> _copyWith({List<T>? items, int? totalItems, int? nextPage, MoreStatus? more}) =>
      PagedData._(
        items: items ?? this.items,
        totalItems: totalItems ?? this.totalItems,
        hasNext: hasNext,
        loadedPages: _loadedPages,
        nextPage: nextPage ?? _nextPage,
        more: more ?? this.more,
      );
}

/// Sayfa sayfa yüklenen liste (FR-64).
///
/// Yenileme ile devam aynı anda sürmez; biri sürerken diğeri başlamaz.
abstract class PagedProvider<T> extends LoadProvider<PagedData<T>> {
  static const _pageSize = 20;

  final _hidden = <Object>{};

  /// Gizlenen kayıtlar [state]'te yoktur; yenilenen listede olsalar da görünmezler.
  @override
  ViewState<PagedData<T>> get state => switch (super.state) {
    DataState(:final data) when _hidden.isNotEmpty => _visible(data),
    final state => state,
  };

  ViewState<PagedData<T>> _visible(PagedData<T> data) {
    final items = [
      for (final item in data.items)
        if (!_hidden.contains(idOf(item))) item,
    ];
    if (items.isEmpty) return data.hasNext ? LoadingState() : EmptyState();
    final hiddenCount = data.items.length - items.length;
    return DataState(data._copyWith(items: items, totalItems: data.totalItems - hiddenCount));
  }

  /// Yüklü kayıtlar, gizlenenlerle birlikte; liste gelmediyse veya boşsa `null`.
  PagedData<T>? get _data => switch (super.state) {
    DataState(:final data) => data,
    _ => null,
  };

  @protected
  Future<PageResult<T>> fetchPage(int page);

  /// Kaydın kimliği; iki sayfada gelen aynı kayıt bununla tanınır.
  @protected
  Object idOf(T item);

  @override
  bool isEmpty(PagedData<T> data) => data.items.isEmpty;

  /// İlk yüklemede tek sayfa, yenilemede yüklü sayfaların hepsi istenir.
  @override
  Future<PagedData<T>> fetch() async {
    final pageCount = _data?._loadedPages ?? 1;
    var result = _append(null, await fetchPage(0));
    while (result.hasNext && result._loadedPages < pageCount) {
      result = _append(result, await fetchPage(result._nextPage));
    }
    return result;
  }

  @override
  Future<void> refresh() async {
    if (_data?.more == MoreStatus.loading) return;
    await super.refresh();
  }

  Future<void> loadMore() async {
    final data = _data;
    if (data == null || !data.hasNext || data.more == MoreStatus.loading || refreshing) return;

    final request = lastRequest;
    PagedData<T> result;
    changeState(DataState(data._copyWith(more: MoreStatus.loading)));
    try {
      result = _append(data, await fetchPage(data._nextPage));
    } on AppError {
      result = data._copyWith(more: MoreStatus.failed);
    }
    if (request == lastRequest) changeState(DataState(result));
  }

  /// Aynı kimlikli kaydı yerinde değiştirir; istek göndermez.
  void replace(T item) {
    final data = _data;
    final id = idOf(item);
    if (data == null || !data.items.any((old) => idOf(old) == id)) return;

    ignorePendingRequest();
    final items = [for (final old in data.items) idOf(old) == id ? item : old];
    changeState(DataState(data._copyWith(items: items, more: MoreStatus.idle)));
  }

  /// Kaydı, silme isteği sürerken listede göstermez.
  @protected
  void hide(Object id) {
    _hidden.add(id);
    changeState(super.state);
  }

  /// Kayıt hâlâ listedeyse eski yerinde yeniden görünür.
  @protected
  void unhide(Object id) {
    _hidden.remove(id);
    changeState(super.state);
  }

  Future<void> remove(Object id) => removeAll({id});

  /// Kayıtları listeden hemen çıkarır, sonra listeyi bir kez yeniler.
  Future<void> removeAll(Set<Object> ids) async {
    final data = _data;
    if (data == null) return;
    final items = [
      for (final item in data.items)
        if (!ids.contains(idOf(item))) item,
    ];
    final removedCount = data.items.length - items.length;
    if (removedCount == 0) return;

    ignorePendingRequest();
    if (items.isEmpty && data.hasNext) return load();
    changeState(
      items.isEmpty
          ? EmptyState()
          : DataState(
              data._copyWith(
                items: items,
                totalItems: data.totalItems - removedCount,
                // Backend'deki sayfalar, çıkan kayıtlar kadar başa kaydı.
                nextPage: items.length ~/ _pageSize,
                more: MoreStatus.idle,
              ),
            ),
    );
    return refresh();
  }

  PagedData<T> _append(PagedData<T>? loaded, PageResult<T> page) {
    final items = [...?loaded?.items];
    final knownIds = {for (final item in items) idOf(item)};
    items.addAll(page.items.where((item) => knownIds.add(idOf(item))));
    return PagedData._(
      items: items,
      totalItems: page.totalItems,
      hasNext: page.hasNext,
      loadedPages: page.page + 1,
      nextPage: page.page + 1,
    );
  }
}
