import 'package:liquor_shop/core/constants/hive_table_constant.dart';
import 'package:liquor_shop/features/auth/domain/entities/auth_entity.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'auth_hive_model.g.dart';

@HiveType(typeId: HiveTableConstant.userTypeId)
class AuthHiveModel extends HiveObject {
  @HiveField(0)
  final String userId;

  @HiveField(1)
  final String fullName;

  @HiveField(2)
  final String email;

  @HiveField(3)
  final String password;

  @HiveField(4)
  final String role;

  @HiveField(5)
  final bool ageVerified;

  @HiveField(6)
  final String? avatarUrl;

  @HiveField(7)
  final String? bio;

  AuthHiveModel({
    String? userId,
    required this.fullName,
    required this.email,
    required this.password,
    this.role = 'user',
    this.ageVerified = false,
    this.avatarUrl,
    this.bio,
  }) : userId = userId ?? const Uuid().v4();

  factory AuthHiveModel.fromEntity(AuthEntity entity) {
    return AuthHiveModel(
      userId: entity.userId,
      fullName: entity.fullName,
      email: entity.email.toLowerCase(),
      password: entity.password,
      role: entity.role,
      ageVerified: entity.ageVerified,
      avatarUrl: entity.avatarUrl,
      bio: entity.bio,
    );
  }

  AuthEntity toEntity() {
    return AuthEntity(
      userId: userId,
      fullName: fullName,
      email: email,
      password: password,
      role: role,
      ageVerified: ageVerified,
      avatarUrl: avatarUrl,
      bio: bio,
    );
  }

  factory AuthHiveModel.fromJson(Map<String, dynamic> json) {
    return AuthHiveModel(
      userId: (json['id'] ?? json['_id'])?.toString(),
      fullName: json['fullName'] as String? ?? '',
      email: (json['email'] as String).toLowerCase(),
      password: '',
      role: json['role'] as String? ?? 'user',
      ageVerified: json['ageVerified'] as bool? ?? false,
      avatarUrl: json['profilePicture'] as String?,
      bio: json['bio'] as String?,
    );
  }
}
