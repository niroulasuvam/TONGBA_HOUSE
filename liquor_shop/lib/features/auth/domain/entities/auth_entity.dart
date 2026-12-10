import 'package:equatable/equatable.dart';

class AuthEntity extends Equatable {
  final String? userId;
  final String fullName;
  final String email;
  final String password;
  final String role;
  final bool ageVerified;
  final String? avatarUrl;
  final String? bio;

  const AuthEntity({
    this.userId,
    required this.fullName,
    required this.email,
    required this.password,
    this.role = 'user',
    this.ageVerified = false,
    this.avatarUrl,
    this.bio,
  });

  String get displayName => fullName.trim();

  bool get isAdminOrStaff => role == 'admin';

  AuthEntity copyWith({String? avatarUrl, bool? ageVerified}) {
    return AuthEntity(
      userId: userId,
      fullName: fullName,
      email: email,
      password: password,
      role: role,
      ageVerified: ageVerified ?? this.ageVerified,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio,
    );
  }

  @override
  List<Object?> get props => [userId, fullName, email, password, role, ageVerified, avatarUrl, bio];
}
