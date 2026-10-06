/// موديل طلب دليفري.
class DeliveryOrder {
  const DeliveryOrder({
    required this.id,
    required this.items,
    required this.address,
    required this.phone,
    required this.status,
    this.shopId,
    this.shopName,
    this.notes,
    this.totalPrice,
    this.createdAt,
  });

  final int id;
  final String items;
  final String address;
  final String phone;
  final String status; // pending | accepted | on_the_way | delivered | cancelled
  final int? shopId;
  final String? shopName;
  final String? notes;
  final num? totalPrice;
  final String? createdAt;

  factory DeliveryOrder.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? shop = json['shop'] as Map<String, dynamic>?;

    return DeliveryOrder(
      id: (json['id'] as num?)?.toInt() ?? 0,
      items: json['items']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      shopId: (json['shop_id'] as num?)?.toInt(),
      shopName: shop?['name']?.toString() ?? json['shop_name']?.toString(),
      notes: json['notes']?.toString(),
      totalPrice: json['total_price'] as num?,
      createdAt: json['created_at']?.toString(),
    );
  }
}
