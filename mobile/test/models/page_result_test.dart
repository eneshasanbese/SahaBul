import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/models/page_result.dart';

void main() {
  test('sayfalı cevap okunur', () {
    final page = PageResult.fromJson({
      'items': [
        {'id': 7},
        {'id': 9},
      ],
      'page': 1,
      'size': 20,
      'totalItems': 42,
      'hasNext': true,
    }, (json) => json['id'] as int);

    expect(page.items, [7, 9]);
    expect(page.page, 1);
    expect(page.size, 20);
    expect(page.totalItems, 42);
    expect(page.hasNext, isTrue);
  });

  test('boş items boş liste olur', () {
    final page = PageResult.fromJson({
      'items': <dynamic>[],
      'page': 0,
      'size': 20,
      'totalItems': 0,
      'hasNext': false,
    }, (json) => json['id'] as int);

    expect(page.items, isEmpty);
    expect(page.hasNext, isFalse);
  });

  test('beklenmeyen veri sunucu hatasıdır', () {
    final page = {'items': <dynamic>[], 'page': 0, 'size': 20, 'totalItems': 0, 'hasNext': false};
    for (final json in <dynamic>[
      null,
      <dynamic>[],
      {...page, 'items': null},
      {...page, 'totalItems': '0'},
      {...page, 'hasNext': null},
    ]) {
      expect(
        () => PageResult.fromJson(json, (item) => item),
        throwsA(isA<ServerError>()),
        reason: '$json',
      );
    }
  });
}
