import 'package:flutter/foundation.dart';

import 'package:local_auth/local_auth.dart';

class BiometricService {
  BiometricService._();

  //////////////////////////////////////////////////
  // LOCAL AUTH
  //////////////////////////////////////////////////

  static final LocalAuthentication
      _auth =
      LocalAuthentication();

  //////////////////////////////////////////////////
  // CHECK SUPPORT
  //////////////////////////////////////////////////

  static Future<bool>
      isBiometricSupported() async {
    try {
      final canCheck =
          await _auth.canCheckBiometrics;

      final supported =
          await _auth.isDeviceSupported();

      return canCheck && supported;
    } catch (e) {
      debugPrint(
        'Biometric Support Error: $e',
      );

      return false;
    }
  }

  //////////////////////////////////////////////////
  // AVAILABLE BIOMETRICS
  //////////////////////////////////////////////////

  static Future<List<BiometricType>>
      getAvailableBiometrics() async {
    try {
      return await _auth
          .getAvailableBiometrics();
    } catch (e) {
      debugPrint(
        'Biometric List Error: $e',
      );

      return [];
    }
  }

  //////////////////////////////////////////////////
  // AUTHENTICATE
  //////////////////////////////////////////////////

  static Future<bool>
      authenticate() async {
    try {
      final result =
          await _auth.authenticate(
        localizedReason:
            'Authenticate to access Gilbatech POS',
      );

      return result;
    } catch (e) {
      debugPrint(
        'Biometric Authentication Error: $e',
      );

      return false;
    }
  }
}