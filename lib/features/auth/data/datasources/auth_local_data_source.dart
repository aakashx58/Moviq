import '../../../../core/errors/failures.dart';

/// Local auth store contract.
abstract interface class AuthLocalDataSource {
  Future<Map<String, String>> login({
    required String email,
    required String password,
  });

  Future<Map<String, String>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  });

  Future<void> logout();

  Future<Map<String, String>?> currentUser();
}

/// In-memory demo implementation so Moviq runs end-to-end without a backend.
///
/// Swap this for a REST or Firebase data source later — the domain and
/// presentation layers stay untouched.
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl() {
    _accounts['demo@moviq.com'] = {
      'name': 'Ada Obi',
      'phone': '+234 801 555 0100',
      'password': 'moviq123',
    };
  }

  final Map<String, Map<String, String>> _accounts = {};
  Map<String, String>? _session;

  static const Duration _latency = Duration(milliseconds: 350);

  @override
  Future<Map<String, String>> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    final key = email.trim().toLowerCase();
    final account = _accounts[key];
    if (account == null || account['password'] != password) {
      throw const AuthFailure(
        'Incorrect email or password. Try the demo account if you are just exploring.',
      );
    }
    _session = {
      'email': key,
      'name': account['name']!,
      'phone': account['phone']!,
    };
    return Map<String, String>.unmodifiable(_session!);
  }

  @override
  Future<Map<String, String>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthFailure('An account with this email already exists.');
    }
    _accounts[key] = {
      'name': name.trim(),
      'phone': phone.trim(),
      'password': password,
    };
    _session = {
      'email': key,
      'name': name.trim(),
      'phone': phone.trim(),
    };
    return Map<String, String>.unmodifiable(_session!);
  }

  @override
  Future<void> logout() async {
    _session = null;
  }

  @override
  Future<Map<String, String>?> currentUser() async {
    final session = _session;
    return session == null ? null : Map<String, String>.unmodifiable(session);
  }
}
