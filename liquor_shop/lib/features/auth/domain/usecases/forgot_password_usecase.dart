import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquor_shop/core/error/failures.dart';
import 'package:liquor_shop/core/usecases/app_usecase.dart';
import 'package:liquor_shop/features/auth/data/repositories/auth_repository.dart';
import 'package:liquor_shop/features/auth/domain/repositories/auth_repository.dart';

final forgotPasswordUseCaseProvider = Provider<ForgotPasswordUseCase>((ref) {
  return ForgotPasswordUseCase(ref.read(authRepositoryProvider));
});

class ForgotPasswordUseCase implements UsecaseWithParams<String, String> {
  final IAuthRepository _authRepository;

  ForgotPasswordUseCase(this._authRepository);

  @override
  Future<Either<Failure, String>> call(String email) {
    return _authRepository.forgotPassword(email);
  }
}
