import '../../customers/services/customer_service.dart';
import '../../sales/services/sales_box_service.dart';

import '../models/customer_intelligence_model.dart';
import '../models/report_period.dart';
import 'report_date_filter_service.dart';

class CustomerIntelligenceService {
CustomerIntelligenceService._();

//////////////////////////////////////////////////
// GENERATE
//////////////////////////////////////////////////

static Future<CustomerIntelligenceModel>
generate({
ReportPeriod period =
ReportPeriod.today,
DateTime? startDate,
DateTime? endDate,
}) async {


//////////////////////////////////////////////////
// LOAD DATA
//////////////////////////////////////////////////

final customers =
    await CustomerService
        .getCustomers();

final sales =
    await SalesBoxService
        .getAllSales();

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
// TOP CUSTOMER
//////////////////////////////////////////////////

String topCustomer = 'N/A';

double topCustomerSpend = 0;

final Map<String, double>
    customerSpend = {};

for (final sale
    in filteredSales) {

  if (sale.isVoided) {
    continue;
  }

  if (sale.customerName
      .trim()
      .isEmpty) {
    continue;
  }

  customerSpend.update(
    sale.customerName.trim(),
    (value) =>
        value + sale.total,
    ifAbsent: () =>
        sale.total,
  );
}

customerSpend.forEach(
  (customer, amount) {

    if (amount >
        topCustomerSpend) {

      topCustomerSpend =
          amount;

      topCustomer =
          customer;
    }

  },
);

//////////////////////////////////////////////////
// HIGHEST DEBTOR
//////////////////////////////////////////////////

String highestDebtor =
    'N/A';

double highestDebt = 0;

for (final customer
    in customers) {

  if (customer
          .outstandingBalance >
      highestDebt) {

    highestDebt =
        customer
            .outstandingBalance;

    highestDebtor =
        customer.fullName;
  }
}

//////////////////////////////////////////////////
// AVERAGE SPEND
//////////////////////////////////////////////////

final totalSpend =
    customerSpend.values.fold(
  0.0,
  (a, b) => a + b,
);

final averageSpend =
    customerSpend.isEmpty
        ? 0.0
        : totalSpend /
            customerSpend.length;

//////////////////////////////////////////////////
// COLLECTION RATE
//////////////////////////////////////////////////

final totalCredit =
    customers.fold<double>(
  0,
  (sum, customer) =>
      sum +
      customer.totalCredit,
);

final totalPaid =
    customers.fold<double>(
  0,
  (sum, customer) =>
      sum +
      customer.totalPaid,
);

final collectionRate =
    totalCredit > 0
        ? (totalPaid /
                totalCredit) *
            100
        : 100.0;

//////////////////////////////////////////////////
// RETURN
//////////////////////////////////////////////////

return CustomerIntelligenceModel(
  topCustomer:
      topCustomer,

  topCustomerSpend:
      topCustomerSpend,

  highestDebtor:
      highestDebtor,

  highestDebt:
      highestDebt,

  totalCustomers:
      customers.length,

  averageSpend:
      averageSpend,

  collectionRate:
      collectionRate,
);


}
}
