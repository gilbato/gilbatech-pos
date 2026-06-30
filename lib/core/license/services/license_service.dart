import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/license_model.dart';
import '../models/license_status.dart';

//////////////////////////////////////////////////
// CONFIG
//////////////////////////////////////////////////

import '../utils/license_config.dart';

//////////////////////////////////////////////////
// SERVICES
//////////////////////////////////////////////////

import 'device_fingerprint_service.dart';

class LicenseService {

  LicenseService._();

//////////////////////////////////////////////////
// CONSTANTS
//////////////////////////////////////////////////

  static const String boxName =
      'licenseBox';

  static const String licenseDataKey =
      'licenseData';

//////////////////////////////////////////////////
// SECURE STORAGE
//////////////////////////////////////////////////

  static const FlutterSecureStorage
      secureStorage =
      FlutterSecureStorage();

  static const String
      secureDeviceKey =
      'deviceKey';

  static const String
      secureLicenseKey =
      'licenseKey';

  static const String
      secureValidationKey =
      'validationKey';

//////////////////////////////////////////////////
// BOX
//////////////////////////////////////////////////

  static Future<Box>
      _openBox() async {

    if (!Hive.isBoxOpen(
      boxName,
    )) {

      return await Hive
          .openBox(
        boxName,
      );
    }

    return Hive.box(
      boxName,
    );
  }

//////////////////////////////////////////////////
// INITIALIZE
//////////////////////////////////////////////////

  static Future<void>
      initialize() async {

    try {

      final existing =
          await getLicense();

      if (existing != null) {
        return;
      }

      final deviceId =
          await DeviceFingerprintService
              .getDeviceFingerprint();

      await initializeTrialLicense(
        deviceId: deviceId,
      );

    } catch (e) {

      debugPrint(
        'License init error: $e',
      );
    }
  }

//////////////////////////////////////////////////
// TRIAL LICENSE
//////////////////////////////////////////////////

  static Future<void>
      initializeTrialLicense({

    required String deviceId,

  }) async {

    try {

      final now =
          DateTime.now();

      final license =
          LicenseModel(

        licenseKey:
            LicenseConfig
                .trialLicenseKey,

        deviceId:
            deviceId,

        firstInstallDate:
            now,

        expiryDate:

            now.add(

          Duration(

            days:
                LicenseConfig
                    .trialDays,

          ),
        ),

        lastValidationDate:
            now,

        status:
            LicenseStatus
                .trial,

        isActive:
            true,

        businessName:
            '',

      );

      await saveLicense(
        license,
      );

    } catch (e) {

      debugPrint(
        'Trial init error: $e',
      );
    }
  }

//////////////////////////////////////////////////
// SAVE
//////////////////////////////////////////////////

  static Future<void>
      saveLicense(
    LicenseModel license,
  ) async {

    try {

      final box =
          await _openBox();

      await box.put(

        licenseDataKey,

        license.toMap(),

      );

      await secureStorage.write(

        key:
            secureDeviceKey,

        value:
            license.deviceId,

      );

      await secureStorage.write(

        key:
            secureLicenseKey,

        value:
            license.licenseKey,

      );

      await secureStorage.write(

        key:
            secureValidationKey,

        value:

            DateTime.now()
                .toIso8601String(),

      );

    } catch (e) {

      debugPrint(
        'Save license error: $e',
      );
    }
  }

//////////////////////////////////////////////////
// GET LICENSE
//////////////////////////////////////////////////

  static Future<
      LicenseModel?>
      getLicense() async {

    try {

      final box =
          await _openBox();

      final data =
          box.get(
        licenseDataKey,
      );

      if (data == null) {
        return null;
      }

      return LicenseModel
          .fromMap(

        Map<String,dynamic>
            .from(data),

      );

    } catch (e) {

      debugPrint(
        'Get license error: $e',
      );

      return null;
    }
  }

//////////////////////////////////////////////////
// LICENSE STATUS
//////////////////////////////////////////////////

  static Future<
      LicenseStatus>
      getLicenseStatus()
      async {

    final license =
        await getLicense();

    if (license == null) {

      return LicenseStatus
          .freemium;
    }

    if (!license.isActive) {

      return LicenseStatus
          .freemium;
    }

    if (license.isExpired) {

      return LicenseStatus
          .expired;
    }

    return license.status;
  }

//////////////////////////////////////////////////
// COMPATIBILITY
//////////////////////////////////////////////////

