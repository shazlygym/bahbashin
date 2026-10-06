import 'dart:async';

import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../providers/app_state.dart';

/// استثناء موحد للـ API مع رسالة عربية جاهزة للعرض.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.fieldErrors});

  final String message;
  final int? statusCode;

  /// أخطاء الحقول من التحقق (422): { "name": ["..."] }
  final Map<String, List<String>>? fieldErrors;

  String? firstFieldError() {
    if (fieldErrors == null || fieldErrors!.isEmpty) return null;
    return fieldErrors!.values.first.isNotEmpty ? fieldErrors!.values.first.first : null;
  }

  factory ApiException.fromDio(DioException e) {
    final int? code = e.response?.statusCode;
    final dynamic data = e.response?.data;

    String message = 'حدث خطأ، حاول تاني.';
    Map<String, List<String>>? fieldErrors;

    if (data is Map) {
      if (data['message'] is String && (data['message'] as String).isNotEmpty) {
        message = data['message'] as String;
      }
      if (data['errors'] is Map) {
        fieldErrors = (data['errors'] as Map).map(
          (key, value) => MapEntry(
            key.toString(),
            value is List ? value.map((e) => e.toString()).toList() : [value.toString()],
          ),
        );
        final String? first = fieldErrors.values.firstOrNull?.firstOrNull;
        if (first != null) message = first;
      }
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      message = 'الاتصال بطيء جدًا، حاول تاني.';
    } else if (e.type == DioExceptionType.connectionError) {
      message = 'مفيش اتصال بالسيرفر، اتأكد من الإنترنت.';
    } else if (code == 404) {
      message = 'العنصر غير موجود.';
    } else if (code == 401) {
      message = 'لازم تسجل دخول الأول.';
    } else if (code == 403) {
      message = 'غير مسموح لك بده الإجراء.';
    } else if (code == 500) {
      message = 'حصلت مشكلة في السيرفر، حاول تاني.';
    }

    return ApiException(message, statusCode: code, fieldErrors: fieldErrors);
  }
}

/// عميل HTTP موحد للتطبيق (Dio + Sanctum token).
class ApiClient {
  ApiClient._() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        headers: {'Accept': 'application/json'},
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        validateStatus: (int? status) => status != null && status < 500,
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          final String? token = AppState.I.token;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  static final ApiClient I = ApiClient._();

  late final Dio _dio;

  /// GET يرجع JSON كـ Map.
  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) async {
    return _send(() => _dio.get<Map<String, dynamic>>(path, queryParameters: query));
  }

  /// POST بجسون.
  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? data}) async {
    return _send(() => _dio.post<Map<String, dynamic>>(path, data: data));
  }

  /// POST بـ multipart (رفع صور) — يستخدم للتعديل كذلك (مسارات التعديل POST في السيرفر).
  Future<Map<String, dynamic>> postForm(String path, FormData form) async {
    return _send(() => _dio.post<Map<String, dynamic>>(path, data: form));
  }

  Future<Map<String, dynamic>> delete(String path) async {
    return _send(() => _dio.delete<Map<String, dynamic>>(path));
  }

  Future<Map<String, dynamic>> _send(
    Future<Response<Map<String, dynamic>>> Function() request,
  ) async {
    try {
      final Response<Map<String, dynamic>> res = await request();
      if (res.statusCode != null && res.statusCode! >= 400) {
        throw ApiException.fromDio(DioException(
          requestOptions: res.requestOptions,
          response: res,
        ));
      }
      return res.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// GET قائمة مقسمة صفحات (data + meta).
  Future<Map<String, dynamic>> getPaged(String path, {Map<String, dynamic>? query, int page = 1}) async {
    final Map<String, dynamic> q = <String, dynamic>{...?query, 'page': page};
    return get(path, query: q);
  }
}
