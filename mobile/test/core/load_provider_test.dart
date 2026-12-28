import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/core/load_provider.dart';
import 'package:sahabul/core/view_state.dart';

void main() {
  late _Numbers provider;
  setUp(() => provider = _Numbers());

  Future<void> loadWith(List<int> data) async {
    final loading = provider.load();
    provider.requests.last.complete(data);
    await loading;
  }

  test('FR-64: yükleniyor → veri, boş ve hata', () async {
    expect(provider.state, isA<LoadingState<List<int>>>());

    await loadWith([1]);
    expect(provider.data, [1]);

    await loadWith([]);
    expect(provider.state, isA<EmptyState<List<int>>>());

    final failing = provider.load();
    expect(provider.state, isA<LoadingState<List<int>>>());
    provider.requests.last.completeError(const ConnectionError());
    await failing;
    expect(provider.error, isA<ConnectionError>());
  });

  test('FR-64: hatadan sonra load yeniden dener', () async {
    provider.setError(const ServerError());

    final retry = provider.load();
    expect(provider.state, isA<LoadingState<List<int>>>());
    provider.requests.last.complete([2]);
    await retry;

    expect(provider.data, [2]);
  });

  test('FR-64: refresh sürerken ve başarısız olunca eski veri kalır', () async {
    await loadWith([1]);

    final refresh = provider.refresh();
    expect(provider.data, [1]);
    provider.requests.last.completeError(const ConnectionError());
    await refresh;

    expect(provider.data, [1]);
  });

  test('FR-64: refresh boş durumu da korur, yeni veriyi gösterir', () async {
    await loadWith([]);

    final refresh = provider.refresh();
    expect(provider.state, isA<EmptyState<List<int>>>());
    provider.requests.last.complete([3]);
    await refresh;

    expect(provider.data, [3]);
  });

  test('FR-64: hata durumunda refresh, load gibidir', () async {
    provider.setError(const ServerError());

    final refresh = provider.refresh();
    expect(provider.state, isA<LoadingState<List<int>>>());
    provider.requests.last.completeError(const ConnectionError());
    await refresh;

    expect(provider.error, isA<ConnectionError>());
  });

  test('FR-64: replacesData true ise başarısız refresh hataya geçer', () async {
    await loadWith([1]);
    provider.replaceOn = 'NOT_FOUND';

    final kept = provider.refresh();
    provider.requests.last.completeError(const ApiError(status: 409, code: 'CONFLICT'));
    await kept;
    expect(provider.data, [1]);

    final replaced = provider.refresh();
    provider.requests.last.completeError(const ApiError(status: 404, code: 'NOT_FOUND'));
    await replaced;
    expect((provider.error as ApiError).code, 'NOT_FOUND');
  });

  test('FR-64: setData ve setError süren isteğin cevabını geçersiz kılar', () async {
    await loadWith([1]);

    final beforeData = provider.refresh();
    provider.setData([2]);
    provider.requests.last.complete([1]);
    await beforeData;
    expect(provider.data, [2]);

    final beforeError = provider.refresh();
    provider.setError(const ServerError());
    provider.requests.last.complete([1]);
    await beforeError;
    expect(provider.error, isA<ServerError>());

    provider.setData([]);
    expect(provider.state, isA<EmptyState<List<int>>>());
  });

  test('FR-64: refresh sürerken ikinci refresh yeniden ister, onun cevabı kalır', () async {
    await loadWith([1]);

    final first = provider.refresh();
    final second = provider.refresh();
    expect(provider.requests, hasLength(3));
    provider.requests[2].complete([3]);
    provider.requests[1].complete([2]);
    await Future.wait([first, second]);

    expect(provider.data, [3]);
  });

  test("FR-64: eski load'un geç gelen cevabı ve hatası yok sayılır", () async {
    final oldData = provider.load();
    final oldError = provider.load();
    final latest = provider.load();
    provider.requests[2].complete([9]);
    provider.requests[0].complete([8]);
    provider.requests[1].completeError(const ServerError());
    await Future.wait([oldData, oldError, latest]);

    expect(provider.data, [9]);
  });

  test('FR-64: kapandıktan sonra gelen cevap yok sayılır', () async {
    final loading = provider.load();
    var notified = false;
    provider.addListener(() => notified = true);
    provider.dispose();
    provider.requests.last.complete([1]);
    await loading;

    expect(notified, isFalse);
    expect(provider.state, isA<LoadingState<List<int>>>());
  });
}

class _Numbers extends LoadProvider<List<int>> {
  final requests = <Completer<List<int>>>[];
  String? replaceOn;

  List<int> get data => (state as DataState<List<int>>).data;
  AppError get error => (state as ErrorState<List<int>>).error;

  @override
  Future<List<int>> fetch() {
    requests.add(Completer());
    return requests.last.future;
  }

  @override
  bool replacesData(AppError error) => error is ApiError && error.code == replaceOn;
}
