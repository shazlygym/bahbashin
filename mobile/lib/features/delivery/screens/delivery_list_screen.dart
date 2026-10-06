import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../../../core/widgets/states.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/delivery_order_model.dart';

/// قائمة طلبات الدليفري - وصلي لحد البيت.
class DeliveryListScreen extends StatefulWidget {
  const DeliveryListScreen({super.key});

  @override
  State<DeliveryListScreen> createState() => _DeliveryListScreenState();
}

class _DeliveryListScreenState extends State<DeliveryListScreen> {
  String? _status; // pending | accepted | on_the_way | delivered | cancelled | null = الكل

  @override
  Widget build(BuildContext context) {
    final bool loggedIn = AppState.I.isLoggedIn;

    return Scaffold(
      appBar: AppBar(title: const Text('الدليفري - وصلي لحد البيت')),
      floatingActionButton: loggedIn
          ? FloatingActionButton.extended(
              heroTag: 'delivery_form',
              onPressed: () async {
                await Navigator.pushNamed(context, '/delivery/form');
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('طلب جديد'),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            )
          : null,
      body: !loggedIn
          ? EmptyState(
              message: 'سجل دخول عشان تطلب توصيل من محلات القرية',
              icon: Icons.delivery_dining_rounded,
              actionLabel: 'تسجيل الدخول',
              onAction: () => Navigator.pushNamed(context, Routes.phoneLogin),
            )
          : Column(
              children: <Widget>[
                // فلتر الحالة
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
                          selected: _status == null,
                          onSelected: (bool s) => setState(() => _status = null),
                        ),
                      ),
                      for (final MapEntry<String, String> opt in StatusChip.deliveryLabels.entries)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text(opt.value),
                            selected: _status == opt.key,
                            onSelected: (bool s) =>
                                setState(() => _status = s ? opt.key : null),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: PagedListView<DeliveryOrder>(
                    key: ValueKey<String>('delivery_${_status ?? 'all'}'),
                    emptyMessage: 'مفيش طلبات لسه - ابدأ أول طلب',
                    emptyIcon: Icons.delivery_dining_rounded,
                    fetch: (int page) => ApiClient.I.getPaged(
                      '/delivery-orders',
                      query: _status == null ? null : <String, dynamic>{'status': _status},
                      page: page,
                    ),
                    fromJson: DeliveryOrder.fromJson,
                    itemBuilder: (BuildContext context, DeliveryOrder order) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _card(context, order),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _card(BuildContext context, DeliveryOrder order) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/delivery/detail', arguments: order.id),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              order.items,
              style: Theme.of(context).textTheme.titleMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            if (order.shopName != null && order.shopName!.isNotEmpty)
              Row(
                children: <Widget>[
                  const Icon(Icons.storefront_rounded,
                      size: 14, color: AppColors.secondary),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      order.shopName!,
                      style: Theme.of(context).textTheme.labelSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 3),
            Row(
              children: <Widget>[
                const Icon(Icons.location_on_rounded,
                    size: 14, color: AppColors.secondary),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    order.address,
                    style: Theme.of(context).textTheme.labelSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                StatusChip(
                  label: StatusChip.deliveryLabels[order.status] ?? order.status,
                  color: StatusChip.deliveryColors[order.status] ?? AppColors.info,
                  compact: true,
                ),
                const Spacer(),
                if (order.totalPrice != null) ...<Widget>[
                  Text(
                    Formatters.money(order.totalPrice),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.secondary,
                        ),
                  ),
                  const SizedBox(width: 10),
                ],
                Text(
                  Formatters.timeAgo(order.createdAt),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
