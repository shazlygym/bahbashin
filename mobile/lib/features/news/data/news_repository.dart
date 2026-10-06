
import 'package:dio/dio.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/api/paged_result.dart';
import 'news_model.dart';

/// مستودع الأخبار.
class NewsRepository {
  final ApiClient _api = ApiClient.I;

  Future<PagedResult<News>> getPaged({int page = 1, String? q}) async {
    final Map<String, dynamic> json = await _api.getPaged(
      '/news',
      query: q == null || q.isEmpty ? null : <String, dynamic>{'q': q},
      page: page,
    );
    return PagedResult<News>.fromJson(json, News.fromJson);
  }

  Future<News> getById(int id) async {
    final Map<String, dynamic> res = await _api.get('/news/$id');
    return News.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<News> create({
    required String title,
    required String body,
    bool isPinned = false,
    String? imagePath,
  }) async {
    final FormData form = FormData();
    form.fields.addAll(<MapEntry<String, String>>[
      MapEntry<String, String>('title', title),
      MapEntry<String, String>('body', body),
      MapEntry<String, String>('is_pinned', isPinned ? '1' : '0'),
    ]);
    if (imagePath != null) {
      form.files.add(
        MapEntry<String, MultipartFile>('image', await MultipartFile.fromFile(imagePath)),
      );
    }

    final Map<String, dynamic> res = await _api.postForm('/news', form);
    return News.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> update(
    int id, {
    required String title,
    required String body,
    bool isPinned = false,
    String? imagePath,
  }) async {
    final FormData form = FormData();
    form.fields.addAll(<MapEntry<String, String>>[
      MapEntry<String, String>('title', title),
      MapEntry<String, String>('body', body),
      MapEntry<String, String>('is_pinned', isPinned ? '1' : '0'),
    ]);
    if (imagePath != null) {
      form.files.add(
        MapEntry<String, MultipartFile>('image', await MultipartFile.fromFile(imagePath)),
      );
    }

    await _api.postForm('/news/$id', form);
  }

  Future<void> delete(int id) => _api.delete('/news/$id');
}
