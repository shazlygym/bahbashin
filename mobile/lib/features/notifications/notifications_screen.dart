import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/providers/app_state.dart';
import '../../core/router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/states.dart';

class _NotificationItem {
  const _NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    this.readAt,
  });

  final String id;
  final String title;
  final String body;
  final String? readAt;

  bool get isUnread => readAt == null;

  factory _NotificationItem.fromJson(Map<String, dynamic> json) =>
      _NotificationItem(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        body: json['body']?.toString() ?? '',
        readAt: json['read_at']?.toString(),
      );
}

/// شاشة الإشعارات.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _loading = true;
  List<_NotificationItem> _items = <_NotificationItem>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!AppState.I.isLoggedIn) {
      setState(() => _loading = false);
      return;
    }

    try {
      final Map<String, dynamic> res = await ApiClient.I.get('/notifications');
      if (!mounted) return;
      setState(() {
        _items = ((res['data'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(_NotificationItem.fromJson)
            .toList();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _markAllRead() async {
    try {
      await ApiClient.I.post('/notifications/read-all');
      if (!mounted) return;
      setState(() {
        _items = _items
            .map((_NotificationItem n) => _NotificationItem(
                  id: n.id,
                  title: n.title,
                  body: n.body,
                  readAt: 'read',
                ))
            .toList();
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: <Widget>[
          if (_items.any((_NotificationItem n) => n.isUnread))
            TextButton(
              onPressed: _markAllRead,
              child: const Text('تعليم الكل'),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (!AppState.I.isLoggedIn) {
      return EmptyState(
        message: 'سجل دخول الأول عشان تشوف إشعاراتك',
        icon: Icons.notifications_off_rounded,
        actionLabel: 'تسجيل الدخول',
        onAction: () => Navigator.pushNamed(context, Routes.phoneLogin),
      );
    }

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_items.isEmpty) {
      return const EmptyState(
        message: 'مفيش إشعارات لسه',
        icon: Icons.notifications_none_rounded,
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: _items.length,
        itemBuilder: (BuildContext context, int i) {
          final _NotificationItem n = _items[i];

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: n.isUnread
                  ? AppColors.accent.withValues(alpha: 0.07)
                  : Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: n.isUnread
                    ? AppColors.accent.withValues(alpha: 0.35)
                    : Theme.of(context).dividerColor,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.notifications_rounded,
                      size: 18, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(n.title, style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 3),
                      Text(n.body, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
                if (n.isUnread)
                  Container(
                    width: 9,
                    height: 9,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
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
