import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/actions.dart';
import '../../../core/widgets/net_image.dart';
import '../../../core/widgets/states.dart';
import '../data/news_model.dart';
import '../data/news_repository.dart';

/// تفاصيل خبر.
class NewsDetailScreen extends StatefulWidget {
  const NewsDetailScreen({super.key, required this.id});

  final int id;

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  final NewsRepository _repo = NewsRepository();
  bool _loading = true;
  News? _news;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    try {
      final News news = await _repo.getById(widget.id);
      if (!mounted) return;
      setState(() {
        _news = news;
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
        title: const Text('تفاصيل الخبر'),
        actions: <Widget>[
          if (_news != null && AppState.I.isAdmin) ...<Widget>[
            IconButton(
              icon: const Icon(Icons.edit_rounded, size: 20),
              onPressed: () async {
                await Navigator.pushNamed(context, '/news/form', arguments: _news!.id);
                _load();
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_rounded, size: 20, color: AppColors.danger),
              onPressed: () async {
                final bool ok = await confirmDialog(
                  context,
                  title: 'حذف الخبر',
                  body: 'متأكد من حذف الخبر؟',
                  confirmLabel: 'حذف',
                );
                if (!ok || !context.mounted) return;
                try {
                  await _repo.delete(_news!.id);
                  if (context.mounted) Navigator.pop(context);
                } on ApiException catch (e) {
                  if (context.mounted) showAppSnack(context, e.message, error: true);
                }
              },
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

  Widget _buildContent(BuildContext context) {
    final News news = _news!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        if (news.image != null && news.image!.isNotEmpty)
          NetImage(url: news.image, width: double.infinity, height: 200, radius: 16),
        const SizedBox(height: 18),
        Text(news.title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            const Icon(Icons.person_rounded, size: 15, color: AppColors.accent),
            const SizedBox(width: 5),
            Text(news.authorName, style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(width: 14),
            const Icon(Icons.schedule_rounded, size: 15, color: AppColors.accent),
            const SizedBox(width: 5),
            Text(
              Formatters.dateTime(news.publishedAt ?? news.createdAt),
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const Spacer(),
            const Icon(Icons.visibility_rounded, size: 15, color: AppColors.accent),
            const SizedBox(width: 4),
            Text('${news.views}', style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
        const Divider(height: 30),
        Text(news.body, style: Theme.of(context).textTheme.bodyLarge),

        const SizedBox(height: 30),
        Center(
          child: OutlinedButton.icon(
            onPressed: () => showReportSheet(context, type: 'news', id: news.id),
            icon: const Icon(Icons.flag_rounded, size: 17),
            label: const Text('الإبلاغ عن الخبر'),
          ),
        ),
      ],
    );
  }
}