  static Future<
      LicenseStatus>
      getCurrentStatus()
      async {

    return await
        getLicenseStatus();
  }

//////////////////////////////////////////////////
// REMAINING DAYS
//////////////////////////////////////////////////

  static Future<int>
      getRemainingDays()
      async {

    final license =
        await getLicense();

    return
        license
            ?.remainingDays ??
        0;
  }

//////////////////////////////////////////////////
// COMPATIBILITY
//////////////////////////////////////////////////

  static Future<int>
      getRemainingTrialDays()
      async {

    return await
        getRemainingDays();
  }

//////////////////////////////////////////////////
// PREMIUM
//////////////////////////////////////////////////

  static Future<bool>
      isPremium()
      async {

    return

        await getLicenseStatus()

        ==

        LicenseStatus
            .premium;
  }

//////////////////////////////////////////////////
// TRIAL
//////////////////////////////////////////////////

  static Future<bool>
      isTrial()
      async {

    return

        await getLicenseStatus()

        ==

        LicenseStatus
            .trial;
  }

//////////////////////////////////////////////////
// FREEMIUM
//////////////////////////////////////////////////

  static Future<bool>
      isFreemium()
      async {

    return

        await getLicenseStatus()

        ==

        LicenseStatus
            .freemium;
  }

//////////////////////////////////////////////////
// EXPIRED
//////////////////////////////////////////////////

  static Future<bool>
      isExpired()
      async {

    return

        await getLicenseStatus()

        ==

        LicenseStatus
            .expired;
  }

//////////////////////////////////////////////////
// ACTIVATED
//////////////////////////////////////////////////

  static Future<bool>
      isActivated()
      async {

    final status =
        await getLicenseStatus();

    return

        status ==
            LicenseStatus.trial ||

        status ==
            LicenseStatus.premium;
  }

//////////////////////////////////////////////////
// DEVICE
//////////////////////////////////////////////////

  static Future<bool>
      verifyCurrentDevice()
      async {

    try {

      final license =
          await getLicense();

      if (license == null) {
        return false;
      }

      final currentDevice =

          await DeviceFingerprintService
              .getDeviceFingerprint();

      return currentDevice ==
          license.deviceId;

    } catch (_) {

      return false;
    }
  }

//////////////////////////////////////////////////
// REFRESH
//////////////////////////////////////////////////

  static Future<void>
      refreshValidation()
      async {

    final license =
        await getLicense();

    if (license == null) {
      return;
    }

    final updated =
        license.copyWith(

      lastValidationDate:
          DateTime.now(),

    );

    await saveLicense(
      updated,
    );
  }

//////////////////////////////////////////////////
// STARTUP
//////////////////////////////////////////////////

  static Future<bool>
      canOpenApplication()
      async {

    try {

      final deviceOk =

          await verifyCurrentDevice();

      if (!deviceOk) {
        return false;
      }

      final status =

          await getLicenseStatus();

      return status !=
          LicenseStatus
              .expired;

    } catch (_) {

      return false;
    }
  }

//////////////////////////////////////////////////
// PRODUCT LIMIT
//////////////////////////////////////////////////

  static Future<bool>
      canAddMoreProducts({

    required int
        currentProductCount,

  }) async {

    if (
    await isPremium()
    ) {
      return true;
    }

    return

        currentProductCount <

        LicenseConfig
            .freemiumProductLimit;
  }

//////////////////////////////////////////////////
// RESET
//////////////////////////////////////////////////

  static Future<void>
      resetLicense()
      async {

    final box =
        await _openBox();

    await box.delete(
      licenseDataKey,
    );

    await secureStorage
        .deleteAll();
  }

//////////////////////////////////////////////////
// SUMMARY
//////////////////////////////////////////////////

  static Future<String>
      getLicenseSummary()
      async {

    final status =
        await getLicenseStatus();

    switch (status) {

      case LicenseStatus.trial:

        final days =
            await getRemainingDays();

        return
            'Trial ($days days left)';

      case LicenseStatus.premium:

        return 'Premium';

      case LicenseStatus.freemium:

        return 'Freemium';

      case LicenseStatus.expired:

        return 'Expired';
    }
  }
}