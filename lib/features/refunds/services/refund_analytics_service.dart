import '../models/refund_request_model.dart';

class RefundAnalyticsService {
  RefundAnalyticsService._();

  //////////////////////////////////////////////////
  // REFUND RATE
  //////////////////////////////////////////////////

  static double refundRate({
    required double sales,
    required double refunds,
  }) {
    if (sales <= 0) {
      return 0;
    }

    return (refunds / sales) * 100;
  }

  //////////////////////////////////////////////////
  // PROFIT LOSS
  //////////////////////////////////////////////////

  static double profitLoss(
    RefundRequestModel request,
  ) {
    return request.refundProfit;
  }

  //////////////////////////////////////////////////
  // COST RECOVERED
  //////////////////////////////////////////////////

  static double inventoryRecovered(
    RefundRequestModel request,
  ) {
    return request.refundCost;
  }

  //////////////////////////////////////////////////
  // TOTAL PRODUCTS
  //////////////////////////////////////////////////

  static int refundedProducts(
    RefundRequestModel request,
  ) {
    return request.totalItems;
  }

  //////////////////////////////////////////////////
  // INVENTORY RESTORED
  //////////////////////////////////////////////////

  static bool inventoryRestored(
    RefundRequestModel request,
  ) {
    return request.restoreInventory;
  }

  //////////////////////////////////////////////////
  // CUSTOMER CREDIT
  //////////////////////////////////////////////////

  static bool customerCreditAdjusted(
    RefundRequestModel request,
  ) {
    return request.customerId.isNotEmpty;
  }
}