import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/contact_buttons.dart';
import '../../../core/widgets/states.dart';
import '../data/quran_teacher_model.dart';
import '../data/quran_teachers_repository.dart';

/// تفاصيل محفظ قرآن: البيانات + أزرار التواصل.
class QuranTeacherDetailScreen extends StatefulWidget {
  const QuranTeacherDetailScreen({super.key, required this.id});

  final int id;

  @override
  State<QuranTeacherDetailScreen> createState() => _QuranTeacherDetailScreenState();
}

class _QuranTeacherDetailScreenState extends State<QuranTeacherDetailScreen> {
  final QuranTeachersRepository _repo = QuranTeachersRepository();
  bool _loading = true;
  QuranTeacher? _teacher;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final QuranTeacher t = await _repo.getById(widget.id);
      if (!mounted) return;
      setState(() {
        _teacher = t;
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
      appBar: AppBar(title: const Text('تفاصيل المحفظي')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? ErrorRetry(message: _error, onRetry: _load)
              : _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final QuranTeacher t = _teacher!;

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
              child: Icon(
                t.gender == 'female' ? Icons.woman_rounded : Icons.man_rounded,
                color: AppColors.primary,
                size: 44,
              ),
            ),
            const SizedBox(height: 12),
            Text(t.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                t.typeLabel,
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
        Center(child: ContactButtons(phone: t.phone)),

        // المكان
        InfoRow(icon: Icons.location_on_rounded, label: 'المكان', value: t.place ?? ''),

        // ملاحظات
        if (t.notes != null && t.notes!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          Text('ملاحظات', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(t.notes!, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ],
    );
  }
}
