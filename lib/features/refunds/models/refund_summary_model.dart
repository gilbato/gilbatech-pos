class RefundSummaryModel {
  final int totalProducts;

  final int totalQuantity;

  final double refundAmount;

  final double refundCost;

  final double refundProfit;

  final bool restoreInventory;

  final bool reverseCustomerCredit;

  const RefundSummaryModel({
    required this.totalProducts,
    required this.totalQuantity,
    required this.refundAmount,
    required this.refundCost,
    required this.refundProfit,
    required this.restoreInventory,
    required this.reverseCustomerCredit,
  });

  double get margin {

    if (refundAmount <= 0) {
      return 0;
    }

    return (refundProfit /
            refundAmount) *
        100;
  }

  bool get hasRefund =>
      refundAmount > 0;
}