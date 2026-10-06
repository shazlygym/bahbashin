import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/contact_buttons.dart';
import '../../../core/widgets/net_image.dart';
import '../../../core/widgets/states.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/shop_model.dart';
import '../data/shops_repository.dart';

/// تفاصيل محل: البيانات + التواصل + الإبلاغ.
class ShopDetailScreen extends StatefulWidget {
  const ShopDetailScreen({super.key, required this.id});

  final int id;

  @override
  State<ShopDetailScreen> createState() => _ShopDetailScreenState();
}

class _ShopDetailScreenState extends State<ShopDetailScreen> {
  final ShopsRepository _repo = ShopsRepository();
  bool _loading = true;
  Shop? _shop;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final Shop shop = await _repo.getById(widget.id);
      if (!mounted) return;
      setState(() {
        _shop = shop;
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
        title: const Text('تفاصيل المحل'),
        actions: <Widget>[
          if (_shop != null)
            IconButton(
              icon: const Icon(Icons.flag_rounded, size: 19),
              onPressed: () => showReportSheet(context, type: 'shop', id: _shop!.id),
              tooltip: 'إبلاغ',
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? ErrorRetry(message: _error, onRetry: _load)
              : _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final Shop shop = _shop!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            if (shop.image != null && shop.image!.isNotEmpty)
              NetImage(url: shop.image, width: 88, height: 88, radius: 16)
            else
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.storefront_rounded,
                    color: AppColors.primary, size: 34),
              ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(shop.name, style: Theme.of(context).textTheme.titleLarge),
                  if (shop.categoryName != null &&
                      shop.categoryName!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 8),
                    StatusChip(label: shop.categoryName!, color: AppColors.accent),
                  ],
                  if (shop.phone.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      shop.phone,
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),

        const Divider(height: 30),

        InfoRow(icon: Icons.person_rounded, label: 'صاحب المحل', value: shop.ownerName ?? ''),
        InfoRow(icon: Icons.location_on_rounded, label: 'العنوان', value: shop.address ?? ''),

        if (shop.description != null && shop.description!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          Text('عن المحل', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(shop.description!, style: Theme.of(context).textTheme.bodyLarge),
        ],

        const SizedBox(height: 24),

        // التواصل
        Center(child: ContactButtons(phone: shop.phone)),
      ],
    );
  }
}
