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
import '../data/library_item_model.dart';
import '../data/library_repository.dart';

/// تفاصيل عنصر المكتبة الخدمية.
class LibraryItemDetailScreen extends StatefulWidget {
  const LibraryItemDetailScreen({super.key, required this.id});

  final int id;

  @override
  State<LibraryItemDetailScreen> createState() => _LibraryItemDetailScreenState();
}

class _LibraryItemDetailScreenState extends State<LibraryItemDetailScreen> {
  final LibraryRepository _repo = LibraryRepository();
  bool _loading = true;
  LibraryItem? _item;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final LibraryItem item = await _repo.getById(widget.id);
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
        title: const Text('تفاصيل الكتاب'),
        actions: <Widget>[
          if (_item != null)
            IconButton(
              icon: const Icon(Icons.flag_rounded, size: 19),
              onPressed: () => showReportSheet(context, type: 'library_item', id: _item!.id),
              tooltip: 'إبلاغ',
            ),
          if (_item != null && _item!.isOwner) ...<Widget>[
            IconButton(
              icon: const Icon(Icons.edit_rounded, size: 20),
              onPressed: () async {
                await Navigator.pushNamed(context, '/library/form', arguments: _item!.id);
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

  Future<void> _delete() async {
    final bool ok = await confirmDialog(
      context,
      title: 'حذف الكتاب',
      body: 'متأكد من حذف الكتاب نهائيًا؟',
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
    final LibraryItem item = _item!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        // صورة الغلاف أو أيقونة
        if (item.image != null && item.image!.isNotEmpty)
          NetImage(url: item.image, width: double.infinity, height: 220, radius: 16)
        else
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.menu_book_rounded, size: 56, color: AppColors.accent),
          ),

        const SizedBox(height: 18),

        // العنوان والشرائط
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text(item.title, style: Theme.of(context).textTheme.headlineSmall),
            ),
            const SizedBox(width: 8),
            StatusChip(label: item.kindLabel, color: AppColors.secondary),
            const SizedBox(width: 6),
            StatusChip(
              label: item.availabilityLabel,
              color: AppColors.accent,
            ),
          ],
        ),

        const SizedBox(height: 10),
        StatusChip(
          label: StatusChip.lostTypeLabels[item.status] ?? item.status,
          color: StatusChip.lostTypeColors[item.status] ?? AppColors.info,
        ),

        if (item.price != null) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            Formatters.money(item.price),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],

        const Divider(height: 30),

        if (item.stage != null && item.stage!.isNotEmpty)
          InfoRow(
            icon: Icons.school_rounded,
            label: 'المرحلة',
            value: item.stage!,
          ),
        if (item.subject != null && item.subject!.isNotEmpty)
          InfoRow(
            icon: Icons.subject_rounded,
            label: 'المادة',
            value: item.subject!,
          ),
        if (item.author.isNotEmpty)
          InfoRow(
            icon: Icons.person_rounded,
            label: 'المؤلف',
            value: item.author,
          ),
        if (item.phone != null && item.phone!.isNotEmpty)
          InfoRow(
            icon: Icons.phone_rounded,
            label: 'رقم التواصل',
            value: item.phone!,
          ),

        if (item.notes != null && item.notes!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          Text('ملاحظات', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(item.notes!, style: Theme.of(context).textTheme.bodyLarge),
        ],

        if (item.phone != null && item.phone!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 22),
          ContactButtons(phone: item.phone),
        ],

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
