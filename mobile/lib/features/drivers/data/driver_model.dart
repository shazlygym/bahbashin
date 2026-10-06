/// موديل سواق.
class Driver {
  const Driver({
    required this.id,
    required this.name,
    required this.vehicleType,
    required this.phone,
    this.areas,
    this.description,
    this.priceNote,
  });

  final int id;
  final String name;
  final String vehicleType;
  final String phone;
  final String? areas;
  final String? description;
  final String? priceNote;

  factory Driver.fromJson(Map<String, dynamic> json) => Driver(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? '',
        vehicleType: json['vehicle_type']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        areas: json['areas']?.toString(),
        description: json['description']?.toString(),
        priceNote: json['price_note']?.toString(),
      );
}
