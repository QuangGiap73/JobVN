import 'dart:typed_data';

import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../error/app_exception.dart';

class ApiClient {
  ApiClient({Dio? dio}) : _dio = dio ?? Dio(_options);
  static final _options = BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: const {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'X-Auth-Mode': 'token',
    },
  );
  final Dio _dio;

  Future<Map<String, dynamic>> post(
    String path, {
    Object? data,
    String? token,
  }) async {
    try {
      final response = await _dio.post<Object?>(
        path,
        data: data,
        options: _optionsFor(token),
      );
      return _asMap(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Map<String, dynamic>> get(String path, {String? token}) async {
    try {
      final response = await _dio.get<Object?>(
        path,
        options: _optionsFor(token),
      );
      return _asMap(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Object? data,
    String? token,
  }) async {
    try {
      final response = await _dio.patch<Object?>(
        path,
        data: data,
        options: _optionsFor(token),
      );
      return _asMap(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Object? data,
    String? token,
  }) async {
    try {
      final response = await _dio.put<Object?>(
        path,
        data: data,
        options: _optionsFor(token),
      );
      return _asMap(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<void> delete(String path, {String? token}) async {
    try {
      await _dio.delete<Object?>(path, options: _optionsFor(token));
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<void> putBytes(
    String url,
    Uint8List bytes, {
    required Map<String, String> headers,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    try {
      await Dio().put<void>(
        url,
        data: Stream<List<int>>.value(bytes),
        options: Options(headers: headers),
        onSendProgress: onSendProgress,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Options? _optionsFor(String? token) => token == null
      ? null
      : Options(headers: {'Authorization': 'Bearer $token'});
  Map<String, dynamic> _asMap(Object? data) {
    if (data == null || data == '') return const {};
    if (data is Map) return Map<String, dynamic>.from(data);
    throw const AppException(message: 'Phản hồi máy chủ không hợp lệ.');
  }

  AppException _mapError(DioException error) {
    final data = error.response?.data;
    if (data is Map) {
      final json = Map<String, dynamic>.from(data);
      return AppException(
        message: json['detail']?.toString() ?? 'Không thể xử lý yêu cầu.',
        code: json['code']?.toString(),
        statusCode: error.response?.statusCode,
      );
    }
    final timedOut =
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout;
    return AppException(
      message: timedOut
          ? 'Kết nối quá thời gian. Vui lòng thử lại.'
          : 'Không thể kết nối đến máy chủ.',
    );
  }
}
