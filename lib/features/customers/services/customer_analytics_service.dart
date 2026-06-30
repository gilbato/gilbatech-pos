import '../models/customer_model.dart';
import '../../sales/services/credit_customer_service.dart';
import 'customer_service.dart';

class CustomerAnalyticsService {
  CustomerAnalyticsService._();

  static final CreditCustomerService
      _creditService =
      CreditCustomerService();

  //////////////////////////////////////////////////
  // TOTAL CUSTOMERS
  //////////////////////////////////////////////////

  static Future<int> totalCustomers() async {
    final customers =
        await CustomerService.getCustomers();

    return customers.length;
  }

  //////////////////////////////////////////////////
  // TOTAL OUTSTANDING
  //////////////////////////////////////////////////

  static Future<double>
      totalOutstandingDebt() async {
    final customers =
        await CustomerService.getCustomers();

    double total = 0;

    for (final customer in customers) {
      total +=
          await _creditService
              .getOutstandingBalance(
        customer.phoneNumber,
      );
    }

    return total;
  }

  //////////////////////////////////////////////////
  // HIGH RISK CUSTOMERS
  //////////////////////////////////////////////////

  static Future<int> highRiskCustomers() async {
    final customers =
        await CustomerService.getCustomers();

    int count = 0;

    for (final customer in customers) {
      final risk =
          await _creditService
              .getRiskLevel(
        customer.phoneNumber,
      );

      if (risk == 'HIGH') {
        count++;
      }
    }

    return count;
  }

  //////////////////////////////////////////////////
  // BLOCKED CUSTOMERS
  //////////////////////////////////////////////////

  static Future<int> blockedCustomers() async {
    final customers =
        await CustomerService.getCustomers();

    return customers
        .where(
          (c) => c.isBlocked,
        )
        .length;
  }

  //////////////////////////////////////////////////
  // RISK SCORE
  //////////////////////////////////////////////////

  static Future<double> riskScore(
    CustomerModel customer,
  ) async {
    final outstanding =
        await _creditService
            .getOutstandingBalance(
      customer.phoneNumber,
    );

    if (customer.creditLimit <= 0) {
      return 100;
    }

    return (outstanding /
            customer.creditLimit) *
        100;
  }

  //////////////////////////////////////////////////
  // TOP DEBTORS
  //////////////////////////////////////////////////

  static Future<List<CustomerModel>>
      topDebtors() async {
    final customers =
        await CustomerService.getCustomers();

    customers.sort(
  (a, b) =>
      b.outstandingBalance.compareTo(
    a.outstandingBalance,
  ),
);

    return customers;
  }
}