/// موديل خط مواصلات.
class Transport {
  const Transport({
    required this.id,
    required this.lineName,
    required this.fromPlace,
    required this.toPlace,
    required this.times,
    this.days,
    this.price,
    this.phone,
    this.notes,
  });

  final int id;
  final String lineName;
  final String fromPlace;
  final String toPlace;
  final String times;
  final String? days;
  final num? price;
  final String? phone;
  final String? notes;

  factory Transport.fromJson(Map<String, dynamic> json) => Transport(
        id: (json['id'] as num?)?.toInt() ?? 0,
        lineName: json['line_name']?.toString() ?? '',
        fromPlace: json['from_place']?.toString() ?? '',
        toPlace: json['to_place']?.toString() ?? '',
        times: json['times']?.toString() ?? '',
        days: json['days']?.toString(),
        price: json['price'] as num?,
        phone: json['phone']?.toString(),
        notes: json['notes']?.toString(),
      );
}
