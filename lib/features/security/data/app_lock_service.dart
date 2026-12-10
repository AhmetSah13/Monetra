import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

enum AuthOutcome { success, cancelled, unavailable, lockedOut, failed }

/// Device authentication and the app-lock flag. The flag is kept in secure
/// storage so it cannot be switched off by editing plain preferences.
class AppLockService {
  static const _key = 'app_lock';
  final _storage = const FlutterSecureStorage();
  final _auth = LocalAuthentication();

  /// Browsers offer no device authentication here, so the lock is mobile only.
  Future<bool> isEnabled() async {
    if (kIsWeb) return false;
    try {
      return await _storage.read(key: _key) == 'on';
    } on Object catch (e) {
      // Unreadable: stay locked. Device authentication still opens the app.
      debugPrint('App lock flag unreadable: $e');
      return true;
    }
  }

  Future<void> setEnabled(bool on) =>
      on ? _storage.write(key: _key, value: 'on') : _storage.delete(key: _key);

  /// Biometrics with the device PIN, pattern or password as the fallback.
  Future<AuthOutcome> authenticate(String reason) async {
    try {
      if (!await _auth.isDeviceSupported()) return AuthOutcome.unavailable;
      return await _auth.authenticate(
            localizedReason: reason,
            persistAcrossBackgrounding: true,
          )
          ? AuthOutcome.success
          : AuthOutcome.failed;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.userRequestedFallback ||
        LocalAuthExceptionCode.authInProgress => AuthOutcome.cancelled,
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noBiometricHardware => AuthOutcome.unavailable,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => AuthOutcome.lockedOut,
        _ => AuthOutcome.failed,
      };
    } on Object catch (e) {
      debugPrint('Authentication error: $e');
      return AuthOutcome.failed;
    }
  }
}
