import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final biometricCredentialsStoreProvider = Provider<BiometricCredentialsStore>((ref) {
  return BiometricCredentialsStore();
});

class BiometricLoginCredentials {
  final String email;
  final String password;

  const BiometricLoginCredentials({required this.email, required this.password});
}

/// Persists the email/password used to unlock the app with a fingerprint,
/// in the OS-backed secure storage (Keystore/Keychain) - the same mechanism
/// already used for the JWT access token, never Hive or plain prefs.
class BiometricCredentialsStore {
  static const _emailKey = 'biometric_login_email';
  static const _passwordKey = 'biometric_login_password';

  final _storage = const FlutterSecureStorage();

  Future<void> save({required String email, required String password}) async {
    await _storage.write(key: _emailKey, value: email);
    await _storage.write(key: _passwordKey, value: password);
  }

  Future<BiometricLoginCredentials?> read() async {
    final email = await _storage.read(key: _emailKey);
    final password = await _storage.read(key: _passwordKey);
    if (email == null || password == null) return null;
    return BiometricLoginCredentials(email: email, password: password);
  }

  Future<bool> hasSavedCredentials() async {
    return await _storage.read(key: _emailKey) != null;
  }

  Future<void> clear() async {
    await _storage.delete(key: _emailKey);
    await _storage.delete(key: _passwordKey);
  }
}
