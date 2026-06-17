// feature: core | layer: network

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/api_constants.dart';
import 'auth_interceptor.dart';
import 'retry_interceptor.dart';

/// Central Dio instance — never instantiate Dio directly in features.
class ApiClient {
  ApiClient({
    FlutterSecureStorage? secureStorage,
    Dio? dio,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage() {
    _dio = dio ?? Dio(_baseOptions);
    _dio.interceptors.addAll([
      RetryInterceptor(dio: _dio),
      AuthInterceptor(
        dio: _dio,
        secureStorage: _secureStorage,
      ),
      LogInterceptor(
        requestBody: true,
        responseBody: true,
      ),
    ]);
  }

  final FlutterSecureStorage _secureStorage;
  late final Dio _dio;

  Dio get dio => _dio;

  static BaseOptions get _baseOptions => BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        sendTimeout: ApiConstants.sendTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
}
