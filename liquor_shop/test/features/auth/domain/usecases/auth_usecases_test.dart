import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquor_shop/core/error/failures.dart';
import 'package:liquor_shop/features/auth/domain/entities/auth_entity.dart';
import 'package:liquor_shop/features/auth/domain/repositories/auth_repository.dart';
import 'package:liquor_shop/features/auth/domain/usecases/forgot_password_usecase.dart';
import 'package:liquor_shop/features/auth/domain/usecases/get_current_usecase.dart';
import 'package:liquor_shop/features/auth/domain/usecases/google_login_usecase.dart';
import 'package:liquor_shop/features/auth/domain/usecases/login_usecase.dart';
import 'package:liquor_shop/features/auth/domain/usecases/logout_usecase.dart';
import 'package:liquor_shop/features/auth/domain/usecases/register_usecase.dart';
import 'package:liquor_shop/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:liquor_shop/features/auth/domain/usecases/upload_avatar_usecase.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements IAuthRepository {}

class FakeAuthEntity extends Fake implements AuthEntity {}

class FakeFile extends Fake implements File {}

void main() {
  late MockAuthRepository repository;

  setUpAll(() {
    registerFallbackValue(FakeAuthEntity());
    registerFallbackValue(FakeFile());
  });

  setUp(() {
    repository = MockAuthRepository();
  });

  const tUser = AuthEntity(
    userId: 'u1',
    fullName: 'Jane Doe',
    email: 'jane@example.com',
    password: '',
    role: 'user',
  );
  const tFailure = ApiFailure(message: 'Something went wrong');

  group('LoginUseCase', () {
    test('returns the user on successful login', () async {
      when(() => repository.login('jane@example.com', 'secret1'))
          .thenAnswer((_) async => const Right(tUser));

      final result = await LoginUseCase(repository)(
        const LoginParams(email: 'jane@example.com', password: 'secret1'),
      );

      expect(result, const Right(tUser));
      verify(() => repository.login('jane@example.com', 'secret1')).called(1);
    });

    test('returns a Failure when credentials are invalid', () async {
      when(() => repository.login(any(), any())).thenAnswer((_) async => const Left(tFailure));

      final result = await LoginUseCase(repository)(
        const LoginParams(email: 'jane@example.com', password: 'wrong'),
      );

      expect(result, const Left(tFailure));
    });
  });

  test('RegisterUseCase builds an AuthEntity and delegates to the repository', () async {
    when(() => repository.register(any())).thenAnswer((_) async => const Right(true));

    final result = await RegisterUseCase(repository)(
      const RegisterParams(fullName: 'Jane Doe', email: 'jane@example.com', password: 'secret1'),
    );

    expect(result, const Right(true));
    final captured = verify(() => repository.register(captureAny())).captured.single as AuthEntity;
    expect(captured.fullName, 'Jane Doe');
    expect(captured.email, 'jane@example.com');
  });

  test('LogoutUseCase delegates to the repository', () async {
    when(() => repository.logout()).thenAnswer((_) async => const Right(true));

    final result = await LogoutUseCase(repository)();

    expect(result, const Right(true));
    verify(() => repository.logout()).called(1);
  });

  test('GetCurrentUseCase returns the cached/remote user', () async {
    when(() => repository.getCurrentUser()).thenAnswer((_) async => const Right(tUser));

    final result = await GetCurrentUseCase(repository)();

    expect(result, const Right(tUser));
  });

  test('GoogleLoginUseCase forwards the ID token to the repository', () async {
    when(() => repository.loginWithGoogle('id-token-123')).thenAnswer((_) async => const Right(tUser));

    final result = await GoogleLoginUseCase(repository)('id-token-123');

    expect(result, const Right(tUser));
    verify(() => repository.loginWithGoogle('id-token-123')).called(1);
  });

  test('ForgotPasswordUseCase forwards the email to the repository', () async {
    when(() => repository.forgotPassword('jane@example.com'))
        .thenAnswer((_) async => const Right('Reset code sent.'));

    final result = await ForgotPasswordUseCase(repository)('jane@example.com');

    expect(result, const Right('Reset code sent.'));
  });

  group('ResetPasswordUseCase', () {
    test('returns a success message when the OTP is valid', () async {
      when(() => repository.resetPassword(email: any(named: 'email'), otp: any(named: 'otp'), newPassword: any(named: 'newPassword')))
          .thenAnswer((_) async => const Right('Password updated.'));

      final result = await ResetPasswordUseCase(repository)(
        const ResetPasswordParams(email: 'jane@example.com', otp: '123456', newPassword: 'newSecret1'),
      );

      expect(result, const Right('Password updated.'));
    });

    test('returns a Failure when the OTP is invalid', () async {
      when(() => repository.resetPassword(email: any(named: 'email'), otp: any(named: 'otp'), newPassword: any(named: 'newPassword')))
          .thenAnswer((_) async => const Left(ApiFailure(message: 'Invalid code.')));

      final result = await ResetPasswordUseCase(repository)(
        const ResetPasswordParams(email: 'jane@example.com', otp: '000000', newPassword: 'newSecret1'),
      );

      expect(result, const Left(ApiFailure(message: 'Invalid code.')));
    });
  });

  test('UploadAvatarUseCase forwards the file to the repository', () async {
    final file = File('avatar.png');
    when(() => repository.uploadAvatar(any())).thenAnswer((_) async => const Right(tUser));

    final result = await UploadAvatarUseCase(repository)(file);

    expect(result, const Right(tUser));
    verify(() => repository.uploadAvatar(file)).called(1);
  });
}
