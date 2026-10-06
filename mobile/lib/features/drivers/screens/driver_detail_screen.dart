import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/contact_buttons.dart';
import '../../../core/widgets/states.dart';
import '../data/driver_model.dart';
import '../data/drivers_repository.dart';

/// تفاصيل سواق: البيانات + أزرار التواصل + إمكانية الإبلاغ.
class DriverDetailScreen extends StatefulWidget {
  const DriverDetailScreen({super.key, required this.id});

  final int id;

  @override
  State<DriverDetailScreen> createState() => _DriverDetailScreenState();
}

class _DriverDetailScreenState extends State<DriverDetailScreen> {
  final DriversRepository _repo = DriversRepository();
  bool _loading = true;
  Driver? _driver;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final Driver dr = await _repo.getById(widget.id);
      if (!mounted) return;
      setState(() {
        _driver = dr;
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
        title: const Text('تفاصيل السواق'),
        actions: <Widget>[
          if (_driver != null)
            IconButton(
              onPressed: () =>
                  showReportSheet(context, type: 'driver', id: _driver!.id),
              icon: const Icon(Icons.flag_rounded),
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
    final Driver dr = _driver!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        // الهيدر
        Column(
          children: <Widget>[
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: const Icon(
                Icons.local_taxi_rounded,
                color: AppColors.primary,
                size: 44,
              ),
            ),
            const SizedBox(height: 12),
            Text(dr.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                dr.vehicleType,
                style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // التواصل
        Center(child: ContactButtons(phone: dr.phone)),

        // البيانات
        InfoRow(
          icon: Icons.location_on_rounded,
          label: 'المناطق',
          value: dr.areas ?? '',
        ),
        InfoRow(
          icon: Icons.payments_rounded,
          label: 'الأجرة',
          value: dr.priceNote ?? '',
        ),

        // الوصف
        if (dr.description != null && dr.description!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          Text('عن الخدمة', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(dr.description!, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ],
    );
  }
}
