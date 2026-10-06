/// مرفق صورة موحد (يرجع من /ads و /lost-items).
class AttachmentInfo {
  const AttachmentInfo({required this.id, required this.url});

  final int id;
  final String? url;

  factory AttachmentInfo.fromJson(Map<String, dynamic> json) => AttachmentInfo(
        id: (json['id'] as num?)?.toInt() ?? 0,
        url: json['url']?.toString(),
      );
}
