import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/sale_model.dart';

class SalesBoxService {
  SalesBoxService._();

  //////////////////////////////////////////////////
  // BOX
  //////////////////////////////////////////////////

  static const String boxName =
      'salesBox';

  static const Uuid _uuid =
      Uuid();

  //////////////////////////////////////////////////
  // OPEN BOX
  //////////////////////////////////////////////////

  static Future<Box> openBox() async {
    try {
      if (!Hive.isBoxOpen(
        boxName,
      )) {
        return await Hive.openBox(
          boxName,
        );
      }

      return Hive.box(
        boxName,
      );
    } catch (e) {
      throw Exception(
        'Failed to open sales box: $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // GENERATE SALE ID
  //////////////////////////////////////////////////

  static String generateSaleId() {
    return _uuid.v4();
  }

  //////////////////////////////////////////////////
  // GENERATE RECEIPT NUMBER
  //////////////////////////////////////////////////

  static String generateReceiptNumber() {
    final now =
        DateTime.now()
            .millisecondsSinceEpoch;

    return 'R-$now';
  }

  //////////////////////////////////////////////////
  // SAVE SALE
  //////////////////////////////////////////////////

  static Future<void> saveSale(
    SaleModel sale,
  ) async {
    final box =
        await openBox();

    await box.put(
      sale.id,
      sale.toMap(),
    );

    await box.flush();
  }

  //////////////////////////////////////////////////
  // UPDATE SALE
  //////////////////////////////////////////////////

  static Future<void> updateSale(
    SaleModel sale,
  ) async {
    final box =
        await openBox();

    await box.put(
      sale.id,
      sale.toMap(),
    );

    await box.flush();
  }

  //////////////////////////////////////////////////
  // GET SALE BY ID
  //////////////////////////////////////////////////

  static Future<SaleModel?>
      getSaleById(
    String saleId,
  ) async {
    final box =
        await openBox();

    final data =
        box.get(saleId);

    if (data == null) {
      return null;
    }

    return SaleModel.fromMap(
      Map<String, dynamic>.from(
        data,
      ),
    );
  }

  //////////////////////////////////////////////////
  // GET ALL SALES
  //////////////////////////////////////////////////

  static Future<List<SaleModel>>
      getAllSales() async {
    final box =
        await openBox();

    return box.values
        .map(
          (e) =>
              SaleModel.fromMap(
            Map<String, dynamic>.from(
              e,
            ),
          ),
        )
        .toList();
  }

  //////////////////////////////////////////////////
  // DELETE SALE
  //////////////////////////////////////////////////

  static Future<void> deleteSale(
    String saleId,
  ) async {
    final box =
        await openBox();

    await box.delete(
      saleId,
    );

    await box.flush();
  }

  //////////////////////////////////////////////////
  // CLEAR SALES
  //////////////////////////////////////////////////

  static Future<void> clearSales()
      async {
    final box =
        await openBox();

    await box.clear();

    await box.flush();
  }

  //////////////////////////////////////////////////
  // SALE EXISTS
  //////////////////////////////////////////////////

  static Future<bool> saleExists(
    String saleId,
  ) async {
    final box =
        await openBox();

    return box.containsKey(
      saleId,
    );
  }

  //////////////////////////////////////////////////
  // SALES COUNT
  //////////////////////////////////////////////////

  static Future<int>
      getSalesCount() async {
    final box =
        await openBox();

    return box.length;
  }
}