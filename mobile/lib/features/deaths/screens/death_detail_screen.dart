import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/contact_buttons.dart';
import '../../../core/widgets/states.dart';
import '../data/death_model.dart';
import '../data/death_repository.dart';

/// تفاصيل وفاة (عرض هادئ ومحترم) + تعديل/حذف للمالك.
class DeathDetailScreen extends StatefulWidget {
  const DeathDetailScreen({super.key, required this.id});

  final int id;

  @override
  State<DeathDetailScreen> createState() => _DeathDetailScreenState();
}

class _DeathDetailScreenState extends State<DeathDetailScreen> {
  final DeathRepository _repo = DeathRepository();
  bool _loading = true;
  Death? _item;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final Death d = await _repo.getById(widget.id);
      if (!mounted) return;
      setState(() {
        _item = d;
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
        title: const Text('تفاصيل الوفاة'),
        actions: <Widget>[
          if (_item != null)
            IconButton(
              icon: const Icon(Icons.flag_rounded, size: 19),
              onPressed: () => showReportSheet(context, type: 'death', id: _item!.id),
              tooltip: 'إبلاغ',
            ),
          if (_item != null && _item!.isOwner) ...<Widget>[
            IconButton(
              icon: const Icon(Icons.edit_rounded, size: 20),
              onPressed: () async {
                await Navigator.pushNamed(context, '/deaths/form', arguments: _item!.id);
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
      body: 'متأكد من حذف إعلان الوفاة نهائيًا؟',
      confirmLabel: 'حذف',
    );
    if (!ok || !context.mounted) return;

    try {
      await _repo.delete(_item!.id);
      if (context.mounted) Navigator.pop(context);
    } on ApiException catch (e) {
      if (context.mounted) showAppSnack(context, e.message, error: true);
    }
  }

  Widget _buildContent(BuildContext context) {
    final Death d = _item!;

    final bool hasFuneral = _hasText(d.funeralTime) ||
        _hasText(d.funeralMosque) ||
        _hasText(d.burialPlace);
    final bool hasCondolence = _hasText(d.condolencePlace) ||
        _hasText(d.condolenceFrom) ||
        _hasText(d.condolenceTo);
    final String condolenceDates = <String>[
      if (_hasText(d.condolenceFrom)) Formatters.simpleDate(d.condolenceFrom),
      if (_hasText(d.condolenceTo)) Formatters.simpleDate(d.condolenceTo),
    ].join(' - ');

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: <Widget>[
        Center(
          child: Text(
            'إنا لله وإنا إليه راجعون',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            d.deceasedName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        if (d.age != null) ...<Widget>[
          const SizedBox(height: 6),
          Center(
            child: Text(
              'توفى عن عمر ${d.age} سنة',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],

        // الجنازة
        if (hasFuneral) ...<Widget>[
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('الجنازة', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (_hasText(d.funeralTime))
                    InfoRow(
                      icon: Icons.schedule_rounded,
                      label: 'الوقت',
                      value: d.funeralTime!,
                    ),
                  if (_hasText(d.funeralMosque))
                    InfoRow(
                      icon: Icons.mosque_rounded,
                      label: 'المسجد',
                      value: d.funeralMosque!,
                    ),
                  if (_hasText(d.burialPlace))
                    InfoRow(
                      icon: Icons.location_on_rounded,
                      label: 'مكان الدفن',
                      value: d.burialPlace!,
                    ),
                ],
              ),
            ),
          ),
        ],

        // العزاء
        if (hasCondolence) ...<Widget>[
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('العزاء', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (_hasText(d.condolencePlace))
                    InfoRow(
                      icon: Icons.home_rounded,
                      label: 'المكان',
                      value: d.condolencePlace!,
                    ),
                  if (condolenceDates.isNotEmpty)
                    InfoRow(
                      icon: Icons.date_range_rounded,
                      label: 'المواعيد',
                      value: condolenceDates,
                    ),
                ],
              ),
            ),
          ),
        ],

        if (_hasText(d.familyNote)) ...<Widget>[
          const SizedBox(height: 18),
          Text('بيان الأسرة', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(d.familyNote!, style: Theme.of(context).textTheme.bodyLarge),
        ],

        if (_hasText(d.notes)) ...<Widget>[
          const SizedBox(height: 18),
          Text('ملاحظات', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(d.notes!, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ],
    );
  }

  static bool _hasText(String? value) => value != null && value.trim().isNotEmpty;
}
