import 'package:equatable/equatable.dart';

/// Signed-in user of Moviq.
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.location = 'Lagos, Nigeria',
    this.isGuest = false,
  });

  const AuthUser.guest()
      : id = 'guest',
        name = 'Guest',
        email = '',
        phone = '',
        location = 'Lagos, Nigeria',
        isGuest = true;

  final String id;
  final String name;
  final String email;
  final String phone;
  final String location;
  final bool isGuest;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'M';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts[1].substring(0, 1))
        .toUpperCase();
  }

  @override
  List<Object?> get props => [id, name, email, phone, location, isGuest];
}
