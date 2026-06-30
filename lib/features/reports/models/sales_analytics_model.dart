class SalesAnalyticsModel {
//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

final double totalSales;

final double totalProfit;

final double cashSales;

final double mobileSales;

final double bankSales;

final double creditSales;

//////////////////////////////////////////////////
// COUNTS
//////////////////////////////////////////////////

final int transactions;

final int customers;

final int productsSold;

//////////////////////////////////////////////////
// ADVANCED ANALYTICS
//////////////////////////////////////////////////

final double averageSale;

final double profitMargin;

final double collectionRate;

//////////////////////////////////////////////////
// CONSTRUCTOR
//////////////////////////////////////////////////

const SalesAnalyticsModel({
required this.totalSales,
required this.totalProfit,
required this.cashSales,
required this.mobileSales,
required this.bankSales,
required this.creditSales,
required this.transactions,
required this.customers,
required this.productsSold,
required this.averageSale,
required this.profitMargin,
required this.collectionRate,
});

//////////////////////////////////////////////////
// HELPERS
//////////////////////////////////////////////////

double get totalPayments =>
cashSales +
mobileSales +
bankSales;

bool get hasCreditSales =>
creditSales > 0;

bool get isProfitable =>
totalProfit > 0;

bool get hasSales =>
totalSales > 0;

String get businessStatus {
if (profitMargin >= 30) {
return 'Excellent';
}


if (profitMargin >= 20) {
  return 'Good';
}

if (profitMargin >= 10) {
  return 'Fair';
}

return 'Needs Attention';


}
}
