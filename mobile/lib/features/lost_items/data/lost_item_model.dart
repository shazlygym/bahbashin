import '../../../../core/api/attachment_info.dart';

/// موديل مفقود.
class LostItem {
  const LostItem({
    required this.id,
    required this.type,
    required this.kind,
    required this.title,
    required this.description,
    this.place,
    this.lostDate,
    this.phone,
    required this.status,
    this.images = const <AttachmentInfo>[],
    this.userName = '',
    this.isOwner = false,
    this.createdAt,
  });

  final int id;
  final String type; // lost | found
  final String kind; // item | animal
  final String title;
  final String description;
  final String? place;
  final String? lostDate; // Y-m-d
  final String? phone;
  final String status; // open | closed
  final List<AttachmentInfo> images;
  final String userName;
  final bool isOwner;
  final String? createdAt;

  bool get isLost => type == 'lost';
  bool get isOpen => status == 'open';

  factory LostItem.fromJson(Map<String, dynamic> json) => LostItem(
        id: (json['id'] as num?)?.toInt() ?? 0,
        type: json['type']?.toString() ?? 'lost',
        kind: json['kind']?.toString() ?? 'item',
        title: json['title']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        place: json['place']?.toString(),
        lostDate: json['lost_date']?.toString(),
        phone: json['phone']?.toString(),
        status: json['status']?.toString() ?? 'open',
        images: ((json['images'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(AttachmentInfo.fromJson)
            .toList(),
        userName: ((json['user'] as Map<String, dynamic>?)?['name'])?.toString() ?? '',
        isOwner: json['is_owner'] == true,
        createdAt: json['created_at']?.toString(),
      );
}
