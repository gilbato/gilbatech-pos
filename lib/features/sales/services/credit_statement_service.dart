
import '../models/sale_model.dart';

import 'credit_customer_service.dart';


class CreditStatementModel {

  final String customerName;

  final String customerPhone;

  final double outstandingBalance;

  final int activeLoans;

  final int overdueLoans;

  final DateTime generatedAt;

  const CreditStatementModel({

    required this.customerName,

    required this.customerPhone,

    required this.outstandingBalance,

    required this.activeLoans,

    required this.overdueLoans,

    required this.generatedAt,

  });
}

class CreditStatementService {

  //////////////////////////////////////////////////
  // DEPENDENCIES
  //////////////////////////////////////////////////

  final CreditCustomerService
      _customerService =
      CreditCustomerService();


  //////////////////////////////////////////////////
  // GENERATE STATEMENT
  //////////////////////////////////////////////////

  Future<CreditStatementModel?>
      generateStatement(
    String customerPhone,
  ) async {

    final summary =
        await _customerService
            .getSummary(
      customerPhone,
    );

    if (
        summary.customerPhone
            .isEmpty
    ) {
      return null;
    }

    return CreditStatementModel(

      customerName:
          summary.customerName,

      customerPhone:
          summary.customerPhone,

      outstandingBalance:
          summary.outstandingBalance,

      activeLoans:
          summary.activeLoans,

      overdueLoans:
          summary.overdueLoans,

      generatedAt:
          DateTime.now(),
    );
  }

  //////////////////////////////////////////////////
  // CUSTOMER CREDIT SALES
  //////////////////////////////////////////////////

  Future<List<SaleModel>>
      getCreditSales(
    String customerPhone,
  ) async {

    return await _customerService
        .getCustomerCredits(
      customerPhone,
    );
  }
}

