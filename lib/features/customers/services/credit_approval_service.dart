import 'customer_service.dart';

class CreditApprovalService {
  CreditApprovalService._();

  static Future<String> createApprovalRequest({
    String? customerId,
    String? customerName,
    String? saleId,
    String? receiptNumber,
    double? requestedAmount,
    String? requestedBy,
    String? requesterRole,
    String? notes,
  }) async {

    if (customerId == null ||
        requestedAmount == null) {
      return 'INVALID_REQUEST';
    }

    final customer =
        await CustomerService.getCustomerById(
      customerId,
    );

    if (customer == null) {
      return 'CUSTOMER_NOT_FOUND';
    }

    //////////////////////////////////////////////////
    // BLOCKED CUSTOMER
    //////////////////////////////////////////////////

    if (customer.isBlocked) {
      return 'CUSTOMER_BLOCKED';
    }

    //////////////////////////////////////////////////
    // CREDIT LIMIT
    //////////////////////////////////////////////////

    final exposure =
        customer.outstandingBalance +
        requestedAmount;

    if (exposure >
        customer.creditLimit) {
      return 'LIMIT_EXCEEDED';
    }

    //////////////////////////////////////////////////
    // APPROVED
    //////////////////////////////////////////////////

    return 'APPROVED';
  }

  static Future<bool> requestApproval({
    String? customerId,
    double? amount,
  }) async {

    final result =
        await createApprovalRequest(
      customerId: customerId,
      requestedAmount: amount,
    );

    return result == 'APPROVED';
  }
}