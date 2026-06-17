// feature: auth | layer: data

import 'package:flutter/foundation.dart';

import '../domain/user_model.dart';

/// Dev-only mock credentials.
/// Enabled in debug builds by default; override with --dart-define ENABLE_MOCK_AUTH=true|false.
abstract final class MockAuth {
  static const String _envFlag = String.fromEnvironment('ENABLE_MOCK_AUTH');

  static bool get enabled {
    switch (_envFlag) {
      case 'true':
        return true;
      case 'false':
        return false;
      default:
        return kDebugMode;
    }
  }

  static const String phoneE164 = '+919999999999';
  static const String otp = '123456';
  static const String accessToken = 'mock_access_token_dev';
  static const String refreshToken = 'mock_refresh_token_dev';

  static const UserModel user = UserModel(
    id: 'mock_user_001',
    phone: phoneE164,
    name: 'Demo Customer',
  );

  static bool isMockPhone(String phone) => enabled && phone == phoneE164;

  static bool isMockSession(String? token) =>
      enabled && token == accessToken;

  static bool isValidMockOtp(String otpCode) => otpCode == otp;
}
