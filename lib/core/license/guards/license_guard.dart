import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// LICENSE
//////////////////////////////////////////////////

import '../screens/activation_screen.dart';
import '../services/license_service.dart';

class LicenseGuard {
  //////////////////////////////////////////////////
  // PRIVATE
  //////////////////////////////////////////////////

  LicenseGuard._();

  //////////////////////////////////////////////////
  // CHECK ACCESS
  //////////////////////////////////////////////////

  static Future<bool> checkAccess(
    BuildContext context,
  ) async {
    try {
      //////////////////////////////////////////////////
      // APP VALIDATION
      //////////////////////////////////////////////////

      final allowed =
          await LicenseService
              .canOpenApplication();

      //////////////////////////////////////////////////
      // WIDGET MAY BE DISPOSED
      //////////////////////////////////////////////////

      if (!context.mounted) {
        return false;
      }

      //////////////////////////////////////////////////
      // ACCESS OK
      //////////////////////////////////////////////////

      if (allowed) {
        await LicenseService
            .refreshValidation();

        return true;
      }

      //////////////////////////////////////////////////
      // REDIRECT
      //////////////////////////////////////////////////

      await _goToActivation(
        context,
      );

      return false;
    } catch (e) {
      debugPrint(
        'License Guard Error: $e',
      );

      if (!context.mounted) {
        return false;
      }

      await _goToActivation(
        context,
      );

      return false;
    }
  }

  //////////////////////////////////////////////////
  // REDIRECT
  //////////////////////////////////////////////////

  static Future<void> _goToActivation(
    BuildContext context,
  ) async {
    if (!context.mounted) {
      return;
    }

    await Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const ActivationScreen(),
      ),
      (_) => false,
    );
  }
}