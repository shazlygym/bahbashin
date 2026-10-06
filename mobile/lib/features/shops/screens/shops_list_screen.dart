import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/net_image.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../data/shop_model.dart';
import '../data/shops_repository.dart';

/// قائمة المحلات مع فلتر التصنيف.
class ShopsListScreen extends StatefulWidget {
  const ShopsListScreen({super.key});

  @override
  State<ShopsListScreen> createState() => _ShopsListScreenState();
}

class _ShopsListScreenState extends State<ShopsListScreen> {
  final ShopsRepository _repo = ShopsRepository();

  List<ShopCategory> _categories = <ShopCategory>[];
  bool _loadingCats = true;
  int? _categoryId;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final List<ShopCategory> cats = await _repo.getCategories();
      if (!mounted) return;
      setState(() {
        _categories = cats;
        _loadingCats = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingCats = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الخدمات والمحلات')),
      body: Column(
        children: <Widget>[
          SizedBox(
            height: 44,
            child: _loadingCats
                ? const SizedBox.shrink()
                : ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: ChoiceChip(
                          label: const Text('الكل'),
                          selected: _categoryId == null,
                          onSelected: (bool s) =>
                              setState(() => _categoryId = s ? null : _categoryId),
                        ),
                      ),
                      for (final ShopCategory c in _categories)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text(c.name),
                            selected: _categoryId == c.id,
                            onSelected: (bool s) =>
                                setState(() => _categoryId = s ? c.id : null),
                          ),
                        ),
                    ],
                  ),
          ),
          Expanded(
            child: PagedListView<Shop>(
              key: ValueKey<String>('shops-${_categoryId ?? 0}'),
              emptyMessage: 'مفيش محلات بهذا التصنيف',
              emptyIcon: Icons.storefront_rounded,
              fetch: (int page) => ApiClient.I.getPaged(
                '/shops',
                query: <String, dynamic>{
                  if (_categoryId != null) 'category_id': _categoryId,
                },
                page: page,
              ),
              fromJson: Shop.fromJson,
              itemBuilder: (BuildContext context, Shop shop) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _shopCard(context, shop),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shopCard(BuildContext context, Shop shop) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/shops/detail', arguments: shop.id),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: <Widget>[
            if (shop.image != null && shop.image!.isNotEmpty)
              NetImage(url: shop.image, width: 60, height: 60, radius: 12)
            else
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.storefront_rounded,
                    color: AppColors.primary, size: 26),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(shop.name, style: Theme.of(context).textTheme.titleMedium),
                  if (shop.categoryName != null &&
                      shop.categoryName!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      shop.categoryName!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                  if (shop.address != null && shop.address!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 5),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.location_on_rounded,
                          size: 14,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            shop.address!,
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
