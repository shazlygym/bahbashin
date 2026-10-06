/// موديل وفاة.
class Death {
  const Death({
    required this.id,
    required this.deceasedName,
    this.age,
    this.deathDate,
    this.funeralTime,
    this.funeralMosque,
    this.burialPlace,
    this.condolencePlace,
    this.condolenceFrom,
    this.condolenceTo,
    this.familyNote,
    this.notes,
    this.isOwner = false,
    this.createdAt,
  });

  final int id;
  final String deceasedName;
  final int? age;
  final String? deathDate; // Y-m-d
  final String? funeralTime;
  final String? funeralMosque;
  final String? burialPlace;
  final String? condolencePlace;
  final String? condolenceFrom; // Y-m-d
  final String? condolenceTo; // Y-m-d
  final String? familyNote;
  final String? notes;
  final bool isOwner;
  final String? createdAt;

  factory Death.fromJson(Map<String, dynamic> json) => Death(
        id: (json['id'] as num?)?.toInt() ?? 0,
        deceasedName: json['deceased_name']?.toString() ?? '',
        age: (json['age'] as num?)?.toInt(),
        deathDate: json['death_date']?.toString(),
        funeralTime: json['funeral_time']?.toString(),
        funeralMosque: json['funeral_mosque']?.toString(),
        burialPlace: json['burial_place']?.toString(),
        condolencePlace: json['condolence_place']?.toString(),
        condolenceFrom: json['condolence_from']?.toString(),
        condolenceTo: json['condolence_to']?.toString(),
        familyNote: json['family_note']?.toString(),
        notes: json['notes']?.toString(),
        isOwner: json['is_owner'] == true,
        createdAt: json['created_at']?.toString(),
      );
}
