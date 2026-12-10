import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _biometricEnabledKey = 'biometric_enabled';

/// Whether the user has explicitly opted into fingerprint login and
/// fingerprint order confirmation, via Settings. Off by default - neither
/// feature shows up anywhere until this is turned on.
final biometricPreferencesProvider =
    NotifierProvider<BiometricPreferencesNotifier, bool>(BiometricPreferencesNotifier.new);

class BiometricPreferencesNotifier extends Notifier<bool> {
  @override
  bool build() {
    Future.microtask(_load);
    return false;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_biometricEnabledKey) ?? false;
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_biometricEnabledKey, enabled);
  }
}
