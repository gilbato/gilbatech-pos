import '../models/refund_item_model.dart';
import '../models/refund_request_model.dart';
import '../../sales/models/sale_model.dart';

class RefundValidationService {
  RefundValidationService._();

  //////////////////////////////////////////////////
// VALIDATE
//////////////////////////////////////////////////

static Future<void> validate({
  required SaleModel sale,
  required RefundRequestModel request,
}) async {
  validateRequest(request);

  //////////////////////////////////////////////////
  // SALE
  //////////////////////////////////////////////////

  if (sale.total <= 0) {
    throw Exception(
      'Invalid sale selected.',
    );
  }
}

//////////////////////////////////////////////////
// VALIDATE REQUEST
//////////////////////////////////////////////////

static void validateRequest(
  RefundRequestModel request,
) {
  validateReason(
    request.reason,
  );

  validateItems(
    request.items,
  );

  validateAmount(
    request.refundAmount,
  );

  validateApproval(
    cashierRole: request.cashierRole,
    approved: request.approved,
  );
}
  

  //////////////////////////////////////////////////
  // REASON
  //////////////////////////////////////////////////

  static void validateReason(
    String reason,
  ) {
    if (reason.trim().isEmpty) {
      throw Exception(
        'Refund reason is required.',
      );
    }

    if (reason.trim().length < 5) {
      throw Exception(
        'Please enter a meaningful refund reason.',
      );
    }
  }

  //////////////////////////////////////////////////
  // ITEMS
  //////////////////////////////////////////////////

  static void validateItems(
    List<RefundItemModel> items,
  ) {
    if (items.isEmpty) {
      throw Exception(
        'No refund items selected.',
      );
    }

    final selected =
        items.where(
      (e) => e.refundQuantity > 0,
    );

    if (selected.isEmpty) {
      throw Exception(
        'Select at least one product to refund.',
      );
    }

    for (final item in selected) {
      validateQuantity(item);
    }
  }

  //////////////////////////////////////////////////
// QUANTITY
//////////////////////////////////////////////////

static void validateQuantity(
  RefundItemModel item,
) {
  //////////////////////////////////////////////////
  // MUST REFUND AT LEAST ONE
  //////////////////////////////////////////////////

  if (item.refundQuantity <= 0) {
    throw Exception(
      '${item.productName}: refund quantity must be greater than zero.',
    );
  }

  //////////////////////////////////////////////////
  // CANNOT EXCEED REMAINING REFUNDABLE QUANTITY
  //////////////////////////////////////////////////

  if (item.refundQuantity >
      item.remainingQuantity) {
    throw Exception(
      '${item.productName}: only ${item.remainingQuantity} item(s) can still be refunded.',
    );
  }

  //////////////////////////////////////////////////
  // MODEL VALIDATION
  //////////////////////////////////////////////////

  if (!item.isValidRefund) {
    throw Exception(
      '${item.productName}: invalid refund quantity.',
    );
  }
}
  //////////////////////////////////////////////////
  // AMOUNT
  //////////////////////////////////////////////////

  static void validateAmount(
    double amount,
  ) {
    if (amount <= 0) {
      throw Exception(
        'Refund amount must be greater than zero.',
      );
    }
  }

  //////////////////////////////////////////////////
  // APPROVAL
  //////////////////////////////////////////////////

  static void validateApproval({
    required String cashierRole,
    required bool approved,
  }) {
    if (cashierRole
            .toLowerCase() ==
        'cashier' &&
        !approved) {
      throw Exception(
        'Manager approval is required.',
      );
    }
  }

  //////////////////////////////////////////////////
// DUPLICATE PRODUCT
//////////////////////////////////////////////////

static void validateDuplicateSelection(
  List<RefundItemModel> items,
) {
  final ids = <String>{};

  for (final item in items) {
    if (!item.selectedForRefund) {
      continue;
    }

    if (ids.contains(item.productId)) {
      throw Exception(
        '${item.productName} has been selected twice.',
      );
    }

    ids.add(item.productId);
  }
}
  //////////////////////////////////////////////////
  // INVENTORY
  //////////////////////////////////////////////////

  static void validateInventoryRestore(
    RefundItemModel item,
  ) {
    if (!item.restoreInventory) {
      return;
    }

    if (item.refundQuantity <= 0) {
      throw Exception(
        'Inventory restore quantity is invalid.',
      );
    }
  }

  //////////////////////////////////////////////////
  // CUSTOMER CREDIT
  //////////////////////////////////////////////////

  static void validateCustomerCredit({
    required bool isCreditSale,
    required String customerId,
  }) {
    if (!isCreditSale) {
      return;
    }

    if (customerId.trim().isEmpty) {
      throw Exception(
        'Credit sale customer not found.',
      );
    }
  }

  //////////////////////////////////////////////////
  // SAFE TO PROCESS
  //////////////////////////////////////////////////

  static bool canProcess(
    RefundRequestModel request,
  ) {
    try {
      validateRequest(request);
      return true;
    } catch (_) {
      return false;
    }
  }
}