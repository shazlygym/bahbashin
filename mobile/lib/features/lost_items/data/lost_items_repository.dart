
import 'package:dio/dio.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/api/paged_result.dart';
import 'lost_item_model.dart';

/// مستودع المفقودات.
class LostItemsRepository {
  final ApiClient _api = ApiClient.I;

  Future<PagedResult<LostItem>> getPaged({
    int page = 1,
    String? q,
    String? type,
    String? kind,
    String? status,
  }) async {
    final Map<String, dynamic> json = await _api.getPaged(
      '/lost-items',
      query: <String, dynamic>{
        if (q != null && q.isNotEmpty) 'q': q,
        if (type != null && type.isNotEmpty) 'type': type,
        if (kind != null && kind.isNotEmpty) 'kind': kind,
        if (status != null && status.isNotEmpty) 'status': status,
      },
      page: page,
    );
    return PagedResult<LostItem>.fromJson(json, LostItem.fromJson);
  }

  Future<LostItem> getById(int id) async {
    final Map<String, dynamic> res = await _api.get('/lost-items/$id');
    return LostItem.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> create({
    required String type,
    required String kind,
    required String title,
    required String description,
    String? place,
    String? lostDate,
    String? phone,
    List<String> imagePaths = const <String>[],
  }) async {
    final FormData form = FormData();
    form.fields.addAll(<MapEntry<String, String>>[
      MapEntry<String, String>('type', type),
      MapEntry<String, String>('kind', kind),
      MapEntry<String, String>('title', title),
      MapEntry<String, String>('description', description),
      if (place != null && place.isNotEmpty) MapEntry<String, String>('place', place),
      if (lostDate != null && lostDate.isNotEmpty) MapEntry<String, String>('lost_date', lostDate),
      if (phone != null && phone.isNotEmpty) MapEntry<String, String>('phone', phone),
    ]);
    for (final String path in imagePaths) {
      form.files.add(
        MapEntry<String, MultipartFile>('images[]', await MultipartFile.fromFile(path)),
      );
    }

    await _api.postForm('/lost-items', form);
  }

  Future<void> update(
    int id, {
    required String type,
    required String kind,
    required String title,
    required String description,
    String? place,
    String? lostDate,
    String? phone,
    List<String> imagePaths = const <String>[],
    List<int> removeAttachmentIds = const <int>[],
  }) async {
    final FormData form = FormData();
    form.fields.addAll(<MapEntry<String, String>>[
      MapEntry<String, String>('type', type),
      MapEntry<String, String>('kind', kind),
      MapEntry<String, String>('title', title),
      MapEntry<String, String>('description', description),
      if (place != null && place.isNotEmpty) MapEntry<String, String>('place', place),
      if (lostDate != null && lostDate.isNotEmpty) MapEntry<String, String>('lost_date', lostDate),
      MapEntry<String, String>('phone', phone ?? ''),
      for (final int rid in removeAttachmentIds)
        MapEntry<String, String>('remove_attachment_ids[]', rid.toString()),
    ]);
    for (final String path in imagePaths) {
      form.files.add(
        MapEntry<String, MultipartFile>('images[]', await MultipartFile.fromFile(path)),
      );
    }

    await _api.postForm('/lost-items/$id', form);
  }

  Future<void> close(int id) => _api.post('/lost-items/$id/close');

  Future<void> delete(int id) => _api.delete('/lost-items/$id');
}
