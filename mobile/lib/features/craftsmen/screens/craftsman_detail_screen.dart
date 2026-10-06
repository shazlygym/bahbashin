import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/contact_buttons.dart';
import '../../../core/widgets/net_image.dart';
import '../../../core/widgets/rating_stars.dart';
import '../../../core/widgets/states.dart';
import '../data/craftsman_model.dart';
import '../data/craftsman_repository.dart';

/// تفاصيل حرفي: بيانات + تقييمات + إضافة/تعديل تقييم.
class CraftsmanDetailScreen extends StatefulWidget {
  const CraftsmanDetailScreen({super.key, required this.id});

  final int id;

  @override
  State<CraftsmanDetailScreen> createState() => _CraftsmanDetailScreenState();
}

class _CraftsmanDetailScreenState extends State<CraftsmanDetailScreen> {
  final CraftsmanRepository _repo = CraftsmanRepository();
  bool _loading = true;
  Craftsman? _craftsman;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final Craftsman c = await _repo.getById(widget.id);
      if (!mounted) return;
      setState(() {
        _craftsman = c;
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
      appBar: AppBar(title: const Text('تفاصيل الحرفي')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? ErrorRetry(message: _error, onRetry: _load)
              : _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final Craftsman c = _craftsman!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        // الهيدر
        Column(
          children: <Widget>[
            NetImage(url: c.image, width: 88, height: 88, radius: 99),
            const SizedBox(height: 12),
            Text(c.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                c.craft,
                style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
            ),
            const SizedBox(height: 8),
            RatingStars(value: c.ratingAvg, size: 22, showValue: true),
            const SizedBox(height: 4),
            Text(
              '${c.ratingsCount} تقييم',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),

        const SizedBox(height: 20),

        // التواصل
        Center(child: ContactButtons(phone: c.phone)),
        const SizedBox(height: 18),

        // التقييم الشخصي
        if (AppState.I.isLoggedIn)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.rate_review_rounded, size: 20, color: AppColors.secondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      c.myRating != null
                          ? 'تقييمك: ${c.myRating!.stars} من 5'
                          : 'لم تقيّم ده الحرفي بعد',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => _rateDialog(context),
                    child: Text(c.myRating != null ? 'تعديل تقييمك' : 'قيّم'),
                  ),
                ],
              ),
            ),
          ),

        if (c.description != null && c.description!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          Text('عن الشغل', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(c.description!, style: Theme.of(context).textTheme.bodyLarge),
        ],

        if (c.address != null && c.address!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              const Icon(Icons.location_on_rounded, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(c.address!, style: Theme.of(context).textTheme.bodyMedium)),
            ],
          ),
        ],

        // التقييمات
        if (c.ratings.isNotEmpty) ...<Widget>[
          const SizedBox(height: 24),
          Text('آخر التقييمات', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          for (final CraftsmanRating r in c.ratings)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Icon(Icons.person_rounded, size: 16, color: AppColors.accent),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(r.userName,
                              style: Theme.of(context).textTheme.titleSmall),
                        ),
                        RatingStars(value: r.stars.toDouble(), size: 14),
                      ],
                    ),
                    if (r.comment != null && r.comment!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(r.comment!, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ),
        ],

        if (!AppState.I.isLoggedIn) ...<Widget>[
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pushNamed(context, Routes.phoneLogin),
              child: const Text('سجل دخول لتقييم الحرفي'),
            ),
          ),
        ],
      ],
    );
  }

  void _rateDialog(BuildContext context) {
    int stars = _craftsman?.myRating?.stars ?? 5;
    final TextEditingController comment =
        TextEditingController(text: _craftsman?.myRating?.comment ?? '');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => StatefulBuilder(
        builder: (BuildContext context, void Function(void Function()) setState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              20 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'تقييم ${_craftsman!.name}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Center(
                  child: RatingStars(
                    value: stars.toDouble(),
                    size: 38,
                    onChanged: (int v) => setState(() => stars = v),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: comment,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'تعليقك (اختياري)'),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      try {
                        await _repo.rate(
                          _craftsman!.id,
                          stars: stars,
                          comment: comment.text.trim(),
                        );
                        if (!sheetContext.mounted) return;
                        Navigator.pop(sheetContext);
                        showAppSnack(context, 'شكرًا لتقييمك');
                        _load();
                      } on ApiException catch (e) {
                        if (sheetContext.mounted) {
                          showAppSnack(sheetContext, e.message, error: true);
                        }
                      }
                    },
                    child: const Text('إرسال التقييم'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
