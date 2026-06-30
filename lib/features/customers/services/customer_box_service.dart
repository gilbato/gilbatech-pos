import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/utils/app_constants.dart';

class CustomerBoxService {
  CustomerBoxService._();

  static Future<Box<Map>> getBox() async {
    if (Hive.isBoxOpen(
      AppConstants.customersBox,
    )) {
      return Hive.box<Map>(
        AppConstants.customersBox,
      );
    }

    return await Hive.openBox<Map>(
      AppConstants.customersBox,
    );
  }
}