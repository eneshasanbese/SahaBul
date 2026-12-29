import 'dart:async';

import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/core/paged_provider.dart';
import 'package:sahabul/core/view_state.dart';
import 'package:sahabul/models/page_result.dart';

/// [from] dahil, [to] hariç.
List<int> range(int from, int to) => [for (var id = from; id < to; id++) id];

/// [NumbersProvider]'ın kaydı.
class NumberItem {
  const NumberItem(this.id, [this.text = '']);

  final int id;
  final String text;
}

/// 20'şer kayıtlık sayfa veren sahte backend.
class NumbersProvider extends PagedProvider<NumberItem> {
  NumbersProvider(int count) : server = [for (final id in range(0, count)) NumberItem(id)];

  List<NumberItem> server;
  bool offline = false;
  final requested = <int>[];
  Completer<void>? _gate;

  PagedData<NumberItem> get data => (state as DataState<PagedData<NumberItem>>).data;
  List<int> get ids => [for (final item in data.items) item.id];

  void deleteOnServer(Set<int> ids) => server.removeWhere((item) => ids.contains(item.id));

  /// [release]'e kadar başlayan istekler, dönen kapı açılana kadar bekler.
  Completer<void> hold() => _gate = Completer<void>();
  void release() => _gate = null;

  Future<void> loadAll() async {
    await load();
    await scrollToEnd();
  }

  Future<void> scrollToEnd() async {
    for (var page = 0; page < 10 && data.hasNext; page++) {
      await loadMore();
    }
  }

  @override
  Future<PageResult<NumberItem>> fetchPage(int page) async {
    requested.add(page);
    final failing = offline;
    final items = [...server];
    await _gate?.future;
    if (failing) throw const ConnectionError();
    return PageResult(
      items: items.skip(page * 20).take(20).toList(),
      page: page,
      size: 20,
      totalItems: items.length,
      hasNext: items.length > (page + 1) * 20,
    );
  }

  @override
  Object idOf(NumberItem item) => item.id;
}
