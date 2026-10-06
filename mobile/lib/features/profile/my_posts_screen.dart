import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/providers/app_state.dart';
import '../../core/router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/paged_list_view.dart';

/// عنصر موحد لقائمة منشوراتي.
class _PostRow {
  const _PostRow({required this.id, required this.title, required this.subtitle, this.createdAt});

  final int id;
  final String title;
  final String subtitle;
  final String? createdAt;

  static _PostRow fromJson(Map<String, dynamic> json, String type) => _PostRow(
        id: (json['id'] as num?)?.toInt() ?? 0,
        title: switch (type) {
          'deaths' => (json['deceased_name'] ?? '').toString(),
          'delivery-orders' => (json['items'] ?? '').toString(),
          _ => (json['title'] ?? '').toString(),
        },
        subtitle: switch (type) {
          'ads' => (json['body'] ?? '').toString(),
          'delivery-orders' => (json['address'] ?? '').toString(),
          _ => (json['description'] ?? json['body'] ?? '').toString(),
        },
        createdAt: json['created_at']?.toString(),
      );
}

/// منشوراتي: كل محتوى المستخدم عبر الموديولز.
class MyPostsScreen extends StatefulWidget {
  const MyPostsScreen({super.key});

  @override
  State<MyPostsScreen> createState() => _MyPostsScreenState();
}

class _MyPostsScreenState extends State<MyPostsScreen> {
  String _type = 'ads';

  static const List<(String, String, IconData)> _types = <(String, String, IconData)>[
    ('ads', 'الإعلانات', Icons.campaign_rounded),
    ('lost-items', 'المفقودات', Icons.travel_explore_rounded),
    ('deaths', 'الوفيات', Icons.event_note_rounded),
    ('library-items', 'المكتبة', Icons.local_library_rounded),
    ('delivery-orders', 'طلبات الدليفري', Icons.delivery_dining_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    if (!AppState.I.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('منشوراتي')),
        body: EmptyState(
          message: 'سجل دخول الأول',
          icon: Icons.lock_rounded,
          actionLabel: 'تسجيل الدخول',
          onAction: () => Navigator.pushNamed(context, Routes.phoneLogin),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('منشوراتي')),
      body: Column(
        children: <Widget>[
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: <Widget>[
                for (final (String type, String label, IconData icon) in _types)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      avatar: Icon(icon, size: 16,
                          color: _type == type ? AppColors.primary : Theme.of(context).colorScheme.outline),
                      label: Text(label),
                      selected: _type == type,
                      onSelected: (bool selected) {
                        if (selected) setState(() => _type = type);
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: PagedListView<_PostRow>(
              key: ValueKey<String>(_type),
              emptyMessage: 'لسه منشورش حاجة هنا',
              fetch: (int page) => ApiClient.I.getPaged(
                '/auth/me/posts',
                query: <String, dynamic>{'type': _type},
                page: page,
              ),
              fromJson: (Map<String, dynamic> j) => _PostRow.fromJson(j, _type),
              itemBuilder: (BuildContext context, _PostRow post) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(post.title, style: Theme.of(context).textTheme.titleSmall),
                      if (post.subtitle.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(post.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                      if (post.createdAt != null) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          Formatters.timeAgo(post.createdAt),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
