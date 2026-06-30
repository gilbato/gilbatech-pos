import '../../sales/models/sale_model.dart';
import '../../sales/services/sales_transaction_service.dart';

import '../../products/models/product_model.dart';
import '../../products/services/product_service.dart';

import '../models/daily_business_statement_model.dart';
import '../models/report_period.dart';
import 'report_date_filter_service.dart';
import 'refund_report_service.dart';

class DailyBusinessStatementService {
DailyBusinessStatementService._();

//////////////////////////////////////////////////
// GENERATE
//////////////////////////////////////////////////

static Future<DailyBusinessStatementModel>
generate({
ReportPeriod period =
ReportPeriod.today,
DateTime? startDate,
DateTime? endDate,
}) async {


//////////////////////////////////////////////////
// LOAD DATA
//////////////////////////////////////////////////

final List<SaleModel> sales =
    await SalesTransactionService
        .getTransactions();

final List<ProductModel> products =
    await ProductService.getProducts();

final now = DateTime.now();

//////////////////////////////////////////////////
// METRICS
//////////////////////////////////////////////////

double grossSales = 0;
double netSales = 0;
double totalProfit = 0;

double totalTax = 0;
double totalDiscounts = 0;
double totalRefunds = 0;

int transactions = 0;
int refundedTransactions = 0;
int productsSold = 0;

double cashSales = 0;
double mobileSales = 0;
double bankSales = 0;
double cardSales = 0;
double creditSales = 0;

final customers = <String>{};

//////////////////////////////////////////////////
// REFUND ANALYTICS
//////////////////////////////////////////////////

final refundAnalytics =
    await RefundReportService.generate(
  period: period,
);

totalRefunds =
    refundAnalytics.refundAmount;

refundedTransactions =
    refundAnalytics.refundCount;
//////////////////////////////////////////////////
// SALES LOOP
//////////////////////////////////////////////////

for (final sale in sales) {

  final includeSale =
      ReportDateFilterService
          .matchesPeriod(
    date: sale.createdAt,
    period: period,
    startDate: startDate,
    endDate: endDate,
  );

  if (!includeSale) {
    continue;
  }

  //////////////////////////////////////////////////
  // SKIP VOIDED
  //////////////////////////////////////////////////

  if (sale.isVoided) {
    continue;
  }

  //////////////////////////////////////////////////
  // GROSS SALES
  //////////////////////////////////////////////////

  grossSales += sale.total;

  //////////////////////////////////////////////////
  // REFUNDED SALES
  //////////////////////////////////////////////////

  if (sale.isRefunded) {

    totalProfit -= sale.profit;

    continue;
  }

  //////////////////////////////////////////////////
  // VALID SALES
  //////////////////////////////////////////////////

  transactions++;

  totalProfit += sale.profit;

  totalTax += sale.taxAmount;

  totalDiscounts +=
      sale.discountAmount;

  productsSold +=
      sale.totalItems;

  cashSales +=
      sale.cashAmount;

  mobileSales +=
      sale.mobileAmount;

  bankSales +=
      sale.bankAmount;

  cardSales +=
      sale.cardAmount;

  creditSales +=
      sale.creditAmount;

  if (sale.customerName
      .trim()
      .isNotEmpty) {

    customers.add(
      sale.customerName.trim(),
    );
  }
}
//////////////////////////////////////////////////
// INVENTORY
//////////////////////////////////////////////////

double inventoryValue = 0;

int lowStockProducts = 0;

for (final product in products) {

  inventoryValue +=
      product.stock *
      product.costPrice;

  if (product.stock <=
      product.minStock) {
    lowStockProducts++;
  }
}

//////////////////////////////////////////////////
// HELD SALES
//////////////////////////////////////////////////

final heldSales = sales.where((sale) {
  return sale.isHeld &&
      ReportDateFilterService.matchesPeriod(
        date: sale.createdAt,
        period: period,
        startDate: startDate,
        endDate: endDate,
      );
}).length;


//////////////////////////////////////////////////
// NET SALES
//////////////////////////////////////////////////

netSales =
    grossSales -
    totalRefunds;

if (netSales < 0) {
  netSales = 0;
}

//////////////////////////////////////////////////
// NET PROFIT
//////////////////////////////////////////////////

if (netSales <= 0) {
  totalProfit = 0;
}
//////////////////////////////////////////////////
// REFUND RATE
//////////////////////////////////////////////////

final double refundRate =
    grossSales > 0
        ? (totalRefunds / grossSales) * 100
        : 0.0;

//////////////////////////////////////////////////
// RETURN
//////////////////////////////////////////////////

return DailyBusinessStatementModel(
  reportDate: now,

  grossSales: grossSales,
  netSales: netSales,
  totalProfit: totalProfit,

  totalTax: totalTax,

  totalDiscounts:
      totalDiscounts,

  totalRefunds:
      totalRefunds,

  refundedTransactions:
    refundedTransactions,

refundRate:
    refundRate,    

  transactions:
      transactions,

  productsSold:
      productsSold,

  customers:
      customers.length,

  cashSales:
      cashSales,

  mobileSales:
      mobileSales,

  bankSales:
      bankSales,

  cardSales:
      cardSales,

  creditSales:
      creditSales,

  inventoryValue:
      inventoryValue,

  lowStockProducts:
      lowStockProducts,

  heldSales:
      heldSales,
);


}
}
