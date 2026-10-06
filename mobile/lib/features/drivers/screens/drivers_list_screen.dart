import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../data/driver_model.dart';

/// قائمة السواقين مع فلتر نوع المركبة.
class DriversListScreen extends StatefulWidget {
  const DriversListScreen({super.key});

  @override
  State<DriversListScreen> createState() => _DriversListScreenState();
}

class _DriversListScreenState extends State<DriversListScreen> {
  String? _vehicleType; // null = الكل

  static const List<String> _vehicleTypes = <String>[
    'توك توك', 'سيارة خاصة', 'نقل بضائع',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('السواقين')),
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
                    selected: _vehicleType == null,
                    onSelected: (bool s) =>
                        setState(() => _vehicleType = s ? null : _vehicleType),
                  ),
                ),
                for (final String vt in _vehicleTypes)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(vt),
                      selected: _vehicleType == vt,
                      onSelected: (bool s) =>
                          setState(() => _vehicleType = s ? vt : null),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: PagedListView<Driver>(
              key: ValueKey<String>('drivers-$_vehicleType'),
              emptyMessage: 'مفيش سواقين بهذه الفلاتر',
              emptyIcon: Icons.local_taxi_rounded,
              fetch: (int page) => ApiClient.I.getPaged(
                '/drivers',
                query: <String, dynamic>{
                  if (_vehicleType != null) 'vehicle_type': _vehicleType,
                },
                page: page,
              ),
              fromJson: Driver.fromJson,
              itemBuilder: (BuildContext context, Driver dr) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _driverCard(context, dr),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _driverCard(BuildContext context, Driver dr) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/drivers/detail', arguments: dr.id),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: const Icon(
                Icons.local_taxi_rounded,
                color: AppColors.primary,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(dr.name, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    dr.vehicleType,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  if (dr.areas != null && dr.areas!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 5),
                    Row(
                      children: <Widget>[
                        const Icon(Icons.location_on_rounded,
                            size: 14, color: AppColors.secondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            dr.areas!,
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (dr.priceNote != null && dr.priceNote!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 3),
                    Row(
                      children: <Widget>[
                        const Icon(Icons.payments_rounded,
                            size: 14, color: AppColors.secondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            dr.priceNote!,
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
