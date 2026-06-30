import '../../sales/models/sale_model.dart';

import '../models/refund_request_model.dart';
import '../models/refund_model.dart';

import 'refund_validation_service.dart';
import 'refund_inventory_service.dart';
import 'refund_customer_service.dart';
import 'refund_receipt_service.dart';
import 'refund_service.dart';

class RefundProcessingService {
  RefundProcessingService._();

  //////////////////////////////////////////////////
  // PROCESS REFUND
  //////////////////////////////////////////////////

  static Future<RefundModel> process({
    required SaleModel sale,
    required RefundRequestModel request,
  }) async {

    //////////////////////////////////////////////////
    // VALIDATION
    //////////////////////////////////////////////////

    await RefundValidationService.validate(
      sale: sale,
      request: request,
    );

    //////////////////////////////////////////////////
    // INVENTORY
    //////////////////////////////////////////////////

    if (request.restoreInventory) {
      await RefundInventoryService.restore(
        request.items,
      );
    }

    //////////////////////////////////////////////////
    // CUSTOMER CREDIT
    //////////////////////////////////////////////////

    if (request.reverseCustomerCredit) {
      await RefundCustomerService.reversePartialCredit(
        sale: sale,
        partialRefund:
            request.refundAmount,
      );
    }

    //////////////////////////////////////////////////
    // PROCESS REFUND
    //////////////////////////////////////////////////

    final refund =
        await RefundService.processRefund(

      sale: sale,

      cashierId:
          request.cashierId,

      cashierName:
          request.cashierName,

      cashierRole:
          request.cashierRole,

      refundAmount:
          request.refundAmount,

      reason:
          request.reason,

      refundedItems:
          request.items
              .map(
                (e) => e.toMap(),
              )
              .toList(),

      approved:
          request.approved,

      approvedBy:
          request.approvedBy,
    );

    //////////////////////////////////////////////////
    // RECEIPT
    //////////////////////////////////////////////////

    RefundReceiptService.build(
      sale: sale,
      request: request,
    );

    //////////////////////////////////////////////////
    // DONE
    //////////////////////////////////////////////////

    return refund;
  }
}