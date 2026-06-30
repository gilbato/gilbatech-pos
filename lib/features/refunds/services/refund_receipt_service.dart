import '../../sales/models/sale_model.dart';

import '../models/refund_request_model.dart';

class RefundReceiptService {
  RefundReceiptService._();

  //////////////////////////////////////////////////
  // BUILD RECEIPT
  //////////////////////////////////////////////////

  static String build({
    required SaleModel sale,
    required RefundRequestModel request,
  }) {
    final buffer = StringBuffer();

    //////////////////////////////////////////////////
    // HEADER
    //////////////////////////////////////////////////

    buffer.writeln(
      '******** REFUND RECEIPT ********',
    );

    buffer.writeln();

    buffer.writeln(
      'Receipt : ${sale.receiptNumber}',
    );

    buffer.writeln(
      'Customer : ${sale.customerName}',
    );

    buffer.writeln(
      'Phone : ${sale.customerPhone}',
    );

    buffer.writeln(
      'Cashier : ${request.cashierName}',
    );

    buffer.writeln(
      'Date : ${request.createdAt}',
    );

    buffer.writeln();

    //////////////////////////////////////////////////
    // ITEMS
    //////////////////////////////////////////////////

    buffer.writeln(
      'Refunded Items',
    );

    buffer.writeln(
      '-----------------------------',
    );

    for (final item in request.items) {
      buffer.writeln(
        item.productName,
      );

      buffer.writeln(
        'Qty : ${item.refundQuantity}',
      );

      buffer.writeln(
        'Unit : ${item.unitPrice.toStringAsFixed(2)}',
      );

      buffer.writeln(
        'Total : ${item.refundValue.toStringAsFixed(2)}',
      );

      buffer.writeln();
    }

    //////////////////////////////////////////////////
    // TOTAL
    //////////////////////////////////////////////////

    buffer.writeln(
      '-----------------------------',
    );

    buffer.writeln(
      'Refund Total',
    );

    buffer.writeln(
      request.refundAmount.toStringAsFixed(2),
    );

    buffer.writeln();

    //////////////////////////////////////////////////
    // REASON
    //////////////////////////////////////////////////

    buffer.writeln(
      'Reason',
    );

    buffer.writeln(
      request.reason,
    );

    buffer.writeln();

    //////////////////////////////////////////////////
    // APPROVAL
    //////////////////////////////////////////////////

    if (request.approved) {
      buffer.writeln(
        'Approved By',
      );

      buffer.writeln(
        request.approvedBy,
      );

      buffer.writeln();
    }

    //////////////////////////////////////////////////
    // FOOTER
    //////////////////////////////////////////////////

    buffer.writeln(
      'Thank you.',
    );

    return buffer.toString();
  }
}