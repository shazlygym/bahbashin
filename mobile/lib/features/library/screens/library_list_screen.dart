import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/net_image.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/library_item_model.dart';

/// قائمة المكتبة الخدمية مع فلاتر النوع والتوفر.
class LibraryListScreen extends StatefulWidget {
  const LibraryListScreen({super.key});

  @override
  State<LibraryListScreen> createState() => _LibraryListScreenState();
}

class _LibraryListScreenState extends State<LibraryListScreen> {
  String? _kind; // book | memo | other | null = الكل
  String? _availability; // borrow | sale | null = الكل

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المكتبة الخدمية')),
      floatingActionButton: AppState.I.isLoggedIn
          ? FloatingActionButton.extended(
              heroTag: 'library_form',
              onPressed: () => Navigator.pushNamed(context, '/library/form'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة كتاب'),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            )
          : null,
      body: Column(
        children: <Widget>[
          // فلتر النوع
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
                    label: const Text('كتب'),
                    selected: _kind == 'book',
                    onSelected: (bool s) => setState(() => _kind = s ? 'book' : null),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: const Text('مذكرات'),
                    selected: _kind == 'memo',
                    onSelected: (bool s) => setState(() => _kind = s ? 'memo' : null),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: const Text('أخرى'),
                    selected: _kind == 'other',
                    onSelected: (bool s) => setState(() => _kind = s ? 'other' : null),
                  ),
                ),
              ],
            ),
          ),
          // فلتر التوفر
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
                    selected: _availability == null,
                    onSelected: (bool s) => setState(() => _availability = null),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: const Text('استعارة'),
                    selected: _availability == 'borrow',
                    onSelected: (bool s) => setState(() => _availability = s ? 'borrow' : null),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: const Text('بيع'),
                    selected: _availability == 'sale',
                    onSelected: (bool s) => setState(() => _availability = s ? 'sale' : null),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PagedListView<LibraryItem>(
              key: ValueKey<String>('library_${_kind ?? 'all'}_${_availability ?? 'all'}'),
              emptyMessage: 'المكتبة فاضية لسه - كن أول واحد يضيف',
              emptyIcon: Icons.menu_book_rounded,
              fetch: (int page) => ApiClient.I.getPaged(
                '/library-items',
                query: <String, dynamic>{
                  if (_kind != null) 'kind': _kind,
                  if (_availability != null) 'availability': _availability,
                },
                page: page,
              ),
              fromJson: LibraryItem.fromJson,
              itemBuilder: (BuildContext context, LibraryItem item) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _card(context, item),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, LibraryItem item) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/library/detail', arguments: item.id),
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
            if (item.image != null && item.image!.isNotEmpty)
              NetImage(url: item.image, width: 60, height: 60, radius: 12)
            else
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.menu_book_rounded, size: 26, color: AppColors.accent),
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
                  const SizedBox(height: 3),
                  Text(
                    <String>[
                      if (item.author.isNotEmpty) item.author,
                      if (item.stage != null && item.stage!.isNotEmpty) item.stage!,
                    ].join(' - '),
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Text(
                        item.availabilityLabel,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppColors.accent,
                              fontSize: 12.5,
                            ),
                      ),
                      const SizedBox(width: 8),
                      StatusChip(
                        label: StatusChip.lostTypeLabels[item.status] ?? item.status,
                        color: StatusChip.lostTypeColors[item.status] ?? AppColors.info,
                        compact: true,
                      ),
                      const Spacer(),
                      if (item.price != null)
                        Text(
                          Formatters.money(item.price),
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: AppColors.secondary,
                              ),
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
}
