import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/paged_result.dart';
import 'states.dart';

/// قائمة لانهائية موحدة: تحميل أولي + سحب للتحديث + تحميل صفحات تلقائي.
///
/// الاستخدام:
/// ```dart
/// PagedListView<AdModel>(
///   fetch: (page) => repo.getAds(page: page, filters: {...}),
///   fromJson: AdModel.fromJson,
///   itemBuilder: (context, ad) => AdCard(ad: ad),
/// )
/// ```
class PagedListView<T> extends StatefulWidget {
  const PagedListView({
    super.key,
    required this.fetch,
    required this.fromJson,
    required this.itemBuilder,
    this.padding = const EdgeInsets.only(bottom: 24),
    this.separator = const SizedBox(height: 12),
    this.scrollController,
    this.emptyMessage = 'مفيش عناصر لسه',
    this.emptyIcon = Icons.inbox_rounded,
  });

  final Future<Map<String, dynamic>> Function(int page) fetch;
  final T Function(Map<String, dynamic>) fromJson;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final EdgeInsetsGeometry padding;
  final Widget separator;
  final ScrollController? scrollController;
  final String emptyMessage;
  final IconData emptyIcon;

  @override
  State<PagedListView<T>> createState() => _PagedListViewState<T>();
}

class _PagedListViewState<T> extends State<PagedListView<T>> {
  final List<T> _items = <T>[];
  bool _loadingFirst = true;
  bool _loadingMore = false;
  bool _hasError = false;
  bool _hasMore = true;
  int _page = 1;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadFirst();
  }

  Future<void> _loadFirst() async {
    setState(() {
      _loadingFirst = true;
      _hasError = false;
    });

    try {
      final Map<String, dynamic> json = await widget.fetch(1);
      final PagedResult<T> result = PagedResult<T>.fromJson(json, widget.fromJson);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(result.items);
        _page = 1;
        _hasMore = result.hasMore;
        _loadingFirst = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _hasError = true;
        _loadingFirst = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'حدث خطأ غير متوقع';
        _hasError = true;
        _loadingFirst = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;

    setState(() => _loadingMore = true);

    try {
      final Map<String, dynamic> json = await widget.fetch(_page + 1);
      final PagedResult<T> result = PagedResult<T>.fromJson(json, widget.fromJson);
      if (!mounted) return;
      setState(() {
        _items.addAll(result.items);
        _page = result.currentPage;
        _hasMore = result.hasMore;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingFirst) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_hasError && _items.isEmpty) {
      return ErrorRetry(message: _error, onRetry: _loadFirst);
    }

    if (_items.isEmpty) {
      return EmptyState(message: widget.emptyMessage, icon: widget.emptyIcon);
    }

    return RefreshIndicator(
      onRefresh: _loadFirst,
      child: ListView.separated(
        controller: widget.scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: widget.padding,
        itemCount: _items.length + (_hasMore ? 1 : 0),
        separatorBuilder: (_, __) => widget.separator,
        itemBuilder: (BuildContext context, int index) {
          if (index >= _items.length) {
            // عنصر التحميل في آخر القائمة
            _scheduleLoadMore();
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
              ),
            );
          }
          return widget.itemBuilder(context, _items[index]);
        },
      ),
    );
  }

  void _scheduleLoadMore() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMore());
  }
}
