class DailyBusinessStatementModel {
  final DateTime reportDate;

  //////////////////////////////////////////////////
  // SALES
  //////////////////////////////////////////////////

  final double grossSales;
  final double netSales;
  final double totalProfit;

  final double totalTax;
  final double totalDiscounts;
  final double totalRefunds;

  //////////////////////////////////////////////////
  // REFUNDS
  //////////////////////////////////////////////////

  final int refundedTransactions;
  final double refundRate;

  //////////////////////////////////////////////////
  // TRANSACTIONS
  //////////////////////////////////////////////////

  final int transactions;
  final int productsSold;
  final int customers;

  //////////////////////////////////////////////////
  // PAYMENTS
  //////////////////////////////////////////////////

  final double cashSales;
  final double mobileSales;
  final double bankSales;
  final double cardSales;
  final double creditSales;

  //////////////////////////////////////////////////
  // INVENTORY
  //////////////////////////////////////////////////

  final double inventoryValue;
  final int lowStockProducts;

  //////////////////////////////////////////////////
  // OPERATIONS
  //////////////////////////////////////////////////

  final int heldSales;

  const DailyBusinessStatementModel({
    required this.reportDate,

    required this.grossSales,
    required this.netSales,
    required this.totalProfit,

    required this.totalTax,
    required this.totalDiscounts,
    required this.totalRefunds,

    required this.refundedTransactions,
    required this.refundRate,

    required this.transactions,
    required this.productsSold,
    required this.customers,

    required this.cashSales,
    required this.mobileSales,
    required this.bankSales,
    required this.cardSales,
    required this.creditSales,

    required this.inventoryValue,
    required this.lowStockProducts,

    required this.heldSales,
  });

  //////////////////////////////////////////////////
  // PROFIT MARGIN
  //////////////////////////////////////////////////

  double get profitMargin {
    if (netSales <= 0) return 0;
    return (totalProfit / netSales) * 100;
  }

  //////////////////////////////////////////////////
  // HEALTHY BUSINESS
  //////////////////////////////////////////////////

  bool get hasRefunds =>
      totalRefunds > 0;

  bool get hasProfit =>
      totalProfit > 0;
}