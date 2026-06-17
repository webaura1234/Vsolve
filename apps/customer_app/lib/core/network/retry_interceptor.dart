// feature: core | layer: network

import 'package:dio/dio.dart';

import '../constants/api_constants.dart';

/// Retries transient network failures with exponential backoff.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({required Dio dio}) : _dio = dio;

  final Dio _dio;

  static const _retryableStatuses = {408, 429, 500, 502, 503, 504};

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final extra = err.requestOptions.extra;
    final attempt = (extra['retryAttempt'] as int?) ?? 0;

    if (!_shouldRetry(err, attempt)) {
      handler.next(err);
      return;
    }

    final delay = Duration(milliseconds: 500 * (attempt + 1));
    await Future<void>.delayed(delay);

    try {
      final options = err.requestOptions;
      options.extra['retryAttempt'] = attempt + 1;
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } catch (e) {
      handler.next(err);
    }
  }

  bool _shouldRetry(DioException err, int attempt) {
    if (attempt >= ApiConstants.maxRetryAttempts) return false;

    return switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError =>
        true,
      DioExceptionType.badResponse =>
        _retryableStatuses.contains(err.response?.statusCode),
      _ => false,
    };
  }
}
