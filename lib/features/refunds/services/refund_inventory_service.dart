import '../../inventory/services/inventory_transaction_service.dart';

import '../models/refund_item_model.dart';

class RefundInventoryService {
  RefundInventoryService._();


//////////////////////////////////////////////////
// RESTORE
//////////////////////////////////////////////////

static Future<void> restore(
  List<RefundItemModel> items,
) async {
  await restoreInventory(items);
}

  //////////////////////////////////////////////////
  // RESTORE INVENTORY
  //////////////////////////////////////////////////

  static Future<void> restoreInventory(
    List<RefundItemModel> items,
  ) async {

    for (final item in items) {

      if (!item.restoreInventory) {
        continue;
      }

      if (item.refundQuantity <= 0) {
        continue;
      }

      await InventoryTransactionService
          .restoreStockFromMap(
        {
          'productId': item.productId,
          'quantity': item.refundQuantity,
        },
      );
    }
  }

  //////////////////////////////////////////////////
  // RESTORE SINGLE ITEM
  //////////////////////////////////////////////////

  static Future<void> restoreItem(
    RefundItemModel item,
  ) async {

    if (!item.restoreInventory) {
      return;
    }

    if (item.refundQuantity <= 0) {
      return;
    }

    await InventoryTransactionService
        .restoreStockFromMap(
      {
        'productId': item.productId,
        'quantity': item.refundQuantity,
      },
    );
  }

  //////////////////////////////////////////////////
  // TOTAL RESTORED
  //////////////////////////////////////////////////

  static int totalRestored(
    List<RefundItemModel> items,
  ) {

    int total = 0;

    for (final item in items) {

      if (!item.restoreInventory) {
        continue;
      }

      total += item.refundQuantity;
    }

    return total;
  }

  //////////////////////////////////////////////////
  // HAS INVENTORY
  //////////////////////////////////////////////////

  static bool hasInventoryRestore(
    List<RefundItemModel> items,
  ) {

    return items.any(
      (item) =>
          item.restoreInventory &&
          item.refundQuantity > 0,
    );
  }

  //////////////////////////////////////////////////
  // INVENTORY VALUE
  //////////////////////////////////////////////////

  static double inventoryValue(
    List<RefundItemModel> items,
  ) {

    double value = 0;

    for (final item in items) {

      if (!item.restoreInventory) {
        continue;
      }

      value += item.refundCost;
    }

    return value;
  }
}