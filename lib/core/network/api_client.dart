import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../error/app_exception.dart';
import '../storage/token_storage.dart';

class ApiClient {
  ApiClient({Dio? dio, TokenStorage? tokenStorage})
    : _dio = dio ?? Dio(_options),
      _tokenStorage = tokenStorage;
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
  final TokenStorage? _tokenStorage;
  Future<AuthTokens?>? _refreshInFlight;

  Future<Map<String, dynamic>> post(
    String path, {
    Object? data,
    String? token,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _withTokenRefresh(
        token,
        (effectiveToken) => _dio.post<Object?>(
          path,
          data: data,
          queryParameters: queryParameters,
          options: _optionsFor(effectiveToken, headers),
        ),
      );
      return _asMap(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Map<String, dynamic>> get(
    String path, {
    String? token,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _withTokenRefresh(
        token,
        (effectiveToken) => _dio.get<Object?>(
          path,
          queryParameters: queryParameters,
          options: _optionsFor(effectiveToken, headers),
        ),
      );
      return _asMap(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<List<Map<String, dynamic>>> getList(
    String path, {
    String? token,
  }) async {
    try {
      final response = await _withTokenRefresh(
        token,
        (effectiveToken) =>
            _dio.get<Object?>(path, options: _optionsFor(effectiveToken)),
      );
      return _asList(response.data);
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
      final response = await _withTokenRefresh(
        token,
        (effectiveToken) => _dio.patch<Object?>(
          path,
          data: data,
          options: _optionsFor(effectiveToken),
        ),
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
      final response = await _withTokenRefresh(
        token,
        (effectiveToken) => _dio.put<Object?>(
          path,
          data: data,
          options: _optionsFor(effectiveToken),
        ),
      );
      return _asMap(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<void> delete(
    String path, {
    Object? data,
    String? token,
    Map<String, String>? headers,
  }) async {
    try {
      await _withTokenRefresh(
        token,
        (effectiveToken) => _dio.delete<Object?>(
          path,
          data: data,
          options: _optionsFor(effectiveToken, headers),
        ),
      );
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

  Options? _optionsFor(String? token, [Map<String, String>? headers]) {
    if (token == null && (headers == null || headers.isEmpty)) return null;
    return Options(
      headers: {
        if (token != null) 'Authorization': 'Bearer $token',
        ...?headers,
      },
    );
  }

  Future<Response<T>> _withTokenRefresh<T>(
    String? token,
    Future<Response<T>> Function(String? token) request,
  ) async {
    try {
      return await request(token);
    } on DioException catch (error) {
      if (token == null ||
          error.response?.statusCode != 401 ||
          _tokenStorage == null) {
        rethrow;
      }

      final latest = await _tokenStorage.read();
      if (latest == null) rethrow;

      // Another request may already have rotated the token. In that case no
      // additional refresh is needed; retry immediately with the latest one.
      if (latest.accessToken != token) {
        return request(latest.accessToken);
      }

      final refreshed = await _refreshTokens();
      if (refreshed == null) rethrow;
      return request(refreshed.accessToken);
    }
  }

  Future<AuthTokens?> _refreshTokens() {
    final pending = _refreshInFlight;
    if (pending != null) return pending;

    final completer = Completer<AuthTokens?>();
    _refreshInFlight = completer.future;
    _performRefresh().then(
      completer.complete,
      onError: completer.completeError,
    );
    return completer.future.whenComplete(() {
      _refreshInFlight = null;
    });
  }

  Future<AuthTokens?> _performRefresh() async {
    final stored = await _tokenStorage?.read();
    if (stored == null) return null;

    try {
      final response = await _dio.post<Object?>(
        '/auth/refresh',
        data: {'refreshToken': stored.refreshToken},
      );
      final result = _asMap(response.data);
      final accessToken = result['accessToken']?.toString();
      final refreshToken = result['refreshToken']?.toString();
      if (accessToken == null || refreshToken == null) return null;

      final tokens = AuthTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
      await _tokenStorage?.save(tokens);
      return tokens;
    } on DioException catch (error) {
      // Only an explicitly invalid/revoked refresh token ends the local
      // session. Temporary network and server errors keep the stored session.
      final statusCode = error.response?.statusCode;
      if (statusCode == 401 || statusCode == 403) {
        await _tokenStorage?.clear();
      }
      return null;
    }
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data == null || data == '') return const {};
    if (data is Map) return Map<String, dynamic>.from(data);
    throw const AppException(message: 'Phản hồi máy chủ không hợp lệ.');
  }

  List<Map<String, dynamic>> _asList(Object? data) {
    if (data == null || data == '') return const [];
    if (data is List) {
      return data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
    }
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
        details: json['errors'],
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
