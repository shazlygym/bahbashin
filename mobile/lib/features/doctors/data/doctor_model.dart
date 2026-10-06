/// موديل طبيب.
class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.phone,
    this.clinicName,
    this.address,
    this.appointmentNote,
  });

  final int id;
  final String name;
  final String specialty;
  final String phone;
  final String? clinicName;
  final String? address;
  final String? appointmentNote;

  factory Doctor.fromJson(Map<String, dynamic> json) => Doctor(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? '',
        specialty: json['specialty']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        clinicName: json['clinic_name']?.toString(),
        address: json['address']?.toString(),
        appointmentNote: json['appointment_note']?.toString(),
      );
}
