import '../../features/settings/services/settings_service.dart';

class CurrencyHelper {
  CurrencyHelper._();

  static Future<String> money(
    double amount,
  ) async {
    return await SettingsService
        .formatCurrency(amount);
  }

  static Future<String> symbol() async {
    return await SettingsService
        .getValue(
      'currencySymbol',
    );
  }

  static Future<String> code() async {
    return await SettingsService
        .getValue(
      'currencyCode',
    );
  }

  static Future<String> name() async {
    return await SettingsService
        .getValue(
      'currencyName',
    );
  }
}