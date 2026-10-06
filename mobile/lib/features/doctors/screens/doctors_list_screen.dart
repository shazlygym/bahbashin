import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../data/doctor_model.dart';

/// قائمة الأطباء مع فلتر التخصص.
class DoctorsListScreen extends StatefulWidget {
  const DoctorsListScreen({super.key});

  @override
  State<DoctorsListScreen> createState() => _DoctorsListScreenState();
}

class _DoctorsListScreenState extends State<DoctorsListScreen> {
  String? _specialty; // null = الكل

  static const List<String> _specialties = <String>[
    'باطنة', 'أسنان', 'نساء وتوليد', 'أطفال', 'عظام', 'عيون',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأطباء')),
      body: Column(
        children: <Widget>[
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: const Text('الكل'),
                    selected: _specialty == null,
                    onSelected: (bool s) =>
                        setState(() => _specialty = s ? null : _specialty),
                  ),
                ),
                for (final String sp in _specialties)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(sp),
                      selected: _specialty == sp,
                      onSelected: (bool s) =>
                          setState(() => _specialty = s ? sp : null),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: PagedListView<Doctor>(
              key: ValueKey<String>('doctors-$_specialty'),
              emptyMessage: 'مفيش أطباء بهذا التخصص',
              emptyIcon: Icons.medical_services_rounded,
              fetch: (int page) => ApiClient.I.getPaged(
                '/doctors',
                query: <String, dynamic>{
                  if (_specialty != null) 'specialty': _specialty,
                },
                page: page,
              ),
              fromJson: Doctor.fromJson,
              itemBuilder: (BuildContext context, Doctor d) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _doctorCard(context, d),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _doctorCard(BuildContext context, Doctor d) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/doctors/detail', arguments: d.id),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: const Icon(
                Icons.medical_services_rounded,
                color: AppColors.primary,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(d.name, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    d.specialty,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  if (d.clinicName != null && d.clinicName!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 5),
                    Row(
                      children: <Widget>[
                        const Icon(Icons.local_hospital_rounded,
                            size: 14, color: AppColors.secondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            d.clinicName!,
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_left_rounded,
              color: Theme.of(context).colorScheme.outline,
            ),
          ],
        ),
      ),
    );
  }
}
