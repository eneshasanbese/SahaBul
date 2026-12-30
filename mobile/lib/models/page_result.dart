import '../core/errors/app_error.dart';

/// Sayfalı listenin bir sayfası.
class PageResult<T> {
  const PageResult({
    required this.items,
    required this.page,
    required this.size,
    required this.totalItems,
    required this.hasNext,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory PageResult.fromJson(dynamic json, T Function(dynamic json) itemFromJson) =>
      switch (json) {
        {
          'items': final List<dynamic> items,
          'page': final int page,
          'size': final int size,
          'totalItems': final int totalItems,
          'hasNext': final bool hasNext,
        } =>
          PageResult(
            items: [for (final item in items) itemFromJson(item)],
            page: page,
            size: size,
            totalItems: totalItems,
            hasNext: hasNext,
          ),
        _ => throw const ServerError(),
      };

  final List<T> items;
  final int page;
  final int size;
  final int totalItems;
  final bool hasNext;
}
