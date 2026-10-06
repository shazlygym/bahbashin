import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/net_image.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../../../core/widgets/rating_stars.dart';
import '../data/craftsman_model.dart';

/// قائمة الحرفيين مع فلتر حرفة وترتيب بالتقييم.
class CraftsmenListScreen extends StatefulWidget {
  const CraftsmenListScreen({super.key});

  @override
  State<CraftsmenListScreen> createState() => _CraftsmenListScreenState();
}

class _CraftsmenListScreenState extends State<CraftsmenListScreen> {
  bool _sortByRating = false;
  int? _selectedCatIndex;

  static const List<String> _crafts = <String>[
    'سباك', 'كهربائي', 'حداد', 'نجار', 'مبيض', 'ألوميتال', 'صيانة أجهزة',
  ];

  @override
  Widget build(BuildContext context) {
    final int cat = _selectedCatIndex ?? -1;

    return Scaffold(
      appBar: AppBar(title: const Text('الحرفيين')),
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
                    selected: cat == -1,
                    onSelected: (bool s) =>
                        setState(() => _selectedCatIndex = s ? null : _selectedCatIndex),
                  ),
                ),
                for (int i = 0; i < _crafts.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(_crafts[i]),
                      selected: cat == i,
                      onSelected: (bool s) =>
                          setState(() => _selectedCatIndex = s ? i : null),
                    ),
                  ),
              ],
            ),
          ),
          // ترتيب بالتقييم
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Row(
              children: <Widget>[
                const Icon(Icons.star_rounded, size: 17, color: AppColors.secondary),
                const SizedBox(width: 6),
                const Expanded(child: Text('الأعلى تقييمًا الأول')),
                Switch(
                  value: _sortByRating,
                  onChanged: (bool v) => setState(() => _sortByRating = v),
                  activeThumbColor: AppColors.primary,
                ),
              ],
            ),
          ),
          Expanded(
            child: PagedListView<Craftsman>(
              key: ValueKey<String>('craftsman-$cat-$_sortByRating'),
              emptyMessage: 'مفيش حرفيين بهذه الفلاتر',
              emptyIcon: Icons.handyman_rounded,
              fetch: (int page) => ApiClient.I.getPaged(
                '/craftsmen',
                query: <String, dynamic>{
                  if (cat >= 0) 'craft': _crafts[cat],
                  if (_sortByRating) 'sort': 'rating',
                },
                page: page,
              ),
              fromJson: Craftsman.fromJson,
              itemBuilder: (BuildContext context, Craftsman c) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _craftCard(context, c),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _craftCard(BuildContext context, Craftsman c) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/craftsmen/detail', arguments: c.id),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: <Widget>[
            NetImage(url: c.image, width: 60, height: 60, radius: 99),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(c.name, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    c.craft,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: <Widget>[
                      RatingStars(value: c.ratingAvg, size: 15, showValue: true),
                      const SizedBox(width: 6),
                      Text(
                        '(${c.ratingsCount} تقييم)',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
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
