import '../../../../core/api/api_client.dart';
import '../../../../core/api/paged_result.dart';
import 'doctor_model.dart';

/// مستودع الأطباء.
class DoctorsRepository {
  final ApiClient _api = ApiClient.I;

  Future<PagedResult<Doctor>> getPaged({int page = 1, String? q, String? specialty}) async {
    final Map<String, dynamic> json = await _api.getPaged(
      '/doctors',
      query: <String, dynamic>{
        if (q != null && q.isNotEmpty) 'q': q,
        if (specialty != null && specialty.isNotEmpty) 'specialty': specialty,
      },
      page: page,
    );
    return PagedResult<Doctor>.fromJson(json, Doctor.fromJson);
  }

  Future<Doctor> getById(int id) async {
    final Map<String, dynamic> res = await _api.get('/doctors/$id');
    return Doctor.fromJson(res['data'] as Map<String, dynamic>);
  }
}
