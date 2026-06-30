import 'package:hive_flutter/hive_flutter.dart';

class CustomerActivityBoxService {
  CustomerActivityBoxService._();

  static const String boxName =
      'customer_activities';

  static Future<Box> getBox() async {
    return await Hive.openBox(
      boxName,
    );
  }
}