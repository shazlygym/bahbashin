import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/constants/services_registry.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/net_image.dart';

/// نتيجة بحث عامة.
class SearchHit {
  const SearchHit({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.route,
    this.image,
    this.icon,
  });

  final int id;
  final String title;
  final String subtitle;
  final String route;
  final String? image;
  final IconData? icon;
}

/// البحث الشامل في كل خدمات القرية.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _q = TextEditingController();
  bool _loading = false;
  String? _error;
  final Map<String, List<SearchHit>> _results = <String, List<SearchHit>>{};

  Future<void> _search() async {
    final String term = _q.text.trim();
    if (term.length < 2) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final Map<String, dynamic> res = await ApiClient.I.get(
        '/search',
        query: <String, dynamic>{'q': term},
      );
      if (!mounted) return;

      setState(() {
        _results
          ..clear()
          ..addAll(_parse(res));
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'حصلت مشكلة في البحث، حاول تاني';
        _loading = false;
      });
    }
  }

  Map<String, List<SearchHit>> _parse(Map<String, dynamic> res) {
    List<SearchHit> hits(String key, {IconData? icon, String Function(Map<String, dynamic>)? subtitleBuilder}) {
      return ((res[key] as List<dynamic>?) ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map((Map<String, dynamic> j) => SearchHit(
                id: (j['id'] as num).toInt(),
                title: (j['name'] ?? j['title'] ?? j['line_name'] ?? '').toString(),
                subtitle: subtitleBuilder?.call(j) ?? '',
                route: _routeFor(key, (j['id'] as num).toInt()),
                image: j['image']?.toString(),
                icon: icon,
              ))
          .toList();
    }

    return <String, List<SearchHit>>{
      'quran_teachers': hits('quran_teachers', icon: Icons.menu_book_rounded,
          subtitleBuilder: (Map<String, dynamic> j) => (j['place'] ?? 'معلم قرآن').toString()),
      'doctors': hits('doctors', icon: Icons.medical_services_rounded,
          subtitleBuilder: (Map<String, dynamic> j) => (j['specialty'] ?? '').toString()),
      'craftsmen': hits('craftsmen', icon: Icons.handyman_rounded,
          subtitleBuilder: (Map<String, dynamic> j) => (j['craft'] ?? '').toString()),
      'drivers': hits('drivers', icon: Icons.local_taxi_rounded,
          subtitleBuilder: (Map<String, dynamic> j) => (j['vehicle_type'] ?? '').toString()),
      'shops': hits('shops', icon: Icons.storefront_rounded,
          subtitleBuilder: (Map<String, dynamic> j) => (j['address'] ?? 'محل').toString()),
      'transports': hits('transports', icon: Icons.directions_bus_rounded,
          subtitleBuilder: (Map<String, dynamic> j) => '${j['from_place']} - ${j['to_place']}'),
      'news': hits('news', icon: Icons.newspaper_rounded,
          subtitleBuilder: (Map<String, dynamic> j) => 'خبر'),
      'ads': hits('ads', icon: Icons.campaign_rounded,
          subtitleBuilder: (Map<String, dynamic> j) => 'إعلان'),
    };
  }

  String _routeFor(String key, int id) {
    final AppService? service = serviceByKey(key);

    if (service?.detailRoute == null) return service?.listRoute ?? '/shell';
    return '${service!.detailRoute!.split('/').take(2).join('/')}/detail';
  }

  @override
  Widget build(BuildContext context) {
    final int totalResults = _results.values.fold<int>(0, (int s, List<SearchHit> l) => s + l.length);

    return Scaffold(
      appBar: AppBar(
        title: const Text('البحث'),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              controller: _q,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'ابحث عن دكتور، سباك، محل...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: _search,
                ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? EmptyState(message: _error!, icon: Icons.error_outline_rounded)
                    : totalResults == 0 && _results.isNotEmpty
                        ? const EmptyState(
                            message: 'مفيش نتائج للبحث ده',
                            icon: Icons.search_off_rounded,
                          )
                        : _results.isEmpty
                            ? const EmptyState(
                                message: 'اكتب حرفين على الأقل وابحث في خدمات القرية كلها',
                                icon: Icons.search_rounded,
                              )
                            : ListView(
                                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                                children: <Widget>[
                                  for (final MapEntry<String, List<SearchHit>> group in _results.entries)
                                    if (group.value.isNotEmpty) ...<Widget>[
                                      Padding(
                                        padding: const EdgeInsets.only(top: 12, bottom: 8),
                                        child: Text(
                                          _groupTitle(group.key),
                                          style: Theme.of(context).textTheme.titleMedium,
                                        ),
                                      ),
                                      ...group.value.map(_hitTile),
                                    ],
                                ],
                              ),
          ),
        ],
      ),
    );
  }

  String _groupTitle(String key) => switch (key) {
        'quran_teachers' => 'محفظي القرآن',
        'doctors' => 'الأطباء',
        'craftsmen' => 'الحرفيين',
        'drivers' => 'السواقين',
        'shops' => 'المحلات',
        'transports' => 'المواصلات',
        'news' => 'الأخبار',
        'ads' => 'الإعلانات',
        _ => key,
      };

  Widget _hitTile(SearchHit hit) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.pushNamed(context, hit.route, arguments: hit.id),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Row(
              children: <Widget>[
                NetImage(url: hit.image, width: 44, height: 44, radius: 10),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        hit.title,
                        style: Theme.of(context).textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (hit.subtitle.isNotEmpty)
                        Text(hit.subtitle, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_left_rounded,
                  color: Theme.of(context).colorScheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
