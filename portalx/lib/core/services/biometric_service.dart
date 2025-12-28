import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class BiometricService {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // Check if biometric hardware is available
  Future<bool> isBiometricAvailable() async {
    try {
      return await _localAuth.canCheckBiometrics ||
          await _localAuth.isDeviceSupported();
    } on PlatformException catch (e) {
      print("Biometric check error: $e");
      return false;
    }
  }

  // Check if user has biometric enrolled (fingerprint/face ID)
  Future<bool> hasBiometricEnrolled() async {
    try {
      return await _localAuth.canCheckBiometrics &&
          (await _localAuth.getAvailableBiometrics()).isNotEmpty;
    } on PlatformException catch (e) {
      print("Check enrolled error: $e");
      return false;
    }
  }

  // Get available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      print("Get biometrics error: $e");
      return [];
    }
  }

  // Get biometric type as string (Face ID, Fingerprint, etc.)
  Future<String> getBiometricTypeString() async {
    try {
      final biometrics = await getAvailableBiometrics();
      
      if (biometrics.contains(BiometricType.face)) {
        return 'Face ID';
      } else if (biometrics.contains(BiometricType.fingerprint)) {
        return 'Fingerprint';
      } else if (biometrics.contains(BiometricType.iris)) {
        return 'Iris Scanner';
      } else {
        return 'Biometric';
      }
    } catch (e) {
      return 'Biometric';
    }
  }

  // Check if biometric is enabled for current user
  Future<bool> isBiometricEnabled() async {
    try {
      final enabled = await _secureStorage.read(key: 'biometric_enabled');
      return enabled == 'true';
    } catch (e) {
      print("Check enabled error: $e");
      return false;
    }
  }

  // Get stored credentials
  Future<Map<String, String?>> getStoredCredentials() async {
    try {
      final email = await _secureStorage.read(key: 'biometric_email');
      final password = await _secureStorage.read(key: 'biometric_password');
      return {'email': email, 'password': password};
    } catch (e) {
      print("Get credentials error: $e");
      return {'email': null, 'password': null};
    }
  }

  // Store credentials for biometric login
  Future<void> storeCredentials(String email, String password) async {
    try {
      await _secureStorage.write(key: 'biometric_email', value: email);
      await _secureStorage.write(key: 'biometric_password', value: password);
      await _secureStorage.write(key: 'biometric_enabled', value: 'true');
    } catch (e) {
      print("Store credentials error: $e");
      rethrow;
    }
  }

  // Clear stored credentials
  Future<void> clearCredentials() async {
    try {
      await _secureStorage.delete(key: 'biometric_email');
      await _secureStorage.delete(key: 'biometric_password');
      await _secureStorage.delete(key: 'biometric_enabled');
    } catch (e) {
      print("Clear credentials error: $e");
      rethrow;
    }
  }

  // Authenticate with biometrics
  Future<bool> authenticate({
    String? reason = 'Authenticate to login to PortalX',
    String? cancelButton = 'Cancel',
    bool stickyAuth = false,
  }) async {
    try {
      final isAvailable = await isBiometricAvailable();
      if (!isAvailable) {
        throw Exception('Biometric authentication not available');
      }

      return await _localAuth.authenticate(
        localizedReason: reason ?? 'Authenticate to login',
        options: AuthenticationOptions(
          stickyAuth: stickyAuth,
          biometricOnly: true,
          useErrorDialogs: true,
          sensitiveTransaction: false,
        ),
      );
    } on PlatformException catch (e) {
      print("Authentication error: $e");
      return false;
    }
  }

  // Check if biometric should be offered (available + enabled)
  Future<bool> shouldOfferBiometric() async {
    final available = await isBiometricAvailable();
    final enrolled = await hasBiometricEnrolled();
    final enabled = await isBiometricEnabled();
    return available && enrolled && enabled;
  }
}