import 'settings_service.dart';

class CurrencySettingsService {

  CurrencySettingsService._();

  //////////////////////////////////////////////////
  // INITIALIZE
  //////////////////////////////////////////////////

  static Future<void>
      initialize() async {

    final settings =
        await SettingsService
            .getCurrencySettings();

    if (
    settings.isEmpty
    ) {

      await saveCurrencySettings(

        currency:
            'TZS',

        currencySymbol:
            'TSh',

      );

    }
  }

  //////////////////////////////////////////////////
  // SAVE
  //////////////////////////////////////////////////

  static Future<void>
      saveCurrencySettings({

    required String currency,

    required String currencySymbol,

  }) async {

    await SettingsService
        .saveCurrencySettings(

      currencyName:
          currency,

      currencyCode:
          currency,

      currencySymbol:
          currencySymbol,

    );

  }

  //////////////////////////////////////////////////
  // GET
  //////////////////////////////////////////////////

  static Future<Map<String,dynamic>>
      getCurrencySettings() async {

    final data =
        await SettingsService
            .getCurrencySettings();

    return {

      'currency':
          data[
              'currencyCode'
          ] ??
          'TZS',

      'currencySymbol':
          data[
              'currencySymbol'
          ] ??
          'TSh',

    };
  }

  //////////////////////////////////////////////////
  // GET SYMBOL
  //////////////////////////////////////////////////

  static Future<String>
      getCurrencySymbol() async {

    final data =
        await getCurrencySettings();

    return data[
        'currencySymbol'
    ];
  }
}