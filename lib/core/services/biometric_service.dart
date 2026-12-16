import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Result of the gate that must pass before any CSV leaves the app.
class BiometricResult {
  const BiometricResult.passed()
      : passed = true,
        unsupported = false,
        message = null;

  const BiometricResult.cancelled()
      : passed = false,
        unsupported = false,
        message = 'Export cancelled.';

  const BiometricResult.unsupported()
      : passed = false,
        unsupported = true,
        message = 'Add a fingerprint or screen lock to this device first.';

  const BiometricResult.failed(String reason)
      : passed = false,
        unsupported = false,
        message = reason;

  final bool passed;
  final bool unsupported;
  final String? message;
}

/// Fingerprint, face or device-credential check in front of the export.
class BiometricService {
  BiometricService({LocalAuthentication? authentication})
      : _auth = authentication ?? LocalAuthentication();

  final LocalAuthentication _auth;

  Future<BiometricResult> authenticate() async {
    try {
      final bool supported = await _auth.isDeviceSupported();
      final bool biometrics = await _auth.canCheckBiometrics;
      if (!supported && !biometrics) {
        return const BiometricResult.unsupported();
      }
      final bool ok = await _auth.authenticate(
        localizedReason: 'Confirm it is you to export feedback',
        biometricOnly: false,
        sensitiveTransaction: true,
        persistAcrossBackgrounding: true,
      );
      return ok ? const BiometricResult.passed() : const BiometricResult.cancelled();
    } on PlatformException catch (error) {
      if (error.code == 'NotAvailable' || error.code == 'NotEnrolled') {
        return const BiometricResult.unsupported();
      }
      return BiometricResult.failed(error.message ?? 'Authentication failed.');
    }
  }
}
