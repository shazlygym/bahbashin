import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../data/quran_teacher_model.dart';

/// قائمة محفظي القرآن مع فلتر النوع ونوع الخدمة.
class QuranTeachersListScreen extends StatefulWidget {
  const QuranTeachersListScreen({super.key});

  @override
  State<QuranTeachersListScreen> createState() => _QuranTeachersListScreenState();
}

class _QuranTeachersListScreenState extends State<QuranTeachersListScreen> {
  String? _gender; // male | female | null (الكل)
  String? _type; // teacher | hafiz | null (الكل)

  static const Map<String, String> _genders = <String, String>{
    'male': 'معلمين',
    'female': 'معلمات',
  };

  static const Map<String, String> _types = <String, String>{
    'teacher': 'معلم تحفيظ',
    'hafiz': 'حافظ',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('محفظي القرآن')),
      body: Column(
        children: <Widget>[
          // فلتر النوع: معلمين / معلمات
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
                    selected: _gender == null,
                    onSelected: (bool s) => setState(() => _gender = s ? null : _gender),
                  ),
                ),
                for (final MapEntry<String, String> e in _genders.entries)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(e.value),
                      selected: _gender == e.key,
                      onSelected: (bool s) =>
                          setState(() => _gender = s ? e.key : null),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          // فلتر الخدمة: معلم تحفيظ / حافظ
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
                    selected: _type == null,
                    onSelected: (bool s) => setState(() => _type = s ? null : _type),
                  ),
                ),
                for (final MapEntry<String, String> e in _types.entries)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(e.value),
                      selected: _type == e.key,
                      onSelected: (bool s) =>
                          setState(() => _type = s ? e.key : null),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: PagedListView<QuranTeacher>(
              key: ValueKey<String>('quran-teachers-$_gender-$_type'),
              emptyMessage: 'مفيش محفظي قرآن بهذه الفلاتر',
              emptyIcon: Icons.menu_book_rounded,
              fetch: (int page) => ApiClient.I.getPaged(
                '/quran-teachers',
                query: <String, dynamic>{
                  if (_gender != null) 'gender': _gender,
                  if (_type != null) 'type': _type,
                },
                page: page,
              ),
              fromJson: QuranTeacher.fromJson,
              itemBuilder: (BuildContext context, QuranTeacher t) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _teacherCard(context, t),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _teacherCard(BuildContext context, QuranTeacher t) {
    return GestureDetector(
      onTap: () =>
          Navigator.pushNamed(context, '/quran-teachers/detail', arguments: t.id),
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
              child: Icon(
                t.gender == 'female' ? Icons.woman_rounded : Icons.man_rounded,
                color: AppColors.primary,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(t.name, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    t.typeLabel,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  if (t.place != null && t.place!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 5),
                    Row(
                      children: <Widget>[
                        const Icon(Icons.location_on_rounded,
                            size: 14, color: AppColors.secondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            t.place!,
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
