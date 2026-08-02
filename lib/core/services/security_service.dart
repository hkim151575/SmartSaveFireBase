import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

class SecurityService {
  SecurityService(this._localAuth);

  final LocalAuthentication _localAuth;

  bool get isSupportedPlatform {
    if (kIsWeb) {
      return false;
    }
    return true;
  }

  /// Whether the device can be used to unlock the app via `authenticate()`.
  ///
  /// Deliberately uses `isDeviceSupported()` only, NOT `canCheckBiometrics`.
  /// `canCheckBiometrics` only detects a physical biometric sensor
  /// (fingerprint reader / IR face camera) with an enrolled biometric.
  /// A Windows Hello PIN (or macOS password, Android device PIN, etc.) is
  /// classified by local_auth as a "device credential", not a biometric,
  /// so relying on `canCheckBiometrics` alone would keep this switch
  /// permanently disabled on machines secured only by a PIN/password —
  /// even though `authenticate(biometricOnly: false)` happily accepts it.
  Future<bool> canUseBiometrics() async {
    if (!isSupportedPlatform) {
      return false;
    }

    try {
      return await _localAuth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate() async {
    if (!isSupportedPlatform) {
      return false;
    }

    try {
      return await _localAuth.authenticate(
        localizedReason: 'Authenticate to unlock your expense data',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  /// Generates a random, unique salt used to hash a PIN.
  /// Each user gets their own salt so two identical PINs never produce
  /// the same stored hash (protects against rainbow-table style attacks).
  String generateSalt({int length = 16}) {
    final Random random = Random.secure();
    final List<int> bytes = List<int>.generate(
      length,
      (_) => random.nextInt(256),
    );
    return base64Url.encode(bytes);
  }

  /// Hashes a PIN with the given salt using SHA-256.
  /// The raw PIN is never stored anywhere, only this hash is persisted.
  String hashPin(String pin, String salt) {
    final Digest digest = sha256.convert(utf8.encode('$salt:$pin'));
    return digest.toString();
  }

  /// Verifies a PIN attempt against a stored salt + hash.
  /// Uses a constant-time comparison to reduce timing-attack surface.
  bool verifyPin(String pin, String salt, String storedHash) {
    if (storedHash.isEmpty || salt.isEmpty) {
      return false;
    }
    final String candidateHash = hashPin(pin, salt);
    return _constantTimeEquals(candidateHash, storedHash);
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) {
      return false;
    }
    int result = 0;
    for (int i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }
}