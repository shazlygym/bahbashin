import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/constants/services_registry.dart';
import '../../core/router.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/section_title.dart';
import '../ads/data/ad_model.dart';
import '../deaths/data/death_model.dart';
import '../news/data/news_model.dart';
import 'widgets/ad_card_mini.dart';
import 'widgets/death_card_mini.dart';
import 'widgets/home_header.dart';
import 'widgets/news_card_mini.dart';
import 'widgets/service_grid_item.dart';

/// الشاشة الرئيسية: هيدر متدرج + بحث عائم + شبكة الخدمات + آخر المحتوى.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  List<News> _news = <News>[];
  List<Death> _deaths = <Death>[];
  List<Ad> _ads = <Ad>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final Map<String, dynamic> res = await ApiClient.I.get('/home');
      if (!mounted) return;
      setState(() {
        _news = ((res['news'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(News.fromJson)
            .toList();
        _deaths = ((res['deaths'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(Death.fromJson)
            .toList();
        _ads = ((res['ads'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(Ad.fromJson)
            .toList();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: <Widget>[
            const HomeHeader(),

            // البحث العائم
            SliverToBoxAdapter(
              child: Transform.translate(
                offset: const Offset(0, -26),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(context, Routes.search),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Theme.of(context).dividerColor),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.07),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.search_rounded,
                              color: Theme.of(context).colorScheme.outline, size: 22),
                          const SizedBox(width: 10),
                          Text(
                            'ابحث في خدمات القرية...',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // شبكة الخدمات (3 أعمدة)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.92,
                ),
                itemCount: appServices.length,
                itemBuilder: (BuildContext context, int i) =>
                    ServiceGridItem(service: appServices[i]),
              ),
            ),

            // آخر الأخبار
            if (!_loading && _news.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 0, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SectionTitle(
                        title: 'آخر الأخبار',
                        actionLabel: 'عرض الكل',
                        onAction: () => Navigator.pushNamed(context, '/news'),
                      ),
                      SizedBox(
                        height: 150,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _news.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (BuildContext context, int i) =>
                              NewsCardMini(news: _news[i]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // وفيات القرية
            if (!_loading && _deaths.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SectionTitle(
                        title: 'وفيات القرية',
                        actionLabel: 'عرض الكل',
                        onAction: () => Navigator.pushNamed(context, '/deaths'),
                      ),
                      ..._deaths.take(3).map(
                            (Death d) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: DeathCardMini(death: d),
                            ),
                          ),
                    ],
                  ),
                ),
              ),

            // إعلانات حديثة
            if (!_loading && _ads.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 0, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SectionTitle(
                        title: 'إعلانات حديثة',
                        actionLabel: 'عرض الكل',
                        onAction: () => Navigator.pushNamed(context, '/ads'),
                      ),
                      SizedBox(
                        height: 190,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _ads.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (BuildContext context, int i) =>
                              AdCardMini(ad: _ads[i]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            if (_loading)
              const SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),

            if (!_loading && _news.isEmpty && _ads.isEmpty && _deaths.isEmpty)
              const SliverToBoxAdapter(
                child: EmptyState(
                  message: 'لسه مفيش محتوى - جرب تحدث الصفحة',
                  icon: Icons.hourglass_empty_rounded,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
