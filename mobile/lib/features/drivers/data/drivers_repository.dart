import '../../../../core/api/api_client.dart';
import '../../../../core/api/paged_result.dart';
import 'driver_model.dart';

/// مستودع السواقين.
class DriversRepository {
  final ApiClient _api = ApiClient.I;

  Future<PagedResult<Driver>> getPaged({int page = 1, String? q, String? vehicleType}) async {
    final Map<String, dynamic> json = await _api.getPaged(
      '/drivers',
      query: <String, dynamic>{
        if (q != null && q.isNotEmpty) 'q': q,
        if (vehicleType != null && vehicleType.isNotEmpty) 'vehicle_type': vehicleType,
      },
      page: page,
    );
    return PagedResult<Driver>.fromJson(json, Driver.fromJson);
  }

  Future<Driver> getById(int id) async {
    final Map<String, dynamic> res = await _api.get('/drivers/$id');
    return Driver.fromJson(res['data'] as Map<String, dynamic>);
  }
}
