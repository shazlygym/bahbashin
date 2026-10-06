import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/contact_buttons.dart';
import '../../../core/widgets/net_image.dart';
import '../../../core/widgets/states.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/lost_item_model.dart';
import '../data/lost_items_repository.dart';

/// تفاصيل إعلان مفقودات: معرض صور + بيانات + تواصل + إغلاق/تعديل/حذف للمالك.
class LostItemDetailScreen extends StatefulWidget {
  const LostItemDetailScreen({super.key, required this.id});

  final int id;

  @override
  State<LostItemDetailScreen> createState() => _LostItemDetailScreenState();
}

class _LostItemDetailScreenState extends State<LostItemDetailScreen> {
  final LostItemsRepository _repo = LostItemsRepository();
  final PageController _pageController = PageController();
  bool _loading = true;
  LostItem? _item;
  String _error = '';
  int _imageIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final LostItem item = await _repo.getById(widget.id);
      if (!mounted) return;
      setState(() {
        _item = item;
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
      appBar: AppBar(
        title: const Text('تفاصيل الإعلان'),
        actions: <Widget>[
          if (_item != null)
            IconButton(
              icon: const Icon(Icons.flag_rounded, size: 19),
              onPressed: () => showReportSheet(context, type: 'lost_item', id: _item!.id),
              tooltip: 'إبلاغ',
            ),
          if (_item != null && _item!.isOwner) ...<Widget>[
            if (_item!.isOpen)
              IconButton(
                icon: const Icon(Icons.check_circle_rounded, size: 20, color: AppColors.success),
                onPressed: _close,
                tooltip: 'إغلاق الإعلان',
              ),
            IconButton(
              icon: const Icon(Icons.edit_rounded, size: 20),
              onPressed: () async {
                await Navigator.pushNamed(context, '/lost-items/form', arguments: _item!.id);
                _load();
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_rounded, size: 20, color: AppColors.danger),
              onPressed: _delete,
            ),
          ],
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? ErrorRetry(message: _error, onRetry: _load)
              : _buildContent(context),
    );
  }

  Future<void> _close() async {
    final bool ok = await confirmDialog(
      context,
      title: 'إغلاق الإعلان',
      body: 'متأكد من إغلاق الإعلان؟ مش هيظهر تاني للمستخدمين الجدد.',
      confirmLabel: 'إغلاق',
    );
    if (!ok || !context.mounted) return;

    try {
      await _repo.close(_item!.id);
      if (!mounted) return;
      showAppSnack(context, 'تم إغلاق الإعلان');
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      showAppSnack(context, e.message, error: true);
    }
  }

  Future<void> _delete() async {
    final bool ok = await confirmDialog(
      context,
      title: 'حذف الإعلان',
      body: 'متأكد من حذف الإعلان نهائيًا؟',
      confirmLabel: 'حذف',
    );
    if (!ok || !mounted) return;

    try {
      await _repo.delete(_item!.id);
      if (mounted) Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) showAppSnack(context, e.message, error: true);
    }
  }

  Widget _buildContent(BuildContext context) {
    final LostItem item = _item!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        // معرض الصور
        if (item.images.isNotEmpty) ...<Widget>[
          SizedBox(
            height: 240,
            child: PageView.builder(
              controller: _pageController,
              itemCount: item.images.length,
              onPageChanged: (int i) => setState(() => _imageIndex = i),
              itemBuilder: (BuildContext context, int i) =>
                  NetImage(url: item.images[i].url, width: double.infinity, radius: 16),
            ),
          ),
          if (item.images.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (int i = 0; i < item.images.length; i++)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _imageIndex
                            ? AppColors.primary
                            : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 18),
        ],

        // العنوان وحالة الإعلان
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text(item.title, style: Theme.of(context).textTheme.headlineSmall),
            ),
            const SizedBox(width: 8),
            StatusChip(
              label: StatusChip.lostTypeLabels[item.type] ?? item.type,
              color: StatusChip.lostTypeColors[item.type] ?? AppColors.info,
            ),
            const SizedBox(width: 6),
            StatusChip(
              label: item.kind == 'animal' ? 'حيوان' : 'شيء',
              color: AppColors.accent,
            ),
          ],
        ),

        if (!item.isOpen) ...<Widget>[
          const SizedBox(height: 10),
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: StatusChip(label: 'مغلق', color: AppColors.success),
          ),
        ],

        const SizedBox(height: 10),
        Text(
          '${Formatters.timeAgo(item.createdAt)}'
          '${item.place != null && item.place!.isNotEmpty ? ' - ${item.place}' : ''}',
          style: Theme.of(context).textTheme.labelMedium,
        ),

        if (item.lostDate != null && item.lostDate!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              const Icon(Icons.calendar_month_rounded, size: 17, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                'تاريخ: ${Formatters.simpleDate(item.lostDate)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ],

        const Divider(height: 30),
        Text(item.description, style: Theme.of(context).textTheme.bodyLarge),

        const SizedBox(height: 24),

        // التواصل
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                const Icon(Icons.person_rounded, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (item.userName.isNotEmpty)
                        Text(item.userName, style: Theme.of(context).textTheme.titleSmall),
                      if (item.phone != null && item.phone!.isNotEmpty)
                        Text(
                          item.phone!,
                          textDirection: TextDirection.ltr,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                ContactButtons(phone: item.phone, compact: true),
              ],
            ),
          ),
        ),

        if (!AppState.I.isLoggedIn) ...<Widget>[
          const SizedBox(height: 14),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pushNamed(context, Routes.phoneLogin),
              child: const Text('سجل دخول للتواصل والإبلاغ'),
            ),
          ),
        ],
      ],
    );
  }
}
