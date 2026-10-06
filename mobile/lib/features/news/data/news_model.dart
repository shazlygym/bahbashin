/// موديل خبر.
class News {
  const News({
    required this.id,
    required this.title,
    required this.body,
    this.image,
    this.isPinned = false,
    this.views = 0,
    this.authorName = '',
    this.publishedAt,
    this.createdAt,
  });

  final int id;
  final String title;
  final String body;
  final String? image;
  final bool isPinned;
  final int views;
  final String authorName;
  final String? publishedAt;
  final String? createdAt;

  factory News.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? author =
        json['author'] as Map<String, dynamic>?;

    return News(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      image: json['image']?.toString(),
      isPinned: json['is_pinned'] == true,
      views: (json['views'] as num?)?.toInt() ?? 0,
      authorName: author?['name']?.toString() ?? '',
      publishedAt: json['published_at']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
