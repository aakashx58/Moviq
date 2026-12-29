import '../../../../core/errors/failures.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._local);

  final AuthLocalDataSource _local;

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final data = await _local.login(email: email, password: password);
      return _toEntity(data);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const AuthFailure(
        'Could not sign you in right now. Please try again.',
      );
    }
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final data = await _local.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
      return _toEntity(data);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const AuthFailure(
        'Could not create your account right now. Please try again.',
      );
    }
  }

  @override
  Future<void> logout() => _local.logout();

  @override
  Future<AuthUser?> currentUser() async {
    final data = await _local.currentUser();
    return data == null ? null : _toEntity(data);
  }

  AuthUser _toEntity(Map<String, String> data) {
    final email = data['email'] ?? '';
    return AuthUser(
      id: email,
      name: data['name'] ?? 'Moviq user',
      email: email,
      phone: data['phone'] ?? '',
    );
  }
}
