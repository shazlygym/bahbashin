import '../../../../core/api/api_client.dart';
import '../../../../core/api/paged_result.dart';
import 'death_model.dart';

/// مستودع الوفيات.
class DeathRepository {
  final ApiClient _api = ApiClient.I;

  Future<PagedResult<Death>> getPaged({int page = 1, String? q}) async {
    final Map<String, dynamic> json = await _api.getPaged(
      '/deaths',
      query: q == null || q.isEmpty ? null : <String, dynamic>{'q': q},
      page: page,
    );
    return PagedResult<Death>.fromJson(json, Death.fromJson);
  }

  Future<Death> getById(int id) async {
    final Map<String, dynamic> res = await _api.get('/deaths/$id');
    return Death.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> create(Map<String, dynamic> data) =>
      _api.post('/deaths', data: data);

  Future<void> update(int id, Map<String, dynamic> data) =>
      _api.post('/deaths/$id', data: data);

  Future<void> delete(int id) => _api.delete('/deaths/$id');
}
