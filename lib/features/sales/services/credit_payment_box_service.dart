import 'package:hive_flutter/hive_flutter.dart';

class CreditPaymentBoxService {

  //////////////////////////////////////////////////
  // BOX NAME
  //////////////////////////////////////////////////

  static const String boxName =
      'credit_payments';

  //////////////////////////////////////////////////
  // OPEN BOX
  //////////////////////////////////////////////////

  static Future<Box> openBox()
  async {

    if (
        Hive.isBoxOpen(
          boxName,
        )
    ) {

      return Hive.box(
        boxName,
      );
    }

    return await Hive.openBox(
      boxName,
    );
  }

  //////////////////////////////////////////////////
  // CLOSE BOX
  //////////////////////////////////////////////////

  static Future<void> closeBox()
  async {

    if (
        Hive.isBoxOpen(
          boxName,
        )
    ) {

      await Hive.box(
        boxName,
      ).close();
    }
  }

  //////////////////////////////////////////////////
  // CLEAR BOX
  //////////////////////////////////////////////////

  static Future<void> clearBox()
  async {

    final box =
        await openBox();

    await box.clear();
  }

  //////////////////////////////////////////////////
  // DELETE BOX
  //////////////////////////////////////////////////

  static Future<void> deleteBox()
  async {

    if (
        Hive.isBoxOpen(
          boxName,
        )
    ) {

      await Hive.box(
        boxName,
      ).deleteFromDisk();

    } else {

      await Hive.deleteBoxFromDisk(
        boxName,
      );
    }
  }
}