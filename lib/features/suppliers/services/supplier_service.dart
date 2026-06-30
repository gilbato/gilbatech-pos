import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/supplier_model.dart';

class SupplierService {
  //////////////////////////////////////////////////
  // BOX
  //////////////////////////////////////////////////

  static const String boxName =
      'suppliers_box';

  //////////////////////////////////////////////////
  // OPEN BOX
  //////////////////////////////////////////////////

  static Future<Box<Map>> openBox() async {
    return await Hive.openBox<Map>(
      boxName,
    );
  }

  //////////////////////////////////////////////////
  // ADD SUPPLIER
  //////////////////////////////////////////////////

  static Future<void>
      addSupplier({
    required String name,
    required String phone,
    required String address,
  }) async {
    final box = await openBox();

    final supplier =
        SupplierModel(
      id: const Uuid().v4(),

      name: name,

      phone: phone,

      address: address,
    );

    await box.put(
      supplier.id,
      supplier.toMap(),
    );
  }

  //////////////////////////////////////////////////
  // GET SUPPLIERS
  //////////////////////////////////////////////////

  static Future<
      List<SupplierModel>>
      getSuppliers() async {
    final box = await openBox();

    final List<SupplierModel>
        suppliers = [];

    for (var item in box.values) {
      suppliers.add(
        SupplierModel.fromMap(item),
      );
    }

    return suppliers;
  }

  //////////////////////////////////////////////////
  // DELETE SUPPLIER
  //////////////////////////////////////////////////

  static Future<void>
      deleteSupplier(
    String id,
  ) async {
    final box = await openBox();

    await box.delete(id);
  }
}