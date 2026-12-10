import 'package:local_auth/local_auth.dart';

/// Thin wrapper around [LocalAuthentication] used for both the login
/// shortcut and the "confirm with fingerprint" step before placing an order.
class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final deviceSupported = await _auth.isDeviceSupported();
      return canCheck && deviceSupported;
    } catch (_) {
      return false;
    }
  }

  /// Prompts the OS biometric UI. Falls back to device PIN/pattern if no
  /// fingerprint/face is enrolled, rather than dead-ending the user.
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
      );
    } catch (_) {
      return false;
    }
  }
}
