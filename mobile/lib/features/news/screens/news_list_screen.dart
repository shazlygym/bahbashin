import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../../../core/widgets/net_image.dart';
import '../data/news_model.dart';

/// قائمة الأخبار (تاب الأخبار + المسار /news).
/// embedded=true يخفي الـ AppBar (لما يكون جوه الشل).
class NewsListScreen extends StatefulWidget {
  const NewsListScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  @override
  Widget build(BuildContext context) {
    final bool isAdmin = AppState.I.isAdmin;

    final Widget list = PagedListView<News>(
      emptyMessage: 'لسه مفيش أخبار',
      emptyIcon: Icons.newspaper_rounded,
      fetch: (int page) => ApiClient.I.getPaged('/news', page: page),
      fromJson: News.fromJson,
      itemBuilder: (BuildContext context, News news) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: _newsCard(context, news),
      ),
    );

    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(title: const Text('الأخبار')),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              heroTag: 'news_form',
              onPressed: () => Navigator.pushNamed(context, '/news/form'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('خبر جديد'),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            )
          : null,
      body: list,
    );
  }

  Widget _newsCard(BuildContext context, News news) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/news/detail', arguments: news.id),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            NetImage(url: news.image, width: 110, height: 110, radius: 0),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (news.isPinned)
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text(
                          'مثبت',
                          style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                    Text(
                      news.title,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${Formatters.timeAgo(news.publishedAt ?? news.createdAt)} - ${news.views} مشاهدة',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
