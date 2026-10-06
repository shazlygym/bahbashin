import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/transport_model.dart';

/// قائمة خطوط المواصلات مع فلتر من / إلى.
class TransportsListScreen extends StatefulWidget {
  const TransportsListScreen({super.key});

  @override
  State<TransportsListScreen> createState() => _TransportsListScreenState();
}

class _TransportsListScreenState extends State<TransportsListScreen> {
  final TextEditingController _from = TextEditingController();
  final TextEditingController _to = TextEditingController();

  // الفلاتر المطبقة فعليًا (بتتغير عند الضغط على زر البحث).
  String _fromFilter = '';
  String _toFilter = '';

  void _applyFilters() {
    setState(() {
      _fromFilter = _from.text.trim();
      _toFilter = _to.text.trim();
    });
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المواصلات')),
      body: Column(
        children: <Widget>[
          // منطقة البحث: من / إلى
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _from,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'من',
                          prefixIcon: Icon(Icons.trip_origin_rounded, size: 18),
                        ),
                        onSubmitted: (_) => _applyFilters(),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.arrow_back_rounded,
                          size: 18, color: AppColors.primary),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _to,
                        textInputAction: TextInputAction.search,
                        decoration: const InputDecoration(
                          hintText: 'إلى',
                          prefixIcon: Icon(Icons.location_on_rounded, size: 18),
                        ),
                        onSubmitted: (_) => _applyFilters(),
                      ),
                    ),
                    IconButton(
                      onPressed: _applyFilters,
                      icon: const Icon(Icons.search_rounded),
                      tooltip: 'بحث',
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: PagedListView<Transport>(
              key: ValueKey<String>('transports-$_fromFilter-$_toFilter'),
              emptyMessage: 'مفيش خطوط مواصلات بهذه الفلاتر',
              emptyIcon: Icons.directions_bus_rounded,
              fetch: (int page) => ApiClient.I.getPaged(
                '/transports',
                query: <String, dynamic>{
                  if (_fromFilter.isNotEmpty) 'from': _fromFilter,
                  if (_toFilter.isNotEmpty) 'to': _toFilter,
                },
                page: page,
              ),
              fromJson: Transport.fromJson,
              itemBuilder: (BuildContext context, Transport t) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _lineCard(context, t),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _lineCard(BuildContext context, Transport t) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/transports/detail', arguments: t.id),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(t.lineName, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            // الاتجاه: من ← إلى
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(t.fromPlace,
                      style: Theme.of(context).textTheme.bodyMedium),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(Icons.arrow_back_rounded,
                      size: 17, color: AppColors.primary),
                ),
                Expanded(
                  child: Text(
                    t.toPlace,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                    textAlign: TextAlign.left,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // المواعيد
            if (t.times.isNotEmpty)
              Row(
                children: <Widget>[
                  const Icon(Icons.schedule_rounded,
                      size: 15, color: AppColors.accent),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(t.times,
                        style: Theme.of(context).textTheme.bodySmall),
                  ),
                ],
              ),
            const SizedBox(height: 8),
            // الأيام + السعر
            Row(
              children: <Widget>[
                if (t.days != null && t.days!.isNotEmpty)
                  StatusChip(label: t.days!, color: AppColors.primary, compact: true),
                const Spacer(),
                if (t.price != null)
                  Text(
                    Formatters.money(t.price),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
