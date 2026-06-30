import '../../refunds/models/refund_model.dart';
import '../../refunds/services/refund_service.dart';

import '../../sales/models/sale_model.dart';
import '../../sales/services/sales_transaction_service.dart';

import '../models/refund_analytics_model.dart';
import '../models/report_period.dart';

import 'report_date_filter_service.dart';

class RefundReportService {

RefundReportService._();

//////////////////////////////////////////////////
// GENERATE
//////////////////////////////////////////////////

static Future<RefundAnalyticsModel>
generate({
ReportPeriod period =
ReportPeriod.today,
}) async {


final List<RefundModel> refunds =
    await RefundService.getRefunds();

final List<SaleModel> sales =
    await SalesTransactionService
        .getTransactions();

//////////////////////////////////////////////////
// METRICS
//////////////////////////////////////////////////

int refundCount = 0;

double refundAmount = 0;

final Map<String, int>
reasons = {};

final Map<String, int>
products = {};

//////////////////////////////////////////////////
// REFUNDS
//////////////////////////////////////////////////

for (final refund in refunds) {

  final includeRefund =
      ReportDateFilterService
          .matchesPeriod(
    date: refund.createdAt,
    period: period,
  );

  if (!includeRefund) {
    continue;
  }

  refundCount++;

  refundAmount +=
      refund.refundAmount;

  //////////////////////////////////////////////////
  // REASON
  //////////////////////////////////////////////////

  final reason =
      refund.reason.trim();

  if (reason.isNotEmpty) {

    reasons[reason] =
        (reasons[reason] ?? 0) + 1;
  }

  //////////////////////////////////////////////////
  // PRODUCTS
  //////////////////////////////////////////////////

  for (final item
      in refund.refundedItems) {

    final product =
        Map<String, dynamic>.from(
      item['product'] ?? {},
    );

    final name =
        product['name']
            ?.toString() ??
        'Unknown';

    products[name] =
        (products[name] ?? 0) + 1;
  }
}

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

double grossSales = 0;

for (final sale in sales) {

  final includeSale =
      ReportDateFilterService
          .matchesPeriod(
    date: sale.createdAt,
    period: period,
  );

  if (!includeSale) {
    continue;
  }

  if (sale.isVoided) {
    continue;
  }

  grossSales += sale.total;
}

//////////////////////////////////////////////////
// RATE
//////////////////////////////////////////////////

final double refundRate =
    grossSales > 0
        ? ((refundAmount /
                grossSales) *
            100)
        : 0.0;

final double safeRefundRate =
    refundRate > 100
        ? 100
        : refundRate;

//////////////////////////////////////////////////
// TOP REASON
//////////////////////////////////////////////////

String topReason =
    'No Refunds';

if (reasons.isNotEmpty) {

  topReason =
      reasons.entries
          .reduce(
            (a, b) =>
                a.value > b.value
                    ? a
                    : b,
          )
          .key;
}

//////////////////////////////////////////////////
// TOP PRODUCT
//////////////////////////////////////////////////

String topProduct =
    'No Refunds';

if (products.isNotEmpty) {

  topProduct =
      products.entries
          .reduce(
            (a, b) =>
                a.value > b.value
                    ? a
                    : b,
          )
          .key;
}

//////////////////////////////////////////////////
// RETURN
//////////////////////////////////////////////////

return RefundAnalyticsModel(
  refundCount: refundCount,
  refundAmount: refundAmount,
  refundRate: safeRefundRate,
  topReason: topReason,
  topProduct: topProduct,
);


}
}
