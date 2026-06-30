import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DeviceFingerprintService {
  DeviceFingerprintService._();

  //////////////////////////////////////////////////
  // STORAGE
  //////////////////////////////////////////////////

  static const FlutterSecureStorage
      _secureStorage =
      FlutterSecureStorage();

  static const String
      _fingerprintKey =
      'gilbatech_device_fingerprint';

  //////////////////////////////////////////////////
  // GET DEVICE FINGERPRINT
  //////////////////////////////////////////////////

  static Future<String>
      getDeviceFingerprint() async {
    try {
      //////////////////////////////////////////////////
      // EXISTING STORED FINGERPRINT
      //////////////////////////////////////////////////

      final existing =
          await _secureStorage.read(
        key: _fingerprintKey,
      );

      //////////////////////////////////////////////////
      // VALID EXISTING
      //////////////////////////////////////////////////

      if (existing != null &&
          existing.trim().isNotEmpty &&
          existing !=
              'INVALID_DEVICE') {
        return existing;
      }

      //////////////////////////////////////////////////
      // GENERATE NEW
      //////////////////////////////////////////////////

      final generated =
          await _generateFingerprint();

      //////////////////////////////////////////////////
      // SAVE SECURELY
      //////////////////////////////////////////////////

      await _secureStorage.write(
        key: _fingerprintKey,
        value: generated,
      );

      return generated;
    } catch (e) {
      debugPrint(
        'Device fingerprint read error: $e',
      );

      return 'INVALID_DEVICE';
    }
  }

  //////////////////////////////////////////////////
  // GENERATE DEVICE FINGERPRINT
  //////////////////////////////////////////////////

  static Future<String>
      _generateFingerprint() async {
    try {
      final deviceInfo =
          DeviceInfoPlugin();

      String rawData = '';

      //////////////////////////////////////////////////
      // ANDROID
      //////////////////////////////////////////////////

      if (defaultTargetPlatform ==
          TargetPlatform.android) {
        final androidInfo =
            await deviceInfo.androidInfo;

        rawData = [
          //////////////////////////////////////////////////
          // STABLE HARDWARE VALUES
          //////////////////////////////////////////////////

          androidInfo.brand,
          androidInfo.manufacturer,
          androidInfo.model,
          androidInfo.device,
          androidInfo.hardware,
          androidInfo.board,
          androidInfo.product,
          androidInfo.fingerprint,

          //////////////////////////////////////////////////
          // OS
          //////////////////////////////////////////////////

          androidInfo.version.release,
          androidInfo.version.sdkInt
              .toString(),
        ].join('|');
      }

      //////////////////////////////////////////////////
      // WINDOWS
      //////////////////////////////////////////////////

      else if (defaultTargetPlatform ==
          TargetPlatform.windows) {
        final windowsInfo =
            await deviceInfo.windowsInfo;

        rawData = [
          windowsInfo.computerName,
          windowsInfo.numberOfCores
              .toString(),
          windowsInfo.systemMemoryInMegabytes
              .toString(),
          windowsInfo.userName,
        ].join('|');
      }

      //////////////////////////////////////////////////
      // LINUX
      //////////////////////////////////////////////////

      else if (defaultTargetPlatform ==
          TargetPlatform.linux) {
        final linuxInfo =
            await deviceInfo.linuxInfo;

        rawData = [
          linuxInfo.machineId ?? '',
          linuxInfo.name,
          linuxInfo.prettyName,
          linuxInfo.variant ?? '',
        ].join('|');
      }

      //////////////////////////////////////////////////
      // MACOS
      //////////////////////////////////////////////////

      else if (defaultTargetPlatform ==
          TargetPlatform.macOS) {
        final macInfo =
            await deviceInfo.macOsInfo;

        rawData = [
          macInfo.computerName,
          macInfo.hostName,
          macInfo.arch,
          macInfo.model,
          macInfo.kernelVersion,
        ].join('|');
      }

      //////////////////////////////////////////////////
      // IOS
      //////////////////////////////////////////////////

      else if (defaultTargetPlatform ==
          TargetPlatform.iOS) {
        final iosInfo =
            await deviceInfo.iosInfo;

        rawData = [
          iosInfo.identifierForVendor ??
              '',
          iosInfo.name,
          iosInfo.model,
          iosInfo.systemName,
          iosInfo.systemVersion,
        ].join('|');
      }

      //////////////////////////////////////////////////
      // UNSUPPORTED PLATFORM
      //////////////////////////////////////////////////

      else {
        rawData =
            'UNSUPPORTED_PLATFORM';
      }

      //////////////////////////////////////////////////
      // EMPTY PROTECTION
      //////////////////////////////////////////////////

      if (rawData
          .trim()
          .isEmpty) {
        return 'INVALID_DEVICE';
      }

      //////////////////////////////////////////////////
      // HASH
      //////////////////////////////////////////////////

      final bytes =
          utf8.encode(rawData);

      final digest =
          sha256.convert(bytes);

      return digest.toString()
          .toUpperCase();
    } catch (e) {
      debugPrint(
        'Generate fingerprint error: $e',
      );

      return 'INVALID_DEVICE';
    }
  }

  //////////////////////////////////////////////////
  // VERIFY DEVICE
  //////////////////////////////////////////////////

  static Future<bool>
      verifyFingerprint(
    String fingerprint,
  ) async {
    try {
      final current =
          await getDeviceFingerprint();

      return current ==
          fingerprint;
    } catch (e) {
      debugPrint(
        'Verify fingerprint error: $e',
      );

      return false;
    }
  }

  //////////////////////////////////////////////////
  // RESET FINGERPRINT
  //////////////////////////////////////////////////

  static Future<void>
      resetFingerprint() async {
    try {
      await _secureStorage.delete(
        key: _fingerprintKey,
      );
    } catch (e) {
      debugPrint(
        'Reset fingerprint error: $e',
      );
    }
  }
}