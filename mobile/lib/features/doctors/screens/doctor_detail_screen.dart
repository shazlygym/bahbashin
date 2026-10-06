import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/contact_buttons.dart';
import '../../../core/widgets/states.dart';
import '../data/doctor_model.dart';
import '../data/doctors_repository.dart';

/// تفاصيل طبيب: البيانات + المواعيد + أزرار التواصل.
class DoctorDetailScreen extends StatefulWidget {
  const DoctorDetailScreen({super.key, required this.id});

  final int id;

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  final DoctorsRepository _repo = DoctorsRepository();
  bool _loading = true;
  Doctor? _doctor;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final Doctor d = await _repo.getById(widget.id);
      if (!mounted) return;
      setState(() {
        _doctor = d;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل الطبيب')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? ErrorRetry(message: _error, onRetry: _load)
              : _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final Doctor d = _doctor!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        // الهيدر
        Column(
          children: <Widget>[
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: const Icon(
                Icons.medical_services_rounded,
                color: AppColors.primary,
                size: 44,
              ),
            ),
            const SizedBox(height: 12),
            Text(d.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                d.specialty,
                style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // التواصل
        Center(child: ContactButtons(phone: d.phone)),

        // بيانات العيادة
        InfoRow(
          icon: Icons.local_hospital_rounded,
          label: 'العيادة',
          value: d.clinicName ?? '',
        ),
        InfoRow(
          icon: Icons.location_on_rounded,
          label: 'العنوان',
          value: d.address ?? '',
        ),

        // مواعيد العيادة
        if (d.appointmentNote != null && d.appointmentNote!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(Icons.schedule_rounded, size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text('مواعيد العيادة', style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 8),
                Text(d.appointmentNote!, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
