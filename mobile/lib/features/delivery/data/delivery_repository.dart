import '../../../../core/api/api_client.dart';
import '../../../../core/api/paged_result.dart';
import 'delivery_order_model.dart';

/// مستودع الدليفري - وصلي لحد البيت.
class DeliveryRepository {
  final ApiClient _api = ApiClient.I;

  /// طلباتي أنا.
  Future<PagedResult<DeliveryOrder>> getMine({int page = 1, String? status}) async {
    final Map<String, dynamic> json = await _api.getPaged(
      '/delivery-orders',
      query: status == null || status.isEmpty ? null : <String, dynamic>{'status': status},
      page: page,
    );
    return PagedResult<DeliveryOrder>.fromJson(json, DeliveryOrder.fromJson);
  }

  Future<DeliveryOrder> getById(int id) async {
    final Map<String, dynamic> res = await _api.get('/delivery-orders/$id');
    return DeliveryOrder.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> create({
    required String items,
    required String address,
    required String phone,
    int? shopId,
    String? shopName,
    String? notes,
  }) async {
    await _api.post(
      '/delivery-orders',
      data: <String, dynamic>{
        'items': items,
        'address': address,
        'phone': phone,
        if (shopId != null) 'shop_id': shopId,
        if (shopName != null && shopName.isNotEmpty && shopId == null) 'shop_name': shopName,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
  }

  Future<void> cancel(int id) => _api.post('/delivery-orders/$id/cancel');
}
