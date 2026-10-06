import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/net_image.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/lost_item_model.dart';

/// قائمة المفقودات مع فلاتر النوع والصنف.
class LostItemsListScreen extends StatefulWidget {
  const LostItemsListScreen({super.key});

  @override
  State<LostItemsListScreen> createState() => _LostItemsListScreenState();
}

class _LostItemsListScreenState extends State<LostItemsListScreen> {
  String? _type; // lost | found | null = الكل
  String? _kind; // item | animal | null = الكل

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المفقودات')),
      floatingActionButton: AppState.I.isLoggedIn
          ? FloatingActionButton.extended(
              heroTag: 'lost_item_form',
              onPressed: () => Navigator.pushNamed(context, '/lost-items/form'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('إعلان جديد'),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            )
          : null,
      body: Column(
        children: <Widget>[
          // فلتر النوع: مفقود / معاين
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
                    onSelected: (bool s) => setState(() => _type = null),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: const Text('مفقود'),
                    selected: _type == 'lost',
                    onSelected: (bool s) => setState(() => _type = s ? 'lost' : null),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: const Text('معاين'),
                    selected: _type == 'found',
                    onSelected: (bool s) => setState(() => _type = s ? 'found' : null),
                  ),
                ),
              ],
            ),
          ),
          // فلتر الصنف: أشياء / حيوانات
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
                    selected: _kind == null,
                    onSelected: (bool s) => setState(() => _kind = null),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: const Text('أشياء'),
                    selected: _kind == 'item',
                    onSelected: (bool s) => setState(() => _kind = s ? 'item' : null),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: const Text('حيوانات'),
                    selected: _kind == 'animal',
                    onSelected: (bool s) => setState(() => _kind = s ? 'animal' : null),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PagedListView<LostItem>(
              key: ValueKey<String>('lost_${_type ?? 'all'}_${_kind ?? 'all'}'),
              emptyMessage: 'مفيش إعلانات هنا - كن أول واحد ينشر',
              emptyIcon: Icons.travel_explore_rounded,
              fetch: (int page) => ApiClient.I.getPaged(
                '/lost-items',
                query: <String, dynamic>{
                  if (_type != null) 'type': _type,
                  if (_kind != null) 'kind': _kind,
                },
                page: page,
              ),
              fromJson: LostItem.fromJson,
              itemBuilder: (BuildContext context, LostItem item) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _card(context, item),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, LostItem item) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/lost-items/detail', arguments: item.id),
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
            if (item.images.isNotEmpty)
              NetImage(url: item.images.first.url, width: 86, height: 86, radius: 12)
            else
              Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.travel_explore_rounded,
                    size: 30, color: AppColors.primary),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      StatusChip(
                        label: StatusChip.lostTypeLabels[item.type] ?? item.type,
                        color: StatusChip.lostTypeColors[item.type] ?? AppColors.info,
                        compact: true,
                      ),
                      const SizedBox(width: 8),
                      Text(_kindOf(item.kind), style: Theme.of(context).textTheme.labelSmall),
                      const Spacer(),
                      if (!item.isOpen)
                        const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: StatusChip(
                            label: 'مغلق',
                            color: AppColors.success,
                            compact: true,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      if (item.place != null && item.place!.isNotEmpty) ...<Widget>[
                        Icon(Icons.location_on_rounded,
                            size: 13, color: Theme.of(context).colorScheme.outline),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            item.place!,
                            style: Theme.of(context).textTheme.labelSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      const Spacer(),
                      Text(
                        Formatters.timeAgo(item.createdAt),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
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

  String _kindOf(String kind) => kind == 'animal' ? 'حيوان' : 'شيء';
}
