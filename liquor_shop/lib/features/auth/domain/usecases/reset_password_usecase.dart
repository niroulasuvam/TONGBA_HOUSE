import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquor_shop/core/error/failures.dart';
import 'package:liquor_shop/core/usecases/app_usecase.dart';
import 'package:liquor_shop/features/auth/data/repositories/auth_repository.dart';
import 'package:liquor_shop/features/auth/domain/repositories/auth_repository.dart';

final resetPasswordUseCaseProvider = Provider<ResetPasswordUseCase>((ref) {
  return ResetPasswordUseCase(ref.read(authRepositoryProvider));
});

class ResetPasswordParams extends Equatable {
  final String email;
  final String otp;
  final String newPassword;

  const ResetPasswordParams({required this.email, required this.otp, required this.newPassword});

  @override
  List<Object?> get props => [email, otp, newPassword];
}

class ResetPasswordUseCase implements UsecaseWithParams<String, ResetPasswordParams> {
  final IAuthRepository _authRepository;

  ResetPasswordUseCase(this._authRepository);

  @override
  Future<Either<Failure, String>> call(ResetPasswordParams params) {
    return _authRepository.resetPassword(
      email: params.email,
      otp: params.otp,
      newPassword: params.newPassword,
    );
  }
}
