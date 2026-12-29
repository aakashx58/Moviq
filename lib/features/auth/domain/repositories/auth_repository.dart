import '../entities/auth_user.dart';

/// Domain contract for authentication.
abstract interface class AuthRepository {
  Future<AuthUser> login({required String email, required String password});

  Future<AuthUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  });

  Future<void> logout();

  Future<AuthUser?> currentUser();
}
