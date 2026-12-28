/// Sayfalı listenin bir sayfası.
class PageResult<T> {
  const PageResult({
    required this.items,
    required this.page,
    required this.size,
    required this.totalItems,
    required this.hasNext,
  });

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemFromJson,
  ) => PageResult(
    items: [for (final item in json['items'] as List) itemFromJson(item as Map<String, dynamic>)],
    page: json['page'] as int,
    size: json['size'] as int,
    totalItems: json['totalItems'] as int,
    hasNext: json['hasNext'] as bool,
  );

  final List<T> items;
  final int page;
  final int size;
  final int totalItems;
  final bool hasNext;
}
