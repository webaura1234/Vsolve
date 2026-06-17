// feature: auth | layer: presentation

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/result.dart';
import '../../data/auth_repository.dart';
import '../../domain/user_model.dart';

part 'auth_provider.g.dart';

enum AuthStatus {
  unknown,
  authenticated,
  unauthenticated,
}

class AuthState {
  const AuthState({
    required this.status,
    this.user,
  });

  final AuthStatus status;
  final UserModel? user;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.unknown;
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(AuthRepositoryRef ref) {
  return AuthRepository();
}

@Riverpod(keepAlive: true)
class Auth extends _$Auth {
  @override
  Future<AuthState> build() async {
    return _checkAuth();
  }

  Future<AuthState> _checkAuth() async {
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.isAuthenticated();

    return switch (result) {
      Success(:final data) when data =>
        await _loadAuthenticatedUser(repository),
      Success() => const AuthState(status: AuthStatus.unauthenticated),
      Failure(:final message) => throw Exception(message),
    };
  }

  Future<AuthState> _loadAuthenticatedUser(AuthRepository repository) async {
    final userResult = await repository.getCurrentUser();
    return switch (userResult) {
      Success(:final data) => AuthState(
          status: AuthStatus.authenticated,
          user: data,
        ),
      Failure() => const AuthState(status: AuthStatus.unauthenticated),
    };
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _checkAuth());
  }

  Future<void> logout() async {
    final repository = ref.read(authRepositoryProvider);
    await repository.logout();
    state = const AsyncData(
      AuthState(status: AuthStatus.unauthenticated),
    );
  }

  /// Sends OTP to the given E.164 phone number (+91XXXXXXXXXX).
  Future<Result<void>> sendOtp(String phone) async {
    final repository = ref.read(authRepositoryProvider);
    return repository.sendOtp(phone);
  }

  /// Verifies OTP and updates auth state on success.
  Future<Result<UserModel>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.verifyOtp(phone: phone, otp: otp);

    if (result case Success(:final data)) {
      state = AsyncData(
        AuthState(
          status: AuthStatus.authenticated,
          user: data,
        ),
      );
    }

    return result;
  }
}
