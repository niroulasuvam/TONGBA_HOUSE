import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquor_shop/core/error/failures.dart';
import 'package:liquor_shop/features/auth/data/repositories/auth_repository.dart' show authRepositoryProvider;
import 'package:liquor_shop/features/auth/domain/entities/auth_entity.dart';
import 'package:liquor_shop/features/auth/domain/repositories/auth_repository.dart';
import 'package:liquor_shop/theme/theme.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements IAuthRepository {}

class FakeAuthEntity extends Fake implements AuthEntity {}

void registerWidgetTestFallbacks() {
  registerFallbackValue(FakeAuthEntity());
}

/// Pumps [child] inside a real MaterialApp + ProviderScope with the auth
/// repository stubbed, so widgets never reach a real Dio/Hive/SecureStorage
/// call in the test sandbox. Pass a specific mock (already stubbed with
/// `when(...)`) to control what a screen sees.
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  MockAuthRepository? authRepository,
}) async {
  final authRepo = authRepository ?? MockAuthRepository();
  if (authRepository == null) {
    when(() => authRepo.getCurrentUser()).thenAnswer((_) async => const Left(LocalDatabaseFailure()));
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(authRepo)],
      child: MaterialApp(theme: AppTheme.lightTheme, home: child),
    ),
  );
  await tester.pump();
}
