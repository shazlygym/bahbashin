import '../../../../core/api/api_client.dart';
import '../../../../core/api/paged_result.dart';
import 'quran_teacher_model.dart';

/// مستودع محفظي القرآن.
class QuranTeachersRepository {
  final ApiClient _api = ApiClient.I;

  Future<PagedResult<QuranTeacher>> getPaged({
    int page = 1,
    String? q,
    String? gender,
    String? type,
  }) async {
    final Map<String, dynamic> json = await _api.getPaged(
      '/quran-teachers',
      query: <String, dynamic>{
        if (q != null && q.isNotEmpty) 'q': q,
        if (gender != null && gender.isNotEmpty) 'gender': gender,
        if (type != null && type.isNotEmpty) 'type': type,
      },
      page: page,
    );
    return PagedResult<QuranTeacher>.fromJson(json, QuranTeacher.fromJson);
  }

  Future<QuranTeacher> getById(int id) async {
    final Map<String, dynamic> res = await _api.get('/quran-teachers/$id');
    return QuranTeacher.fromJson(res['data'] as Map<String, dynamic>);
  }
}
