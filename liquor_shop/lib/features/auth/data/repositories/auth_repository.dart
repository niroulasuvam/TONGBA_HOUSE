import 'dart:io';

import 'package:dio/dio.dart';
import 'package:liquor_shop/core/error/failures.dart';
import 'package:liquor_shop/features/auth/data/datasources/local/auth_local_datasource.dart';
import 'package:liquor_shop/features/auth/data/datasources/remote/auth_remote_datasource.dart';
import 'package:liquor_shop/features/auth/data/models/auth_hive_model.dart';
import 'package:liquor_shop/features/auth/domain/entities/auth_entity.dart';
import 'package:liquor_shop/features/auth/domain/repositories/auth_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.read(authRemoteDatasourceProvider),
    ref.read(authLocalDatasourceProvider),
  );
});

class AuthRepositoryImpl implements IAuthRepository {
  final AuthRemoteDatasource _remoteDatasource;
  final AuthLocalDatasource _localDatasource;

  AuthRepositoryImpl(this._remoteDatasource, this._localDatasource);

  @override
  Future<Either<Failure, AuthEntity>> getCurrentUser() async {
    try {
      // The backend's /auth/me only echoes the JWT payload (sub/email/role),
      // not the full profile, so the local cache (populated at login/register
      // with the complete user) is the richer source and takes priority.
      final cachedUser = await _localDatasource.getCurrentUser();
      if (cachedUser != null) {
        return Right(cachedUser.toEntity());
      }

      final remoteUser = await _remoteDatasource.getCurrentUser();
      if (remoteUser != null) {
        await _localDatasource.cacheUser(remoteUser);
        return Right(remoteUser.toEntity());
      }

      return const Left(LocalDatabaseFailure(message: 'No active session.'));
    } catch (error) {
      return Left(LocalDatabaseFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthEntity>> login(
    String email,
    String password,
  ) async {
    try {
      final user = await _remoteDatasource.login(email, password);
      if (user == null) {
        return const Left(ApiFailure(message: 'Invalid email or password.'));
      }
      await _localDatasource.cacheUser(user);
      return Right(user.toEntity());
    } on DioException catch (error) {
      return Left(ApiFailure(message: _extractMessage(error), statusCode: error.response?.statusCode));
    } catch (error) {
      return Left(ApiFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthEntity>> loginWithGoogle(String idToken) async {
    try {
      final user = await _remoteDatasource.loginWithGoogle(idToken);
      if (user == null) {
        return const Left(ApiFailure(message: 'Google sign-in failed.'));
      }
      await _localDatasource.cacheUser(user);
      return Right(user.toEntity());
    } on DioException catch (error) {
      return Left(ApiFailure(message: _extractMessage(error), statusCode: error.response?.statusCode));
    } catch (error) {
      return Left(ApiFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> forgotPassword(String email) async {
    try {
      return Right(await _remoteDatasource.forgotPassword(email));
    } on DioException catch (error) {
      return Left(ApiFailure(message: _extractMessage(error), statusCode: error.response?.statusCode));
    } catch (error) {
      return Left(ApiFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final message = await _remoteDatasource.resetPassword(email: email, otp: otp, newPassword: newPassword);
      return Right(message);
    } on DioException catch (error) {
      return Left(ApiFailure(message: _extractMessage(error), statusCode: error.response?.statusCode));
    } catch (error) {
      return Left(ApiFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> logout() async {
    try {
      await _localDatasource.logout();
      return Right(await _remoteDatasource.logout());
    } catch (error) {
      return Left(ApiFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> register(AuthEntity entity) async {
    try {
      final model = AuthHiveModel.fromEntity(entity);
      return Right(await _remoteDatasource.register(model));
    } on DioException catch (error) {
      return Left(ApiFailure(message: _extractMessage(error), statusCode: error.response?.statusCode));
    } catch (error) {
      return Left(ApiFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthEntity>> uploadAvatar(File file) async {
    try {
      final avatarUrl = await _remoteDatasource.uploadAvatar(file);
      // Fall back to the remote profile (not a blank placeholder) if the
      // local cache missed, so a cold cache never wipes the user's name.
      final cachedUser = await _localDatasource.getCurrentUser() ?? await _remoteDatasource.getCurrentUser();
      if (cachedUser == null) {
        return const Left(LocalDatabaseFailure(message: 'No active session.'));
      }
      final updatedEntity = cachedUser.toEntity().copyWith(avatarUrl: avatarUrl);
      await _localDatasource.cacheUser(AuthHiveModel.fromEntity(updatedEntity));
      return Right(updatedEntity);
    } on DioException catch (error) {
      return Left(ApiFailure(message: _extractMessage(error), statusCode: error.response?.statusCode));
    } catch (error) {
      return Left(ApiFailure(message: error.toString()));
    }
  }

  String _extractMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['message'] != null) {
      final message = data['message'];
      return message is List ? message.join(', ') : message.toString();
    }
    return error.message ?? 'Something went wrong. Please try again.';
  }
}
