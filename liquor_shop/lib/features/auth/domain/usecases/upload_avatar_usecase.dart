import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquor_shop/core/error/failures.dart';
import 'package:liquor_shop/core/usecases/app_usecase.dart';
import 'package:liquor_shop/features/auth/data/repositories/auth_repository.dart';
import 'package:liquor_shop/features/auth/domain/entities/auth_entity.dart';
import 'package:liquor_shop/features/auth/domain/repositories/auth_repository.dart';

final uploadAvatarUseCaseProvider = Provider<UploadAvatarUseCase>((ref) {
  return UploadAvatarUseCase(ref.read(authRepositoryProvider));
});

class UploadAvatarUseCase implements UsecaseWithParams<AuthEntity, File> {
  final IAuthRepository _authRepository;

  UploadAvatarUseCase(this._authRepository);

  @override
  Future<Either<Failure, AuthEntity>> call(File params) {
    return _authRepository.uploadAvatar(params);
  }
}
