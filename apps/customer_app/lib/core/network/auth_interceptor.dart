// feature: core | layer: network

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/api_constants.dart';

/// Attaches JWT to requests and refreshes token on 401.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
  })  : _dio = dio,
        _secureStorage = secureStorage;

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;
  bool _isRefreshing = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['skipAuth'] == true) {
      handler.next(options);
      return;
    }

    final token = await _secureStorage.read(key: ApiConstants.accessTokenKey);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    if (_isRefreshing) {
      handler.next(err);
      return;
    }

    _isRefreshing = true;
    try {
      final refreshed = await _refreshToken();
      if (refreshed) {
        final token =
            await _secureStorage.read(key: ApiConstants.accessTokenKey);
        err.requestOptions.headers['Authorization'] = 'Bearer $token';
        final response = await _dio.fetch<dynamic>(err.requestOptions);
        handler.resolve(response);
        return;
      }
    } catch (_) {
      await _clearTokens();
    } finally {
      _isRefreshing = false;
    }

    handler.next(err);
  }

  Future<bool> _refreshToken() async {
    final refreshToken =
        await _secureStorage.read(key: ApiConstants.refreshTokenKey);
    if (refreshToken == null || refreshToken.isEmpty) {
      return false;
    }

    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.refreshToken,
      data: {'refresh_token': refreshToken},
      options: Options(extra: {'skipAuth': true}),
    );

    final data = response.data;
    if (data == null) return false;

    final accessToken = data['access_token'] as String?;
    final newRefreshToken = data['refresh_token'] as String?;

    if (accessToken == null) return false;

    await _secureStorage.write(
      key: ApiConstants.accessTokenKey,
      value: accessToken,
    );
    if (newRefreshToken != null) {
      await _secureStorage.write(
        key: ApiConstants.refreshTokenKey,
        value: newRefreshToken,
      );
    }
    return true;
  }

  Future<void> _clearTokens() async {
    await _secureStorage.delete(key: ApiConstants.accessTokenKey);
    await _secureStorage.delete(key: ApiConstants.refreshTokenKey);
    await _secureStorage.delete(key: ApiConstants.userIdKey);
  }
}
