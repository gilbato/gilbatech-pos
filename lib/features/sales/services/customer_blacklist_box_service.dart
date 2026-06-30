import 'package:hive_flutter/hive_flutter.dart';

class CustomerBlacklistBoxService {

  static const String
      boxName =
      'customer_blacklist';

  static Future<Box>
      openBox() async {

    return await Hive.openBox(
      boxName,
    );
  }
}