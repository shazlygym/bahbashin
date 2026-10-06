import '../../../../core/api/attachment_info.dart';

/// موديل إعلان.
class Ad {
  const Ad({
    required this.id,
    required this.title,
    required this.body,
    this.price,
    this.phone,
    this.place,
    this.isFeatured = false,
    this.categoryId,
    this.categoryName,
    this.images = const <AttachmentInfo>[],
    this.userName = '',
    this.isOwner = false,
    this.createdAt,
  });

  final int id;
  final String title;
  final String body;
  final num? price;
  final String? phone;
  final String? place;
  final bool isFeatured;
  final int? categoryId;
  final String? categoryName;
  final List<AttachmentInfo> images;
  final String userName;
  final bool isOwner;
  final String? createdAt;

  factory Ad.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? category = json['category'] as Map<String, dynamic>?;
    final Map<String, dynamic>? user = json['user'] as Map<String, dynamic>?;

    return Ad(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      price: json['price'] as num?,
      phone: json['phone']?.toString(),
      place: json['place']?.toString(),
      isFeatured: json['is_featured'] == true,
      categoryId: (json['category_id'] as num?)?.toInt() ?? (category?['id'] as num?)?.toInt(),
      categoryName: category?['name']?.toString(),
      images: ((json['images'] as List<dynamic>?) ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(AttachmentInfo.fromJson)
          .toList(),
      userName: user?['name']?.toString() ?? '',
      isOwner: json['is_owner'] == true,
      createdAt: json['created_at']?.toString(),
    );
  }
}

/// تصنيف إعلانات.
class AdCategory {
  const AdCategory({required this.id, required this.name});

  final int id;
  final String name;

  factory AdCategory.fromJson(Map<String, dynamic> json) => AdCategory(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? '',
      );
}
