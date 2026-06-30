import '../../sales/services/sales_service.dart';

import '../models/report_period.dart';
import '../models/top_product_model.dart';

import 'report_date_filter_service.dart';

class TopProductsService {
TopProductsService._();

//////////////////////////////////////////////////
// TOP PRODUCTS
//////////////////////////////////////////////////

static Future<List<TopProductModel>>
getTopProducts({
ReportPeriod period =
ReportPeriod.today,
DateTime? startDate,
DateTime? endDate,
}) async {


final sales =
    await SalesService.getSales();

//////////////////////////////////////////////////
// FILTER SALES
//////////////////////////////////////////////////

final filteredSales =
    sales.where((sale) {

  return ReportDateFilterService
      .matchesPeriod(
    date: sale.createdAt,
    period: period,
    startDate: startDate,
    endDate: endDate,
  );

}).toList();

//////////////////////////////////////////////////
// COUNT PRODUCTS
//////////////////////////////////////////////////

final Map<String, int>
    counts = {};

for (final sale
    in filteredSales) {

  //////////////////////////////////////////////////
  // SKIP VOIDED
  //////////////////////////////////////////////////

  if (sale.isVoided) {
    continue;
  }

  //////////////////////////////////////////////////
  // SKIP REFUNDED
  //////////////////////////////////////////////////

  if (sale.isRefunded) {
    continue;
  }

  //////////////////////////////////////////////////
  // COUNT PRODUCTS
  //////////////////////////////////////////////////

  for (final item
      in sale.cartItems) {

    final name =
        item['productName']
            ?.toString() ??
        'Unknown';

    final qty =
        (item['quantity']
                as num?)
            ?.toInt() ??
        0;

    counts[name] =
        (counts[name] ?? 0) +
            qty;
  }
}

//////////////////////////////////////////////////
// BUILD RESULTS
//////////////////////////////////////////////////

final results =
    counts.entries
        .map(
          (entry) =>
              TopProductModel(
            name: entry.key,
            quantity:
                entry.value,
          ),
        )
        .toList();

//////////////////////////////////////////////////
// SORT DESC
//////////////////////////////////////////////////

results.sort(
  (a, b) =>
      b.quantity.compareTo(
    a.quantity,
  ),
);

//////////////////////////////////////////////////
// TOP 5
//////////////////////////////////////////////////

return results
    .take(5)
    .toList();


}
}
