import '../../../../core/api/api_client.dart';
import '../../../../core/api/paged_result.dart';
import 'craftsman_model.dart';

/// مستودع الحرفيين.
class CraftsmanRepository {
  final ApiClient _api = ApiClient.I;

  Future<PagedResult<Craftsman>> getPaged({
    int page = 1,
    String? q,
    String? craft,
    bool sortByRating = false,
  }) async {
    final Map<String, dynamic> json = await _api.getPaged(
      '/craftsmen',
      query: <String, dynamic>{
        if (q != null && q.isNotEmpty) 'q': q,
        if (craft != null && craft.isNotEmpty) 'craft': craft,
        if (sortByRating) 'sort': 'rating',
      },
      page: page,
    );
    return PagedResult<Craftsman>.fromJson(json, Craftsman.fromJson);
  }

  Future<Craftsman> getById(int id) async {
    final Map<String, dynamic> res = await _api.get('/craftsmen/$id');
    return Craftsman.fromJson(res['data'] as Map<String, dynamic>);
  }

  /// إضافة/تحديث تقييم المستخدم للحرفي.
  Future<void> rate(int id, {required int stars, String? comment}) async {
    await _api.post(
      '/craftsmen/$id/ratings',
      data: <String, dynamic>{'stars': stars, 'comment': comment},
    );
  }
}
