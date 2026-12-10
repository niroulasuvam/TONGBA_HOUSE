import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:liquor_shop/core/providers/biometric_preferences_provider.dart';
import 'package:liquor_shop/core/providers/biometric_provider.dart';
import 'package:liquor_shop/core/services/biometric/biometric_credentials_store.dart';
import 'package:liquor_shop/core/services/biometric/biometric_service.dart';
import 'package:liquor_shop/features/auth/domain/usecases/get_current_usecase.dart';
import 'package:liquor_shop/features/auth/domain/usecases/google_login_usecase.dart';
import 'package:liquor_shop/features/auth/domain/usecases/login_usecase.dart';
import 'package:liquor_shop/features/auth/domain/usecases/logout_usecase.dart';
import 'package:liquor_shop/features/auth/domain/usecases/register_usecase.dart';
import 'package:liquor_shop/features/auth/domain/usecases/upload_avatar_usecase.dart';
import 'package:liquor_shop/features/auth/presentation/state/auth_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authViewModelProvider = NotifierProvider<AuthViewModel, AuthState>(
  AuthViewModel.new,
);

class AuthViewModel extends Notifier<AuthState> {
  late final LoginUseCase _loginUseCase;
  late final GoogleLoginUseCase _googleLoginUseCase;
  late final RegisterUseCase _registerUseCase;
  late final LogoutUseCase _logoutUseCase;
  late final GetCurrentUseCase _getCurrentUseCase;
  late final UploadAvatarUseCase _uploadAvatarUseCase;
  late final BiometricService _biometricService;
  late final BiometricCredentialsStore _biometricCredentialsStore;

  @override
  AuthState build() {
    _loginUseCase = ref.read(loginUseCaseProvider);
    _googleLoginUseCase = ref.read(googleLoginUseCaseProvider);
    _registerUseCase = ref.read(registerUseCaseProvider);
    _logoutUseCase = ref.read(logoutUseCaseProvider);
    _getCurrentUseCase = ref.read(getCurrentUseCaseProvider);
    _uploadAvatarUseCase = ref.read(uploadAvatarUseCaseProvider);
    _biometricService = ref.read(biometricServiceProvider);
    _biometricCredentialsStore = ref.read(biometricCredentialsStoreProvider);
    return const AuthState();
  }

  /// Whether the login screen should offer a fingerprint shortcut: the user
  /// turned it on in Settings, the device supports it, and a password login
  /// has been saved for it to replay.
  Future<bool> canUseBiometricLogin() async {
    if (!ref.read(biometricPreferencesProvider)) return false;
    if (!await _biometricService.isAvailable()) return false;
    return _biometricCredentialsStore.hasSavedCredentials();
  }

  /// Clears the saved fingerprint-login credentials; called when the user
  /// turns the Settings toggle off.
  Future<void> disableBiometricLogin() => _biometricCredentialsStore.clear();

  /// Prompts the fingerprint/PIN prompt, then logs in with whichever
  /// credentials were saved from the last successful password login.
  Future<void> loginWithBiometrics() async {
    final credentials = await _biometricCredentialsStore.read();
    if (credentials == null) {
      state = state.copyWith(
        status: AuthStatus.error,
        message: 'No saved login for fingerprint sign-in yet. Log in with your password first.',
      );
      return;
    }

    final authenticated = await _biometricService.authenticate('Log in to Tongba House');
    if (!authenticated) return; // Cancelled or failed the OS prompt; stay quiet.

    await login(email: credentials.email, password: credentials.password);
  }

  /// Restores the session from a cached/remote user, e.g. on app startup
  /// or when re-entering a screen that needs a fresh profile. Silently
  /// leaves the state untouched if there is no active session.
  Future<void> loadCurrentUser() async {
    final result = await _getCurrentUseCase();
    result.fold(
      (_) {},
      (user) => state = state.copyWith(status: AuthStatus.authenticated, user: user),
    );
  }

  Future<void> logout() async {
    await _logoutUseCase();
    state = const AuthState();
  }

  Future<bool> uploadAvatar(File file) async {
    final result = await _uploadAvatarUseCase(file);
    return result.fold(
      (failure) {
        state = state.copyWith(message: failure.message);
        return false;
      },
      (user) {
        state = state.copyWith(user: user);
        return true;
      },
    );
  }

  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(status: AuthStatus.loading, clearMessage: true);

    final trimmedEmail = email.trim();
    final result = await _loginUseCase(
      LoginParams(email: trimmedEmail, password: password),
    );

    await result.fold(
      (failure) async => state = state.copyWith(
        status: AuthStatus.error,
        message: failure.message,
      ),
      (user) async {
        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          message: 'Welcome back, ${user.fullName}!',
        );
        // Remember this login so the fingerprint shortcut can use it next time.
        await _biometricCredentialsStore.save(email: trimmedEmail, password: password);
      },
    );
  }

  Future<void> loginWithGoogle() async {
    state = state.copyWith(status: AuthStatus.loading, clearMessage: true);

    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (error) {
      // User closed the account picker; go back to the form quietly.
      if (error.code == GoogleSignInExceptionCode.canceled) {
        state = state.copyWith(status: AuthStatus.initial);
        return;
      }
      state = state.copyWith(
        status: AuthStatus.error,
        message: 'Google sign-in failed: ${error.description ?? error.code.name}',
      );
      return;
    } catch (error) {
      state = state.copyWith(status: AuthStatus.error, message: 'Google sign-in failed: $error');
      return;
    }

    final idToken = account.authentication.idToken;
    if (idToken == null) {
      state = state.copyWith(
        status: AuthStatus.error,
        message: 'Could not get Google ID token. Check Android OAuth SHA-1/SHA-256 and Web client ID.',
      );
      return;
    }

    final result = await _googleLoginUseCase(idToken);
    result.fold(
      (failure) => state = state.copyWith(status: AuthStatus.error, message: failure.message),
      (user) => state = state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        message: 'Welcome, ${user.fullName}!',
      ),
    );
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    bool ageVerified = false,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, clearMessage: true);

    final result = await _registerUseCase(
      RegisterParams(
        fullName: fullName.trim(),
        email: email.trim(),
        password: password,
        ageVerified: ageVerified,
      ),
    );

    result.fold(
      (failure) => state = state.copyWith(
        status: AuthStatus.error,
        message: failure.message,
      ),
      (_) => state = state.copyWith(
        status: AuthStatus.registered,
        message: 'Account created successfully! Please log in.',
      ),
    );
  }
}
