/// موديل محل.
class Shop {
  const Shop({
    required this.id,
    required this.name,
    required this.phone,
    this.categoryId,
    this.categoryName,
    this.ownerName,
    this.address,
    this.description,
    this.image,
  });

  final int id;
  final String name;
  final String phone;
  final int? categoryId;
  final String? categoryName;
  final String? ownerName;
  final String? address;
  final String? description;
  final String? image;

  factory Shop.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? category = json['category'] as Map<String, dynamic>?;

    return Shop(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      categoryId: (json['shop_id'] as num?)?.toInt(),
      categoryName: category?['name']?.toString(),
      ownerName: json['owner_name']?.toString(),
      address: json['address']?.toString(),
      description: json['description']?.toString(),
      image: json['image']?.toString(),
    );
  }
}

/// تصنيف محلات.
class ShopCategory {
  const ShopCategory({required this.id, required this.name});

  final int id;
  final String name;

  factory ShopCategory.fromJson(Map<String, dynamic> json) => ShopCategory(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? '',
      );
}
