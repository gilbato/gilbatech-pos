import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/settings/services/settings_service.dart';
import '../../features/settings/services/currency_settings_service.dart';

import '../../features/auth/services/auth_service.dart';

class AppBootstrapService {

  static Future<void>
      initialize() async {

    await SystemChrome
        .setPreferredOrientations([

      DeviceOrientation
          .portraitUp,
    ]);

    await Hive
        .initFlutter();

    await SettingsService
        .initializeDefaultSettings();

    await CurrencySettingsService
        .initialize();

    await AuthService
        .initializeDefaultAdmin();
  }
}