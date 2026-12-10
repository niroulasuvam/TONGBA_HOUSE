import 'package:liquor_shop/core/error/failures.dart';
import 'package:liquor_shop/core/usecases/app_usecase.dart';
import 'package:liquor_shop/features/auth/data/repositories/auth_repository.dart';
import 'package:liquor_shop/features/auth/domain/entities/auth_entity.dart';
import 'package:liquor_shop/features/auth/domain/repositories/auth_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final registerUseCaseProvider = Provider<RegisterUseCase>((ref) {
  return RegisterUseCase(ref.read(authRepositoryProvider));
});

class RegisterParams extends Equatable {
  final String fullName;
  final String email;
  final String password;
  final bool ageVerified;

  const RegisterParams({
    required this.fullName,
    required this.email,
    required this.password,
    this.ageVerified = false,
  });

  @override
  List<Object?> get props => [fullName, email, password, ageVerified];
}

class RegisterUseCase implements UsecaseWithParams<bool, RegisterParams> {
  final IAuthRepository _authRepository;

  RegisterUseCase(this._authRepository);

  @override
  Future<Either<Failure, bool>> call(RegisterParams params) {
    final user = AuthEntity(
      fullName: params.fullName,
      email: params.email,
      password: params.password,
      ageVerified: params.ageVerified,
    );

    return _authRepository.register(user);
  }
}
