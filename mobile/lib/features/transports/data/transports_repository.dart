import '../../../../core/api/api_client.dart';
import '../../../../core/api/paged_result.dart';
import 'transport_model.dart';

/// مستودع المواصلات.
class TransportsRepository {
  final ApiClient _api = ApiClient.I;

  Future<PagedResult<Transport>> getPaged({
    int page = 1,
    String? q,
    String? from,
    String? to,
  }) async {
    final Map<String, dynamic> json = await _api.getPaged(
      '/transports',
      query: <String, dynamic>{
        if (q != null && q.isNotEmpty) 'q': q,
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
      },
      page: page,
    );
    return PagedResult<Transport>.fromJson(json, Transport.fromJson);
  }

  Future<Transport> getById(int id) async {
    final Map<String, dynamic> res = await _api.get('/transports/$id');
    return Transport.fromJson(res['data'] as Map<String, dynamic>);
  }
}
