import '../../../../core/api/api_client.dart';
import '../../../../core/api/paged_result.dart';
import 'shop_model.dart';

/// مستودع المحلات.
class ShopsRepository {
  final ApiClient _api = ApiClient.I;

  Future<PagedResult<Shop>> getPaged({int page = 1, String? q, int? categoryId}) async {
    final Map<String, dynamic> json = await _api.getPaged(
      '/shops',
      query: <String, dynamic>{
        if (q != null && q.isNotEmpty) 'q': q,
        if (categoryId != null) 'category_id': categoryId,
      },
      page: page,
    );
    return PagedResult<Shop>.fromJson(json, Shop.fromJson);
  }

  Future<Shop> getById(int id) async {
    final Map<String, dynamic> res = await _api.get('/shops/$id');
    return Shop.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<List<ShopCategory>> getCategories() async {
    final Map<String, dynamic> res =
        await _api.get('/categories', query: <String, dynamic>{'type': 'shop'});
    return ((res['data'] as List<dynamic>?) ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(ShopCategory.fromJson)
        .toList();
  }
}
