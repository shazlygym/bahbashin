import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/contact_buttons.dart';
import '../../../core/widgets/states.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/delivery_order_model.dart';
import '../data/delivery_repository.dart';

/// تفاصيل طلب دليفري: الحالة + الطلب + بيانات التوصيل + التواصل.
class DeliveryDetailScreen extends StatefulWidget {
  const DeliveryDetailScreen({super.key, required this.id});

  final int id;

  @override
  State<DeliveryDetailScreen> createState() => _DeliveryDetailScreenState();
}

class _DeliveryDetailScreenState extends State<DeliveryDetailScreen> {
  final DeliveryRepository _repo = DeliveryRepository();
  bool _loading = true;
  DeliveryOrder? _order;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final DeliveryOrder order = await _repo.getById(widget.id);
      if (!mounted) return;
      setState(() {
        _order = order;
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

  bool get _canCancel =>
      _order != null && (_order!.status == 'pending' || _order!.status == 'accepted');

  Future<void> _cancel() async {
    final bool ok = await confirmDialog(
      context,
      title: 'إلغاء الطلب',
      body: 'إلغاء الطلب؟ مش هينفع ترجعه بعد الإلغاء.',
      confirmLabel: 'إلغاء الطلب',
    );
    if (!ok || !context.mounted) return;

    try {
      await _repo.cancel(_order!.id);
      if (!mounted) return;
      showAppSnack(context, 'تم إلغاء الطلب');
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      showAppSnack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الطلب'),
        actions: <Widget>[
          if (_canCancel)
            IconButton(
              icon: const Icon(Icons.cancel_rounded, size: 20, color: AppColors.danger),
              onPressed: _cancel,
              tooltip: 'إلغاء الطلب',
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
    final DeliveryOrder order = _order!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        // الحالة والتاريخ
        Row(
          children: <Widget>[
            StatusChip(
              label: StatusChip.deliveryLabels[order.status] ?? order.status,
              color: StatusChip.deliveryColors[order.status] ?? AppColors.info,
            ),
            const Spacer(),
            Text(
              Formatters.dateTime(order.createdAt),
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),

        if (order.totalPrice != null) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            Formatters.money(order.totalPrice),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],

        const SizedBox(height: 18),

        // الطلب
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(Icons.receipt_long_rounded,
                        size: 20, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text('الطلب', style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 10),
                Text(order.items, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // التوصيل
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(Icons.delivery_dining_rounded,
                        size: 20, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text('التوصيل', style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 8),
                if (order.shopName != null && order.shopName!.isNotEmpty)
                  InfoRow(
                    icon: Icons.storefront_rounded,
                    label: 'المحل',
                    value: order.shopName!,
                  ),
                InfoRow(
                  icon: Icons.location_on_rounded,
                  label: 'العنوان',
                  value: order.address,
                ),
                if (order.notes != null && order.notes!.isNotEmpty)
                  InfoRow(
                    icon: Icons.notes_rounded,
                    label: 'ملاحظات',
                    value: order.notes!,
                  ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),
        ContactButtons(phone: order.phone),
      ],
    );
  }
}
