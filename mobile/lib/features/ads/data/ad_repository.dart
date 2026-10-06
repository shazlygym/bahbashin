
import 'package:dio/dio.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/api/paged_result.dart';
import 'ad_model.dart';

/// مستودع الإعلانات.
class AdRepository {
  final ApiClient _api = ApiClient.I;

  Future<PagedResult<Ad>> getPaged({
    int page = 1,
    String? q,
    int? categoryId,
  }) async {
    final Map<String, dynamic> json = await _api.getPaged(
      '/ads',
      query: <String, dynamic>{
        if (q != null && q.isNotEmpty) 'q': q,
        if (categoryId != null) 'category_id': categoryId,
      },
      page: page,
    );
    return PagedResult<Ad>.fromJson(json, Ad.fromJson);
  }

  Future<Ad> getById(int id) async {
    final Map<String, dynamic> res = await _api.get('/ads/$id');
    return Ad.fromJson(res['data'] as Map<String, dynamic>);
  }

  /// تصنيفات الإعلانات للفلاتر.
  Future<List<AdCategory>> getCategories() async {
    final Map<String, dynamic> res = await _api.get('/categories', query: <String, dynamic>{'type': 'ad'});
    return ((res['data'] as List<dynamic>?) ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(AdCategory.fromJson)
        .toList();
  }

  /// إنشاء إعلان مع صور.
  Future<void> create({
    required String title,
    required String body,
    num? price,
    String? phone,
    String? place,
    int? categoryId,
    List<String> imagePaths = const <String>[],
  }) async {
    final FormData form = FormData();
    form.fields.addAll(<MapEntry<String, String>>[
      MapEntry<String, String>('title', title),
      MapEntry<String, String>('body', body),
      if (price != null) MapEntry<String, String>('price', price.toString()),
      if (phone != null && phone.isNotEmpty) MapEntry<String, String>('phone', phone),
      if (place != null && place.isNotEmpty) MapEntry<String, String>('place', place),
      if (categoryId != null) MapEntry<String, String>('category_id', categoryId.toString()),
    ]);
    for (final String path in imagePaths) {
      form.files.add(
        MapEntry<String, MultipartFile>('images[]', await MultipartFile.fromFile(path)),
      );
    }

    await _api.postForm('/ads', form);
  }

  /// تعديل إعلان مع صور جديدة وحذف صور قديمة.
  Future<void> update(
    int id, {
    required String title,
    required String body,
    num? price,
    String? phone,
    String? place,
    int? categoryId,
    List<String> imagePaths = const <String>[],
    List<int> removeAttachmentIds = const <int>[],
  }) async {
    final FormData form = FormData();
    form.fields.addAll(<MapEntry<String, String>>[
      MapEntry<String, String>('title', title),
      MapEntry<String, String>('body', body),
      if (price != null) MapEntry<String, String>('price', price.toString()),
      MapEntry<String, String>('phone', phone ?? ''),
      if (place != null && place.isNotEmpty) MapEntry<String, String>('place', place),
      if (categoryId != null) MapEntry<String, String>('category_id', categoryId.toString()),
      for (final int rid in removeAttachmentIds)
        MapEntry<String, String>('remove_attachment_ids[]', rid.toString()),
    ]);
    for (final String path in imagePaths) {
      form.files.add(
        MapEntry<String, MultipartFile>('images[]', await MultipartFile.fromFile(path)),
      );
    }

    await _api.postForm('/ads/$id', form);
  }

  Future<void> delete(int id) => _api.delete('/ads/$id');
}
