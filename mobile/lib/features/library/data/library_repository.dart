
import 'package:dio/dio.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/api/paged_result.dart';
import 'library_item_model.dart';

/// مستودع المكتبة الخدمية.
class LibraryRepository {
  final ApiClient _api = ApiClient.I;

  Future<PagedResult<LibraryItem>> getPaged({
    int page = 1,
    String? q,
    String? kind,
    String? stage,
    String? availability,
  }) async {
    final Map<String, dynamic> json = await _api.getPaged(
      '/library-items',
      query: <String, dynamic>{
        if (q != null && q.isNotEmpty) 'q': q,
        if (kind != null && kind.isNotEmpty) 'kind': kind,
        if (stage != null && stage.isNotEmpty) 'stage': stage,
        if (availability != null && availability.isNotEmpty) 'availability': availability,
      },
      page: page,
    );
    return PagedResult<LibraryItem>.fromJson(json, LibraryItem.fromJson);
  }

  Future<LibraryItem> getById(int id) async {
    final Map<String, dynamic> res = await _api.get('/library-items/$id');
    return LibraryItem.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> create({
    required String title,
    required String kind,
    required String availability,
    String? author,
    String? stage,
    String? subject,
    num? price,
    String? phone,
    String? notes,
    String? imagePath,
  }) async {
    final FormData form = FormData();
    form.fields.addAll(<MapEntry<String, String>>[
      MapEntry<String, String>('title', title),
      MapEntry<String, String>('kind', kind),
      MapEntry<String, String>('availability', availability),
      if (author != null && author.isNotEmpty) MapEntry<String, String>('author', author),
      if (stage != null && stage.isNotEmpty) MapEntry<String, String>('stage', stage),
      if (subject != null && subject.isNotEmpty) MapEntry<String, String>('subject', subject),
      if (price != null) MapEntry<String, String>('price', price.toString()),
      if (phone != null && phone.isNotEmpty) MapEntry<String, String>('phone', phone),
      if (notes != null && notes.isNotEmpty) MapEntry<String, String>('notes', notes),
    ]);
    if (imagePath != null) {
      form.files.add(
        MapEntry<String, MultipartFile>('image', await MultipartFile.fromFile(imagePath)),
      );
    }

    await _api.postForm('/library-items', form);
  }

  Future<void> update(
    int id, {
    required String title,
    required String kind,
    required String availability,
    String? author,
    String? stage,
    String? subject,
    num? price,
    String? phone,
    String? notes,
    String? status,
    String? imagePath,
  }) async {
    final FormData form = FormData();
    form.fields.addAll(<MapEntry<String, String>>[
      MapEntry<String, String>('title', title),
      MapEntry<String, String>('kind', kind),
      MapEntry<String, String>('availability', availability),
      if (author != null && author.isNotEmpty) MapEntry<String, String>('author', author),
      if (stage != null && stage.isNotEmpty) MapEntry<String, String>('stage', stage),
      if (subject != null && subject.isNotEmpty) MapEntry<String, String>('subject', subject),
      if (price != null) MapEntry<String, String>('price', price.toString()),
      MapEntry<String, String>('phone', phone ?? ''),
      if (notes != null && notes.isNotEmpty) MapEntry<String, String>('notes', notes),
      if (status != null) MapEntry<String, String>('status', status),
    ]);
    if (imagePath != null) {
      form.files.add(
        MapEntry<String, MultipartFile>('image', await MultipartFile.fromFile(imagePath)),
      );
    }

    await _api.postForm('/library-items/$id', form);
  }

  Future<void> delete(int id) => _api.delete('/library-items/$id');
}
