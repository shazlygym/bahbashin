import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/net_image.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../data/ad_model.dart';
import '../data/ad_repository.dart';

/// قائمة الإعلانات مع فلتر تصنيفات.
class AdsListScreen extends StatefulWidget {
  const AdsListScreen({super.key});

  @override
  State<AdsListScreen> createState() => _AdsListScreenState();
}

class _AdsListScreenState extends State<AdsListScreen> {
  final AdRepository _repo = AdRepository();
  List<AdCategory> _categories = <AdCategory>[];
  int? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final List<AdCategory> cats = await _repo.getCategories();
      if (!mounted) return;
      setState(() => _categories = cats);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعلانات')),
      floatingActionButton: AppState.I.isLoggedIn
          ? FloatingActionButton.extended(
              heroTag: 'ad_form',
              onPressed: () => Navigator.pushNamed(context, '/ads/form'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('إعلان جديد'),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            )
          : null,
      body: Column(
        children: <Widget>[
          // فلتر التصنيفات
          if (_categories.isNotEmpty)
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
                      selected: _selectedCategory == null,
                      onSelected: (bool s) => setState(() => _selectedCategory = null),
                    ),
                  ),
                  for (final AdCategory cat in _categories)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(cat.name),
                        selected: _selectedCategory == cat.id,
                        onSelected: (bool s) =>
                            setState(() => _selectedCategory = s ? cat.id : null),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: PagedListView<Ad>(
              key: ValueKey<int?>(_selectedCategory),
              emptyMessage: 'مفيش إعلانات هنا - كن أول واحد ينشر',
              emptyIcon: Icons.campaign_rounded,
              fetch: (int page) => ApiClient.I.getPaged(
                '/ads',
                query: _selectedCategory == null
                    ? null
                    : <String, dynamic>{'category_id': _selectedCategory},
                page: page,
              ),
              fromJson: Ad.fromJson,
              itemBuilder: (BuildContext context, Ad ad) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _adCard(context, ad),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _adCard(BuildContext context, Ad ad) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/ads/detail', arguments: ad.id),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            NetImage(
              url: ad.images.isNotEmpty ? ad.images.first.url : null,
              width: 86,
              height: 86,
              radius: 12,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          ad.title,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (ad.isFeatured)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Text(
                            'مميز',
                            style: TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.secondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ad.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      if (ad.price != null) ...<Widget>[
                        Text(
                          Formatters.money(ad.price),
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: AppColors.secondary,
                              ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      if (ad.categoryName != null)
                        Text(ad.categoryName!, style: Theme.of(context).textTheme.labelSmall),
                      const Spacer(),
                      Text(Formatters.timeAgo(ad.createdAt),
                          style: Theme.of(context).textTheme.labelSmall),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
