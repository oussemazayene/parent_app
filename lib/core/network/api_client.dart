import 'package:dio/dio.dart';

import '../storage/session_storage.dart';
import 'api_config.dart';

/// Error with a message that can be shown to the user as is.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Single Dio instance shared by every repository.
/// Adds the JWT to each request and turns errors into [ApiException].
class ApiClient {
  ApiClient._() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = SessionStorage.instance.token;
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._();

  /// Called when the server rejects the saved token (expired or invalid).
  static void Function()? onUnauthorized;

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      contentType: Headers.jsonContentType,
    ),
  );

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) {
    return _send(() => dio.get(path, queryParameters: query));
  }

  Future<dynamic> post(String path, {Object? data}) {
    return _send(() => dio.post(path, data: data));
  }

  Future<dynamic> patch(String path, {Object? data}) {
    return _send(() => dio.patch(path, data: data));
  }

  Future<dynamic> delete(String path) {
    return _send(() => dio.delete(path));
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return response.data;
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  ApiException _toApiException(DioException e) {
    final status = e.response?.statusCode;

    if (status == 401 && SessionStorage.instance.isLoggedIn) {
      onUnauthorized?.call();
    }

    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      final message = data['message'];
      return ApiException(
        message is List ? message.join('\n') : message.toString(),
        statusCode: status,
      );
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          'Cannot reach the server. Is the backend running at ${ApiConfig.baseUrl}?',
        );
      default:
        return ApiException(
          'Something went wrong (${status ?? e.type.name})',
          statusCode: status,
        );
    }
  }
}
