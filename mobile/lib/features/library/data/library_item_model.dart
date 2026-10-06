/// موديل عنصر مكتبة.
class LibraryItem {
  const LibraryItem({
    required this.id,
    required this.title,
    required this.author,
    required this.kind,
    required this.availability,
    this.stage,
    this.subject,
    this.price,
    this.phone,
    this.image,
    required this.status,
    this.notes,
    this.isOwner = false,
  });

  final int id;
  final String title;
  final String author;
  final String kind; // book | memo | other
  final String availability; // borrow | sale | both
  final String? stage;
  final String? subject;
  final num? price;
  final String? phone;
  final String? image;
  final String status; // available | unavailable
  final String? notes;
  final bool isOwner;

  bool get isAvailable => status == 'available';

  String get kindLabel => switch (kind) {
        'memo' => 'مذكرة',
        'other' => 'أخرى',
        _ => 'كتاب',
      };

  String get availabilityLabel => switch (availability) {
        'sale' => 'للبيع',
        'both' => 'استعارة وبيع',
        _ => 'للاستعارة',
      };

  factory LibraryItem.fromJson(Map<String, dynamic> json) => LibraryItem(
        id: (json['id'] as num?)?.toInt() ?? 0,
        title: json['title']?.toString() ?? '',
        author: json['author']?.toString() ?? '',
        kind: json['kind']?.toString() ?? 'book',
        availability: json['availability']?.toString() ?? 'borrow',
        stage: json['stage']?.toString(),
        subject: json['subject']?.toString(),
        price: json['price'] as num?,
        phone: json['phone']?.toString(),
        image: json['image']?.toString(),
        status: json['status']?.toString() ?? 'available',
        notes: json['notes']?.toString(),
        isOwner: json['is_owner'] == true,
      );
}
