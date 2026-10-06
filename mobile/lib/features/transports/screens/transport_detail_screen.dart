import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/contact_buttons.dart';
import '../../../core/widgets/states.dart';
import '../data/transport_model.dart';
import '../data/transports_repository.dart';

/// تفاصيل خط مواصلات: الاتجاه + المواعيد + السعر + التواصل.
class TransportDetailScreen extends StatefulWidget {
  const TransportDetailScreen({super.key, required this.id});

  final int id;

  @override
  State<TransportDetailScreen> createState() => _TransportDetailScreenState();
}

class _TransportDetailScreenState extends State<TransportDetailScreen> {
  final TransportsRepository _repo = TransportsRepository();
  bool _loading = true;
  Transport? _item;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final Transport t = await _repo.getById(widget.id);
      if (!mounted) return;
      setState(() {
        _item = t;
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
        title: const Text('تفاصيل الخط'),
        actions: <Widget>[
          if (_item != null)
            IconButton(
              icon: const Icon(Icons.flag_rounded, size: 19),
              onPressed: () =>
                  showReportSheet(context, type: 'transport', id: _item!.id),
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
    final Transport t = _item!;
    final bool hasSchedule =
        t.times.isNotEmpty || (t.days != null && t.days!.isNotEmpty);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        // اسم الخط والاتجاه: من ← إلى
        Text(t.lineName, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                t.fromPlace,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Icon(
                Icons.arrow_back_rounded,
                size: 22,
                color: AppColors.primary,
              ),
            ),
            Expanded(
              child: Text(
                t.toPlace,
                textAlign: TextAlign.left,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ],
        ),

        if (t.price != null) ...<Widget>[
          const SizedBox(height: 10),
          Text(
            Formatters.money(t.price),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],

        // المواعيد
        if (hasSchedule) ...<Widget>[
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('المواعيد', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (t.times.isNotEmpty)
                    InfoRow(
                      icon: Icons.schedule_rounded,
                      label: 'التوقيت',
                      value: t.times,
                    ),
                  if (t.days != null && t.days!.isNotEmpty)
                    InfoRow(
                      icon: Icons.event_repeat_rounded,
                      label: 'الأيام',
                      value: t.days!,
                    ),
                ],
              ),
            ),
          ),
        ],

        if (t.notes != null && t.notes!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 18),
          Text('ملاحظات', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(t.notes!, style: Theme.of(context).textTheme.bodyLarge),
        ],

        const SizedBox(height: 24),

        // التواصل
        Center(child: ContactButtons(phone: t.phone)),
      ],
    );
  }
}
