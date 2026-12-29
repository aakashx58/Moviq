import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import 'auth_state.dart';

/// Owns the authentication session for the whole app.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(
    this._login,
    this._register,
    this._logout,
    this._currentUser,
  ) : super(const AuthInitial());

  final LoginUseCase _login;
  final RegisterUseCase _register;
  final LogoutUseCase _logout;
  final GetCurrentUserUseCase _currentUser;

  AuthUser? get user {
    final current = state;
    return current is AuthAuthenticated ? current.user : null;
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      final user = await _login(email: email, password: password);
      emit(AuthAuthenticated(user));
    } on Failure catch (failure) {
      emit(AuthError(failure.message));
    } catch (_) {
      emit(
        const AuthError('Could not sign you in right now. Please try again.'),
      );
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      final user = await _register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
      emit(AuthAuthenticated(user));
    } on Failure catch (failure) {
      emit(AuthError(failure.message));
    } catch (_) {
      emit(
        const AuthError(
          'Could not create your account right now. Please try again.',
        ),
      );
    }
  }

  Future<void> continueAsGuest() async {
    emit(const AuthAuthenticated(AuthUser.guest()));
  }

  Future<void> restoreSession() async {
    final user = await _currentUser();
    emit(
      user == null ? const AuthUnauthenticated() : AuthAuthenticated(user),
    );
  }

  Future<void> logout() async {
    await _logout();
    emit(const AuthUnauthenticated());
  }
}
