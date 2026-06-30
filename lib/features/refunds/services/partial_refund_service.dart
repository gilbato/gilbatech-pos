import '../../sales/models/sale_model.dart';

import '../models/refund_item_model.dart';
import '../models/refund_request_model.dart';
import '../models/refund_summary_model.dart';

class PartialRefundService {
  PartialRefundService._();

 //////////////////////////////////////////////////
// BUILD ITEMS FROM SALE
//////////////////////////////////////////////////

static List<RefundItemModel> buildItems(
  SaleModel sale,
) {
  return sale.cartItems
      .map(
        (rawItem) => RefundItemModel.fromSaleItem(
          Map<String, dynamic>.from(rawItem),
        ),
      )
      .toList();
}
  //////////////////////////////////////////////////
// UPDATE REFUND QUANTITY
//////////////////////////////////////////////////

static RefundItemModel updateQuantity({
  required RefundItemModel item,
  required int quantity,
}) {
  int qty = quantity;

  //////////////////////////////////////////////////
  // MINIMUM
  //////////////////////////////////////////////////

  if (qty < 0) {
    qty = 0;
  }

  //////////////////////////////////////////////////
  // MAXIMUM AVAILABLE
  //////////////////////////////////////////////////

  if (qty > item.remainingQuantity) {
    qty = item.remainingQuantity;
  }

  //////////////////////////////////////////////////
  // RETURN UPDATED ITEM
  //////////////////////////////////////////////////

  return item.copyWith(
    refundQuantity: qty,
  );
}

  //////////////////////////////////////////////////
  // BUILD REQUEST
  //////////////////////////////////////////////////

 static RefundRequestModel buildRequest({
  required SaleModel sale,
  required List<RefundItemModel> items,

  required String cashierId,
  required String cashierName,
  required String cashierRole,

  required String reason,

  required bool reverseCustomerCredit,

  required bool approved,
  required String approvedBy,

  required DateTime createdAt,
}) {
    return RefundRequestModel(
      saleId: sale.id,
      receiptNumber:
          sale.receiptNumber,
      customerId:
          sale.customerId,
      customerName:
          sale.customerName,
      customerPhone:
          sale.customerPhone,
      cashierId:
          cashierId,
      cashierName:
          cashierName,
      cashierRole:
          cashierRole,
      reason: reason,

reverseCustomerCredit:
    reverseCustomerCredit,

approved: approved,
approvedBy: approvedBy,

items: items
    .where(
      (e) => e.refundQuantity > 0,
    )
    .toList(),

createdAt: createdAt,
    );
  }

  //////////////////////////////////////////////////
  // SUMMARY
  //////////////////////////////////////////////////

  static RefundSummaryModel buildSummary(
    List<RefundItemModel> items,
    bool reverseCredit,
  ) {
    int totalProducts = 0;

    int totalQuantity = 0;

    double refundAmount = 0;

    double refundCost = 0;

    double refundProfit = 0;

    bool restoreInventory = false;

    for (final item in items) {
      if (!item.selectedForRefund) {
  continue;
}

      totalProducts++;

      totalQuantity +=
          item.refundQuantity;

      refundAmount +=
          item.refundValue;

      refundCost +=
          item.refundCost;

      refundProfit +=
          item.refundProfit;

      if (item.restoreInventory) {
        restoreInventory = true;
      }
    }

    return RefundSummaryModel(
      totalProducts:
          totalProducts,
      totalQuantity:
          totalQuantity,
      refundAmount:
          refundAmount,
      refundCost:
          refundCost,
      refundProfit:
          refundProfit,
      restoreInventory:
          restoreInventory,
      reverseCustomerCredit:
          reverseCredit,
    );
  }

  //////////////////////////////////////////////////
  // HAS ITEMS
  //////////////////////////////////////////////////

  static bool hasRefundItems(
    List<RefundItemModel> items,
  ) {
    return items.any(
      (e) => e.refundQuantity > 0,
    );
  }

  //////////////////////////////////////////////////
  // TOTAL REFUND
  //////////////////////////////////////////////////

  static double totalRefund(
    List<RefundItemModel> items,
  ) {
    return items.fold(
      0,
      (total, item) =>
          total + item.refundValue,
    );
  }

  //////////////////////////////////////////////////
  // TOTAL PROFIT
  //////////////////////////////////////////////////

  static double totalProfitLoss(
    List<RefundItemModel> items,
  ) {
    return items.fold(
      0,
      (total, item) =>
          total + item.refundProfit,
    );
  }

  //////////////////////////////////////////////////
  // TOTAL COST
  //////////////////////////////////////////////////

  static double totalCost(
    List<RefundItemModel> items,
  ) {
    return items.fold(
      0,
      (total, item) =>
          total + item.refundCost,
    );
  }
}