/// نتيجة قائمة مقسمة صفحات من السيرفر (Laravel paginator).
class PagedResult<T> {
  PagedResult({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int total;

  bool get hasMore => currentPage < lastPage;

  /// التحويل من استجابة Laravel: { data: [...], meta: {...} }
  factory PagedResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final List<dynamic> list = json['data'] as List<dynamic>? ?? <dynamic>[];
    final Map<String, dynamic> meta =
        (json['meta'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    return PagedResult<T>(
      items: list.whereType<Map<String, dynamic>>().map(fromJson).toList(),
      currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
      total: (meta['total'] as num?)?.toInt() ?? list.length,
    );
  }
}
