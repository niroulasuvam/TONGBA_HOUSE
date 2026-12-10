import 'package:liquor_shop/core/error/failures.dart';
import 'package:liquor_shop/core/usecases/app_usecase.dart';
import 'package:liquor_shop/features/auth/data/repositories/auth_repository.dart';
import 'package:liquor_shop/features/auth/domain/entities/auth_entity.dart';
import 'package:liquor_shop/features/auth/domain/repositories/auth_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final googleLoginUseCaseProvider = Provider<GoogleLoginUseCase>((ref) {
  return GoogleLoginUseCase(ref.read(authRepositoryProvider));
});

class GoogleLoginUseCase implements UsecaseWithParams<AuthEntity, String> {
  final IAuthRepository _authRepository;

  GoogleLoginUseCase(this._authRepository);

  @override
  Future<Either<Failure, AuthEntity>> call(String idToken) {
    return _authRepository.loginWithGoogle(idToken);
  }
}
