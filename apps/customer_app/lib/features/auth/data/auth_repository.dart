// feature: auth | layer: data

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/result.dart';
import '../domain/user_model.dart';
import 'auth_api.dart';
import 'mock_auth.dart';

/// Auth data access — providers must never call Dio directly.
class AuthRepository {
  AuthRepository({
    ApiClient? apiClient,
    FlutterSecureStorage? secureStorage,
  })  : _apiClient = apiClient ?? ApiClient(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage() {
    _authApi = AuthApi(_apiClient.dio);
  }

  final ApiClient _apiClient;
  final FlutterSecureStorage _secureStorage;
  late final AuthApi _authApi;

  Future<Result<bool>> isAuthenticated() async {
    try {
      final token =
          await _secureStorage.read(key: ApiConstants.accessTokenKey);
      return Success(token != null && token.isNotEmpty);
    } catch (e) {
      return Failure('Failed to read auth state', exception: Exception('$e'));
    }
  }

  Future<Result<void>> sendOtp(String phone) async {
    if (MockAuth.isMockPhone(phone)) {
      return const Success(null);
    }

    try {
      await _authApi.sendOtp({'phone': phone});
      return const Success(null);
    } on Exception catch (e) {
      return Failure('Failed to send OTP', exception: e);
    } catch (e) {
      return Failure('Failed to send OTP', exception: Exception('$e'));
    }
  }

  Future<Result<UserModel>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    if (MockAuth.isMockPhone(phone)) {
      if (!MockAuth.isValidMockOtp(otp)) {
        return const Failure('OTP verification failed');
      }

      try {
        await _secureStorage.write(
          key: ApiConstants.accessTokenKey,
          value: MockAuth.accessToken,
        );
        await _secureStorage.write(
          key: ApiConstants.refreshTokenKey,
          value: MockAuth.refreshToken,
        );
        await _secureStorage.write(
          key: ApiConstants.userIdKey,
          value: MockAuth.user.id,
        );
        return const Success(MockAuth.user);
      } catch (e) {
        return Failure('OTP verification failed', exception: Exception('$e'));
      }
    }

    try {
      final response = await _authApi.verifyOtp({
        'phone': phone,
        'otp': otp,
      });

      await _secureStorage.write(
        key: ApiConstants.accessTokenKey,
        value: response.accessToken,
      );
      if (response.refreshToken != null) {
        await _secureStorage.write(
          key: ApiConstants.refreshTokenKey,
          value: response.refreshToken,
        );
      }

      await _secureStorage.write(
        key: ApiConstants.userIdKey,
        value: response.user.id,
      );

      return Success(response.user);
    } catch (e) {
      return Failure('OTP verification failed', exception: Exception('$e'));
    }
  }

  Future<Result<UserModel>> getCurrentUser() async {
    try {
      final token =
          await _secureStorage.read(key: ApiConstants.accessTokenKey);
      if (MockAuth.isMockSession(token)) {
        return const Success(MockAuth.user);
      }

      final user = await _authApi.getCurrentUser();
      return Success(user);
    } catch (e) {
      return Failure('Failed to load user', exception: Exception('$e'));
    }
  }

  Future<Result<void>> logout() async {
    try {
      await _secureStorage.delete(key: ApiConstants.accessTokenKey);
      await _secureStorage.delete(key: ApiConstants.refreshTokenKey);
      await _secureStorage.delete(key: ApiConstants.userIdKey);
      return const Success(null);
    } catch (e) {
      return Failure('Logout failed', exception: Exception('$e'));
    }
  }
}
