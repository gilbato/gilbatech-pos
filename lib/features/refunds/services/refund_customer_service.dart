import '../../customers/services/customer_activity_logger.dart';
import '../../customers/services/customer_service.dart';

import '../../sales/models/sale_model.dart';

class RefundCustomerService {
  RefundCustomerService._();

  //////////////////////////////////////////////////
  // REVERSE CUSTOMER CREDIT
  //////////////////////////////////////////////////

  static Future<void> reverseCredit({
    required SaleModel sale,
    required double refundAmount,
  }) async {

    //////////////////////////////////////////////////
    // NOT A CREDIT SALE
    //////////////////////////////////////////////////

    if (!sale.isCreditSale) {
      return;
    }

    //////////////////////////////////////////////////
    // NO CUSTOMER
    //////////////////////////////////////////////////

    if (sale.customerId.trim().isEmpty) {
      return;
    }

    //////////////////////////////////////////////////
    // NOTHING TO REVERSE
    //////////////////////////////////////////////////

    if (refundAmount <= 0) {
      return;
    }

    //////////////////////////////////////////////////
    // DON'T REVERSE MORE THAN CREDIT
    //////////////////////////////////////////////////

    final amount =
        refundAmount > sale.creditAmount
            ? sale.creditAmount
            : refundAmount;

    //////////////////////////////////////////////////
    // REVERSE CREDIT
    //////////////////////////////////////////////////

    await CustomerService.reverseCreditDebt(
      customerId: sale.customerId,
      amount: amount,
    );

    //////////////////////////////////////////////////
    // CUSTOMER ACTIVITY
    //////////////////////////////////////////////////

    final customer =
        await CustomerService.getCustomerById(
      sale.customerId,
    );

    if (customer != null) {
      await CustomerActivityLogger.refund(
        customerId: customer.id,
        amount: amount,
        receiptNumber: sale.receiptNumber,
        saleId: sale.id,
        outstandingBefore:
            customer.outstandingBalance + amount,
        outstandingAfter:
            customer.outstandingBalance,
      );
    }
  }

  //////////////////////////////////////////////////
  // PARTIAL CREDIT REVERSAL
  //////////////////////////////////////////////////

  static Future<void> reversePartialCredit({
    required SaleModel sale,
    required double partialRefund,
  }) async {

    if (!sale.isCreditSale) {
      return;
    }

    if (sale.total <= 0) {
      return;
    }

    final ratio =
        partialRefund / sale.total;

    final amount =
        sale.creditAmount * ratio;

    await reverseCredit(
      sale: sale,
      refundAmount: amount,
    );
  }

  //////////////////////////////////////////////////
  // HAS CREDIT
  //////////////////////////////////////////////////

  static bool hasCustomerCredit(
    SaleModel sale,
  ) {

    return sale.isCreditSale &&
        sale.creditAmount > 0 &&
        sale.customerId.isNotEmpty;
  }

  //////////////////////////////////////////////////
  // CREDIT TO REVERSE
  //////////////////////////////////////////////////

  static double calculateCreditToReverse({
    required SaleModel sale,
    required double refundAmount,
  }) {

    if (!sale.isCreditSale) {
      return 0;
    }

    if (sale.total <= 0) {
      return 0;
    }

    if (refundAmount >= sale.total) {
      return sale.creditAmount;
    }

    return (sale.creditAmount *
            refundAmount) /
        sale.total;
  }
}