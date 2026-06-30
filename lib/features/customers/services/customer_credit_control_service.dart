import 'customer_service.dart';

class CustomerCreditControlService {
  CustomerCreditControlService._();

  //////////////////////////////////////////////////
  // UPDATE CUSTOMER CREDIT
  //////////////////////////////////////////////////

  static Future<void> updateCustomerCredit({
    required String customerId,
    required double amount,
  }) async {
    await CustomerService.addCreditDebt(
      customerId: customerId,
      amount: amount,
    );
  }

  //////////////////////////////////////////////////
  // RISK SCORE
  //////////////////////////////////////////////////

  static Future<double> evaluateCustomerRisk(
    dynamic customer,
  ) async {
    return 0;
  }
}