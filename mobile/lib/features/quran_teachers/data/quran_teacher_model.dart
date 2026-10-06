/// موديل معلم قرآن.
class QuranTeacher {
  const QuranTeacher({
    required this.id,
    required this.name,
    required this.phone,
    required this.gender,
    required this.type,
    this.place,
    this.notes,
  });

  final int id;
  final String name;
  final String phone;
  final String gender; // male | female
  final String type; // teacher | hafiz
  final String? place;
  final String? notes;

  String get typeLabel => type == 'hafiz' ? 'حافظ' : 'معلم تحفيظ';

  factory QuranTeacher.fromJson(Map<String, dynamic> json) => QuranTeacher(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        gender: json['gender']?.toString() ?? 'male',
        type: json['type']?.toString() ?? 'teacher',
        place: json['place']?.toString(),
        notes: json['notes']?.toString(),
      );
}
