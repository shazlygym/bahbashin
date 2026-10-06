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
import '../data/ad_model.dart';
import '../data/ad_repository.dart';

/// تفاصيل إعلان: معرض صور + بيانات + تواصل + تعديل/حذف للمالك.
class AdDetailScreen extends StatefulWidget {
  const AdDetailScreen({super.key, required this.id});

  final int id;

  @override
  State<AdDetailScreen> createState() => _AdDetailScreenState();
}

class _AdDetailScreenState extends State<AdDetailScreen> {
  final AdRepository _repo = AdRepository();
  final PageController _pageController = PageController();
  bool _loading = true;
  Ad? _ad;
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
      final Ad ad = await _repo.getById(widget.id);
      if (!mounted) return;
      setState(() {
        _ad = ad;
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
          if (_ad != null)
            IconButton(
              icon: const Icon(Icons.flag_rounded, size: 19),
              onPressed: () => showReportSheet(context, type: 'ad', id: _ad!.id),
              tooltip: 'إبلاغ',
            ),
          if (_ad != null && _ad!.isOwner) ...<Widget>[
            IconButton(
              icon: const Icon(Icons.edit_rounded, size: 20),
              onPressed: () async {
                await Navigator.pushNamed(context, '/ads/form', arguments: _ad!.id);
                _load();
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_rounded, size: 20, color: AppColors.danger),
              onPressed: () => _delete(context),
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

  Future<void> _delete(BuildContext context) async {
    final bool ok = await confirmDialog(
      context,
      title: 'حذف الإعلان',
      body: 'متأكد من حذف الإعلان نهائيًا؟',
      confirmLabel: 'حذف',
    );
    if (!ok || !context.mounted) return;

    try {
      await _repo.delete(_ad!.id);
      if (context.mounted) Navigator.pop(context);
    } on ApiException catch (e) {
      if (context.mounted) showAppSnack(context, e.message, error: true);
    }
  }

  Widget _buildContent(BuildContext context) {
    final Ad ad = _ad!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        // معرض الصور
        if (ad.images.isNotEmpty) ...<Widget>[
          SizedBox(
            height: 240,
            child: PageView.builder(
              controller: _pageController,
              itemCount: ad.images.length,
              onPageChanged: (int i) => setState(() => _imageIndex = i),
              itemBuilder: (BuildContext context, int i) =>
                  NetImage(url: ad.images[i].url, width: double.infinity, radius: 16),
            ),
          ),
          if (ad.images.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (int i = 0; i < ad.images.length; i++)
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

        // العنوان والسعر
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text(ad.title, style: Theme.of(context).textTheme.headlineSmall),
            ),
            if (ad.isFeatured)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  'مميز',
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondary,
                  ),
                ),
              ),
          ],
        ),

        if (ad.price != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            Formatters.money(ad.price),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],

        const SizedBox(height: 10),
        Text(
          '${Formatters.timeAgo(ad.createdAt)}'
          '${ad.place != null && ad.place!.isNotEmpty ? ' - ${ad.place}' : ''}'
          '${ad.categoryName != null ? ' - ${ad.categoryName}' : ''}',
          style: Theme.of(context).textTheme.labelMedium,
        ),

        const Divider(height: 30),
        Text(ad.body, style: Theme.of(context).textTheme.bodyLarge),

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
                      Text(ad.userName, style: Theme.of(context).textTheme.titleSmall),
                      if (ad.phone != null && ad.phone!.isNotEmpty)
                        Text(
                          ad.phone!,
                          textDirection: TextDirection.ltr,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                ContactButtons(phone: ad.phone, compact: true),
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
